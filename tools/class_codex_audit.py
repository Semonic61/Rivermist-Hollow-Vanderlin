"""List declarations and dynamic hooks from the same include tree as the generator."""

import csv
import sys

from class_codex import ROOT, read_project


def report():
    reader = read_project(ROOT)
    data = reader.build()
    for path, rows in data["jobs"].items():
        fields = reader.inherited(path)
        owners = list(reader.lineage(path))
        equipment = 0
        for kit in {fields.get("outfit"), fields.get("outfit_female")}:
            if kit and kit.startswith("/datum/outfit/"):
                owners.extend(reader.lineage(kit))
                equipment += len(data["outfits"].get(kit, []))
        sources = list(dict.fromkeys(reader.locations.get(owner, "").split(":")[0]
                                    for owner in owners))
        review = sorted({note for note in reader.review
                         if note.partition(":")[0] in sources})
        yield (fields.get("title", "").strip('"'), path, reader.locations[path],
               len(rows), equipment, " | ".join(review))


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("Title", "Job type", "Declaration", "Parsed hook rows",
                     "Outfit rows", "Files to review (includes inherited sources)"))
    writer.writerows(report())
