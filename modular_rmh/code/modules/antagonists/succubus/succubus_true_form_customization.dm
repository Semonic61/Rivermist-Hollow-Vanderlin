// Per-character demon form profile: the name, look and anatomy of a succubus's true flesh.
// Fields left on their defaults follow the character the demon is derived from.

/// Saved per character slot, since the demon is derived from that character.
/datum/preference/list_type/succubus_true_form
	savefile_key = "succubus_true_form"
	savefile_identifier = PREF_CHARACTER
	category = "succubus"
	// Only the demon body reads this; the ordinary character spawn never applies it.
	should_apply = FALSE
	var/static/list/choice_fields = list(
		"pronouns" = "Pronouns",
		"skin" = "Skin",
		"horns" = "Horns",
		"hair_style" = "Hair style",
		"penis" = "Penis",
		"vagina" = "Vagina",
		"breasts" = "Breasts",
	)
	var/static/list/color_fields = list(
		"hair_color" = "Hair color",
		"eye_color" = "Eye color",
	)

/datum/preferences
	var/succubus_true_form_prompt = FALSE

/client/verb/customize_succubus_true_form()
	set name = "Demon Form Customization"
	set category = "Preferences"
	var/datum/preference/list_type/succubus_true_form/customization = GLOB.preference_entries[/datum/preference/list_type/succubus_true_form]
	customization?.handle_link(prefs, mob)

/// Demon skin tone name -> color.
/proc/get_succubus_skin_tones()
	var/static/list/skin_tones
	if(!skin_tones)
		var/datum/species/demon/demon_species = new
		skin_tones = demon_species.get_skin_list()
	return skin_tones

/// Horn style name -> sprite accessory type: the demon's own longhorns, then every tiefling style.
/proc/get_succubus_horn_options()
	var/static/list/horn_options
	if(!horn_options)
		horn_options = list()
		var/list/horn_types = list(/datum/sprite_accessory/horns/longhorns)
		var/datum/customizer_choice/organ/horns/tiefling/horn_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/organ/horns/tiefling)
		if(horn_choice)
			horn_types |= horn_choice.sprite_accessories
		for(var/horn_type in horn_types)
			var/datum/sprite_accessory/horn_style = SPRITE_ACCESSORY(horn_type)
			if(horn_style)
				horn_options[horn_style.name] = horn_type
	return horn_options

/// Hair style name -> sprite accessory type, from the humanoid head hair list.
/proc/get_succubus_hair_options()
	var/static/list/hair_options
	if(!hair_options)
		hair_options = list()
		var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
		for(var/style_type in hair_choice?.sprite_accessories)
			var/datum/sprite_accessory/style = SPRITE_ACCESSORY(style_type)
			if(style)
				hair_options[style.name] = style_type
	return hair_options

/datum/preference/list_type/succubus_true_form/create_default_value(datum/preferences/prefs)
	return list(
		// A null name, color or "inherit" follows the character; "random" skin rolls a fresh tone each life.
		"name" = null,
		"pronouns" = "inherit",
		"skin" = "random",
		"horns" = /datum/sprite_accessory/horns/longhorns,
		"hair_style" = "inherit",
		"hair_color" = null,
		"eye_color" = null,
		"penis" = "inherit",
		"vagina" = "inherit",
		"breasts" = "inherit",
	)

/// Label -> stored value for a choice field, or null for any other field.
/datum/preference/list_type/succubus_true_form/proc/get_options(field)
	switch(field)
		if("pronouns")
			return list("Same as my character" = "inherit", HE_HIM = HE_HIM, SHE_HER = SHE_HER, THEY_THEM = THEY_THEM, IT_ITS = IT_ITS)
		if("skin")
			var/list/skin_options = list("Random each life" = "random")
			for(var/tone_name in get_succubus_skin_tones())
				skin_options[tone_name] = tone_name
			return skin_options
		if("horns")
			return get_succubus_horn_options()
		if("hair_style")
			return list("Same as my character" = "inherit") + get_succubus_hair_options()
		if("penis", "vagina", "breasts")
			return list("Same as my character" = "inherit", "Present" = "present", "None" = "absent")
	return null

