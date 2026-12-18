/datum/round_event_control/skellysiege
	name = "Skeleton Omen"
	track = EVENT_TRACK_OMENS
	typepath = /datum/round_event/worldsiege
	weight = 10
	max_occurrences = 2
	min_players = 0
	req_omen = TRUE
	earliest_start = 60 MINUTES
	todreq = list("dusk", "night", "dawn", "day")

	tags = list(
		TAG_RAID,
		TAG_BATTLE,
	)

	var/last_siege = 0
