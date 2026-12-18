/client
	/// Weather plane master whose visual this client places.
	var/atom/movable/screen/plane_master/weather_effect/weather_render_plane
	/// Movable eye whose moves move the weather visual.
	var/atom/movable/weather_render_movable
	/// Turf the weather visual was last placed for; null places it again from scratch.
	var/turf/weather_render_turf
	/// SSParticleWeather.weather_render_serial when the visual was last placed.
	var/weather_render_serial = 0
	/// Camera pixel shift from looking into the distance.
	var/weather_camera_offset_x = 0
	var/weather_camera_offset_y = 0

/// Binds this client to its plane master and eye; returns the visual to place, or null when there is none.
/client/proc/ensure_weather_render()
	var/datum/particle_weather/weather = SSParticleWeather.runningWeather
	if(!mob || !weather?.running || !weather.weather_icon_state)
		clear_weather_render()
		return null
	var/datum/hud/viewer_hud = mob.hud_used
	if(!viewer_hud)
		clear_weather_render()
		return null
	var/atom/movable/screen/plane_master/weather_effect/plane = viewer_hud.plane_masters["[WEATHER_EFFECT_PLANE]"]
	if(!istype(plane) || QDELETED(plane))
		clear_weather_render()
		return null
	var/obj/weather_effect/visual = plane.get_active_weather_visual()
	if(!visual)
		clear_weather_render()
		return null

	if(plane != weather_render_plane)
		if(weather_render_plane)
			UnregisterSignal(weather_render_plane, COMSIG_PARENT_QDELETING)
		weather_render_plane = plane
		RegisterSignal(plane, COMSIG_PARENT_QDELETING, PROC_REF(on_weather_render_plane_deleted))
		weather_render_turf = null
	if(weather_render_serial != SSParticleWeather.weather_render_serial)
		weather_render_serial = SSParticleWeather.weather_render_serial
		weather_render_turf = null

	var/atom/current_eye = eye || mob
	var/atom/movable/movable_eye = ismovable(current_eye) ? current_eye : null
	if(movable_eye != weather_render_movable)
		unbind_weather_render_eye()
		if(movable_eye)
			weather_render_movable = movable_eye
			RegisterSignal(movable_eye, COMSIG_MOVABLE_MOVED, PROC_REF(on_weather_render_eye_moved))
			RegisterSignal(movable_eye, COMSIG_PARENT_QDELETING, PROC_REF(on_weather_render_eye_deleted))
		weather_render_turf = null
	return visual

/// Moves the weather visual after this client's eye, plane master or the weather changed.
/client/proc/update_weather_render()
	var/obj/weather_effect/visual = ensure_weather_render()
	if(!visual)
		return
	var/turf/new_turf = get_turf(eye || mob)
	if(!new_turf)
		return
	var/turf/old_turf = weather_render_turf
	weather_render_turf = new_turf
	if(!old_turf || old_turf.z != new_turf.z)
		visual.set_camera_offset(weather_camera_offset_x, weather_camera_offset_y)
		visual.set_absolute_position(new_turf)
		return
	var/offset_x = new_turf.x - old_turf.x
	var/offset_y = new_turf.y - old_turf.y
	if(!offset_x && !offset_y)
		return
	var/glide_rate = 0
	if(weather_render_movable?.glide_size > 0)
		glide_rate = round(world.icon_size / weather_render_movable.glide_size * world.tick_lag, world.tick_lag)
	var/largest_change = max(abs(offset_x), abs(offset_y))
	var/teleport_threshold = glide_rate ? max(12, round((glide_rate / world.tick_lag) * 3) + 1) : 12
	if(largest_change > teleport_threshold)
		visual.set_absolute_position(new_turf)
		return
	visual.update_position(offset_x, offset_y, glide_rate, glide_rate > 0)

/client/proc/clear_weather_render()
	unbind_weather_render_eye()
	if(weather_render_plane)
		UnregisterSignal(weather_render_plane, COMSIG_PARENT_QDELETING)
		weather_render_plane = null
	weather_render_turf = null
	weather_render_serial = 0

/client/proc/unbind_weather_render_eye()
	if(!weather_render_movable)
		return
	UnregisterSignal(weather_render_movable, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING))
	weather_render_movable = null

/// Keeps the weather visual fixed to the world while the camera is shifted by pixels.
/client/proc/set_weather_camera_offset(new_offset_x, new_offset_y, transition_time = 0, easing_mode = 0)
	weather_camera_offset_x = new_offset_x
	weather_camera_offset_y = new_offset_y
	if(!weather_render_plane || !weather_render_turf)
		return
	var/obj/weather_effect/visual = weather_render_plane.get_active_weather_visual()
	visual?.set_camera_offset(new_offset_x, new_offset_y, transition_time, easing_mode)

/client/proc/on_weather_render_eye_moved(atom/movable/source)
	SIGNAL_HANDLER
	update_weather_render()

/client/proc/on_weather_render_eye_deleted(datum/source)
	SIGNAL_HANDLER
	unbind_weather_render_eye()
	weather_render_turf = null

/client/proc/on_weather_render_plane_deleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(weather_render_plane, COMSIG_PARENT_QDELETING)
	weather_render_plane = null
	weather_render_turf = null

/mob/reset_perspective(atom/new_perspective)
	. = ..()
	client?.update_weather_render()
