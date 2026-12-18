/obj/item/reagent_containers/glass/bottle/beer/emberwine
	name = "bottle of cheap red wine"
	desc = "A bottle with an unmarked, tannin-tinted cork-seal. Zybantu red or another such cheap wine, in all likelihood."
	list_reagents = list(/datum/reagent/consumable/ethanol/beer/emberwine = 24)
	disguised_reagent = /datum/reagent/consumable/ethanol/beer/emberwine
	true_name = "bottle of Emberwine"
	true_desc = "My alchemy knows this brew: Emberwine, red wine laced with a slow aphrodisiac. A cup warms the blood and stirs desire after a while. More than three sips at once overwhelms the drinker, and drinking the whole bottle can leave a lovefiend's craving that never leaves."

/datum/supply_pack/food/drinks/emberwine
	name = "emberwine"
	cost = 25
	contains = /obj/item/reagent_containers/glass/bottle/beer/emberwine

/datum/alch_cauldron_recipe/emberwine
	recipe_name = "Emberwine"
	smells_like = "sweetness"
	output_reagents = list(/datum/reagent/consumable/ethanol/beer/emberwine = 20)
	required_essences = list(
		/datum/thaumaturgical_essence/chaos = 2,
		/datum/thaumaturgical_essence/life = 2,
		/datum/thaumaturgical_essence/fire = 2,
	)
