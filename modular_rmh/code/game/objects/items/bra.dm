/obj/item/clothing/bra
	name = "bra"
	desc = "An absolute necessity, for your chest."
	icon = 'modular_rmh/icons/clothing/underwear/bra.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/underwear/onmob/bra.dmi'
	icon_state = "bra"
	item_state = "bra"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	blade_dulling = DULLING_CUT
	max_integrity = 200
	integrity_failure = 0.1
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	boob_sized = FALSE
	sewrepair = /datum/attribute/skill/misc/sewing/mending
	salvage_result = /obj/item/natural/cloth
	slot_flags = ITEM_SLOT_UNDER_TOP
	flags_inv = HIDEBOOB

/obj/item/clothing/bra/apply_components()
	. = ..()
	AddComponent(/datum/component/storage/concrete/bra)

/obj/item/clothing/bra/bikini
	name = "bikini top"
	desc = "The centerpiece of a bathing suit."
	icon_state = "bikini_top"
	item_state = "bikini_top"
	boob_sized = TRUE

// Craft

/datum/repeatable_crafting_recipe/sewing/bra
	name = "bra"
	output = /obj/item/clothing/bra
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/repeatable_crafting_recipe/sewing/bra/bikini
	name = "bikini top"
	output = /obj/item/clothing/bra/bikini

/datum/component/storage/concrete/bra
	max_w_class = WEIGHT_CLASS_SMALL
	max_items = 2
	screen_max_rows = 1
	screen_max_columns = 2

/// Time for someone else to pull an item out of a worn bra.
#define BRA_STRIP_TAKE_TIME (2 SECONDS)

/// Strip panel rows listing what is tucked in the worn bra, each a link that takes it.
/mob/living/carbon/human/proc/get_bra_strip_rows(extra_only)
	. = list()
	if(!bra)
		return
	for(var/obj/item/tucked in bra.contents)
		. += "<tr><td>&nbsp;&nbsp;<A href='byond://?src=[REF(src)];bra_item=[REF(tucked)];extra_only=[extra_only]'>[tucked.name]</A> <font color=grey>(in bra)</font></td></tr>"

/// TRUE when no armor hides the bra from the strip panel.
/mob/living/carbon/human/proc/bra_reachable_by_strip()
	var/list/armor_cover = check_armor_obscured_slots(TRUE)
	var/extra_obscured = (armor_cover[SLOT_CHECK_EXTRA] << 1) >> 1
	return !(extra_obscured & ITEM_SLOT_UNDER_TOP)

/// Stripper pulls tucked out of the worn bra into their hand, after a short wait.
/mob/living/carbon/human/proc/strip_from_bra(mob/living/stripper, obj/item/tucked, extra_only)
	if(!isliving(stripper) || !istype(tucked) || !bra || tucked.loc != bra || !bra_reachable_by_strip())
		show_inv(stripper, extra_only)
		return FALSE
	if(stripper.get_active_held_item())
		to_chat(stripper, span_warning("I need an empty hand."))
		return FALSE
	var/surrender_mod = 1
	if(surrendering || is_compliant())
		surrender_mod = 0.5
	show_compliance_notice(stripper)
	visible_message(span_warning("[stripper] reaches into [src]'s [bra.name]."), span_danger("[stripper] reaches into my [bra.name]!"), null, null, stripper)
	to_chat(stripper, span_danger("I reach into [src]'s [bra.name]..."))
	var/taken = FALSE
	if(do_after(stripper, BRA_STRIP_TAKE_TIME * surrender_mod, src) && bra && tucked.loc == bra && Adjacent(stripper))
		if(SEND_SIGNAL(bra, COMSIG_TRY_STORAGE_TAKE, tucked, get_turf(src)))
			stripper.put_in_hands(tucked)
			log_combat(stripper, src, "took [tucked] from the bra of")
			taken = TRUE
	if(Adjacent(stripper))
		show_inv(stripper, extra_only)
	else
		stripper << browse(null, "window=mob[REF(src)]")
	return taken

#undef BRA_STRIP_TAKE_TIME
