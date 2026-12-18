"""Read the DME's DM declarations without loading a world or running spawn code."""

import argparse
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SLOTS = set("""head mask neck glasses cloak armor shirt suit armsleeves wrists gloves
pants shoes ring backl backr belt beltl beltr l_hand r_hand l_pocket r_pocket mouth
choker earring_l earring_r legwear_socks accessory underwear bra undershirt garter""".split())
HOOKS = ("after_spawn", "pre_outfit_equip", "pre_equip", "post_equip")
ITEM = r"/obj/item(?:/\w+)+"
TOKEN = re.compile(r'"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*[\s\S]*?\*/')
HEADER = re.compile(r"^(/(?:datum/(?:job|outfit)|obj/item)(?:/\w+)*)(\(.*\))?\s*$")
FIELD = re.compile(r"(?:var/(?:list/)?)?(\w+)\s*=\s*(.+)")
DEFINE = re.compile(r'^#define\s+(\w+)\s+("[^"\n]*"|-?\d+|/[\w/]+)\s*$', re.M)
LABEL = re.compile(r'"([^"[\]\\]{1,90})"')


def split_args(body):
    """Split only top-level commas, preserving quoted labels and nested pick(list())."""
    depth = start = 0
    for m in re.finditer(r'"(?:\\.|[^"\\])*"|[(),]', body):
        token = m[0]
        if token == "(":
            depth += 1
        elif token == ")":
            depth -= 1
        elif token == "," and not depth:
            yield body[start:m.start()].strip()
            start = m.end()
    if body[start:].strip():
        yield body[start:].strip()


def args(expr, name="list"):
    if expr.startswith(name + "(") and expr.endswith(")"):
        return list(split_args(expr[len(name) + 1:-1]))
    return []


def statements(text):
    """Yield physical source location, indentation and a joined logical statement."""
    pending = ""
    depth = 0
    for n, line in enumerate(text.splitlines(), 1):
        value = line.strip()
        if not value:
            continue
        if not pending or line.startswith("/"):
            number = n
            indent = len(line.expandtabs(4)) - len(line.lstrip())
            pending = ""
            depth = 0
        pending += " " + value.rstrip("\\")
        plain = TOKEN.sub("", value)
        depth += plain.count("(") - plain.count(")")
        if depth <= 0 and not value.endswith("\\"):
            yield number, indent, pending.strip()
            pending = ""


def item_models(expr):
    if re.fullmatch(ITEM, expr):
        return [expr]
    weighted = args(expr, "pickweight")
    if len(weighted) == 1:
        entries = args(weighted[0])
        if entries and all(re.fullmatch(ITEM + r"\s*=\s*[1-9]\d*", e) for e in entries):
            return [entry.partition("=")[0].strip() for entry in entries]
    models = args(expr, "pick")
    if len(models) == 1:
        models = args(models[0])
    if all(re.fullmatch(ITEM, model) for model in models):
        return models
    return []


