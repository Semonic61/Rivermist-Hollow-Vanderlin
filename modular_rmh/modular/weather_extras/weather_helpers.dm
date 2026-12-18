/// Worn on the face or head, these keep blowing dust out of the eyes.
GLOBAL_LIST_INIT(weather_eye_protection, typecacheof(list(
	/obj/item/clothing/face/goggles,
	/obj/item/clothing/face/spectacles/golden,
	/obj/item/clothing/face/lordmask/naledi,
)))

/// Head coverings that shield the face from wind and sand.
GLOBAL_LIST_INIT(weather_hoods, typecacheof(list(
	/obj/item/clothing/head/hooded,
	/obj/item/clothing/head/roguehood,
	/obj/item/clothing/head/menacing,
)))

/// Whether z has no weather at all, as levels with the ignore-weather trait do.
/proc/weather_z_sheltered(z)
	var/z_key = "[z]"
	if(!(z_key in GLOB.weatherproof_z_levels) && SSmapping.level_has_any_trait(z, list(ZTRAIT_IGNORE_WEATHER_TRAIT)))
		GLOB.weatherproof_z_levels |= z_key
	return (z_key in GLOB.weatherproof_z_levels)

/// Whether weather reaches T: an open, unroofed turf on a level that has weather.
/proc/weather_turf_exposed(turf/T)
	if(!isopenturf(T) || T.density || !T.is_weather_exposed())
		return FALSE
	return !weather_z_sheltered(T.z)

/// Whether L is out under the sky, alive and standing on a turf.
/proc/weather_mob_outdoors(mob/living/L)
	if(QDELETED(L) || L.stat == DEAD || !isturf(L.loc))
		return FALSE
	return weather_turf_exposed(L.loc)

/// Living mobs of connected clients that stand out under the sky.
/proc/get_weather_exposed_clients()
	. = list()
	for(var/client/viewer as anything in GLOB.clients)
		var/mob/living/L = viewer.mob
		if(!isliving(L) || !weather_mob_outdoors(L))
			continue
		. += L

/**
 * Calls down one lightning strike near a living character on a level with weather,
 * or on a random weathered turf when there is none. Returns TRUE if a strike landed.
 */
/proc/weather_lightning_strike(search_range = 7)
	var/list/viable_mobs = list()
	for(var/client/viewer as anything in GLOB.clients)
		var/mob/living/L = viewer.mob
		if(!isliving(L) || weather_z_sheltered(L.z))
			continue
		viable_mobs += L

	var/turf/lightning_turf
	var/mob/living/anchor = DEFAULTPICK(viable_mobs, null)
	if(anchor)
		var/list/turfs = list()
		for(var/turf/open/candidate in range(anchor, search_range))
			if(!candidate.is_weather_exposed())
				continue
			turfs += candidate
		if(!length(turfs))
			return FALSE
		lightning_turf = pick(turfs)
	else
		var/turf/picked_turf = DEFAULTPICK(SSParticleWeather.weathered_turfs, null)
		if(!picked_turf?.is_weather_exposed())
			return FALSE
		lightning_turf = picked_turf

	new /obj/effect/temp_visual/target/lightning(lightning_turf)
	phobia_broadcast_event(PHOBIA_EVENT_LIGHTNING, lightning_turf, 12)
	return TRUE

/// Whether the mob carries a trait that shields it from this weather.
/datum/particle_weather/proc/mob_weather_immune(mob/living/L)
	if(HAS_TRAIT(L, TRAIT_WEATHER_IMMUNE))
		return TRUE
	return immunity_type && HAS_TRAIT(L, immunity_type)

/// FALSE once weather may no longer hurt this mob. Weather alone never kills and never hurts enough to bring on shock.
/mob/living/proc/can_take_weather_damage()
	return health > maxHealth * ENVIRONMENT_TEMPERATURE_HEALTH_FLOOR && getShock() < WEATHER_PAIN_CAP

/// Whether goggles or a mask in good repair cover the eyes.
/mob/living/proc/has_weather_eye_protection()
	return FALSE

/mob/living/carbon/has_weather_eye_protection()
	for(var/obj/item/worn as anything in list(wear_mask, head))
		if(!worn || worn.obj_broken)
			continue
		if(is_type_in_typecache(worn, GLOB.weather_eye_protection))
			return TRUE
	return FALSE

/// Whether a hood in good repair covers the head.
/mob/living/proc/has_weather_hood()
	return FALSE

/mob/living/carbon/has_weather_hood()
	if(!head || head.obj_broken)
		return FALSE
	return is_type_in_typecache(head, GLOB.weather_hoods)
