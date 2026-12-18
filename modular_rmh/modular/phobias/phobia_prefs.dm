// Phobias window: saved choices, quirk point, fitting at spawn, the creator's data and actions,
// and the move of the old fear quirks into phobias.

/datum/preferences
	/// Phobias window choices: source id = settings from sanitize_phobia_config().
	var/list/phobias = list()

/// Quirk points the phobias give: the sum of their scores, at least the minimum for any phobia,
/// at most the cap.
/datum/preferences/proc/phobia_point_value()
	if(!length(phobias))
		return 0
	var/total = 0
	for(var/source_id in phobias)
		var/datum/phobia_source/source = get_phobia_source(source_id)
		if(source)
			total += phobia_config_points(phobias[source_id], source)
	return clamp(total, PHOBIA_POINTS_MIN, PHOBIA_POINTS_MAX)

/datum/preferences/proc/validate_phobias()
	if(!islist(phobias))
		phobias = list()
		return
	var/list/clean = list()
	for(var/raw_id in phobias)
		if(length(clean) >= PHOBIA_MAX)
			break
		var/datum/phobia_source/source = get_phobia_source("[raw_id]")
		if(!source || clean[source.id])
			continue
		clean[source.id] = sanitize_phobia_config(phobias[raw_id], source)
	phobias = clean

/// Runs in apply_prefs_to(). Preview bodies get no phobias.
/datum/preferences/proc/apply_phobias_to_human(mob/living/carbon/human/character, character_setup = FALSE)
	if(!ishuman(character))
		return
	character.remove_phobias_from(PHOBIA_ORIGIN_PREFS)
	if(character_setup || istype(character, /mob/living/carbon/human/dummy))
		return
	for(var/source_id in phobias)
		character.add_phobia(source_id, phobias[source_id], PHOBIA_ORIGIN_PREFS)

/*
 * CHARACTER CREATOR
 */

/// Fears, reactions and limits, the same for every character.
/proc/phobia_catalog_data()
	var/static/list/catalog
	if(catalog)
		return catalog
	var/list/categories = list()
	for(var/category_id in GLOB.phobia_categories)
		categories += list(list("id" = category_id, "name" = GLOB.phobia_categories[category_id]))
	var/list/sources = list()
	for(var/source_id in GLOB.phobia_sources)
		var/datum/phobia_source/source = GLOB.phobia_sources[source_id]
		if(istype(source, /datum/phobia_source/race))
			var/datum/phobia_source/race/race = source
			race.describe_species()
		var/usable = source.usable_triggers()
		sources += list(list(
			"id" = source.id,
			"name" = source.name,
			"desc" = source.desc,
			"category" = source.category,
			"sight" = (usable & PHOBIA_TRIGGER_SIGHT) ? 1 : 0,
			"examine" = (usable & PHOBIA_TRIGGER_EXAMINE) ? 1 : 0,
			"hearing" = (usable & PHOBIA_TRIGGER_HEARING) ? 1 : 0,
			"philia" = source.philia_capable ? 1 : 0,
		))
	var/list/reactions = list()
	for(var/reaction_id in GLOB.phobia_reactions)
		var/datum/phobia_reaction/reaction = GLOB.phobia_reactions[reaction_id]
		reactions += list(list(
			"id" = reaction.id,
			"name" = reaction.name,
			"desc" = reaction.desc,
			"allowed" = reaction.allowed_triggers,
			"defaults" = reaction.default_triggers & reaction.allowed_triggers,
			"hard" = reaction.hard_cc ? 1 : 0,
			"severity" = reaction.severity,
		))
	var/list/emotes = list()
	for(var/emote_key in GLOB.phobia_emote_keys)
		emotes += list(list("key" = emote_key, "name" = GLOB.phobia_emote_keys[emote_key]))
	catalog = list(
		"categories" = categories,
		"sources" = sources,
		"reactions" = reactions,
		"emotes" = emotes,
		"triggers" = list(
			"sight" = PHOBIA_TRIGGER_SIGHT,
			"examine" = PHOBIA_TRIGGER_EXAMINE,
			"hearing" = PHOBIA_TRIGGER_HEARING,
		),
		"max" = PHOBIA_MAX,
		"max_emotes" = PHOBIA_MAX_EMOTES,
		"custom_max" = PHOBIA_CUSTOM_EMOTE_MAX,
		"cooldown_min" = PHOBIA_COOLDOWN_MIN,
		"cooldown_max" = PHOBIA_COOLDOWN_MAX,
		"cooldown_default" = PHOBIA_COOLDOWN_DEFAULT,
		"points_min" = PHOBIA_POINTS_MIN,
		"points_max" = PHOBIA_POINTS_MAX,
		"severity_points" = list(
			PHOBIA_SEVERITY_FLAVOUR,
			PHOBIA_SEVERITY_MILD,
			PHOBIA_SEVERITY_STRONG,
			PHOBIA_SEVERITY_SEVERE,
		),
		"progress_steps" = PHOBIA_PROGRESS_STEPS,
		"progress_cooldown" = PHOBIA_PROGRESS_COOLDOWN / (1 SECONDS),
	)
	return catalog

