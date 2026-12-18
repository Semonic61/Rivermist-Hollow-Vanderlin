/// Alpha of the fog detail layer for a main fog alpha.
#define FOG_DETAIL_ALPHA(main_alpha) max(0, round((main_alpha) * 0.48))
#define FOG_DETAIL_ICON 'modular_rmh/icons/effects/weather_fog_detail.dmi'

/// Tiled weather texture shown on a weather plane master, kept fixed to the world as the viewer moves.
/obj/weather_effect
	name = "weather"
	icon = 'modular_rmh/icons/effects/weather_screen.dmi'
	icon_state = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_PLANE
	alpha = 0
	/// Side of one texture tile in pixels.
	var/tile_size = 512
	/// Tiles per side of the tiled picture.
	var/tile_count = 3
	/// Pixels the texture shifts for each tile the viewer moves; world.icon_size keeps it fixed to the world.
	var/parallax_speed = 32
	/// Offset that keeps the texture in place as the viewer moves, wrapped to within half a tile.
	var/lock_offset_x = 0
	var/lock_offset_y = 0
	/// The viewer's camera pixel shift, cancelled out of the position.
	var/camera_offset_x = 0
	var/camera_offset_y = 0

/// Shows weather's texture at effect_alpha and starts its scroll.
/obj/weather_effect/proc/configure(datum/particle_weather/weather, effect_alpha)
	animate(src)
	transform = null
	cut_overlays()
	icon = weather.weather_icon
	icon_state = weather.weather_icon_state
	color = weather.weather_visual_color
	blend_mode = weather.blend_type || BLEND_DEFAULT
	tile_size = max(world.icon_size, weather.weather_tile_size)
	tile_count = max(3, weather.weather_tile_count)
	parallax_speed = weather.parallax_weather ? weather.weather_parallax_speed : world.icon_size
	lock_offset_x = 0
	lock_offset_y = 0
	camera_offset_x = 0
	camera_offset_y = 0
	pixel_w = 0
	pixel_z = 0
	var/offset = -round((tile_size * tile_count) / 2)
	pixel_x = offset
	pixel_y = offset
	add_tiles()
	alpha = effect_alpha

	if(!weather.weather_scroll_x && !weather.weather_scroll_y)
		return
	var/scroll_time = max(1, weather.weather_scroll_time)
	var/matrix/end_transform = matrix()
	end_transform.Translate(weather.weather_scroll_x, weather.weather_scroll_y)
	animate(src, transform = end_transform, time = scroll_time, loop = -1)
	if(weather.weather_scroll_pingpong)
		animate(transform = null, time = scroll_time)
	else
		animate(transform = null, time = 0)

/// Fills the tile_count by tile_count grid with copies of the icon; the icon itself is the first tile.
/obj/weather_effect/proc/add_tiles()
	var/list/tiles = list()
	for(var/tile_x in 0 to tile_count - 1)
		for(var/tile_y in 0 to tile_count - 1)
			if(!tile_x && !tile_y)
				continue
			var/mutable_appearance/tile = mutable_appearance(icon, icon_state)
			tile.pixel_x = tile_x * tile_size
			tile.pixel_y = tile_y * tile_size
			tile.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			tiles += tile
	add_overlay(tiles)

/obj/weather_effect/proc/set_effect_alpha(new_alpha, transition_time = 0)
	if(transition_time > 0)
		animate(src, alpha = new_alpha, time = transition_time, tag = "weather_alpha")
	else
		animate(src, tag = "weather_alpha")
		alpha = new_alpha

/obj/weather_effect/proc/clear_visual()
	animate(src)
	transform = null
	cut_overlays()
	icon_state = null
	alpha = 0
	lock_offset_x = 0
	lock_offset_y = 0
	camera_offset_x = 0
	camera_offset_y = 0
	pixel_w = 0
	pixel_z = 0
	color = null
	blend_mode = BLEND_DEFAULT

/obj/weather_effect/proc/apply_position(transition_time = 0, easing_mode = 0)
	var/target_x = round(lock_offset_x - camera_offset_x, 1)
	var/target_y = round(lock_offset_y - camera_offset_y, 1)
	if(transition_time > 0)
		animate(src, pixel_w = target_x, pixel_z = target_y, time = transition_time, easing = easing_mode, tag = "weather_position")
	else
		animate(src, tag = "weather_position")
		pixel_w = target_x
		pixel_z = target_y

/// Wraps a lock offset to within half a tile of zero.
/obj/weather_effect/proc/wrap_offset(offset)
	var/half_tile = tile_size * 0.5
	if(offset > half_tile)
		return offset - tile_size
	if(offset < -half_tile)
		return offset + tile_size
	return offset

/// Places the texture for a viewer on T without animation.
/obj/weather_effect/proc/set_absolute_position(turf/T)
	if(!T)
		return
	lock_offset_x = wrap_offset(-(((T.x - 1) * parallax_speed) % tile_size))
	lock_offset_y = wrap_offset(-(((T.y - 1) * parallax_speed) % tile_size))
	apply_position()

