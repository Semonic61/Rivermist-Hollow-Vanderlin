/// Chance each second that a hailstone strikes an exposed character.
#define HAIL_HIT_CHANCE 8
/// Share of the wear a weapon blow of the same force would put on a head covering.
#define HAIL_ARMOR_WEAR 0.2

// Everything that falls as rain acts on objects as rain: it douses fires, waters soil and fills open vessels.
/datum/particle_weather/rain/weather_obj_act(obj/L)
	if(!can_weather_act_obj(L))
		L.weather = FALSE
		return
	L.weather = TRUE
	L.weather_act_on(PARTICLEWEATHER_RAIN, severity)

// ---- Hail ----

/datum/particle_weather/hail
	name = "Hail"
	desc = "Stones of ice pelt down from a grey-green sky."
	weather_icon_state = "hail"
	weather_visual_color = "#ccffff"
	weather_scroll_y = -512
	weather_scroll_time = 16
	weather_alpha_min = 125
	weather_alpha_max = 245
	weather_tile_count = 4

	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/hail
	indoor_weather_sounds = /datum/looping_sound/indoor_hail

	weather_duration_lower = 2 MINUTES
	weather_duration_upper = 4 MINUTES
	minSeverity = 30
	maxSeverity = 60
	maxSeverityChange = 5
	severitySteps = 5
	immunity_type = TRAIT_SNOWSTORM_IMMUNE
	target_trait = PARTICLEWEATHER_HAIL
	forecast_tag = "hail"
	temperature_modification = -3

/datum/particle_weather/hail/weather_act(mob/living/L)
	if(issimple(L) || mob_weather_immune(L) || !prob(HAIL_HIT_CHANCE))
		return
	hail_strike(L)

/// One hailstone on L's head. On a body it hurts without leaving a wound, and it stops once weather may no longer hurt L.
/datum/particle_weather/hail/proc/hail_strike(mob/living/L)
	if(!L.can_take_weather_damage())
		return
	var/damage = min(rand(5, 10), L.health - L.maxHealth * ENVIRONMENT_TEMPERATURE_HEALTH_FLOOR)
	var/blocked = L.run_armor_check(BODY_ZONE_HEAD, "blunt", "Hailstones rattle off my head covering.", "My head covering softens the hail.", damage = damage, blade_dulling = BCLASS_BLUNT, intdamfactor = HAIL_ARMOR_WEAR)
	if(blocked >= damage)
		return
	L.apply_damage(damage, BRUTE, BODY_ZONE_HEAD, blocked, can_crit = FALSE)
	if(prob(25))
		to_chat(L, span_danger("Hailstones pound my head!"))

// ---- Blood rain ----

/datum/stress_event/blood_rain_gruumsh
	stress_change = -3
	timer = 1 MINUTES
	desc = span_boldred("The sky rains blood! Gruumsh is watching!")

/datum/stress_event/blood_rain_lolth
	stress_change = -3
	timer = 1 MINUTES
	desc = span_boldred("The sky bleeds for the Spider Queen.")

/// Red rain that soaks like any rain and gladdens the followers of Gruumsh and Lolth.
/datum/particle_weather/rain/blood_rain
	name = "Blood Rain"
	desc = "Warm red rain falls from rust-coloured clouds."
	weather_icon_state = "rain"
	weather_visual_color = "#ff0000"
	weather_scroll_y = -512
	weather_scroll_time = 20
	weather_alpha_min = 100
	weather_alpha_max = 195
	weather_tile_count = 4

	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/rain
	indoor_weather_sounds = /datum/looping_sound/indoor_rain

	minSeverity = 1
	maxSeverity = 15
	maxSeverityChange = 2
	severitySteps = 5
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	target_trait = PARTICLEWEATHER_BLOODRAIN
	forecast_tag = "bloodrain"
	temperature_modification = -1

/datum/particle_weather/rain/blood_rain/weather_act(mob/living/L)
	if(!prob(20))
		return
	if(istype(L.patron, /datum/patron/inhumen/graggar))
		L.add_stress(/datum/stress_event/blood_rain_gruumsh)
	else if(istype(L.patron, /datum/patron/inhumen/zizo))
		L.add_stress(/datum/stress_event/blood_rain_lolth)

/datum/particle_weather/rain/blood_rain/storm
	name = "Blood Storm"
	desc = "A downpour of warm red rain."
	weather_icon_state = "rain_storm"
	weather_scroll_time = 12
	weather_alpha_min = 120
	weather_alpha_max = 220

	weather_sounds = /datum/looping_sound/storm

	minSeverity = 4
	maxSeverity = 100
	maxSeverityChange = 50
	severitySteps = 50
	temperature_modification = -2

// ---- Fireflies ----

/datum/stress_event/fireflies
	stress_change = -2
	timer = 30 SECONDS
	desc = span_green("The drifting lights calm me.")

/datum/particle_weather/fireflies
	name = "Fireflies"
	desc = "Warm lights drift silently through the air."
	weather_icon = 'modular_rmh/icons/effects/weather.dmi'
	weather_icon_state = "fireflies"
	weather_visual_color = "#fff9e3"
	weather_scroll_x = 512
	weather_scroll_y = 0
	weather_scroll_time = 1050
	weather_alpha_min = 205
	weather_alpha_max = 255
	weather_tile_count = 5
	weather_fade_time = 5 SECONDS

	weather_duration_lower = 4 MINUTES
	weather_duration_upper = 8 MINUTES
	minSeverity = 1
	maxSeverity = 5
	maxSeverityChange = 15
	target_trait = PARTICLEWEATHER_FIREFLIES
	forecast_tag = "fireflies"

