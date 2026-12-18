// OLD HORSE SUMMON
/*
/datum/action/cooldown/spell/conjure/summon_horse
	name = "Summon Horse"
	desc = "Summons your mount."
	button_icon_state = "deathdoor"
	self_cast_possible = FALSE

	antimagic_flags = NONE

	charge_required = FALSE
	has_visual_effects = FALSE
	spell_type = SPELL_STAMINA

	spell_cost = 20

	invocation = "COME HERE, GIRL!"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 11 MINUTES
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/tame/saddled)
	summon_radius = 0
	summon_lifespan = 10 MINUTES

/datum/action/cooldown/spell/conjure/summon_horse/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/rider = owner
	rider.emote("whistle", forced = TRUE)

/datum/action/cooldown/spell/conjure/summon_horse/post_summon(atom/summoned_object, atom/cast_on)
	var/mob/living/horse = summoned_object
	horse.befriend(owner)

//TYPES

/datum/action/cooldown/spell/conjure/summon_horse/male
	name = "Summon Horse (male)"
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/male/tame/saddled)
	invocation = "COME HERE, BOY!"

/datum/action/cooldown/spell/conjure/summon_horse/black
	name = "Summon Horse (black)"
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/black/tame/saddled)

/datum/action/cooldown/spell/conjure/summon_horse/black_male
	name = "Summon Horse (black male)"
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/black/male/tame/saddled)
	invocation = "COME HERE, BOY!"

/datum/action/cooldown/spell/conjure/summon_horse/brown
	name = "Summon Horse (brown)"
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/brown/tame/saddled)

/datum/action/cooldown/spell/conjure/summon_horse/brown_male
	name = "Summon Horse (brown male)"
	summon_type = list(/mob/living/simple_animal/hostile/retaliate/saiga/horse/brown/male/tame/saddled)
	invocation = "COME HERE, BOY!"
*/

/datum/quirk/positive/saddleborn
	name = "Saddleborn"
	desc = "I can choose and name a horse, send it away, and call it back outdoors. Losing my companion will weigh heavily on me."
	point_value = -6
	preview_render = FALSE
	var/datum/weakref/mount
	var/busy = FALSE
	var/riding_bonus_applied = FALSE

/datum/quirk/positive/saddleborn/on_spawn()
	. = ..()
	if(!ishuman(owner))
		return
	owner.add_spell(/datum/action/cooldown/spell/undirected/saddleborn/choose)
	apply_riding_bonus()

/datum/quirk/positive/saddleborn/after_job_spawn(datum/job/job)
	. = ..()
	apply_riding_bonus()

/datum/quirk/positive/saddleborn/proc/apply_riding_bonus()
	if(!ishuman(owner))
		return
	// Apply the same one-rank bonus once, including when a job grants the quirk.
	if(riding_bonus_applied || !owner.attributes)
		return
	riding_bonus_applied = TRUE
	owner.clamped_adjust_skill_level(/datum/attribute/skill/misc/riding, 10, SKILL_LEVEL_EXPERT, TRUE)


/datum/quirk/positive/saddleborn/on_remove()
	var/mob/living/simple_animal/horse = mount?.resolve()
	if(horse)
		UnregisterSignal(horse, COMSIG_MOB_DEATH)
		if(isnull(horse.loc))
			qdel(horse)
	owner?.remove_spell(/datum/action/cooldown/spell/undirected/saddleborn/choose)
	owner?.remove_spell(/datum/action/cooldown/spell/undirected/saddleborn/send_away)
	owner?.remove_spell(/datum/action/cooldown/spell/undirected/saddleborn/whistle)
	return ..()

/datum/quirk/positive/saddleborn/proc/bond_with(mob/living/simple_animal/horse)
	mount = WEAKREF(horse)
	horse.befriend(owner)
	RegisterSignal(horse, COMSIG_MOB_DEATH, PROC_REF(on_mount_death))

/datum/quirk/positive/saddleborn/proc/on_mount_death()
	SIGNAL_HANDLER
	to_chat(owner, span_boldwarning("My treasured mount is gone!"))
	owner.add_stress(/datum/stress_event/saddleborn_mount_died)

/datum/stress_event/saddleborn_mount_died
	timer = 60 MINUTES
	stress_change = 10
	desc = span_red("There will never be another creature like them. They are lost, and so am I.")

/datum/action/cooldown/spell/undirected/saddleborn
	button_icon_state = "deathdoor"
	antimagic_flags = NONE
	charge_required = FALSE
	has_visual_effects = FALSE
	spell_type = SPELL_STAMINA
	spell_cost = 0

