/// Every tornado and dust devil in the world.
GLOBAL_LIST_EMPTY(weather_tornadoes)

/// A whirling funnel of wind that drifts over open ground and flings loose things and people aside.
/obj/effect/weather_tornado
	name = "tornado"
	desc = "A funnel of furiously spinning air."
	icon = 'modular_rmh/icons/effects/tornado.dmi'
	icon_state = "Tornado"
	pixel_x = -96
	pixel_y = -32
	plane = GAME_PLANE
	layer = ABOVE_MOB_LAYER
	alpha = 150
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	movement_type = FLYING
	/// Tiles around the funnel that it pulls on.
	var/radius = 5
	/// Furthest a pulled thing is thrown.
	var/throw_distance = 15
	/// Deciseconds between drift steps.
	var/drift_delay = 1 SECONDS
	/// Deciseconds before the funnel dies out on its own.
	var/lifetime = 180 SECONDS
	var/sound_volume = 75
	/// Extra tiles the howl carries beyond normal sound range.
	var/sound_extra_range = 10
	/// Characters with this trait stand fast.
	var/wind_immunity_trait = TRAIT_RAINSTORM_IMMUNE
	/// Weather that raised the funnel; it dies out when that weather ends. Null for one an admin placed.
	var/datum/particle_weather/source_weather
	var/drift_dir = SOUTH
	COOLDOWN_DECLARE(dies_out)
	COOLDOWN_DECLARE(next_drift)
	COOLDOWN_DECLARE(next_turn)
	COOLDOWN_DECLARE(next_pull)
	COOLDOWN_DECLARE(next_sound)

/obj/effect/weather_tornado/Initialize(mapload, datum/particle_weather/new_source)
	. = ..()
	source_weather = new_source
	GLOB.weather_tornadoes += src
	COOLDOWN_START(src, dies_out, lifetime)
	START_PROCESSING(SSfaster_obj, src)
	visible_message(span_warning("\A [src] rises out of the howling wind!"))

/obj/effect/weather_tornado/Destroy()
	GLOB.weather_tornadoes -= src
	source_weather = null
	STOP_PROCESSING(SSfaster_obj, src)
	return ..()

/// Whether the weather that raised this funnel still blows.
/obj/effect/weather_tornado/proc/source_active()
	if(!source_weather)
		return TRUE
	if(QDELETED(source_weather) || SSParticleWeather.runningWeather != source_weather)
		return FALSE
	return source_weather.running && source_weather.severity > 0

/obj/effect/weather_tornado/process(delta_time)
	if(COOLDOWN_FINISHED(src, dies_out) || !source_active())
		qdel(src)
		return
	if(COOLDOWN_FINISHED(src, next_sound))
		COOLDOWN_START(src, next_sound, 49 SECONDS)
		playsound(src, 'modular_rmh/sound/weather/tornado.ogg', sound_volume, FALSE, sound_extra_range)
	if(COOLDOWN_FINISHED(src, next_pull))
		COOLDOWN_START(src, next_pull, 1 SECONDS)
		spin_pull()
	if(COOLDOWN_FINISHED(src, next_drift))
		COOLDOWN_START(src, next_drift, drift_delay)
		drift()

/obj/effect/weather_tornado/proc/drift()
	if(COOLDOWN_FINISHED(src, next_turn))
		drift_dir = pick(GLOB.alldirs)
		COOLDOWN_START(src, next_turn, rand(3, 8) SECONDS)
	if(weather_turf_exposed(get_step(src, drift_dir)))
		step(src, drift_dir)

/// Whether the funnel can catch A.
/obj/effect/weather_tornado/proc/can_catch(atom/movable/A)
	if(A.anchored || !isturf(A.loc) || istype(A, /obj/effect/weather_tornado))
		return FALSE
	if(ismob(A) && !isliving(A))
		return FALSE
	if(A.move_resist > MOVE_FORCE_EXTREMELY_STRONG)
		return FALSE
	if(!weather_turf_exposed(A.loc))
		return FALSE
	if(!isliving(A))
		return TRUE
	var/mob/living/L = A
	if(HAS_TRAIT(L, TRAIT_WEATHER_IMMUNE) || HAS_TRAIT(L, wind_immunity_trait))
		return FALSE
	if(source_weather && (source_weather.mob_weather_immune(L) || !source_weather.can_weather_effect(L)))
		return FALSE
	return TRUE

