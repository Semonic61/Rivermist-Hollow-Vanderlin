/datum/controller/subsystem/ParticleWeather
	/// Weather plane masters of every HUD; each one owns the visuals its client sees.
	var/list/atom/movable/screen/plane_master/weather_effect/weather_planes = list()
	/// Raised each time a weather's visuals start, so clients place them again.
	var/weather_render_serial = 0

/datum/controller/subsystem/ParticleWeather/proc/register_weather_plane(atom/movable/screen/plane_master/weather_effect/plane)
	weather_planes |= plane
	sync_weather_plane(plane)

/datum/controller/subsystem/ParticleWeather/proc/unregister_weather_plane(atom/movable/screen/plane_master/weather_effect/plane)
	weather_planes -= plane

/// Shows the running weather on plane, or clears plane when no weather runs.
/datum/controller/subsystem/ParticleWeather/proc/sync_weather_plane(atom/movable/screen/plane_master/weather_effect/plane)
	var/datum/particle_weather/weather = runningWeather
	if(!weather?.running || !weather.weather_icon_state)
		plane.hide_weather()
		return
	plane.show_weather(weather, get_weather_alpha(weather.severityMod()))

/// Alpha of the weather visuals at severity_mod.
/datum/controller/subsystem/ParticleWeather/proc/get_weather_alpha(severity_mod)
	var/datum/particle_weather/weather = runningWeather
	if(!weather || severity_mod <= 0)
		return 0
	return round(weather.weather_alpha_min + ((weather.weather_alpha_max - weather.weather_alpha_min) * min(1, severity_mod)))

/datum/controller/subsystem/ParticleWeather/proc/start_weather_visuals()
	weather_render_serial++
	for(var/atom/movable/screen/plane_master/weather_effect/plane as anything in weather_planes)
		sync_weather_plane(plane)
	for(var/client/viewer as anything in GLOB.clients)
		viewer.update_weather_render()

/datum/controller/subsystem/ParticleWeather/proc/set_weather_severity(severity_mod, transition_time = 0)
	var/new_alpha = get_weather_alpha(severity_mod)
	for(var/atom/movable/screen/plane_master/weather_effect/plane as anything in weather_planes)
		plane.set_weather_alpha(new_alpha, transition_time)

/datum/controller/subsystem/ParticleWeather/proc/stop_weather_visuals()
	for(var/client/viewer as anything in GLOB.clients)
		viewer.clear_weather_render()
	for(var/atom/movable/screen/plane_master/weather_effect/plane as anything in weather_planes)
		plane.hide_weather()

/// Keeps every client's weather visual on its current plane master and eye.
/datum/controller/subsystem/ParticleWeather/proc/refresh_weather_render()
	for(var/client/viewer as anything in GLOB.clients)
		viewer.update_weather_render()

/atom/movable/screen/plane_master/weather_effect
	/// World-locked texture for falling weather.
	var/obj/weather_effect/weather_visual
	/// Parallax layer for fog; exists only while fog runs.
	var/obj/weather_effect/fog_parallax/fog_visual

/atom/movable/screen/plane_master/weather_effect/proc/setup_weather_visuals()
	weather_visual = new
	vis_contents += weather_visual
	SSParticleWeather.register_weather_plane(src)

/atom/movable/screen/plane_master/weather_effect/proc/release_weather_visuals()
	SSParticleWeather.unregister_weather_plane(src)
	remove_fog_visual()
	if(weather_visual)
		vis_contents -= weather_visual
		QDEL_NULL(weather_visual)

/// Returns the visual that shows the running weather, or null.
/atom/movable/screen/plane_master/weather_effect/proc/get_active_weather_visual()
	if(fog_visual)
		return fog_visual
	if(weather_visual?.icon_state)
		return weather_visual
	return null

/atom/movable/screen/plane_master/weather_effect/proc/show_weather(datum/particle_weather/weather, effect_alpha)
	remove_filter(list("weather_filter", "weather_filter_secondary"))
	if(weather.filter_type)
		add_filter("weather_filter", 2, weather.filter_type)
	if(weather.secondary_filter_type)
		add_filter("weather_filter_secondary", 3, weather.secondary_filter_type)
	if(weather.parallax_weather)
		weather_visual?.clear_visual()
		if(!fog_visual)
			fog_visual = new
			vis_contents += fog_visual
		fog_visual.configure(weather, effect_alpha)
		return
	remove_fog_visual()
	weather_visual?.configure(weather, effect_alpha)

/atom/movable/screen/plane_master/weather_effect/proc/hide_weather()
	remove_filter(list("weather_filter", "weather_filter_secondary"))
	remove_fog_visual()
	weather_visual?.clear_visual()

/atom/movable/screen/plane_master/weather_effect/proc/set_weather_alpha(new_alpha, transition_time = 0)
	var/obj/weather_effect/visual = get_active_weather_visual()
	visual?.set_effect_alpha(new_alpha, transition_time)

/atom/movable/screen/plane_master/weather_effect/proc/remove_fog_visual()
	if(!fog_visual)
		return
	vis_contents -= fog_visual
	QDEL_NULL(fog_visual)