/datum/preference/list_type/succubus_true_form/deserialize(list/input, datum/preferences/prefs)
	var/list/profile = create_default_value(prefs)
	if(!islist(input))
		return profile
	if(istext(input["name"]))
		profile["name"] = reject_bad_name(input["name"])
	for(var/field in color_fields)
		var/color = input[field]
		if(istext(color) && findtext(color, GLOB.is_color))
			profile[field] = sanitize_hexcolor(color, 6, TRUE)
	for(var/field in choice_fields)
		var/list/options = get_options(field)
		for(var/label in options)
			if(options[label] == input[field])
				profile[field] = input[field]
				break
	return profile

/datum/preference/list_type/succubus_true_form/serialize(list/input)
	return deepCopyList(input)

/datum/preference/list_type/succubus_true_form/handle_link(datum/preferences/prefs, mob/user)
	if(!prefs || user?.client?.prefs != prefs)
		return
	var/list/profile = prefs.read_preference(type)
	var/character_name = html_encode(prefs.read_preference(/datum/preference/text/real_name))
	var/list/page = list("<h2>Demon Form</h2>")
	page += "<p>Saved with [character_name]. These choices shape your true flesh when this character awakens as a succubus or incubus. Anything left as \"same as my character\" follows the character.</p>"
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(user)
	if(succubus_antag?.is_preparing_in_lair())
		page += "<p><b>While you prepare in your lair, changes reshape your true flesh at once, or when you next shed a disguise there.</b></p>"
	else if(succubus_antag)
		page += "<p><b>You have entered the mortal world. Changes now take effect in your next life.</b></p>"
	var/name_text = profile["name"] ? html_encode(profile["name"]) : "<i>same as my character</i>"
	page += "<b>Name:</b> [name_text] <a href='byond://?src=[REF(src)];field=name'>Change</a> &middot; <a href='byond://?src=[REF(src)];field=clear_name'>Same as my character</a><br>"
	for(var/field in color_fields)
		var/color = profile[field]
		if(color)
			page += "<b>[color_fields[field]]:</b> <span style='color:[color]'>&#9679;</span> <a href='byond://?src=[REF(src)];field=[field]'>[color]</a> &middot; <a href='byond://?src=[REF(src)];field=clear_[field]'>Same as my character</a><br>"
		else
			page += "<b>[color_fields[field]]:</b> <a href='byond://?src=[REF(src)];field=[field]'><i>same as my character</i></a><br>"
	for(var/field in choice_fields)
		var/list/options = get_options(field)
		var/current_label
		for(var/label in options)
			if(options[label] == profile[field])
				current_label = label
				break
		page += "<b>[choice_fields[field]]:</b> <a href='byond://?src=[REF(src)];field=[field]'>[html_encode(current_label)]</a><br>"
	page += "<p>Horns, a barbed tail and wings always mark the demon. Hair color also colors a beard. Open this menu through Preferences &rarr; Demon Form Customization.</p>"
	var/datum/browser/popup = new(user, "succubus_true_form", "Demon Form Customization", 540, 560)
	popup.set_content(page.Join())
	popup.open()

/datum/preference/list_type/succubus_true_form/Topic(href, list/href_list)
	var/mob/user = usr
	var/datum/preferences/prefs = user?.client?.prefs
	if(!prefs || prefs.succubus_true_form_prompt)
		return
	var/field = href_list["field"]
	var/list/profile = prefs.read_preference(type)
	var/new_value
	var/changed = FALSE
	prefs.succubus_true_form_prompt = TRUE
	switch(field)
		if("clear_name")
			field = "name"
			changed = TRUE
		if("clear_hair_color")
			field = "hair_color"
			changed = TRUE
		if("clear_eye_color")
			field = "eye_color"
			changed = TRUE
		if("name")
			var/entered = browser_input_text(user, "Choose your demon's name.", "Demon Form Customization", profile["name"], MAX_NAME_LEN, encode = FALSE)
			new_value = reject_bad_name(entered)
			changed = !isnull(new_value)
			if(entered && !changed)
				to_chat(user, span_warning("That name will not do."))
		if("hair_color", "eye_color")
			var/entered = input(user, "Choose your demon's [LOWER_TEXT(color_fields[field])].", "Demon Form Customization", profile[field] || "#ffffff") as color|null
			if(entered)
				new_value = sanitize_hexcolor(entered, 6, TRUE)
				changed = TRUE
		else
			if(field in choice_fields)
				var/list/options = get_options(field)
				var/chosen = browser_input_list(user, "Choose your demon's [LOWER_TEXT(choice_fields[field])].", "Demon Form Customization", options)
				if(chosen in options)
					new_value = options[chosen]
					changed = TRUE
	if(QDELETED(prefs))
		return
	prefs.succubus_true_form_prompt = FALSE
	if(user?.client?.prefs != prefs)
		return
	if(changed)
		profile = deepCopyList(prefs.read_preference(type))
		profile[field] = new_value
		prefs.write_preference(type, profile)
		prefs.save_character()
		var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(user)
		succubus_antag?.on_true_form_profile_edited()
	handle_link(prefs, user)