/// Flings everything loose in range around the funnel, sideways to the line from its centre.
/obj/effect/weather_tornado/proc/spin_pull()
	if(!weather_turf_exposed(loc))
		return
	for(var/atom/movable/A in range(radius, src))
		if(A == src || !can_catch(A))
			continue
		var/dx = (A.x > x) - (A.x < x)
		var/dy = (A.y > y) - (A.y < y)
		if(!dx && !dy)
			continue
		var/turf/destination = pick_landing(A, -dy, dx)
		if(!destination)
			continue
		A.throw_at(destination, get_dist(A, destination), 10)
		if(ishuman(A))
			var/mob/living/carbon/human/H = A
			H.set_resting(TRUE, TRUE)
			H.Immobilize(2 SECONDS)
			to_chat(H, span_danger("[src] catches me and hurls me aside!"))

/// The furthest open, unroofed turf along the throw line, or null.
/obj/effect/weather_tornado/proc/pick_landing(atom/movable/A, shift_x, shift_y)
	var/turf/origin = get_turf(A)
	if(!origin)
		return null
	var/distance = throw_distance
	while(distance > 0)
		var/turf/landing = locate(origin.x + shift_x * distance, origin.y + shift_y * distance, origin.z)
		if(weather_turf_exposed(landing))
			return landing
		distance--
	return null

/// A small whirl of sand and dust.
/obj/effect/weather_tornado/dust_devil
	name = "dust devil"
	desc = "A small, quick whirl of sand and dust."
	color = "#5f4b37"
	radius = 2
	throw_distance = 3
	drift_delay = 0.3 SECONDS
	lifetime = 360 SECONDS
	sound_volume = 10
	sound_extra_range = 0
	wind_immunity_trait = TRAIT_SANDSTORM_IMMUNE

/obj/effect/weather_tornado/dust_devil/Initialize(mapload, datum/particle_weather/new_source)
	. = ..()
	transform = transform.Scale(0.55, 0.55)

/// A storm funnel that also batters what stands near it. Only an admin raises it.
/obj/effect/weather_tornado/wrath
	name = "Umberlee's wrath"
	desc = "A ruinous funnel of wind and sea spray."
	color = "#00d8d8"
	lifetime = 240 SECONDS
	/// Tiles around the funnel whose structures it batters.
	var/batter_radius = 4
	COOLDOWN_DECLARE(next_batter)

/obj/effect/weather_tornado/wrath/Initialize(mapload, datum/particle_weather/new_source)
	. = ..()
	transform = transform.Scale(1.2, 1.2)

/obj/effect/weather_tornado/wrath/process(delta_time)
	. = ..()
	if(QDELETED(src) || !COOLDOWN_FINISHED(src, next_batter))
		return
	COOLDOWN_START(src, next_batter, 0.5 SECONDS)
	batter()

/// Damages structures near the funnel; a structure can break but is never destroyed or deleted.
/obj/effect/weather_tornado/wrath/proc/batter()
	if(!weather_turf_exposed(loc))
		return
	for(var/obj/structure/S in range(batter_radius, src))
		if(!S.uses_integrity || (S.resistance_flags & INDESTRUCTIBLE))
			continue
		var/integrity = S.get_integrity()
		if(integrity <= 1)
			continue
		var/damage = min(rand(10, 25), integrity - 1)
		S.take_damage(damage, BRUTE, "blunt", FALSE)

/// Removes the funnels that weather raised.
/proc/clear_weather_tornadoes(datum/particle_weather/weather)
	for(var/obj/effect/weather_tornado/funnel as anything in GLOB.weather_tornadoes.Copy())
		if(funnel.source_weather == weather)
			qdel(funnel)