/datum/action/cooldown/spell/undirected/saddleborn/proc/get_bond()
	if(!ishuman(owner))
		return null
	var/mob/living/carbon/human/rider = owner
	return rider.get_quirk(/datum/quirk/positive/saddleborn)

/datum/action/cooldown/spell/undirected/saddleborn/before_cast(atom/cast_on)
	. = ..()
	var/datum/quirk/positive/saddleborn/bond = get_bond()
	if(!bond || bond.busy)
		return . | SPELL_CANCEL_CAST
	var/area/place = get_area(owner)
	if(!place?.outdoors)
		to_chat(owner, span_warning("I need to be outside to call or send away my mount."))
		return . | SPELL_CANCEL_CAST

/datum/action/cooldown/spell/undirected/saddleborn/proc/play_arrival_sound(mob/living/simple_animal/horse)
	playsound(horse, pick('sound/vo/mobs/saiga/npc_horse_rearup_01.ogg', 'sound/vo/mobs/saiga/npc_horse_rearup_02.ogg', 'sound/vo/mobs/saiga/npc_horse_rearup_03.ogg'), 70, TRUE)

/datum/action/cooldown/spell/undirected/saddleborn/proc/start_shared_mount_cooldown()
	var/mob/living/rider = owner
	var/datum/action/cooldown/spell/send_away = rider.get_spell(/datum/action/cooldown/spell/undirected/saddleborn/send_away, TRUE)
	var/datum/action/cooldown/spell/whistle = rider.get_spell(/datum/action/cooldown/spell/undirected/saddleborn/whistle, TRUE)
	send_away?.StartCooldown()
	whistle?.StartCooldown()

/datum/action/cooldown/spell/undirected/saddleborn/choose
	name = "Choose Mount"
	desc = "Choose and name your treasured horse outdoors."

/datum/action/cooldown/spell/undirected/saddleborn/choose/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/rider = owner
	var/datum/quirk/positive/saddleborn/bond = rider.get_quirk(/datum/quirk/positive/saddleborn)
	var/static/list/horses = list(
		"White Female" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/tame/saddled,
		"White Male" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/male/tame/saddled,
		"Black Female" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/black/tame/saddled,
		"Black Male" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/black/male/tame/saddled,
		"Brown Female" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/brown/tame/saddled,
		"Brown Male" = /mob/living/simple_animal/hostile/retaliate/saiga/horse/brown/male/tame/saddled,
	)
	bond.busy = TRUE
	var/choice = tgui_input_list(rider, "What form does your treasured horse take?", "Saddleborn", horses)
	var/horse_type = horses[choice]
	var/horse_name
	var/barding
	if(horse_type && !QDELETED(rider) && !QDELETED(bond))
		horse_name = tgui_input_text(rider, "What is your horse's name? Leave empty to keep its default name.", "Saddleborn", max_length = MAX_NAME_LEN)
	if(horse_type && !QDELETED(rider) && !QDELETED(bond))
		barding = tgui_input_list(rider, "What protection does your horse wear?", "Saddleborn", list("None", "Padded Barding", "Chainmail Barding"))
	if(QDELETED(bond) || QDELETED(rider))
		return
	bond.busy = FALSE
	var/turf/destination = get_turf(rider)
	var/area/place = get_area(destination)
	if(!horse_type || !place?.outdoors || !isopenturf(destination) || isopenspace(destination))
		return

	var/mob/living/simple_animal/horse = new horse_type(destination)
	if(horse_name)
		horse_name = sanitize(horse_name)
	if(horse_name)
		horse.name = horse_name
		horse.real_name = horse.name
	switch(barding)
		if("Padded Barding")
			horse.bbarding = new /obj/item/clothing/barding(horse)
		if("Chainmail Barding")
			horse.bbarding = new /obj/item/clothing/barding/chain(horse)
	horse.update_appearance(UPDATE_OVERLAYS)
	bond.bond_with(horse)
	rider.emote("attnwhistle", forced = TRUE)
	play_arrival_sound(horse)
	if(!rider.buckled)
		horse.buckle_mob(rider, TRUE)
	rider.add_spell(/datum/action/cooldown/spell/undirected/saddleborn/send_away)
	rider.add_spell(/datum/action/cooldown/spell/undirected/saddleborn/whistle)
	QDEL_IN(src, 0)

/datum/action/cooldown/spell/undirected/saddleborn/send_away
	name = "Mount: Send Away"
	desc = "Send your treasured mount away while standing beside it outdoors."
	cooldown_time = 1 MINUTES