/datum/preferences/proc/character_creator_phobia_data()
	var/list/entries = list()
	for(var/source_id in phobias)
		var/list/config = phobias[source_id]
		var/datum/phobia_source/source = get_phobia_source(source_id)
		entries += list(list(
			"source" = source_id,
			"reactions" = config["reactions"],
			"emotes" = config["emotes"],
			"custom" = config["custom"],
			"cooldown" = config["cooldown"],
			"progression" = config["progression"],
			"philia" = config["philia"],
			"points" = source ? phobia_config_points(config, source) : 0,
		))
	return list(
		"entries" = entries,
		"points" = phobia_point_value(),
		"balance" = calculate_quirk_balance(),
	)

/// One change from the window. TRUE when the saved choices changed.
/datum/preferences/proc/character_creator_phobia_act(mob/user, list/params)
	var/datum/phobia_source/source = get_phobia_source(params["source"])
	if(!source)
		return FALSE
	var/list/config = phobias[source.id]
	var/list/before = phobias.Copy()
	switch(params["op"])
		if("add")
			if(config || length(phobias) >= PHOBIA_MAX)
				return FALSE
			phobias[source.id] = default_phobia_config(source)
		if("remove")
			if(!config)
				return FALSE
			phobias -= source.id
		if("reaction")
			var/datum/phobia_reaction/reaction = GLOB.phobia_reactions["[params["reaction"]]"]
			var/triggers = text2num("[params["triggers"]]")
			if(!config || !reaction || !isnum(triggers))
				return FALSE
			var/list/changed = config.Copy()
			var/list/changed_reactions = config["reactions"]
			changed_reactions = changed_reactions.Copy()
			changed_reactions[reaction.id] = triggers
			changed["reactions"] = changed_reactions
			phobias[source.id] = sanitize_phobia_config(changed, source)
		if("emote")
			var/emote_key = "[params["emote"]]"
			if(!config || !(emote_key in GLOB.phobia_emote_keys))
				return FALSE
			var/list/changed = config.Copy()
			var/list/changed_emotes = config["emotes"]
			changed_emotes = changed_emotes.Copy()
			if(text2num("[params["on"]]"))
				if(length(changed_emotes) >= PHOBIA_MAX_EMOTES)
					return FALSE
				changed_emotes |= emote_key
			else
				changed_emotes -= emote_key
			changed["emotes"] = changed_emotes
			phobias[source.id] = sanitize_phobia_config(changed, source)
		if("custom")
			if(!config)
				return FALSE
			var/text = params["text"]
			var/clean_text = sanitize_phobia_custom_emote(text)
			if(istext(text) && length(trim(text)) && !length(clean_text))
				to_chat(user, span_warning("That emote cannot be used."))
				return FALSE
			var/list/changed = config.Copy()
			changed["custom"] = clean_text
			phobias[source.id] = sanitize_phobia_config(changed, source)
		if("cooldown")
			var/seconds = text2num("[params["seconds"]]")
			if(!config || !isnum(seconds))
				return FALSE
			var/list/changed = config.Copy()
			changed["cooldown"] = seconds
			phobias[source.id] = sanitize_phobia_config(changed, source)
		if("progression", "philia")
			if(!config)
				return FALSE
			var/list/changed = config.Copy()
			var/turn_on = text2num("[params["on"]]") ? 1 : 0
			changed[params["op"]] = turn_on
			var/list/clean = sanitize_phobia_config(changed, source)
			if(clean[params["op"]] != turn_on)
				return FALSE
			phobias[source.id] = clean
		else
			return FALSE
	if(calculate_quirk_balance() < 0)
		phobias = before
		to_chat(user, span_warning("That would leave too few quirk points. Remove a positive quirk first."))
		return FALSE
	if(user)
		update_menu_data(user)
	return TRUE

/*
 * OLD FEAR QUIRKS
 *
 * Traumatized, Fear of Darkness and Jesterphobic became phobias. Their reactions
 * are kept close to what the quirks did.
 */

/// Freeze and scream, as Traumatized did.
/proc/phobia_preset_freeze()
	return sanitize_phobia_config(list(
		"reactions" = list("stupor" = PHOBIA_TRIGGER_SIGHT),
		"emotes" = list("scream"),
		"cooldown" = 30,
	))

