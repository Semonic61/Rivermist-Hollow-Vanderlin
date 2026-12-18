/datum/round_event_control/worldsiege/rousman
	name = "Rousman Siege"
	typepath = /datum/round_event/worldsiege/rousman
	weight = 10
	max_occurrences = 1
	min_players = 4
	todreq = null
	earliest_start = 35 MINUTES
	track = EVENT_TRACK_RAIDS

	raid_text = "The rousman horde approaches."

/datum/round_event/worldsiege/rousman
	horde_name = "rousman horde"
	siege_trait = /datum/world_trait/rousman_siege
	horde_job = /datum/job/rousman
	npc_types = list(
		/mob/living/carbon/human/species/rousman/ambush = 1,
	)