/obj/weather_effect/proc/set_camera_offset(new_offset_x, new_offset_y, transition_time = 0, easing_mode = 0)
	camera_offset_x = new_offset_x
	camera_offset_y = new_offset_y
	apply_position(transition_time, easing_mode)

/// Shifts the texture for a viewer that moved by the given tiles, gliding with the viewer when animate_position is set.
/obj/weather_effect/proc/update_position(offset_tiles_x, offset_tiles_y, glide_rate, animate_position)
	var/change_x = offset_tiles_x * parallax_speed
	var/change_y = offset_tiles_y * parallax_speed
	var/old_x = lock_offset_x
	var/old_y = lock_offset_y
	var/half_tile = tile_size * 0.5
	// Jump a whole tile first when the move would leave the wrapped range; the jump is invisible.
	while(old_x - change_x > half_tile)
		lock_offset_x -= tile_size
		old_x -= tile_size
		pixel_w = round(lock_offset_x - camera_offset_x, 1)
	while(old_x - change_x < -half_tile)
		lock_offset_x += tile_size
		old_x += tile_size
		pixel_w = round(lock_offset_x - camera_offset_x, 1)
	while(old_y - change_y > half_tile)
		lock_offset_y -= tile_size
		old_y -= tile_size
		pixel_z = round(lock_offset_y - camera_offset_y, 1)
	while(old_y - change_y < -half_tile)
		lock_offset_y += tile_size
		old_y += tile_size
		pixel_z = round(lock_offset_y - camera_offset_y, 1)
	lock_offset_x -= change_x
	lock_offset_y -= change_y
	if(animate_position && max(abs(change_x), abs(change_y)) > 1)
		apply_position(max(1, glide_rate))
	else
		apply_position()

/// Fog texture drifting with the viewer, with a second detail layer on top.
/obj/weather_effect/fog_parallax
	icon = 'modular_rmh/icons/effects/weather_fog.dmi'
	var/obj/weather_effect/fog_parallax_detail/detail_layer

/obj/weather_effect/fog_parallax/Destroy()
	remove_detail_layer()
	return ..()

/obj/weather_effect/fog_parallax/proc/remove_detail_layer()
	if(!detail_layer)
		return
	vis_contents -= detail_layer
	QDEL_NULL(detail_layer)

/obj/weather_effect/fog_parallax/configure(datum/particle_weather/weather, effect_alpha)
	. = ..()
	// Only a weather drawn in the detail sheet gets the second layer.
	if(!icon_exists(FOG_DETAIL_ICON, weather.weather_icon_state))
		remove_detail_layer()
		return
	if(!detail_layer)
		detail_layer = new
	if(!(detail_layer in vis_contents))
		vis_contents += detail_layer
	detail_layer.configure_detail(weather, tile_size, tile_count, effect_alpha)

/obj/weather_effect/fog_parallax/set_effect_alpha(new_alpha, transition_time = 0)
	. = ..()
	detail_layer?.set_effect_alpha(FOG_DETAIL_ALPHA(new_alpha), transition_time)

/obj/weather_effect/fog_parallax/clear_visual()
	. = ..()
	remove_detail_layer()

/// Fainter fog layer that drifts slowly on its own over the main fog texture.
/obj/weather_effect/fog_parallax_detail
	icon = FOG_DETAIL_ICON
	appearance_flags = KEEP_TOGETHER

/obj/weather_effect/fog_parallax_detail/proc/configure_detail(datum/particle_weather/weather, new_tile_size, new_tile_count, effect_alpha)
	animate(src)
	transform = null
	cut_overlays()
	icon_state = weather.weather_icon_state
	color = weather.weather_visual_color
	alpha = FOG_DETAIL_ALPHA(effect_alpha)
	blend_mode = weather.blend_type || BLEND_DEFAULT
	tile_size = new_tile_size
	tile_count = new_tile_count
	pixel_x = 0
	pixel_y = 0
	pixel_w = 0
	pixel_z = 0
	add_tiles()
	var/drift_time = max(360, round(max(1, weather.weather_scroll_time) * 0.96))
	animate(src, pixel_w = round(tile_size * 0.25), pixel_z = round(tile_size * -0.09375), time = drift_time, loop = -1, easing = SINE_EASING)
	animate(pixel_w = round(tile_size * 0.15625), pixel_z = round(tile_size * 0.140625), time = max(330, drift_time), easing = SINE_EASING)
	animate(pixel_w = round(tile_size * -0.1875), pixel_z = round(tile_size * 0.078125), time = max(390, round(drift_time * 1.15)), easing = SINE_EASING)
	animate(pixel_w = 0, pixel_z = 0, time = max(360, round(drift_time * 1.05)), easing = SINE_EASING)

#undef FOG_DETAIL_ALPHA
#undef FOG_DETAIL_ICON