/// Exposed characters a funnel raised by weather may appear near.
/proc/get_tornado_anchors(datum/particle_weather/weather, immunity_trait)
	. = list()
	for(var/mob/living/L as anything in get_weather_exposed_clients())
		if(HAS_TRAIT(L, TRAIT_WEATHER_IMMUNE) || HAS_TRAIT(L, immunity_trait))
			continue
		if(weather && (weather.mob_weather_immune(L) || !weather.can_weather_effect(L)))
			continue
		. += L

/**
 * Raises a funnel of path for weather near a random exposed character.
 * Tornadoes appear some distance away and keep apart; dust devils appear close, outside town.
 * Returns TRUE if one appeared.
 */
/proc/spawn_weather_tornado(path, datum/particle_weather/weather, max_active = 2, min_distance = 8, max_distance = 20, min_spacing = 30, attempts = 5)
	if(!ispath(path, /obj/effect/weather_tornado))
		return FALSE
	if(weather && (QDELETED(weather) || SSParticleWeather.runningWeather != weather || !weather.running || weather.severity <= 0))
		return FALSE
	var/active = 0
	for(var/obj/effect/weather_tornado/funnel as anything in GLOB.weather_tornadoes)
		if(funnel.type == path)
			active++
	if(active >= max_active)
		return FALSE
	var/obj/effect/weather_tornado/funnel_type = path
	var/immunity_trait = initial(funnel_type.wind_immunity_trait)
	var/mob/living/anchor = DEFAULTPICK(get_tornado_anchors(weather, immunity_trait), null)
	if(!anchor)
		return FALSE
	var/turf/center = get_turf(anchor)

	if(ispath(path, /obj/effect/weather_tornado/dust_devil))
		var/nearby = 0
		for(var/obj/effect/weather_tornado/dust_devil/devil in range(7, center))
			nearby++
		if(nearby >= 2)
			return FALSE
		var/list/possible = list()
		for(var/turf/open/candidate in range(7, center))
			if(!weather_turf_exposed(candidate) || istype(get_area(candidate), /area/outdoors/town))
				continue
			possible += candidate
		if(!length(possible))
			return FALSE
		new path(pick(possible), weather)
		return TRUE

	for(var/i in 1 to attempts)
		var/distance = rand(min_distance, max_distance)
		var/angle = rand(0, 359)
		var/turf/candidate = locate(center.x + round(distance * cos(angle)), center.y + round(distance * sin(angle)), center.z)
		if(!weather_turf_exposed(candidate))
			continue
		var/too_close = FALSE
		for(var/obj/effect/weather_tornado/other as anything in GLOB.weather_tornadoes)
			if(other.type == path && other.z == candidate.z && get_dist(other, candidate) < min_spacing)
				too_close = TRUE
				break
		if(too_close)
			continue
		new path(candidate, weather)
		return TRUE
	return FALSE

/client/proc/spawn_weather_tornado_verb()
	set category = "GameMaster"
	set name = "Spawn Tornado"
	set desc = "Spawns a tornado of a chosen kind at your location."

	if(!holder)
		return
	var/static/list/kinds = list(
		"Tornado" = /obj/effect/weather_tornado,
		"Dust devil" = /obj/effect/weather_tornado/dust_devil,
		"Umberlee's wrath (batters structures)" = /obj/effect/weather_tornado/wrath,
	)
	var/choice = browser_input_list(src, "Choose a tornado", "Tornado", kinds)
	if(!choice)
		return
	var/turf/spawn_turf = get_turf(mob)
	if(!spawn_turf)
		return
	var/path = kinds[choice]
	new path(spawn_turf)
	if(!weather_turf_exposed(spawn_turf))
		to_chat(src, span_warning("The tornado is under a roof; it will not move or pull until it is out in the open."))
	message_admins("[key_name_admin(usr)] spawned [choice] at [ADMIN_VERBOSEJMP(spawn_turf)].")
	log_admin("[key_name(usr)] spawned [choice] at [AREACOORD(spawn_turf)].")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Spawn Tornado")
