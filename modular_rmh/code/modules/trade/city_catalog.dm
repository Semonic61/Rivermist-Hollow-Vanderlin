/// Category order is shared by the public CITY terminals and NERVMASTER.
/proc/rmh_city_category_labels()
	if(!SStreasury.city_virtual_enabled)
		return list("Materials", "Food", "Ore")
	return list("Materials", "Ore", "Refined", "Alchemy", "Food", "Fruit", "Vegetable", "Animal", "Seafood")

/// Expanded goods start empty and use a fixed market demand with separate auto-import pricing.
/datum/stock/stockpile/catalog
	virtual_only = TRUE
	importexport_amt = 10
	stable_price = TRUE
	auto_eligible = TRUE
	auto_import_premium_percent = 50

/datum/stock/stockpile/catalog/New()
	. = ..()
	var/obj/item/stocked_type = item_type
	desc = initial(stocked_type.desc)

/datum/stock/stockpile/catalog/material
	city_category = "Materials"
	city_limit = 60
	payout_price = 1
	withdraw_price = 3
	export_price = 2
	oversupply_amount = 30
	oversupply_payout = 1

/datum/stock/stockpile/catalog/material/clay
	name = "Clay"
	item_type = /obj/item/natural/clay

/datum/stock/stockpile/catalog/material/fibers
	name = "Fibers"
	item_type = /obj/item/natural/fibers

/datum/stock/stockpile/catalog/material/fur
	name = "Fur"
	item_type = /obj/item/natural/fur
	payout_price = 2
	withdraw_price = 5
	export_price = 3

/datum/stock/stockpile/catalog/ore
	city_category = "Ore"
	city_limit = 50
	payout_price = 3
	withdraw_price = 7
	export_price = 5
	oversupply_amount = 25
	oversupply_payout = 1

/datum/stock/stockpile/catalog/ore/cinnabar
	name = "Cinnabar"
	item_type = /obj/item/ore/cinnabar

/datum/stock/stockpile/catalog/refined
	city_category = "Refined"
	city_limit = 30
	payout_price = 4
	withdraw_price = 9
	export_price = 6
	importexport_amt = 5
	oversupply_amount = 15
	oversupply_payout = 1

/datum/stock/stockpile/catalog/refined/iron
	name = "Iron Ingot"
	item_type = /obj/item/ingot/iron
	payout_price = 6
	withdraw_price = 12
	export_price = 8

/datum/stock/stockpile/catalog/refined/copper
	name = "Copper Ingot"
	item_type = /obj/item/ingot/copper

/datum/stock/stockpile/catalog/refined/tin
	name = "Tin Ingot"
	item_type = /obj/item/ingot/tin

/datum/stock/stockpile/catalog/refined/bronze
	name = "Bronze Ingot"
	item_type = /obj/item/ingot/bronze
	payout_price = 6
	withdraw_price = 12
	export_price = 8

/datum/stock/stockpile/catalog/refined/steel
	name = "Steel Ingot"
	item_type = /obj/item/ingot/steel
	payout_price = 8
	withdraw_price = 16
	export_price = 12

/datum/stock/stockpile/catalog/refined/gold
	name = "Gold Ingot"
	item_type = /obj/item/ingot/gold
	payout_price = 10
	withdraw_price = 20
	export_price = 15

/datum/stock/stockpile/catalog/refined/silver
	name = "Silver Ingot"
	item_type = /obj/item/ingot/silver
	payout_price = 9
	withdraw_price = 18
	export_price = 12

/datum/stock/stockpile/catalog/alchemy
	city_category = "Alchemy"
	city_limit = 25
	payout_price = 3
	withdraw_price = 7
	export_price = 5
	importexport_amt = 5
	oversupply_amount = 12
	oversupply_payout = 1

/datum/stock/stockpile/catalog/alchemy/viscera
	name = "Viscera"
	item_type = /obj/item/alch/viscera

