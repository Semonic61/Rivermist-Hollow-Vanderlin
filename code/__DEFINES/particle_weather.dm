#define SKY_BLOCKED 0
#define SKY_VISIBLE 1
#define SKY_VISIBLE_BORDER 2

/// Layer of a shared outdoor look on z-level z, so that a level above draws over the level below.
#define OUTDOOR_LOOK_LAYER(z) (OBJ_LAYER + (z) * 0.001)
/// Turfs that may show one shared outdoor look before a new one is made for the same picture.
#define OUTDOOR_LOOK_MAX_USERS 256

#define PARTICLEWEATHER_RAIN "weather_rain"
#define PARTICLEWEATHER_SNOW "weather_snow"
//RMH EDITED START
#define PARTICLEWEATHER_FOG "weather_fog"
#define PARTICLEWEATHER_LEAVES "weather_leaves"
#define PARTICLEWEATHER_PETALS "weather_petals"
#define PARTICLEWEATHER_HAIL "weather_hail"
#define PARTICLEWEATHER_BLOODRAIN "weather_bloodrain"
#define PARTICLEWEATHER_FIREFLIES "weather_fireflies"
#define PARTICLEWEATHER_HEATWAVE "weather_heatwave"
#define PARTICLEWEATHER_DRYTHUNDER "weather_drythunder"
#define PARTICLEWEATHER_HURRICANE "weather_hurricane"
#define PARTICLEWEATHER_SAND "weather_sand"
#define PARTICLEWEATHER_SANDSTORM "weather_sandstorm"
#define PARTICLEWEATHER_DUST "weather_dust"
#define PARTICLEWEATHER_ASH "weather_ash"

/// Shortest and longest wait between a weather being forecast and its start.
#define WEATHER_FORECAST_DELAY_MIN (2 MINUTES)
#define WEATHER_FORECAST_DELAY_MAX (5 MINUTES)
/// How long before a forecast weather starts characters outdoors get the last notice.
#define WEATHER_LATE_NOTICE_TIME (30 SECONDS)
/// Weather stops hurting once the pain felt reaches this: enough to dull the senses, short of where shock starts to build.
#define WEATHER_PAIN_CAP 60
//RMH EDITED END

#define MAX_LAYER_SNOW_LEVELS 3
//RMH EDITED START
/// Snow piles in the world at which no new pile is placed; existing piles may still deepen.
#define MAX_SNOW_PILES 60000
/// Turfs a running weather special effect tries each subsystem fire.
#define SNOW_PLACE_ATTEMPTS_PER_FIRE 300
/// Snow piles one subsystem fire may create; the last drift of a fire may run past it.
#define SNOW_PILES_PER_FIRE 120
/// Percent chance that a weather hit on a snow pile adds a layer.
#define SNOW_DEEPEN_CHANCE 25
/// Crossings after which a snow pile stops slowing movement, until it gains a layer.
#define SNOW_PACKED_CROSSINGS 2
//RMH EDITED END

GLOBAL_LIST_EMPTY(weather_act_upon_list)

/// Weather immunities, also protect mobs inside them.
#define TRAIT_SNOWSTORM_IMMUNE "snowstorm_immune"
#define TRAIT_WEATHER_IMMUNE "weather_immune" //Immune to ALL weather effects.
#define TRAIT_RAINSTORM_IMMUNE "rainstorm_immune"
#define TRAIT_SANDSTORM_IMMUNE "sandstorm_immune" //RMH EDITED
#define TRAIT_LAVA_IMMUNE "lava_immune" //Used by lava turfs and The Floor Is Lava.
#define TRAIT_ACID_IMMUNE "acid_immune"

#define SUNLIGHT_DARK_MATRIX \
	list                     \
	(                        \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 1           \
	)
