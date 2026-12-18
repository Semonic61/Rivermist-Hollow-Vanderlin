/// Немота
/datum/quirk/negative/muted
	name = "Mute"
	desc = "Whether by a grim stroke of fate or born to the quietude, you're mute."
	desc_hint = "(Being mute is not an excuse to forego roleplay. Use of custom emotes is recommended)"
	point_value = 2

/datum/quirk/negative/muted/on_spawn()
	if(!ishuman(owner))
		return
	ADD_TRAIT(owner, TRAIT_MUTE, "[type]")

/datum/quirk/negative/muted/on_remove()
	if(!owner)
		return
	if(HAS_TRAIT(owner, TRAIT_MUTE))
		REMOVE_TRAIT(owner, TRAIT_MUTE, "[type]")

/// Compliance mode is on from spawn and cannot be turned off; being told to yield makes them yield.
/datum/quirk/negative/compliant
	name = "Compliant"
	desc = "No matter how hard I try, I can't put up a fight when someone grabs, ties or strips me."
	desc_hint = "Compliance mode is always on and cannot be turned off: others' grabs on you always tighten (you can still pull free), tying or stripping you takes half the time, and anyone you hold slips free at once. Someone fighting you who says \"yield\", or anyone who whispers it next to you, makes you yield."
	point_value = 3
	preview_render = FALSE

/datum/quirk/negative/compliant/on_spawn()
	. = ..()
	owner?.set_compliance(TRUE)

/datum/quirk/negative/compliant/on_remove()
	if(!QDELETED(owner))
		owner.set_compliance(FALSE)
	return ..()

/datum/quirk/negative/compliant/on_examined(mob/user, list/P, list/examine_contents)
	if(HAS_TRAIT(user, TRAIT_RECOGNIZE_ADDICTS))
		LAZYADDASSOCLIST(examine_contents, EXAMINE_SECT_PREGEAR, span_info("Compliant..."))
