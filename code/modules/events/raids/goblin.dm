/datum/round_event_control/worldsiege/goblin
	name = "Goblin Siege"
	typepath = /datum/round_event/worldsiege/goblin
	weight = 10
	max_occurrences = 1
	min_players = 4
	todreq = null
	earliest_start = 35 MINUTES
	track = EVENT_TRACK_RAIDS

	raid_text = "The goblin horde approaches."

/datum/round_event/worldsiege/goblin
	horde_name = "goblin horde"
	siege_trait = /datum/world_trait/goblin_siege
	horde_job = /datum/job/goblin
	npc_types = list(
		/mob/living/carbon/human/species/goblin/npc/ambush = 3,
		/mob/living/carbon/human/species/goblin/npc/ambush/cave = 1,
	)
