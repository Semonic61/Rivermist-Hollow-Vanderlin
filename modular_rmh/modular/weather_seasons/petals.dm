/// Blossom petals drifting on the wind. Only a visual.
/datum/particle_weather/petals
	name = "Petals"
	desc = "Blossom petals drift on the wind."
	weather_icon = 'modular_rmh/icons/effects/weather_screen.dmi'
	weather_icon_state = "sakura"
	weather_visual_color = null
	weather_scroll_x = -512
	weather_scroll_y = -512
	weather_scroll_time = 80
	weather_alpha_min = 100
	weather_alpha_max = 220
	weather_tile_count = 4

	minSeverity = 5
	maxSeverity = 100
	maxSeverityChange = 0
	severitySteps = 100
	target_trait = PARTICLEWEATHER_PETALS
	forecast_tag = "petals"