// --- Applying the profile to her true flesh -------------------------------------------------------

/datum/antagonist/succubus
	/// The demon form profile changed while she wore a disguise in her lair; she takes the new shape when she sheds it there.
	var/true_form_profile_pending = FALSE
	/// Skin tone rolled when her demon form was first derived, kept while the profile asks for a random tone.
	var/demon_skin_tone

/datum/antagonist/succubus/proc/get_owner_prefs()
	RETURN_TYPE(/datum/preferences)
	var/client/owner_client = owner?.current?.client
	if(owner_client)
		return owner_client.prefs
	if(owner?.key)
		return GLOB.preferences_datums[ckey(owner.key)]

/// Applies the demon form profile, or the owner's saved one, to her true flesh. Fields that follow
/// the character are reset from starting_form, so clearing an override restores the character's look.
/// The caller refreshes the body's appearance afterward.
/datum/antagonist/succubus/proc/apply_true_form_profile(mob/living/carbon/human/body, list/profile)
	if(!istype(body) || !istype(body.dna?.species, /datum/species/demon))
		return FALSE
	var/datum/preference/list_type/succubus_true_form/customization = GLOB.preference_entries[/datum/preference/list_type/succubus_true_form]
	if(isnull(profile))
		var/datum/preferences/owner_prefs = get_owner_prefs()
		profile = owner_prefs?.read_preference(/datum/preference/list_type/succubus_true_form)
	profile = customization.deserialize(profile)

	if(profile["name"])
		body.real_name = profile["name"]
		body.dna.real_name = profile["name"]
	else if(starting_form)
		body.real_name = starting_form.real_name
		body.dna.real_name = starting_form.dna.real_name
	if(profile["pronouns"] != "inherit")
		body.pronouns = profile["pronouns"]
	else if(starting_form)
		body.pronouns = starting_form.pronouns

	demon_skin_tone ||= body.skin_tone
	var/list/skin_tones = get_succubus_skin_tones()
	body.skin_tone = (profile["skin"] != "random" && skin_tones[profile["skin"]]) || demon_skin_tone
	body.dna.update_ui_block(DNA_SKIN_TONE_BLOCK)

	// Each horn is a separate organ, so every organ in the slot takes the style.
	var/list/horn_organs = body.getorganslotlist(ORGAN_SLOT_HORNS)
	for(var/obj/item/organ/horn as anything in horn_organs)
		horn.set_accessory_type(profile["horns"])
	if(length(horn_organs))
		var/obj/item/organ/first_horn = horn_organs[1]
		body.dna.organ_dna[ORGAN_SLOT_HORNS] = first_horn.create_organ_dna()

	starting_form?.restore_appearance_features(body)
	var/hair_style = profile["hair_style"] != "inherit" ? profile["hair_style"] : null
	set_true_form_hair(body, hair_style, profile["hair_color"])
	var/right_eye_color = profile["eye_color"] || starting_form?.eye_color_right
	var/left_eye_color = profile["eye_color"] || starting_form?.eye_color_left
	if(right_eye_color)
		body.set_eye_color(right_eye_color, left_eye_color, FALSE, TRUE)

	apply_true_form_anatomy(body, profile)
	body.update_organ_colors()
	return TRUE

