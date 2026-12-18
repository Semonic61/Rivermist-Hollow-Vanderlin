/// Read in the hand to learn the weather now, or the weather on its way and roughly how soon.
/obj/item/barometer
	name = "barometer"
	desc = "A glass tube of coloured spirit on a brass needle. It stirs before the weather turns."
	icon = 'modular_rmh/icons/obj/barometer.dmi'
	icon_state = "barometer"
	w_class = WEIGHT_CLASS_SMALL
	grid_width = 32
	grid_height = 64
	sellprice = VALUE_IRON_ITEM

/obj/item/barometer/attack_self(mob/user, list/modifiers)
	. = ..()
	if(.)
		return
	user.visible_message(span_notice("[user] studies [src]."), span_notice("I study [src]."))
	if(!do_after(user, 3 SECONDS, src))
		return
	to_chat(user, span_notice(get_reading()))
	return TRUE

/obj/item/barometer/proc/get_reading()
	var/datum/particle_weather/weather = SSParticleWeather.runningWeather
	if(!weather)
		return "The needle rests on fair weather. No change is coming."
	var/reading = weather.get_barometer_reading()
	if(weather.running)
		if(weather.severity > 0)
			return "The needle points firmly to [reading]."
		return "The needle drifts back; [reading] is passing."
	var/time_left = weather.next_hit_time - world.time
	var/when = "at any moment"
	if(time_left > 3 MINUTES)
		when = "before long"
	else if(time_left > 1 MINUTES)
		when = "soon"
	return "The needle swings toward [reading]. It will come [when]."

/datum/supply_pack/tools/barometer
	name = "Barometer"
	cost = 30
	contains = /obj/item/barometer

/datum/world_faction/coastal_merchants/New()
	uncommon_pool += list(
		/datum/supply_pack/tools/barometer,
	)
	return ..()

/datum/artificer_recipe/tools/barometer
	name = "Barometer (+1 Glass)"
	required_item = /obj/item/ingot/bronze
	additional_items = list(/obj/item/natural/glass = 1)
	created_item = /obj/item/barometer
	hammers_per_item = 6
	craftdiff = 3