/// Scream and falter in the dark, as Fear of Darkness did.
/proc/phobia_preset_darkness()
	return sanitize_phobia_config(list(
		"reactions" = list(
			"nervous_thoughts" = PHOBIA_TRIGGER_SIGHT,
			"hesitation" = PHOBIA_TRIGGER_SIGHT,
		),
		"emotes" = list("scream"),
		"cooldown" = 30,
	))

/// Shiver and scream; used for jesters and for phobias from brain traumas.
/proc/phobia_preset_shaken()
	return sanitize_phobia_config(list(
		"reactions" = list(
			"shiver" = PHOBIA_TRIGGER_SIGHT | PHOBIA_TRIGGER_EXAMINE,
			"nervous_thoughts" = PHOBIA_TRIGGER_SIGHT | PHOBIA_TRIGGER_HEARING,
			"stutter" = PHOBIA_TRIGGER_HEARING,
			"hesitation" = PHOBIA_TRIGGER_SIGHT,
		),
		"emotes" = list("scream"),
		"cooldown" = 30,
	))

/// Phobias for the old fear quirks in a saved or exported quirk list. Quirk types may be paths,
/// path text, or the "legacy_fear:<name>" text that migrate_fear_quirk_save() leaves for dead paths.
/proc/phobias_from_legacy_quirks(list/quirk_entries)
	var/list/found = list()
	if(!islist(quirk_entries))
		return found
	for(var/list/entry in quirk_entries)
		if(!islist(entry))
			continue
		switch(replacetext("[entry["type"]]", "legacy_fear:", "/datum/quirk/negative/"))
			if("/datum/quirk/negative/traumatized")
				var/list/picks = islist(entry["value"]) ? entry["value"] : list(entry["value"])
				var/added = FALSE
				for(var/pick in picks)
					var/source_id = legacy_traumatized_source("[pick]")
					if(source_id && !found[source_id])
						found[source_id] = phobia_preset_freeze()
						added = TRUE
				// The quirk feared goblins when no fear was picked.
				if(!added && !found["race_goblin"])
					found["race_goblin"] = phobia_preset_freeze()
			if("/datum/quirk/negative/fear_darkness")
				found["darkness"] = phobia_preset_darkness()
			if("/datum/quirk/negative/jesterphobia")
				found["jesters"] = phobia_preset_shaken()
	return found

/// Phobia id for one Traumatized pick, or null. Race fears come before creature families.
/proc/legacy_traumatized_source(pick)
	if(pick == "Nobles")
		return "nobles"
	var/species_type = text2path(pick)
	if(!ispath(species_type, /datum/species))
		return null
	var/datum/phobia_source/family_match
	for(var/source_id in GLOB.phobia_sources)
		var/datum/phobia_source/source = GLOB.phobia_sources[source_id]
		if(!source.species_types?[species_type])
			continue
		if(istype(source, /datum/phobia_source/race))
			return source.id
		family_match ||= source
	return family_match?.id

/// Savefile step: moves the old fear quirks of a slot into its phobias.
/datum/preferences/proc/migrate_fear_quirk_save(savefile/S)
	var/quirk_text = S.ExportText("quirks")
	var/static/regex/fear_check = regex(@"/datum/quirk/negative/(traumatized|fear_darkness|jesterphobia)\b")
	if(!quirk_text || !fear_check.Find(quirk_text))
		return
	// Dead paths read back as null, so they become text first.
	var/static/regex/fear_paths = regex(@"/datum/quirk/negative/(traumatized|fear_darkness|jesterphobia)\b", "g")
	S.ImportText("quirks", fear_paths.Replace(quirk_text, "\"legacy_fear:$1\""))
	var/list/quirk_data
	S["quirks"] >> quirk_data
	if(!islist(quirk_data))
		return
	var/list/found = phobias_from_legacy_quirks(quirk_data)
	for(var/list/entry in quirk_data.Copy())
		if(islist(entry) && istext(entry["type"]) && findtext(entry["type"], "legacy_fear:") == 1)
			quirk_data -= list(entry)
	WRITE_FILE(S["quirks"], quirk_data)
	if(!length(found))
		return
	var/list/saved
	S["phobias"] >> saved
	if(!islist(saved))
		saved = list()
	for(var/source_id in found)
		if(!saved[source_id] && length(saved) < PHOBIA_MAX)
			saved[source_id] = found[source_id]
	WRITE_FILE(S["phobias"], saved)
	if(parent)
		to_chat(parent, span_notice("Your fear quirks are now phobias, in the Phobias section of character setup. Check your quirk points there."))