/// Sets head hair style and color, growing hair on a bald head when a style is chosen. Color also applies to a beard.
/datum/antagonist/succubus/proc/set_true_form_hair(mob/living/carbon/human/body, style, color)
	var/datum/bodypart_feature/hair/head/hair = body.get_bodypart_feature_of_slot(BODYPART_FEATURE_HAIR)
	if(!hair && style)
		hair = new
		hair.hair_color = color || sanitize_hexcolor(starting_form?.hair_color, 6, TRUE, "#FFFFFF")
		hair.accessory_colors = hair.hair_color
		body.add_bodypart_feature(hair)
	if(hair && style)
		hair.accessory_type = style
		hair.natural_accessory_type = style
	if(color)
		body.set_hair_color(color, FALSE)
		body.set_facial_hair_color(color, FALSE)

/// Adds or removes genitals to match the profile. "Same as my character" restores the character's own organs.
/datum/antagonist/succubus/proc/apply_true_form_anatomy(mob/living/carbon/human/body, list/profile)
	// Slot -> list(profile field, organ grown by "Present" when the character has none). The womb is never grown.
	var/static/list/anatomy_slots = list(
		ORGAN_SLOT_PENIS = list("penis", /obj/item/organ/genitals/penis),
		ORGAN_SLOT_TESTICLES = list("penis", /obj/item/organ/genitals/filling_organ/testicles),
		ORGAN_SLOT_VAGINA = list("vagina", /obj/item/organ/genitals/filling_organ/vagina),
		ORGAN_SLOT_WOMB = list("vagina", null),
		ORGAN_SLOT_BREASTS = list("breasts", /obj/item/organ/genitals/filling_organ/breasts),
	)
	var/list/character_organ_dna = starting_form?.dna?.organ_dna
	for(var/slot in anatomy_slots)
		var/list/slot_rule = anatomy_slots[slot]
		var/choice = profile[slot_rule[1]]
		var/default_type = slot_rule[2]
		var/datum/organ_dna/character_dna = character_organ_dna?[slot]
		if(character_dna && !character_dna.can_create_organ())
			character_dna = null
		var/wanted
		switch(choice)
			if("present")
				wanted = !!(character_dna || default_type)
			if("absent")
				wanted = FALSE
			else
				wanted = !!character_dna
		var/obj/item/organ/current_organ = get_real_organ(body, slot)
		if(wanted && !current_organ)
			var/obj/item/organ/new_organ = character_dna ? character_dna.create_organ(null, body.dna.species) : new default_type
			new_organ.Insert(body, TRUE, FALSE)
			body.dna.organ_dna[slot] = new_organ.create_organ_dna()
		else if(!wanted && current_organ && remove_true_form_organ(body, current_organ))
			body.dna.organ_dna -= slot

/// Removes a genital organ. A vagina or womb carrying a pregnancy stays.
/datum/antagonist/succubus/proc/remove_true_form_organ(mob/living/carbon/human/body, obj/item/organ/organ)
	if(organ.slot == ORGAN_SLOT_VAGINA || organ.slot == ORGAN_SLOT_WOMB)
		var/obj/item/organ/genitals/filling_organ/vagina/hole = get_real_organ(body, ORGAN_SLOT_VAGINA)
		var/obj/item/organ/genitals/filling_organ/womb/womb = body.get_womb()
		if(body.GetComponent(/datum/component/pregnancy) || organ.GetComponent(/datum/component/pregnancy) || (istype(hole) && hole.carries_pregnancy()) || womb?.carries_pregnancy())
			return FALSE
	organ.Remove(body)
	qdel(organ)
	return TRUE

/// Applies the saved profile to her current true flesh and stores the result as her true form.
/datum/antagonist/succubus/proc/rebuild_true_form_from_profile(mob/living/carbon/human/body)
	if(!apply_true_form_profile(body))
		return FALSE
	body.updateappearance(mutcolor_update = TRUE)
	body.update_body_parts(TRUE)
	body.name = body.get_visible_name()
	base_form?.capture(body)
	return TRUE

/// Menu edits reshape her at once while she prepares in her lair in true form. Disguised there, they wait until she sheds the disguise.
/datum/antagonist/succubus/proc/on_true_form_profile_edited()
	var/mob/living/carbon/human/body = owner?.current
	if(!ishuman(body) || !is_preparing_in_lair())
		return
	if(!is_in_true_form())
		true_form_profile_pending = TRUE
		to_chat(body, span_notice("My true flesh will take this shape when I next shed my disguise here."))
		return
	true_form_profile_pending = FALSE
	rebuild_true_form_from_profile(body)
