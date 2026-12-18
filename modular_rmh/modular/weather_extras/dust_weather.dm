/// Light dust over the view of a character whose eyes are covered.
/atom/movable/screen/fullscreen/weather_dust
	icon_state = "smok"
	layer = CRIT_LAYER
	color = "#c3b091"
	alpha = 125

/atom/movable/screen/fullscreen/weather_dust/protected
	alpha = 90

/// Narrowed view of a character with sand in the eyes.
/atom/movable/screen/fullscreen/weather_dust_nearsight
	icon_state = "inqvision"
	layer = CRIT_LAYER

/// Wind-borne sand and dust: warm, blurs uncovered eyes and tires those without a hood.
/datum/particle_weather/dust
	name = "Dust"
	weather_icon = 'modular_rmh/icons/effects/weather.dmi'
	weather_icon_state = "sand_light"
	weather_fade_time = 5 SECONDS
	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/sandstorm
	weather_duration_lower = 3 MINUTES
	weather_duration_upper = 6 MINUTES
	maxSeverityChange = 15
	immunity_type = TRAIT_SANDSTORM_IMMUNE
	/// Chance each second to blur the sight of a character with uncovered eyes.
	var/blur_chance = 0
	/// Chance each second to tire a character with no hood.
	var/tire_chance = 0
	/// Energy each tiring gust takes.
	var/tire_amount = 10
	/// Exposed characters see dust over their view, and a narrowed view without eye protection.
	var/screen_dust = FALSE
	/// Chance of raising dust devils at each roll, and how many may whirl at once.
	var/dust_devil_chance = 0
	var/max_dust_devils = 0
	COOLDOWN_DECLARE(dust_devil_roll)

/datum/particle_weather/dust/Destroy()
	clear_weather_tornadoes(src)
	if(screen_dust)
		for(var/mob/living/L as anything in GLOB.mob_living_list)
			clear_dust_screen(L)
	return ..()

/datum/particle_weather/dust/try_weather_act(mob/living/L)
	. = ..()
	if(!screen_dust)
		return
	if(L.mind && running && severity > 0 && L.stat != DEAD && can_weather(L) && can_weather_effect(L) && !mob_weather_immune(L))
		show_dust_screen(L)
	else
		clear_dust_screen(L)

/datum/particle_weather/dust/weather_act(mob/living/L)
	if(mob_weather_immune(L))
		return
	if(blur_chance && prob(blur_chance) && !L.has_weather_eye_protection())
		L.adjust_eye_blur_up_to(2 SECONDS, 6 SECONDS)
	if(tire_chance && prob(tire_chance) && !L.has_weather_hood())
		L.adjust_energy(-tire_amount)

/datum/particle_weather/dust/tick()
	if(!dust_devil_chance || severity <= 0 || !COOLDOWN_FINISHED(src, dust_devil_roll))
		return
	COOLDOWN_START(src, dust_devil_roll, rand(15, 40) SECONDS)
	if(!prob(dust_devil_chance))
		return
	for(var/i in 1 to 2)
		spawn_weather_tornado(/obj/effect/weather_tornado/dust_devil, src, max_dust_devils)

/datum/particle_weather/dust/proc/show_dust_screen(mob/living/L)
	if(L.has_weather_eye_protection())
		L.overlay_fullscreen("weather_dust", /atom/movable/screen/fullscreen/weather_dust/protected)
		L.clear_fullscreen("weather_dust_nearsight", FALSE)
		return
	L.overlay_fullscreen("weather_dust", /atom/movable/screen/fullscreen/weather_dust)
	L.overlay_fullscreen("weather_dust_nearsight", /atom/movable/screen/fullscreen/weather_dust_nearsight)

/datum/particle_weather/dust/proc/clear_dust_screen(mob/living/L)
	L.clear_fullscreen("weather_dust")
	L.clear_fullscreen("weather_dust_nearsight")