/datum/particle_weather/fireflies/weather_act(mob/living/L)
	if(prob(20))
		L.add_stress(/datum/stress_event/fireflies)

// ---- Heatwave ----

/obj/effect/temp_visual/heat_ripple
	name = "heat ripple"
	icon = 'modular_rmh/icons/effects/heat_ripple.dmi'
	icon_state = "heatwave"
	plane = GAME_PLANE
	layer = ABOVE_MOB_LAYER
	alpha = 30
	duration = 2 SECONDS
	randomdir = FALSE

/obj/effect/temp_visual/heat_ripple/Initialize(mapload)
	. = ..()
	animate(src, alpha = 65, time = 0.8 SECONDS)
	animate(alpha = 0, time = 1.2 SECONDS)

/datum/particle_weather/heatwave
	name = "Heatwave"
	desc = "Stifling heat that is hard to escape under the open sky."
	weather_icon = 'modular_rmh/icons/effects/weather.dmi'
	weather_icon_state = "heatwave"
	weather_visual_color = "#eed19c"
	weather_scroll_x = 25
	weather_scroll_y = 128
	weather_alpha_min = 55
	weather_alpha_max = 110
	weather_fade_time = 5 SECONDS

	weather_sounds = /datum/looping_sound/hot_wind

	weather_duration_lower = 4 MINUTES
	weather_duration_upper = 7 MINUTES
	minSeverity = 10
	maxSeverity = 70
	maxSeverityChange = 15
	target_trait = PARTICLEWEATHER_HEATWAVE
	forecast_tag = "heatwave"
	temperature_modification = 10

	COOLDOWN_DECLARE(next_ripple)

/datum/particle_weather/heatwave/tick()
	if(severity <= 0 || !COOLDOWN_FINISHED(src, next_ripple))
		return
	COOLDOWN_START(src, next_ripple, rand(3, 6) SECONDS)
	var/mob/living/anchor = DEFAULTPICK(get_weather_exposed_clients(), null)
	if(!anchor)
		return
	var/list/places = list()
	for(var/turf/open/candidate in range(6, anchor))
		if(weather_turf_exposed(candidate))
			places += candidate
	for(var/i in 1 to min(3, max(1, round(severity / 45))))
		if(!length(places))
			break
		var/turf/open/selected = pick_n_take(places)
		new /obj/effect/temp_visual/heat_ripple(selected)

// ---- Dry thunderstorm ----

/datum/particle_weather/dry_thunderstorm
	name = "Dry Thunderstorm"
	desc = "Thunder rolls through dry air; the rain never comes."
	weather_icon = 'modular_rmh/icons/effects/weather.dmi'
	weather_icon_state = "dry_thunder"
	weather_visual_color = "#e9edcc"
	weather_alpha_min = 30
	weather_alpha_max = 70
	weather_fade_time = 5 SECONDS

	weather_sounds = /datum/looping_sound/dry_thunder

	weather_duration_lower = 3 MINUTES
	weather_duration_upper = 5 MINUTES
	minSeverity = 10
	maxSeverity = 70
	maxSeverityChange = 15
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	target_trait = PARTICLEWEATHER_DRYTHUNDER
	forecast_tag = "drythunder"

	COOLDOWN_DECLARE(thunder)

/datum/particle_weather/dry_thunderstorm/tick()
	if(severity <= 0 || !COOLDOWN_FINISHED(src, thunder))
		return
	COOLDOWN_START(src, thunder, rand(5, 40) SECONDS)
	weather_lightning_strike()

// ---- Hurricane ----

/// A great storm of wind and rain with lightning and tornadoes. Only an admin calls it.
/datum/particle_weather/rain/hurricane
	name = "Hurricane"
	desc = "Umberlee's storm brings driving rain, lightning and tornadoes."
	weather_icon_state = "rain_storm"
	weather_visual_color = "#a9d9e1"
	weather_scroll_x = -512
	weather_scroll_y = -512
	weather_scroll_time = 10
	weather_alpha_min = 135
	weather_alpha_max = 240
	weather_tile_count = 4
	weather_fade_time = 5 SECONDS

	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/hurricane
	indoor_weather_sounds = /datum/looping_sound/indoor_rain

	weather_duration_lower = 5 MINUTES
	weather_duration_upper = 10 MINUTES
	minSeverity = 100
	maxSeverity = 150
	maxSeverityChange = 50
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	target_trait = PARTICLEWEATHER_HURRICANE
	forecast_tag = "hurricane"
	temperature_modification = -6

	COOLDOWN_DECLARE(thunder)
	COOLDOWN_DECLARE(tornado_roll)

/datum/particle_weather/rain/hurricane/Destroy()
	clear_weather_tornadoes(src)
	return ..()

/datum/particle_weather/rain/hurricane/weather_act(mob/living/L)
	if(!mob_weather_immune(L) && prob(20))
		L.wash(CLEAN_WASH)

/datum/particle_weather/rain/hurricane/tick()
	if(severity <= 0)
		return
	if(COOLDOWN_FINISHED(src, thunder))
		COOLDOWN_START(src, thunder, rand(5, 40) SECONDS)
		weather_lightning_strike()
	if(!COOLDOWN_STARTED(src, tornado_roll))
		COOLDOWN_START(src, tornado_roll, 1 MINUTES)
		return
	if(!COOLDOWN_FINISHED(src, tornado_roll))
		return
	COOLDOWN_START(src, tornado_roll, 1 MINUTES)
	if(prob(15))
		spawn_weather_tornado(/obj/effect/weather_tornado, src, 2)

#undef HAIL_HIT_CHANCE
#undef HAIL_ARMOR_WEAR
