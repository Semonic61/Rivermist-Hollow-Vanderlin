// Hunting & Tracking pack - which ground holds a footprint.

/turf
	/// Chance (0-100) that a living mob leaves a footprint when stepping onto this turf.
	var/track_prob = 0

/// This turf's footprint chance right now.
/turf/proc/get_track_prob()
	return track_prob

/turf/open/floor/dirt
	track_prob = 10

/// Mud holds a print better than dry dirt.
/turf/open/floor/dirt/get_track_prob()
	return muddy ? 20 : track_prob

/turf/open/floor/grass
	track_prob = 10

/turf/open/floor/snow
	track_prob = 20

/turf/open/floor/snow/patchy
	track_prob = 10

/turf/open/floor/snow/rough
	track_prob = 10

/turf/open/floor/snowpath
	track_prob = 10

/turf/open/floor/sand
	track_prob = 20

/turf/open/floor/AzureSand
	track_prob = 20

/turf/open/floor/carpet
	track_prob = 10

/turf/open/floor/twig
	track_prob = 5

/turf/open/floor/wood
	track_prob = 5

/turf/open/floor/woodturned
	track_prob = 5

/turf/open/floor/ruinedwood
	track_prob = 5

/turf/open/floor/concrete
	track_prob = 5

/turf/open/floor/rooftop
	track_prob = 10

/turf/open/floor/cobble
	track_prob = 3

/turf/open/floor/cobble/mossy
	track_prob = 10

/turf/open/floor/blocks
	track_prob = 10

/turf/open/floor/tile
	track_prob = 10

/turf/open/floor/tile/bath
	track_prob = 20

/turf/open/floor/hexstone
	track_prob = 10

/turf/open/floor/herringbone
	track_prob = 10

/turf/open/floor/churchmarble
	track_prob = 5

/turf/open/floor/church
	track_prob = 5

/turf/open/floor/churchrough
	track_prob = 10

/turf/open/floor/churchbrick
	track_prob = 5

/turf/open/floor/cobblerock
	track_prob = 10

/turf/open/floor/naturalstone
	track_prob = 10