class Analyzer:
    def __init__(self):
        self.fields = defaultdict(dict)
        self.hooks = defaultdict(dict)
        self.defines = {}
        self.verbs = {}
        self.review = []
        self.locations = {}

    def read(self, source, text):
        if not any(s in text for s in ("/datum/job", "/datum/outfit", "/obj/item", "#define", "set name")):
            return
        text = TOKEN.sub(lambda m: m[0] if m[0][0] == '"' else "\n" * m[0].count("\n"), text)
        self.defines.update(DEFINE.findall(text))
        for verb in re.finditer(r'^(/mob/[\w/]+)\([^\n]*\)\s+set name\s*=\s*"([^"[\]]+)"', text, re.M):
            self.verbs[verb[1]] = verb[2]
        owner = hook = None
        conditional = 0
        for line, depth, stmt in statements(text):
            if stmt.startswith("#if"):
                conditional += 1
            if stmt.startswith("#endif"):
                conditional = max(0, conditional - 1)
            if stmt.startswith("#"):
                continue
            if not depth:
                owner = hook = None
                header = HEADER.fullmatch(stmt)
                if not header:
                    continue
                owner = header[1]
                if conditional:
                    if owner.startswith(("/datum/job/", "/datum/outfit/")):
                        self.review.append(f"{source}:{line} conditional compilation {owner}")
                    owner = None
                    continue
                if header[2]:
                    owner, _, hook = owner.rpartition("/")
                    owner = owner.removesuffix("/proc")
                    if hook not in HOOKS + ("Initialize", "populate_contents"):
                        owner = None
                        continue
                    # DM can introduce a type solely by defining an override.
                    if owner.startswith(("/datum/job/", "/datum/outfit/")):
                        self.locations.setdefault(owner, f"{source}:{line}")
                    self.hooks[owner][hook] = []
                else:
                    self.locations[owner] = f"{source}:{line}"
                continue
            if not owner or conditional:
                continue
            if hook:
                self.hooks[owner][hook].append((depth, stmt, f"{source}:{line}"))
            elif field := FIELD.fullmatch(stmt):
                name, value = field.groups()
                if not owner.startswith("/obj/") or name in (
                    "list_reagents", "disguised_reagent", "populate_contents", "parent_type"
                ):
                    self.fields[owner][name] = value

    def lineage(self, path):
        seen = set()
        while path.count("/") >= 2:
            if path in seen:
                raise ValueError(f"parent_type cycle at {path}")
            seen.add(path)
            yield path
            path = self.fields.get(path, {}).get("parent_type", path.rpartition("/")[0])

    def inherited(self, path):
        fields = {}
        for ancestor in reversed(list(self.lineage(path))):
            fields.update(self.fields.get(ancestor, {}))
        return fields

    def grants(self, path):
        result = []
        for hook in HOOKS:
            bodies = []
            for ancestor in self.lineage(path):
                if ancestor in ("/datum/job", "/datum/job/advclass", "/datum/outfit"):
                    break  # Base behavior is read from the compiled job by DM.
                body = self.hooks.get(ancestor, {}).get(hook)
                if body is not None:
                    bodies.append(body)
                    if not any("..(" in s for _, s, _ in body):
                        break
            for body in reversed(bodies):
                result.extend(self.analyze_hook(body))
        return result

    def analyze_hook(self, body):
        rows = []
        scopes = []
        local = {}
        aliases = defaultdict(list)
        item_vars = defaultdict(list)
        previous = {}
        devotion = {}
        random_vars = set()
        for indent, stmt, location in body:
            while scopes and scopes[-1][0] >= indent:
                scopes.pop()
            if stmt.startswith("switch("):
                scopes.append((indent, "", stmt[7:-1]))
                continue
            test = re.fullmatch(r"(?:else )?if\((.*)\)", stmt)
            if test or stmt == "else":
                condition = test[1] if test else ""
                switch = scopes[-1][2] if scopes else None
                gender = re.fullmatch(r"\w+\.gender == (MALE|FEMALE)", condition)
                if switch and LABEL.findall(condition):
                    prefix = "Random" if switch in random_vars else "Choice"
                    label = prefix + " · " + " / ".join(LABEL.findall(condition))
                elif switch and re.fullmatch(r"\d+", condition):
                    prefix = "Random" if switch in random_vars or switch.startswith(("rand(", "pick(")) else "Variant"
                    label = f"{prefix} · {condition}"
                elif gender:
                    label = gender[1].title()
                elif not condition and previous.get(indent) in ("Female", "Male"):
                    label = "Male" if previous[indent] == "Female" else "Female"
                elif species := re.fullmatch(r"[\w?.]+\.id == (SPEC_ID_\w+)", condition):
                    label = self.defines.get(species[1], '"Conditional"').strip('"')
                elif condition.startswith("prob("):
                    label = "Random"
                else:
                    label = "Conditional"
                previous[indent] = label
                scopes.append((indent, label, None))
                if "equip_to_" not in condition:
                    continue

            context = " · ".join(label for _, label, _ in scopes if label)

            def emit(kind, target, value="", section="", quantity=1):
                group = " · ".join(filter(None, (context, section))) or "Additional grants"
                rows.append([kind, group, target, value, quantity])

            assignment = re.fullmatch(r"(?:var/(?:static/)?(?:list/)?)?(\w+)\s*=\s*(.+)", stmt)
            if assignment:
                name, expr = assignment.groups()
                expr = expr.removeprefix(name + " = ")
                expr = local.get(expr, expr)
                local[name] = expr
                if name not in SLOTS:
                    for model in item_models(expr):
                        item_vars[name].append((context, model))
                if expr.startswith(("pick(", "pickweight(", "rand(")):
                    random_vars.add(name)
                if name in SLOTS and expr != "null":
                    models = item_models(expr)
                    if not models:
                        self.review.append(f"{location} unresolved slot {name}")
                    for item in models:
                        emit("item", item, name, f"Random {name} · one" if len(models) > 1 else "Outfit")
                    continue
                if re.fullmatch(r"/datum/(?:attribute/)?skill/[\w/]+", expr):
                    aliases[name].append((context, expr))

            if packed := re.fullmatch(r"backpack_contents\s*\+?=\s*(list\(.*\))", stmt):
                for item, amount in self.contents(packed[1], location).items():
                    emit("item", item, "Pack", "Packed items", amount)
                continue

            menu = re.search(r"\b(select_equippable|pick_ogre_weapon)\((.*)\)$", stmt)
            if menu:
                parts = list(split_args(menu[2]))
                index = 2 if menu[1] == "pick_ogre_weapon" else 1
                if len(parts) <= index:
                    self.review.append(f"{location} unresolved menu arguments")
                    continue
                var = parts[index]
                title = next((m[1] for arg in parts if (m := re.fullmatch(r'message\s*=\s*"([^"[\]]+)"', arg))), "Choose one")
                options = args(local.get(var, var))
                if not options:
                    self.review.append(f"{location} unresolved equipment menu")
                for option in options:
                    pair = re.fullmatch(r'"([^"[\]]+)"\s*=\s*(.+)', option)
                    if not pair:
                        self.review.append(f"{location} unresolved option")
                        continue
                    bundle = args(pair[2])
                    models = bundle if bundle and all(re.fullmatch(ITEM, m) for m in bundle) else item_models(pair[2])
                    if pair[2] == "null":
                        emit("option", pair[1], "", title)
                    elif not models:
                        self.review.append(f"{location} unresolved model for {pair[1]}")
                    for item in models:
                        emit("item", item, pair[1] + (" · random model" if len(models) > 1 and not bundle else ""), title)
                continue

            new = re.search(r"\bnew\s+("+ITEM+r")\b", stmt)
            typed = re.match(r"var("+ITEM+r")/\w+\s*=\s*new\s*\(", stmt)
            if new or typed:
                emit("item", (new or typed)[1], "Gear")
                continue
            if dynamic := re.search(r"\bnew (\w+)\(", stmt):
                models = item_vars[dynamic[1]]
                for case, item in models:
                    section = "Random · one" if dynamic[1] in random_vars else ""
                    if case and case != context:
                        section = " · ".join(filter(None, (case, section)))
                    emit("item", item, "Gear", section)
                if not models and "/obj/item" in stmt and local.get(dynamic[1]) not in ("TRUE", "FALSE"):
                    self.review.append(f"{location} unresolved item constructor")
                continue

            call = re.search(r"\b(add_quirk|add_sheet|add_spell|grant_language|adjust_skillrank(?:_up_to)?|clamped_adjust_skillrank|adjust_stat_modifier|change_stat|ADD_TRAIT)\((.*)\)$", stmt)
            if not call:
                training = re.fullmatch(r"(\w+)\.make_(priest|acolyte|templar|cleric)\(\)", stmt)
                if training:
                    devotion[training[1]] = training[2].title()
                    continue
                grant = re.fullmatch(r"(\w+)\.grant_to\(\w+\)", stmt)
                if grant and grant[1] in devotion:
                    emit("option", "Devotion", devotion[grant[1]], "Depends on patron")
                    self.review.append(f"{location} patron-specific miracles and traits")
                    continue
                verb = re.search(r"\badd_verb\(\w+,\s*(/mob/[\w/]+)\)", stmt)
                if verb and verb[1] in self.verbs:
                    emit("option", self.verbs[verb[1]], "", "Abilities")
                    continue
                if re.search(r"\b(?:add_quirk|select_outfit|add_verb|grant_to|adjust_skill_level|set_skillrank)\(|backpack_contents\s*[+=]", stmt):
                    self.review.append(f"{location} check dynamic grant: {stmt[:100]}")
                continue
            fn = call[1]
            values = [self.defines.get(v, v) for v in split_args(call[2])]
            if len(values) < (2 if "skillrank" in fn or fn in ("ADD_TRAIT", "adjust_stat_modifier", "change_stat") else 1):
                self.review.append(f"{location} unresolved arguments for {fn}")
                continue
            if fn == "add_quirk" and values[0].startswith("/datum/quirk/"):
                emit("quirk", values[0])
            elif fn == "add_sheet" and values[0].startswith("/datum/attribute_holder/sheet/job/"):
                emit("sheet", values[0])
            elif fn == "add_spell" and re.fullmatch(r"/datum/action/cooldown/spell/[\w/]+", values[0]):
                emit("spell", values[0])
            elif fn == "grant_language" and re.fullmatch(r"/datum/language/[\w/]+", values[0]):
                emit("language", values[0])
            elif fn == "ADD_TRAIT" and LABEL.fullmatch(values[1]):
                emit("trait", values[1].strip('"'))
            elif "skillrank" in fn and args(values[1], "pick"):
                amounts = args(values[1], "pick")
                if values[0].startswith("/datum/") and all(v.isdigit() for v in amounts):
                    emit("skill", values[0], " / ".join(f"+{int(v)*10}" for v in amounts), "Random · one")
                else:
                    self.review.append(f"{location} unresolved random skill")
            elif "skillrank" in fn and re.fullmatch(r"-?\d+", values[1]):
                amount = int(values[1]) * 10
                value = f"min {amount}" if fn.endswith("_up_to") else f"{amount:+}"
                if fn.startswith("clamped") and len(values) > 2 and values[2].isdigit():
                    value += f" (max {int(values[2])*10})"
                if values[0].startswith("/datum/"):
                    emit("skill", values[0], value)
                elif values[0] in aliases:
                    for case, skill in aliases[values[0]]:
                        emit("skill", skill, value, case)
                else:
                    self.review.append(f"{location} unresolved skill")
            elif fn in ("adjust_stat_modifier", "change_stat") and re.fullmatch(r"-?\d+", values[-1]) and LABEL.fullmatch(values[-2]):
                emit("stat", values[-2].strip('"'), f"{int(values[-1]):+}")
            else:
                self.review.append(f"{location} unresolved {fn}")
        return rows

    def contents(self, expr, location, reagent=False):
        result = {}
        for entry in args(expr):
            path, _, count = entry.partition("=")
            path = path.strip()
            count = count.strip() or "1"
            pattern = r"/datum/reagent/[\w/]+" if reagent else ITEM
            if not re.fullmatch(pattern, path) or not re.fullmatch(r"\d+(?:\.\d+)?", count):
                self.review.append(f"{location} unresolved contents")
                if reagent:
                    return None
                continue
            if float(count) > 0:
                result[path] = result.get(path, 0) + float(count)
        return result

    def build(self):
        jobs, kits, recipes, bags = {}, {}, {}, {}
        for path, location in sorted(self.locations.items()):
            if path.startswith("/datum/job/"):
                jobs[path] = self.grants(path)
            elif path.startswith("/datum/outfit/"):
                rows = []
                for key, expr in self.inherited(path).items():
                    if key in SLOTS and expr != "null":
                        models = item_models(expr)
                        if not models:
                            self.review.append(f"{location} unresolved slot {key}")
                        for item in models:
                            group = f"Random {key} · one" if len(models) > 1 else "Base outfit"
                            rows.append(["item", group, item, key, 1])
                    if key in ("backpack_contents", "scabbards") and expr != "null":
                        group, slot = ("Packed items", "Pack") if key == "backpack_contents" else ("Scabbards", "Sheath")
                        if not expr.startswith("list("):
                            self.review.append(f"{location} check dynamic {key}")
                        for item, count in self.contents(expr, location).items():
                            rows.append(["item", group, item, slot, count])
                kits[path] = rows + self.grants(path)

        # Only follow items reachable from equipment. Never infer a disguised fill.
        pending = {row[2] for table in (jobs, kits) for rows in table.values()
                   for row in rows if row[0] == "item"}
        visited = set()
        while pending:
            path = pending.pop()
            if path in visited:
                continue
            visited.add(path)
            fields = self.inherited(path)
            location = self.locations.get(path, path)
            if path.startswith("/obj/item/storage/"):
                entries = self.contents(fields.get("populate_contents", ""), location)
                if entries:
                    bags[path] = entries
                    pending.update(entries)
                if path in self.hooks and "populate_contents" in self.hooks[path]:
                    self.review.append(f"{location} custom storage fill")
            if not path.startswith("/obj/item/reagent_containers/glass/"):
                continue
            if fields.get("disguised_reagent", "null") != "null":
                continue
            expr = fields.get("list_reagents", "")
            dynamic = any(re.search(r"\b(?:add_reagent|add_reagent_list|clear_reagents|list_reagents)\b", s)
                          for owner in self.lineage(path) if owner != "/obj/item/reagent_containers"
                          for _, s, _ in self.hooks.get(owner, {}).get("Initialize", []))
            if not dynamic and expr == "null" and path in self.locations:
                recipes[path] = {}
                continue
            if dynamic or not expr.startswith("list(") or not expr.endswith(")"):
                self.review.append(f"{location} verify initial fill of {path}")
                continue
            recipe = self.contents(expr, location, reagent=True)
            if recipe is not None and len(recipe) <= 1:
                recipes[path] = recipe
            elif recipe:
                self.review.append(f"{location} check mixture reactions")
        return {"jobs": jobs, "outfits": kits, "recipes": recipes, "bags": bags}