/datum/action/cooldown/spell/undirected/saddleborn/send_away/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/datum/quirk/positive/saddleborn/bond = get_bond()
	var/mob/living/simple_animal/horse = bond.mount?.resolve()
	if(!horse || horse.stat == DEAD || !horse.loc || !owner.Adjacent(horse) || horse.buckled || horse.has_buckled_mobs())
		to_chat(owner, span_warning("I need to stand beside my living, unridden mount."))
		return . | SPELL_CANCEL_CAST
	return . | SPELL_NO_IMMEDIATE_COOLDOWN

/datum/action/cooldown/spell/undirected/saddleborn/send_away/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/rider = owner
	var/datum/quirk/positive/saddleborn/bond = rider.get_quirk(/datum/quirk/positive/saddleborn)
	var/mob/living/simple_animal/horse = bond.mount?.resolve()
	bond.busy = TRUE
	var/completed = do_after(rider, 7 SECONDS, target = horse)
	if(QDELETED(bond))
		return
	bond.busy = FALSE
	var/area/place = get_area(rider)
	if(!completed || QDELETED(horse) || horse.stat == DEAD || !place?.outdoors || !rider.Adjacent(horse) || horse.buckled || horse.has_buckled_mobs())
		return
	horse.moveToNullspace()
	if(QDELETED(horse) || horse.loc)
		return
	start_shared_mount_cooldown()
	rider.visible_message(span_notice("[rider] sends [horse] trotting away."))
	if(place.town_area || place.keep_area || is_centcom_level(rider.z))
		horse.apply_status_effect(/datum/status_effect/buff/healing/saddleborn, 0.25)

/datum/status_effect/buff/healing/saddleborn
	duration = 5 MINUTES
	examine_text = "SUBJECTPRONOUN looks well-rested!"
	outline_colour = "#f5c2c2"

/datum/action/cooldown/spell/undirected/saddleborn/whistle
	name = "Mount: Whistle"
	desc = "Whistle outdoors to call your treasured mount back."
	cooldown_time = 1 MINUTES

/datum/action/cooldown/spell/undirected/saddleborn/whistle/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/datum/quirk/positive/saddleborn/bond = get_bond()
	var/mob/living/simple_animal/horse = bond.mount?.resolve()
	if(!horse || horse.stat == DEAD)
		to_chat(owner, span_warning("Dark has them now..."))
		return . | SPELL_CANCEL_CAST
	var/area/horse_area = get_area(horse)
	if(horse.buckled || horse.has_buckled_mobs() || (horse.loc && !horse_area?.outdoors))
		to_chat(owner, span_warning("My mount must be unridden and outdoors to hear me."))
		return . | SPELL_CANCEL_CAST
	if(horse.loc && (horse in view(owner)))
		to_chat(owner, span_warning("My trusty steed is nearby!"))
		return . | SPELL_CANCEL_CAST

	return . | SPELL_NO_IMMEDIATE_COOLDOWN

/datum/action/cooldown/spell/undirected/saddleborn/whistle/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/rider = owner
	var/datum/quirk/positive/saddleborn/bond = rider.get_quirk(/datum/quirk/positive/saddleborn)
	var/mob/living/simple_animal/horse = bond.mount?.resolve()
	var/turf/original_location = get_turf(horse)
	var/area/origin = get_area(rider)
	var/return_delay = original_location ? 5 SECONDS : 10 SECONDS
	var/dangerous = origin.threat_region == THREAT_REGION_MOUNT_DECAP || origin.warden_area
	if(origin.threat_region == THREAT_REGION_MOUNT_DECAP)
		return_delay += 10 SECONDS
	if(origin.warden_area)
		return_delay += 5 SECONDS
	if(origin.keep_area)
		return_delay = HAS_TRAIT(rider, TRAIT_NOBLE) ? 3 SECONDS : return_delay - 3 SECONDS
	if(origin.town_area)
		return_delay -= 5 SECONDS
	if(original_location)
		horse.moveToNullspace()
	bond.busy = TRUE
	rider.emote("attnwhistle", forced = TRUE)
	var/completed = do_after(rider, max(1 SECONDS, return_delay))
	if(QDELETED(bond))
		return
	bond.busy = FALSE
	var/turf/destination = get_turf(rider)
	var/area/place = get_area(destination)
	if(!completed || QDELETED(horse) || horse.stat == DEAD || horse.loc || horse.buckled || horse.has_buckled_mobs() || !place?.outdoors || !isopenturf(destination) || isopenspace(destination))
		if(!QDELETED(horse) && !horse.loc && original_location)
			horse.forceMove(original_location)
		return
	horse.forceMove(destination)
	if(QDELETED(horse) || horse.loc != destination)
		return
	start_shared_mount_cooldown()
	play_arrival_sound(horse)
	if(!rider.buckled)
		horse.buckle_mob(rider, TRUE)
	if(dangerous && !rider.goodluck(10))
		rider.consider_ambush(ignore_cooldown = TRUE)
