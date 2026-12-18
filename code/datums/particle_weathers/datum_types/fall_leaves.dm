//RMH EDITED - leaf particles removed

/datum/particle_weather/fall_leaves
	name = "Fall Leaves"
	desc = "Gentle fall, la la description."
	//RMH EDITED START
	weather_icon_state = "leaves"
	weather_visual_color = null
	weather_scroll_x = -512
	weather_scroll_y = -512
	weather_scroll_time = 80
	weather_alpha_min = 100
	weather_alpha_max = 220
	weather_tile_count = 4
	//RMH EDITED END

	//RMH EDITED - falling leaves have no rain sound

	minSeverity = 5
	maxSeverity = 100
	maxSeverityChange = 0
	severitySteps = 100
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 1
	//RMH EDITED START
	target_trait = PARTICLEWEATHER_LEAVES
	forecast_tag = "leaves"
	//RMH EDITED END