/datum/particle_weather/dust/sand_light
	name = "Blowing Sand"
	desc = "A warm wind carries sand and dust."
	weather_icon_state = "sand_light"
	weather_visual_color = "#f0d7b4"
	weather_scroll_x = 512
	weather_scroll_y = 0
	weather_scroll_time = 72
	weather_alpha_min = 170
	weather_alpha_max = 235
	weather_tile_count = 5
	parallax_weather = TRUE
	weather_parallax_speed = 16
	minSeverity = 10
	maxSeverity = 70
	target_trait = PARTICLEWEATHER_SAND
	forecast_tag = "sand"
	temperature_modification = 3
	blur_chance = 1
	dust_devil_chance = 30
	max_dust_devils = 5

/datum/particle_weather/dust/sandstorm
	name = "Sandstorm"
	desc = "A strong wind drives thick clouds of sand."
	weather_icon_state = "sand_storm"
	weather_visual_color = "#a88a52"
	weather_scroll_x = 512
	weather_scroll_y = 0
	weather_scroll_time = 55
	weather_alpha_min = 160
	weather_alpha_max = 240
	minSeverity = 40
	maxSeverity = 100
	target_trait = PARTICLEWEATHER_SANDSTORM
	forecast_tag = "sandstorm"
	temperature_modification = 5
	blur_chance = 5
	tire_chance = 7
	screen_dust = TRUE
	dust_devil_chance = 50
	max_dust_devils = 10

/datum/particle_weather/dust/dust_storm
	name = "Dust Storm"
	desc = "A fierce dust storm sweeps across the land."
	weather_icon = 'modular_rmh/icons/effects/weather_screen.dmi'
	weather_icon_state = "fog"
	weather_visual_color = "#d3bf8c"
	weather_scroll_x = -512
	weather_scroll_y = 0
	weather_scroll_time = 200
	weather_alpha_min = 155
	weather_alpha_max = 245
	weather_tile_count = 4
	weather_sounds = /datum/looping_sound/dust_storm
	indoor_weather_sounds = /datum/looping_sound/indoor_dust_storm
	weather_duration_lower = 5 MINUTES
	weather_duration_upper = 15 MINUTES
	minSeverity = 5
	maxSeverity = 15
	maxSeverityChange = 2
	severitySteps = 5
	target_trait = PARTICLEWEATHER_DUST
	forecast_tag = "dust"
	temperature_modification = 2
	blur_chance = 3
	tire_chance = 4
	screen_dust = TRUE

/// Hot volcanic ash that warms the air and settles burning on the skin. Only an admin calls it.
/datum/particle_weather/ashstorm
	name = "Ashstorm"
	desc = "Hot volcanic ash darkens the sky."
	weather_icon = 'modular_rmh/icons/effects/weather.dmi'
	weather_icon_state = "ash"
	weather_visual_color = "#e1ddd8"
	weather_scroll_x = -512
	weather_scroll_y = -512
	weather_scroll_time = 42
	weather_alpha_min = 215
	weather_alpha_max = 255
	weather_tile_count = 5
	parallax_weather = TRUE
	weather_parallax_speed = 20
	weather_fade_time = 5 SECONDS
	scale_vol_with_severity = TRUE
	weather_sounds = /datum/looping_sound/ashstorm
	indoor_weather_sounds = /datum/looping_sound/indoor_ashstorm
	weather_duration_lower = 3 MINUTES
	weather_duration_upper = 6 MINUTES
	minSeverity = 30
	maxSeverity = 75
	maxSeverityChange = 15
	target_trait = PARTICLEWEATHER_ASH
	forecast_tag = "ash"
	temperature_modification = 6

/datum/particle_weather/ashstorm/weather_act(mob/living/L)
	if(mob_weather_immune(L) || !prob(5))
		return
	L.adjust_fire_stacks(1)
	to_chat(L, span_danger("Hot ash stings my skin!"))
