
//RMH EDITED - rain particles removed

/datum/particle_weather/rain/try_weather_act(mob/living/L)
	if(!L.mind)
		return
	if(!can_weather(L))
		stop_weather_sound_effect(L)
		return
	weather_sound_effect(L)
	if(can_weather_effect(L))
		weather_act(L)
		var/mob/living/carbon/C = L
		if(!iscarbon(C))
			return
		var/mob/living/carbon/human/H = C
		var/obj/item/clothing/cloak/cloak_on_body = null
		// The cloak slot also holds sashes and vests, which lack is_rain_protective.
		if(ishuman(C) && istype(H.cloak, /obj/item/clothing/cloak))
			cloak_on_body = H.cloak

		var/has_hood = istype(C.head, /obj/item/clothing/head/hooded) || istype(C.head, /obj/item/clothing/head/roguehood)
		var/cloak_protection = cloak_on_body?.is_rain_protective

		if(has_hood && cloak_protection)
			C.SoakMob(FEET, dirty_water = FALSE, rain = TRUE)
		else if(cloak_protection)
			C.SoakMob(FULL_HEAD, dirty_water = FALSE, rain = TRUE)
			C.SoakMob(FEET, dirty_water = FALSE, rain = TRUE)
		else if(has_hood)
			C.SoakMob(CHEST, dirty_water = FALSE, rain = TRUE)
			C.SoakMob(FEET, dirty_water = FALSE, rain = TRUE)
		else
			C.SoakMob(FULL_BODY, dirty_water = FALSE, rain = TRUE)

/datum/particle_weather/rain/rain_gentle
	name = "Rain"
	desc = "Gentle Rain, la la description."
	//RMH EDITED START
	weather_icon_state = "rain"
	weather_visual_color = "#ccffff"
	weather_scroll_y = -512
	weather_scroll_time = 20
	weather_alpha_min = 75
	weather_alpha_max = 165
	weather_tile_count = 4
	//RMH EDITED END

	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/rain
	indoor_weather_sounds = /datum/looping_sound/indoor_rain

	minSeverity = 1
	maxSeverity = 15
	maxSeverityChange = 2
	severitySteps = 5
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 1
	target_trait = PARTICLEWEATHER_RAIN
	forecast_tag = "rain"

	temperature_modification = -1

/datum/particle_weather/rain/rain_storm
	name = "Rain"
	desc = "Gentle Rain, la la description."
	//RMH EDITED START
	weather_icon_state = "rain_storm"
	weather_visual_color = "#ccffff"
	weather_scroll_y = -512
	weather_scroll_time = 12
	weather_alpha_min = 95
	weather_alpha_max = 190
	weather_tile_count = 4
	//RMH EDITED END

	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/storm
	indoor_weather_sounds = /datum/looping_sound/indoor_rain

	minSeverity = 4
	maxSeverity = 100
	maxSeverityChange = 50
	severitySteps = 50
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 1
	target_trait = PARTICLEWEATHER_RAIN
	forecast_tag = "rain"

	temperature_modification = -2

	COOLDOWN_DECLARE(thunder)

/datum/particle_weather/rain/rain_storm/tick()
	if(!COOLDOWN_FINISHED(src, thunder))
		return
	// Started before the attempt so a failed search does not retry every fire.
	COOLDOWN_START(src, thunder, rand(5, 40) * 1 SECONDS)

	weather_lightning_strike() //RMH EDITED