def read_project(root):
    analyzer = Analyzer()
    dme = (root / "vanderlin.dme").read_text(encoding="utf-8-sig")
    for include in re.findall(r'^\s*#include\s+"([^"]+\.dm)"', dme, re.M):
        source = include.replace("\\", "/")
        if source.startswith(("code/modules/unit_tests/", "modular_rmh/code/modules/jobs/class_codex/")):
            continue
        data = (root / source).read_bytes()
        if any(key in data for key in (b"/datum/job", b"/datum/outfit", b"/obj/item", b"#define", b"set name")):
            analyzer.read(source, data.decode("utf-8-sig", errors="replace"))
    return analyzer


def analyze(root):
    analyzer = read_project(root)
    return analyzer.build(), analyzer.review


def save(path, text):
    data = text.encode("utf-8")
    if not path.exists() or path.read_bytes() != data:
        path.parent.mkdir(parents=True, exist_ok=True)
        temp = path.with_suffix(path.suffix + ".tmp")
        temp.write_bytes(data)
        temp.replace(path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    root = parser.parse_args().root
    data, review = analyze(root)
    if not data["jobs"] or not data["outfits"]:
        raise SystemExit("Class codex: no jobs or outfits found")
    payload = json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    save(root / "tmp/class_codex.json", payload)
    save(root / "tmp/class_codex_review.txt", "".join(line + "\n" for line in sorted(set(review))))
    print("Class codex:", {key: len(rows) for key, rows in data.items()}, "review:", len(set(review)))
