/datum/round_event_control/worldsiege
	name = "Skeleton Siege"
	typepath = /datum/round_event/worldsiege
	weight = 10
	max_occurrences = 1
	min_players = 4
	earliest_start = 35 MINUTES
	track = EVENT_TRACK_RAIDS

	tags = list(
		TAG_WAR,
		TAG_RAID,
		TAG_COMBAT,
	)

	var/last_siege
	var/raid_text = "The skeleton horde approaches."

/datum/round_event_control/worldsiege/preRunEvent()
	. = ..()
	if(. == EVENT_READY)
		priority_announce(raid_text, "", 'sound/misc/evilevent.ogg')
	last_siege = world.time

/datum/round_event/worldsiege
	announceWhen	= 1
	/// How announcements name the horde.
	var/horde_name = "skeleton horde"
	/// World trait that opens the horde job in the latejoin menu.
	var/datum/world_trait/siege_trait = /datum/world_trait/skeleton_siege
	/// Job given to those who answer the call.
	var/datum/job/horde_job = /datum/job/skeleton
	/// AI raider typepaths and their pick weights.
	var/list/npc_types = list(
		/mob/living/carbon/human/species/skeleton/npc/easy = 3,
		/mob/living/carbon/human/species/skeleton/npc/medium = 2,
	)

/datum/round_event/worldsiege/setup()
	return TRUE

/datum/round_event/worldsiege/start()
	new /datum/siege(horde_name, siege_trait, horde_job, npc_types, rand(4 MINUTES, 8 MINUTES))
