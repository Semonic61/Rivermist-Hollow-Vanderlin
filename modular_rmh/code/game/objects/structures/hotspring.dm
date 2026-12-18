// Washing in hot springs, same as in open water.

/obj/structure/hotspring
	/// Hygiene multiplier for washing here, same as bathhouse pools.
	var/cleanliness_factor = 5

/obj/structure/hotspring/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN || edge || !isliving(user))
		return
	var/mob/living/bather = user
	var/list/wash_sounds = list('sound/foley/waterwash (1).ogg', 'sound/foley/waterwash (2).ogg')
	bather.visible_message(span_info("[bather] starts to wash in [src]."))
	if(!do_after(bather, 3 SECONDS, src))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

	bather.wash(CLEAN_WASH)
	var/datum/reagents/splash = new()
	splash.add_reagent(/datum/reagent/water, 4)
	splash.trans_to(bather, splash.total_volume, transfered_by = bather, method = TOUCH)
	playsound(bather, pick(wash_sounds), 100, FALSE)

	bather.ExtinguishMob()
	if(length(bather.get_bathing_clothes()))
		to_chat(bather, span_notice("I could probably clean myself faster if I weren't wearing clothes..."))
		bather.adjust_hygiene(HYGIENE_GAIN_CLOTHED * cleanliness_factor)
		bather.adjust_fire_stacks(-4)
	else
		bather.adjust_hygiene(HYGIENE_GAIN_UNCLOTHED * cleanliness_factor)
		bather.adjust_fire_stacks(-2)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/hotspring/item_interaction_secondary(mob/living/user, obj/item/tool, list/modifiers)
	if(user.cmode || edge)
		return ..()

	var/list/wash_sounds = list('sound/foley/waterwash (1).ogg', 'sound/foley/waterwash (2).ogg')
	playsound(user, pick(wash_sounds), 100, FALSE)
	user.visible_message(span_info("[user] starts to wash [tool] in [src]."))
	if(!do_after(user, 3 SECONDS, src) || QDELETED(tool) || tool.loc != user)
		return ITEM_INTERACT_BLOCKING

	tool.wash(CLEAN_WASH)
	if(istype(tool, /obj/item/clothing))
		var/obj/item/clothing/clothing = tool
		if(clothing.wetable)
			clothing.wet.add_water(20, dirty = FALSE, washed_properly = TRUE)

	user.nobles_seen_servant_work()
	playsound(user, pick(wash_sounds), 100, FALSE)
	return ITEM_INTERACT_SUCCESS
