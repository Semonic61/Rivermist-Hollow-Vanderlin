/turf/open/floor
	/// Type this snowy floor had before it took the snowy look. Null on floors mapped snowy.
	var/season_bare_type

/// Gives a floor under open sky the snowy or the green look. Returns the new turf, or null if nothing changed.
/datum/controller/subsystem/season/proc/apply_ground_look(turf/target, snowy)
	var/new_type
	if(snowy)
		new_type = snowy_types[target.type]
	else
		new_type = bare_types[target.type]
		if(new_type)
			var/turf/open/floor/snowy_ground = target
			new_type = snowy_ground.season_bare_type || new_type
	if(!new_type || !target.is_weather_exposed())
		return null
	var/old_type = target.type
	var/turf/open/floor/new_ground = target.ChangeTurf(new_type, flags = CHANGETURF_INHERIT_AIR)
	if(snowy)
		new_ground.season_bare_type = old_type
	return new_ground
