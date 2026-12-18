/// Seasonal forecasts hold valid weather, chances and temperatures, and follow a change of season.
/datum/unit_test/seasonal_forecasts
	var/old_season_mode
	var/datum/forecast/old_forecast

/datum/unit_test/seasonal_forecasts/New()
	. = ..()
	old_season_mode = CONFIG_GET(string/season_mode)
	old_forecast = SSParticleWeather.selected_forecast
	// The season changes below must not repaint the map under the other tests.
	SSseason.look_frozen = TRUE

/datum/unit_test/seasonal_forecasts/Destroy()
	CONFIG_SET(string/season_mode, old_season_mode)
	if(SSParticleWeather.selected_forecast != old_forecast)
		qdel(SSParticleWeather.selected_forecast)
	SSParticleWeather.selected_forecast = old_forecast
	old_forecast = null
	SSseason.look_frozen = FALSE
	return ..()

/datum/unit_test/seasonal_forecasts/Run()
	var/list/seasons = list(SEASON_SPRING, SEASON_SUMMER, SEASON_AUTUMN, SEASON_WINTER)
	for(var/season in seasons)
		var/forecast_type = get_seasonal_forecast_type(season)
		var/datum/forecast/seasonal/forecast = new forecast_type()
		if(forecast.season != season)
			TEST_FAIL("[forecast_type] is the forecast for [season] but has season [forecast.season]")
		check_forecast_data(forecast)
		qdel(forecast)

	// A test forecast stands in so the swap never deletes the real one.
	SSParticleWeather.selected_forecast = new /datum/forecast/seasonal/summer()
	for(var/season in seasons)
		CONFIG_SET(string/season_mode, LOWER_TEXT(season))
		SSParticleWeather.update_seasonal_forecast()
		var/datum/forecast/seasonal/current = SSParticleWeather.selected_forecast
		TEST_ASSERT(istype(current, /datum/forecast/seasonal), "update_seasonal_forecast() left a non-seasonal forecast for [season]")
		TEST_ASSERT_EQUAL(current.season, season, "update_seasonal_forecast() did not switch to the [season] forecast")

/datum/unit_test/seasonal_forecasts/proc/check_forecast_data(datum/forecast/seasonal/forecast)
	var/list/weather_lists = list(
		"dawn" = forecast.dawn_weather,
		"day" = forecast.day_weather,
		"dusk" = forecast.dusk_weather,
		"night" = forecast.night_weather,
	)
	var/list/chances = list(
		"dawn" = forecast.dawn_prob,
		"day" = forecast.day_prob,
		"dusk" = forecast.dusk_prob,
		"night" = forecast.night_prob,
	)
	for(var/time_of_day in weather_lists)
		var/list/weathers = weather_lists[time_of_day]
		for(var/datum/particle_weather/weather as anything in weathers)
			if(!ispath(weather, /datum/particle_weather))
				TEST_FAIL("[forecast.type] [time_of_day] holds [weather], which is not a weather type")
				continue
			if(!initial(weather.forecast_tag))
				TEST_FAIL("[forecast.type] [time_of_day] holds [weather], which has no forecast_tag")

		var/chance = chances[time_of_day]
		if(!isnum(chance) || chance < 0 || chance > 100)
			TEST_FAIL("[forecast.type] [time_of_day] chance [chance] is outside 0 to 100")

		var/list/range = forecast.temp_ranges[time_of_day]
		if(!islist(range) || length(range) != 2 || !isnum(range[1]) || !isnum(range[2]))
			TEST_FAIL("[forecast.type] [time_of_day] temperature range is not two numbers")
			continue
		if(range[1] > range[2])
			TEST_FAIL("[forecast.type] [time_of_day] temperature range starts above its end")