/datum/stock/stockpile/catalog/alchemy/sinew
	name = "Sinew"
	item_type = /obj/item/alch/sinew

/datum/stock/stockpile/catalog/alchemy/calendula
	name = "Calendula"
	item_type = /obj/item/alch/herb/calendula

/datum/stock/stockpile/catalog/alchemy/essence
	name = "Essence of Wilderness"
	item_type = /obj/item/natural/cured/essence
	payout_price = 10
	withdraw_price = 22
	export_price = 16

/datum/stock/stockpile/catalog/fruit
	city_category = "Fruit"
	city_limit = 40
	payout_price = 2
	withdraw_price = 5
	export_price = 3
	oversupply_amount = 20
	oversupply_payout = 1

/datum/stock/stockpile/catalog/fruit/apple
	name = "Apple"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/apple

/datum/stock/stockpile/catalog/fruit/pear
	name = "Pear"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/pear

/datum/stock/stockpile/catalog/fruit/blackberry
	name = "Blackberry"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/blackberry

/datum/stock/stockpile/catalog/fruit/raspberry
	name = "Raspberry"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/raspberry

/datum/stock/stockpile/catalog/fruit/strawberry
	name = "Strawberry"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/strawberry

/datum/stock/stockpile/catalog/fruit/lemon
	name = "Lemon"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/lemon

/datum/stock/stockpile/catalog/fruit/lime
	name = "Lime"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/lime

/datum/stock/stockpile/catalog/fruit/tangerine
	name = "Tangerine"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/tangerine

/datum/stock/stockpile/catalog/fruit/plum
	name = "Plum"
	item_type = /obj/item/reagent_containers/food/snacks/produce/fruit/plum

/datum/stock/stockpile/catalog/vegetable
	city_category = "Vegetable"
	city_limit = 40
	payout_price = 2
	withdraw_price = 5
	export_price = 3
	oversupply_amount = 20
	oversupply_payout = 1

/datum/stock/stockpile/catalog/vegetable/cabbage
	name = "Cabbage"
	item_type = /obj/item/reagent_containers/food/snacks/produce/vegetable/cabbage

/datum/stock/stockpile/catalog/vegetable/onion
	name = "Onion"
	item_type = /obj/item/reagent_containers/food/snacks/produce/vegetable/onion

/datum/stock/stockpile/catalog/vegetable/sugar
	name = "Sugar"
	item_type = /obj/item/reagent_containers/food/snacks/sugar

/datum/stock/stockpile/catalog/vegetable/coffee
	name = "Coffee Beans"
	item_type = /obj/item/reagent_containers/food/snacks/produce/coffeebeans

/datum/stock/stockpile/catalog/vegetable/tea
	name = "Dried Tea Leaves"
	item_type = /obj/item/reagent_containers/food/snacks/produce/tealeaves_dry

/datum/stock/stockpile/catalog/animal
	city_category = "Animal"
	city_limit = 30
	payout_price = 2
	withdraw_price = 5
	export_price = 3
	importexport_amt = 5
	oversupply_amount = 15
	oversupply_payout = 1

/datum/stock/stockpile/catalog/animal/fat
	name = "Fat"
	item_type = /obj/item/reagent_containers/food/snacks/fat

/datum/stock/stockpile/catalog/animal/tallow
	name = "Tallow"
	item_type = /obj/item/reagent_containers/food/snacks/tallow

/datum/stock/stockpile/catalog/animal/butter
	name = "Butter"
	item_type = /obj/item/reagent_containers/food/snacks/butter

/datum/stock/stockpile/catalog/seafood
	city_category = "Seafood"
	city_limit = 25
	payout_price = 2
	withdraw_price = 5
	export_price = 3
	importexport_amt = 5
	oversupply_amount = 12
	oversupply_payout = 1

/datum/stock/stockpile/catalog/seafood/mince
	name = "Minced Fish"
	item_type = /obj/item/reagent_containers/food/snacks/meat/mince/fish
