// Bandit lair crew: highwaymen and thieves who share one faction list inside the lair pocket.

/// Highwaymen, thieves and sea raiders, so the crew are packmates with each other and with their captors' captives.
#define BANDIT_LAIR_CREW_FACTIONS list(FACTION_VIKINGS, "thieves", "viking")

/mob/living/carbon/human/species/human/northern/highwayman/lair
	faction = BANDIT_LAIR_CREW_FACTIONS
	wander = FALSE

/mob/living/carbon/human/species/human/northern/thief/lair
	faction = BANDIT_LAIR_CREW_FACTIONS
	wander = FALSE

#undef BANDIT_LAIR_CREW_FACTIONS
