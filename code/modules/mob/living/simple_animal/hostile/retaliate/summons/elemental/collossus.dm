/mob/living/simple_animal/hostile/retaliate/elemental/collossus
	icon = 'icons/mob/summonable/64x64.dmi'
	name = "earthen colossus"
	icon_state = "collossus"
	icon_living = "collossus"
	icon_dead = "vvd"
	summon_primer = "You are a colossus, a massive elemental. Elementals such as yourself are immeasurably old. Now you've been pulled from your home into a new world, that is decidedly less peaceful then your carefully guarded plane. How you react to these events, only time can tell."
	tier = 4
	gender = MALE
	emote_hear = null
	emote_see = null
	speak_chance = 1
	see_in_dark = 6
	move_to_delay = 16
	base_intents = list(/datum/intent/simple/elementalt2_unarmed)
	butcher_results = list()
	faction = list("elemental")
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	health = 1500
	maxHealth = 1500
	melee_damage_lower = 40
	melee_damage_upper = 70
	vision_range = 7
	aggro_vision_range = 9
	environment_smash = ENVIRONMENT_SMASH_NONE
	simple_detect_bonus = 20
	retreat_distance = 0
	minimum_distance = 0
	food_type = list()
	ranged = TRUE
	projectiletype = /obj/projectile/earthenchunk
	footstep_type = FOOTSTEP_MOB_BAREFOOT
	pooptype = null
	ranged = TRUE
	simple_detect_bonus = 20
	deaggroprob = 0
	defprob = 40
	defdrain = 10
	del_on_deaggro = 44 SECONDS
	retreat_health = 0.3

	attack_sound = list('sound/combat/hits/onstone/wallhit.ogg')
	SET_BASE_PIXEL(-32, 0)
	dodgetime = 0
	aggressive = 1

	base_constitution = 20
	base_endurance = 20
	base_strength = 16
	base_speed = 3

	ai_controller = /datum/ai_controller/collossus

	del_on_death = TRUE

	/// Most crawlers its thrown rocks can have alive at once.
	var/max_crawler_minions = 6
	/// Crawlers its thrown rocks shook loose that are still alive.
	var/list/crawler_minions

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/Initialize()
	. = ..()
	AddComponent(/datum/component/ai_aggro_system)

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/Destroy()
	for(var/mob/living/crawler as anything in crawler_minions)
		UnregisterSignal(crawler, COMSIG_PARENT_QDELETING)
	crawler_minions = null
	return ..()

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/proc/get_free_crawler_slots()
	return max(max_crawler_minions - LAZYLEN(crawler_minions), 0)

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/proc/add_crawler_minion(mob/living/crawler)
	LAZYADD(crawler_minions, crawler)
	RegisterSignal(crawler, COMSIG_PARENT_QDELETING, PROC_REF(on_crawler_qdeleting))

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/proc/on_crawler_qdeleting(datum/source)
	SIGNAL_HANDLER
	LAZYREMOVE(crawler_minions, source)

/mob/living/simple_animal/hostile/retaliate/elemental/collossus/death(gibbed)
	var/turf/deathspot = get_turf(src)
	new /obj/item/natural/elementalrelic(deathspot)
	new /obj/item/natural/melded/t2(deathspot)
	new /obj/item/natural/elementalfragment(deathspot)
	new /obj/item/natural/elementalshard(deathspot)
	new /obj/item/natural/elementalmote(deathspot)
	new /obj/item/natural/elementalmote(deathspot)
	new /obj/item/natural/elementalmote(deathspot)
	new /obj/item/natural/elementalmote(deathspot)
	spill_embedded_objects()
	return ..()

/obj/projectile/earthenchunk
	name = "Elemental Chunk"
	icon_state = "rock"
	damage = 30
	damage_type = BRUTE
	flag = "magic"
	range = 10
	speed = 16 //higher is slower
	/// Percent chance per hit to shake crawlers loose.
	var/crawler_chance = 20
	/// Crawlers shaken loose per successful roll.
	var/crawler_count = 3

/obj/effect/temp_visual/stomp
	icon = 'icons/effects/effects.dmi'
	icon_state = "phaseout"
	light_outer_range = 2
	duration = 5
	layer = ABOVE_ALL_MOB_LAYER //this doesnt render above mobs? it really should

/obj/projectile/earthenchunk/on_hit(atom/target, blocked = FALSE, pierce_hit)
	. = ..()
	if(prob(crawler_chance))
		scatter_crawlers()
	qdel(src)

/// Drops crawlers on open tiles around the impact, within the thrower's minion cap.
/obj/projectile/earthenchunk/proc/scatter_crawlers()
	var/mob/living/simple_animal/hostile/retaliate/elemental/collossus/thrower = firer
	if(!istype(thrower))
		thrower = null
	var/allowed = thrower ? min(crawler_count, thrower.get_free_crawler_slots()) : crawler_count
	if(allowed <= 0)
		return

	// Crawlers placed in rock can never move, yet their AI keeps pathing.
	var/list/open_turfs = list()
	for(var/turf/open/candidate in RANGE_TURFS(1, src))
		if(isgroundlessturf(candidate) || candidate.is_blocked_turf(TRUE))
			continue
		open_turfs += candidate
	if(!length(open_turfs))
		return

	visible_message(span_notice("[src] breaks apart, scattering minor elementals about!"))
	for(var/i in 1 to allowed)
		var/mob/living/simple_animal/hostile/retaliate/elemental/crawler/crawler = new(pick(open_turfs))
		thrower?.add_crawler_minion(crawler)
