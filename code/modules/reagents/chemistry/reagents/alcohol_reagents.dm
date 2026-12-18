////////////// I don't know who made this header before I refactored alcohols but I'm going to fucking strangle them because it was so ugly, holy Christ
// ALCOHOLS //
//////////////
#define ALCOHOL_THRESHOLD_MODIFIER 1 //Greater numbers mean that less alcohol has greater intoxication potential
#define ALCOHOL_EXPONENT 1.6 //The exponent applied to boozepwr to make higher volume alcohol at least a little bit damaging to the liver

/datum/reagent/consumable/ethanol
	name = "Ethanol"
	description = "A well-known alcohol with a variety of applications."
	color = "#404030" // rgb: 64, 64, 48
	nutriment_factor = 0
	taste_description = "alcohol"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	liquid_fire_power = 10
	hydration_factor = 10
	boiling_point = T0C + 78 // Ethanol boils at 78.4C
	var/boozepwr = 65 //Higher numbers equal higher hardness, higher hardness equals more intense alcohol poisoning
	var/datum/reagent/age_path
	var/age_time = 10 MINUTES
	var/age_timer

/datum/reagent/consumable/ethanol/on_bodypart_absorb(obj/item/bodypart/BP, mob/living/carbon/M, amount_to_transfer)
	BP.disinfect_limb(boozepwr)
	for(var/datum/injury/injury in BP.injuries)
		injury.adjust_germ_level(-boozepwr * 0.5)
	BP.adjust_germ_level(-boozepwr * 0.1)

/datum/reagent/consumable/ethanol/New()
	. = ..()
	if(age_path && holder)
		age_timer = addtimer(CALLBACK(src, PROC_REF(age_beer)), age_time, TIMER_OVERRIDE | TIMER_STOPPABLE | TIMER_UNIQUE)
	if(!price_per_unit)
		price_per_unit = 0.5 + (boozepwr * 0.02)

/datum/reagent/consumable/ethanol/on_merge(data, amount)
	. = ..()
	if(age_path && holder)
		var/timeleft = timeleft(age_timer)
		var/total_amount = volume + amount

		var/existing_progress = (volume / total_amount) * (age_time - timeleft)
		var/new_progress = (amount / total_amount) * age_time
		var/adjusted_progress = existing_progress + new_progress

		age_timer = addtimer(CALLBACK(src, PROC_REF(age_beer)), adjusted_progress, TIMER_OVERRIDE | TIMER_STOPPABLE | TIMER_UNIQUE)

/datum/reagent/consumable/ethanol/on_mob_metabolize(mob/living/L)
	. = ..()
	L.increase_chem_effect(CE_PAINKILLER, boozepwr/2, "[type]")

/datum/reagent/consumable/ethanol/on_mob_end_metabolize(mob/living/L)
	. = ..()
	L.decrease_chem_effect(CE_PAINKILLER, boozepwr/2, "[type]")

/datum/reagent/consumable/ethanol/proc/age_beer()
	var/old_volume = volume
	var/datum/reagents/old_holder = holder
	holder?.remove_reagent(src.type, volume)
	old_holder?.add_reagent(age_path, old_volume)
/*
Boozepwr Chart
Note that all higher effects of alcohol poisoning will inherit effects for smaller amounts (i.e. light poisoning inherts from slight poisoning)
In addition, severe effects won't always trigger unless the drink is poisonously strong
All effects don't start immediately, but rather get worse over time; the rate is affected by the imbiber's alcohol tolerance

0: Non-alcoholic
1-10: Barely classifiable as alcohol - occassional slurring
11-20: Slight alcohol content - slurring
21-30: Below average - imbiber begins to look slightly drunk
31-40: Just below average - no unique effects
41-50: Average - mild disorientation, imbiber begins to look drunk
51-60: Just above average - disorientation, vomiting, imbiber begins to look heavily drunk
61-70: Above average - small chance of blurry vision, imbiber begins to look smashed
71-80: High alcohol content - blurry vision, imbiber completely shitfaced
81-90: Extremely high alcohol content - heavy toxin damage, passing out
91-100: Dangerously toxic - swift death
*/

/datum/reagent/consumable/ethanol/on_mob_life(mob/living/carbon/C, efficiency)
	if(C.drunkenness < volume * boozepwr * ALCOHOL_THRESHOLD_MODIFIER * efficiency || boozepwr < 0)
		var/booze_power = boozepwr
		if(HAS_TRAIT(C, TRAIT_ALCOHOL_TOLERANCE)) //we're an accomplished drinker
			booze_power *= 0.7
		if(HAS_TRAIT(C, TRAIT_LIGHT_DRINKER))
			booze_power *= 1.7
		C.drunkenness = max((C.drunkenness + (sqrt(volume) * booze_power * ALCOHOL_RATE * efficiency)), 0) //Volume, power, and server alcohol rate effect how quickly one gets drunk
	return ..()

/datum/reagent/consumable/ethanol/reaction_obj(obj/O, reac_volume)
	. = ..()
	O.adjust_germ_level(-boozepwr * reac_volume)
	if(istype(O, /obj/item/paper))
		var/obj/item/paper/paperaffected = O
		paperaffected.clearpaper()
		to_chat(usr, "<span class='notice'>[paperaffected]'s ink washes away.</span>")
	if(istype(O, /obj/item/book))
		if(reac_volume >= 5)
			var/obj/item/book/affectedbook = O
			affectedbook.dat = null
			O.visible_message("<span class='notice'>[O]'s writing is washed away by [name]!</span>")
		else
			O.visible_message("<span class='warning'>[O]'s ink is smeared by [name], but doesn't wash away!</span>")
	return

/datum/reagent/consumable/ethanol/reaction_mob(mob/living/M, method=TOUCH, reac_volume)//Splashing people with ethanol isn't quite as good as fuel.
	if(!isliving(M))
		return

	if(method in list(TOUCH, VAPOR, PATCH))
		M.adjust_fire_stacks(reac_volume / 15)

	return ..()

/datum/reagent/consumable/ethanol/beer
	drink_type = DRINKTYPE_ALE
	name = "Rivermist Smallbeer"
	description = "A humble, lightly fermented grain brew prepared by the local brewers of Rivermist Hollow. Cheap, mild and familiar to nearly every household."
	color = "#a17c10" // rgb: 102, 67, 0
	nutriment_factor = 0.1
	boozepwr = 25
	taste_description = "ale"
	glass_name = "glass of Rivermist Smallbeer"
	glass_desc = ""
	price_per_unit = 0.05

/datum/reagent/consumable/ethanol/rum
	drink_type = DRINKTYPE_SPIRIT
	name = "Rum"
	description = ""
	color = "#5f3b23" // rgb: 102, 67, 0
	boozepwr = 25
	taste_description = "rum"

/datum/reagent/consumable/ethanol/cider
	drink_type = DRINKTYPE_CIDER
	name = "Apple Cider"
	boozepwr = 40
	taste_description = "cider"
	glass_name = "glass of cider"
	color = "#d8a175"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/cider/pear
	name = "Pear Cider"
	color = "#6aa945"

/datum/reagent/consumable/ethanol/cider/strawberry
	name = "Strawberry Cider"
	color = "#da4d4d"
	taste_description = "strawberry cider"

/datum/reagent/consumable/ethanol/aqua_vitae
	drink_type = DRINKTYPE_SPIRIT
	name = "Aqua Vitae"
	boozepwr = 150
	taste_description = "death"
	color = "#6e6e6e"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/brandy
	drink_type = DRINKTYPE_SPIRIT
	name = "Apple Brandy"
	boozepwr = 60
	taste_description = "brandy"
	glass_name = "glass of brandy"
	color = "#6aa945"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/brandy/pear
	name = "Pear Brandy"

/datum/reagent/consumable/ethanol/brandy/strawberry
	name = "Strawberry Brandy"
	color = "#bb1a1a"

/datum/reagent/consumable/ethanol/brandy/tangerine
	name = "Tangerine Brandy"
	color = "#bb751a"

/datum/reagent/consumable/ethanol/brandy/plum
	name = "Plum Brandy"
	color = "#5c0449"

/datum/reagent/consumable/ethanol/wine
	drink_type = DRINKTYPE_WINE
	description = "An ordinary red wine produced from the vineyards of Amn. A familiar companion to meals in both taverns and merchant households."
	name = "Amnian Table Wine"
	boozepwr = 30
	taste_description = "wine"
	glass_name = "glass of Amnian Table Wine"
	color = "#8a0b0b"

/datum/reagent/consumable/ethanol/ale
	drink_type = DRINKTYPE_ALE
	name = "Ale"
	description = "A dark alcoholic beverage made with malted barley and yeast."
	color = "#664300" // rgb: 102, 67, 0
	boozepwr = 65
	taste_description = "hearty barley ale"
	glass_icon_state = "aleglass"
	glass_name = "glass of ale"
	glass_desc = ""


// BEERS - Imported for now, later the styles will be 'mockable', if and when I get to brewing.

// Human Production - Underwhelming, but cheap.

/datum/reagent/consumable/ethanol/gin
	drink_type = DRINKTYPE_SPIRIT
	name = "Gin"
	boozepwr = 12
	taste_description = "fruity"
	color = "#809978"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/spottedhen
	drink_type = DRINKTYPE_ALE
	description = "A light Calishite lager with a clean, refreshing taste. A modest southern brew commonly found in merchants' taverns."
	name = "Golden Sands Basic"
	boozepwr = 15
	taste_description = "cheap pisswater"
	color = "#DBD77F"
	quality = DRINK_NICE
	price_per_unit = 0.055

/datum/reagent/consumable/ethanol/hagwoodbitter
	drink_type = DRINKTYPE_ALE
	description = "A dark, full-bodied stout from Arabel in Cormyr. Its roasted bitterness lingers long after the last sip."
	name = "Bitter Black"
	boozepwr = 25
	taste_description = "dull crispness"
	color = "#BBB525"
	quality = DRINK_NICE
	price_per_unit = 0.0525

/datum/reagent/consumable/ethanol/blackgoat
	drink_type = DRINKTYPE_ALE
	description = "A Calishite lager flavoured with oranges and currants, giving it a delicate sweetness and a pleasantly tart finish."
	name = "Golden Sands Orange"
	boozepwr = 25
	taste_description = "overwhelming sourness"
	color = "#401806"
	quality = DRINK_NICE
	price_per_unit = 0.1

/datum/reagent/consumable/ethanol/onion
	drink_type = DRINKTYPE_SPIRIT
	description = "A suspiciously cloudy brew with a pungent scent of onions. Its label depicts a rat guarding a barrel as though it were a dragon's hoard."
	name = "Ratkeeper's Brew"
	boozepwr = 10
	taste_description = "spicy sweet malty overtones"
	color = "#683e00"
	quality = DRINK_NICE
	price_per_unit = 0.025

// Elf Production - LEAF-LOVERS MOTHERFUCKER

/datum/reagent/consumable/ethanol/aurorian
	drink_type = DRINKTYPE_WINE
	description = "A delicate elven ale brewed with fragrant woodland herbs. Light upon the tongue, with a subtle floral bitterness."
	name = "Evereskan Herbal Ale"
	boozepwr = 5
	taste_description = "subtle herbaceous undertones"
	color = "#5D8A8A"
	quality = DRINK_NICE
	price_per_unit = 0.2

/datum/reagent/consumable/ethanol/fireleaf // cabbbage
	drink_type = DRINKTYPE_SPIRIT
	description = "An unusual elven spirit distilled from leafy vegetables. Beneath its fresh herbal aroma lies a surprisingly sharp warmth."
	name = "Evermeet Fireleaf"
	boozepwr = 2
	taste_description = "bland liquor"
	color = "#475e45"
	quality = DRINK_NICE
	price_per_unit = 0.2

// Dwarven Production - Best in the Realms

/datum/reagent/consumable/ethanol/butterhairs
	drink_type = DRINKTYPE_ALE
	description = "A rich golden ale crafted by the dwarven brewers of Citadel Adbar. Its thick foam and hearty malt flavour speak of generations of craftsmanship."
	name = "Adbar Golden Ale"
	boozepwr = 30
	taste_description = "buttery richness"
	color = "#5D8A8A"
	quality = DRINK_GOOD
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/stonebeards
	drink_type = DRINKTYPE_SPIRIT
	description = "A celebrated dwarven ale matured in deep mountain cellars. Only a handful of casks are released each year, making it a prized possession among collectors."
	name = "Mithral Hall Reserve"
	boozepwr = 40
	taste_description = "potent oatlike liquor"
	color = "#5D8A8A"
	quality = DRINK_GOOD
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/voddena // Not vodka. Trust me.
	drink_type = DRINKTYPE_SPIRIT
	description = "A fiercely potent dwarven spirit infused with warming spices. Its makers claim that a single sip is enough to rekindle a dying forge."
	name = "Adbar Forgefire"
	boozepwr = 55  // holy shit
	taste_description = "burning starchy wet dirt"
	color = "#a1a1a1"
	quality = DRINK_NICE
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/limoncello
	drink_type = DRINKTYPE_SPIRIT
	name = "Limoncello"
	boozepwr = 45  // holy shit
	taste_description = "burning and lemony"
	color = "#d2da63"
	quality = DRINK_GOOD

// WINE - Fancy.. And yes: all drinks are beer, technically. Cope. Seethe. I didnt code it like this.

// Human Production - Grape Based

/datum/reagent/consumable/ethanol/sourwine // Peasant grade shit.
	drink_type = DRINKTYPE_WINE
	description = "A harsh, unusually sour wine sold by the less reputable merchants of Westgate. Commonly diluted with mineral water before serving."
	name = "Westgate Sour"
	boozepwr = 20
	taste_description = "sour wine"
	color = "#552b4b"
	price_per_unit = 0.2

/datum/reagent/consumable/ethanol/whitewine
	drink_type = DRINKTYPE_WINE
	description = "A sweet wine from the vineyards of Amn, best enjoyed slowly after a generous meal."
	name = "Amnian Dessert Wine"
	boozepwr = 30
	taste_description = "sweet white wine"
	color = "#F3ED91"
	quality = DRINK_NICE
	price_per_unit = 0.2

/datum/reagent/consumable/ethanol/redwine
	drink_type = DRINKTYPE_WINE
	description = "A red wine from the halfling vineyards of Tethyr's Purple Hills, carrying the pleasant character of the southern countryside."
	name = "Farlindell Red"
	boozepwr = 30
	taste_description = "tannin-stricken wine"
	color = "#571111"
	quality = DRINK_NICE
	price_per_unit = 0.2

/datum/reagent/consumable/ethanol/jackberrywine
	drink_type = DRINKTYPE_WINE
	name = "Jacksberry Wine"
	boozepwr = 15
	taste_description = "sickly sweet young wine"
	color = "#3b2342"
	quality = DRINK_NICE
	age_path = /datum/reagent/consumable/ethanol/jackberrywine/aged
	age_time = 10 MINUTES
	price_per_unit = 0.2

/datum/reagent/consumable/ethanol/jackberrywine/aged
	name = "Aged Jacksberry Wine"
	boozepwr = 30
	taste_description = "sickly sweet aged wine"
	color = "#402249"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/jackberrywine/delectable

/datum/reagent/consumable/ethanol/jackberrywine/delectable
	name = "Delectable Jacksberry Wine"
	boozepwr = 30
	taste_description = "sickly sweet delectably aged wine"
	color = "#652679"
	quality = DRINK_VERYGOOD
	age_path = null

/datum/reagent/consumable/ethanol/plum_wine
	drink_type = DRINKTYPE_WINE
	name = "Umeshu"
	boozepwr = 15
	taste_description = "sickly sweet young wine"
	color = "#c997d8"
	quality = DRINK_NICE
	age_path = /datum/reagent/consumable/ethanol/plum_wine/aged
	age_time = 10 MINUTES

/datum/reagent/consumable/ethanol/plum_wine/aged
	name = "Aged Umeshu"
	boozepwr = 30
	taste_description = "sickly sweet aged wine"
	color = "#c27cd8"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/plum_wine/delectable

/datum/reagent/consumable/ethanol/plum_wine/delectable
	name = "Delectable Umeshu"
	boozepwr = 30
	taste_description = "sickly sweet delectably aged wine"
	color = "#a854c2"
	quality = DRINK_VERYGOOD
	age_path = null

/datum/reagent/consumable/ethanol/tangerine
	drink_type = DRINKTYPE_WINE
	name = "Tangerine Wine"
	boozepwr = 15
	taste_description = "bittersweet young wine"
	color = "#e7aa59"
	quality = DRINK_NICE
	age_path = /datum/reagent/consumable/ethanol/tangerine/aged

/datum/reagent/consumable/ethanol/tangerine/aged
	name = "Aged Tangerine Wine"
	boozepwr = 30
	taste_description = "bittersweet aged wine"
	color = "#d68d2d"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/tangerine/delectable

/datum/reagent/consumable/ethanol/tangerine/delectable
	name = "Delectable Tangerine Wine"
	boozepwr = 30
	taste_description = "bittersweet delectably aged wine"
	color = "#eb9321"
	quality = DRINK_VERYGOOD
	age_path = null

/datum/reagent/consumable/ethanol/raspberry
	drink_type = DRINKTYPE_WINE
	name = "Raspberry Wine"
	boozepwr = 15
	taste_description = "bittersweet young wine"
	color = "#ee5ea6"
	quality = DRINK_NICE
	age_path = /datum/reagent/consumable/ethanol/raspberry/aged

/datum/reagent/consumable/ethanol/raspberry/aged
	name = "Aged Raspberry Wine"
	boozepwr = 30
	taste_description = "bittersweet aged wine"
	color = "#d83788"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/raspberry/delectable

/datum/reagent/consumable/ethanol/raspberry/delectable
	name = "Delectable Raspberry Wine"
	boozepwr = 30
	taste_description = "bittersweet delectably aged wine"
	color = "#db0d74"
	quality = DRINK_VERYGOOD
	age_path = null

/datum/reagent/consumable/ethanol/blackberry
	drink_type = DRINKTYPE_WINE
	name = "Blackberry Wine"
	boozepwr = 15
	taste_description = "bitter tart young wine"
	color = "#861491"
	quality = DRINK_NICE
	age_path = /datum/reagent/consumable/ethanol/blackberry/aged

/datum/reagent/consumable/ethanol/blackberry/aged
	name = "Aged Blackberry Wine"
	boozepwr = 30
	taste_description = "bitter tart aged wine"
	color = "#58065f"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/blackberry/delectable

/datum/reagent/consumable/ethanol/blackberry/delectable
	name = "Delectable Blackberry Wine"
	boozepwr = 30
	taste_description = "bitter tart delectably aged wine"
	color = "#330038"
	quality = DRINK_VERYGOOD
	age_path = null

/datum/reagent/consumable/ethanol/tiefling
	drink_type = DRINKTYPE_WINE
	description = "A peculiar blood-red vintage with a faint inner glow. Its rich flavour is followed by an intense, almost infernal warmth. A controversial delicacy among wealthy collectors."
	name = "Young Infernal Bloodwine"
	boozepwr = 15
	taste_description = "bitter young wine"
	color = "#b32525"
	quality = DRINK_NICE
	glows = TRUE
	age_path = /datum/reagent/consumable/ethanol/tiefling/aged

/datum/reagent/consumable/ethanol/tiefling/aged
	description = "A peculiar blood-red vintage with a faint inner glow. Its rich flavour is followed by an intense, almost infernal warmth. A controversial delicacy among wealthy collectors."
	name = "Infernal Bloodwine"
	boozepwr = 30
	taste_description = "bitter aged wine"
	color = "#e21313"
	quality = DRINK_GOOD
	age_path = /datum/reagent/consumable/ethanol/tiefling/delectable

/datum/reagent/consumable/ethanol/tiefling/delectable
	description = "A peculiar blood-red vintage with a faint inner glow. Its rich flavour is followed by an intense, almost infernal warmth. A controversial delicacy among wealthy collectors."
	name = "Delectable Infernal Bloodwine"
	boozepwr = 30
	taste_description = "bitter delectably aged wine"
	color = "#ff0000"
	quality = DRINK_VERYGOOD
	age_path = null

// Elf Production - Berries & Herbal

/datum/reagent/consumable/ethanol/elfred
	drink_type = DRINKTYPE_WINE
	description = "A magnificent ruby-coloured elven vintage, said to capture the essence of sunlight and summer fruits. A delicacy worthy of the finest noble tables."
	name = "Elverquisst"
	boozepwr = 15
	taste_description = "delectable fruity notes"
	color = "#6C0000"
	quality = DRINK_GOOD
	price_per_unit = 1.75

/datum/reagent/consumable/ethanol/elfblue
	drink_type = DRINKTYPE_WINE
	description = "An exquisite wine with a distinctive azure tint, imported from the renowned city of Silverymoon. A bottle of this vintage would grace any noble banquet."
	name = "Silverymoon Blue"
	boozepwr = 50
	taste_description = "saintly sweetness"
	color = "#2C9DAF"
	quality = DRINK_FANTASTIC
	price_per_unit = 3

/datum/reagent/consumable/ethanol/jagdtrunk // JÄGERMEISTER!!!!
	drink_type = DRINKTYPE_SPIRIT
	description = "A dark herbal spirit traditionally carried by Rashemi hunters. Its fierce warmth and bitter roots make it a popular remedy in the tales of northern woodsmen."
	name = "Rashemi Hunter's Bitter"
	boozepwr = 55  // gotta be stronk
	taste_description = "spicy herbal remedy"
	color = "#331f18"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/apfelweinheim
	drink_type = DRINKTYPE_CIDER
	description = "A fragrant fruit cider from the lands surrounding the Vilhon Reach, blending the sweetness of pears with the crispness of apples and other orchard fruits."
	name = "Vilhon Cider"
	boozepwr = 45
	taste_description = "tart crispness and mellow sweetness"
	color = "#e0cb55"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/rtoper
	drink_type = DRINKTYPE_ALE
	description = "An exceptionally tart cider produced near the Trollbark Forest. Local brewers claim that ageing their barrels in damp woodland cellars gives the drink its peculiar character."
	name = "Trollbark Cider"
	boozepwr = 40
	taste_description = "overwhelming tartness"
	color = "#e0a400"
	quality = DRINK_NICE

/datum/reagent/consumable/ethanol/nred
	drink_type = DRINKTYPE_WINE
	description = "A reddish brew from the Vilhon region with a sharp, lingering finish. Its containers are marked with the likeness of a one-eyed giant."
	name = "Old One Eye"
	boozepwr = 30
	taste_description = "heavy caramel note and slight bitterness"
	color = "#543633"
	quality = DRINK_GOOD

/datum/reagent/consumable/ethanol/gronnmead
	drink_type = DRINKTYPE_MEAD
	description = "A deep crimson honey-wine enriched with wild berries gathered in the northern highlands of Rashemen."
	name = "Rashemi Red Mead"
	boozepwr = 35
	taste_description = "notes of honey and red berries" //I love red mead ok...
	color = "#772C48"
	quality = DRINK_GOOD

// Tuigan drinks

/datum/reagent/consumable/ethanol/avarmead
	drink_type = DRINKTYPE_MEAD
	description = "A strong golden honey-wine carried by merchants across the Endless Waste. Sweet upon the tongue, yet deceptively potent."
	name = "Tuigan Golden Mead"
	boozepwr = 30
	taste_description = "spicy honey"
	color = "#e0a400"
	quality = DRINK_GOOD

/datum/reagent/consumable/ethanol/avarrice
	drink_type = DRINKTYPE_WINE
	description = "A cloudy rice wine traded along the eastern caravan routes. Its rustic flavour reflects the meeting of settled eastern cultures and the nomadic steppes."
	name = "Shou Frontier Rice Wine"
	boozepwr = 30
	taste_description = "tangy sweetness"
	color = "#ddcbc9"
	quality = DRINK_GOOD

/datum/reagent/consumable/ethanol/saigamilk //No way, kumys from avar!!!
	drink_type = DRINKTYPE_SPIRIT
	description = "A sour, lightly salted drink made from fermented saiga milk. A regional variation of the kumiss favoured by nomadic Tuigan tribes."
	name = "Tuigan Saiga Kumiss"
	boozepwr = 15
	taste_description = "bubbly, sour salt"
	color = "#dddddd"

// Kozakuran drinks

/datum/reagent/consumable/ethanol/kgunlager
	drink_type = DRINKTYPE_ALE
	description = "A pale eastern lager brewed in the islands of Kozakura and refined with green tea, leaving a gentle herbal finish."
	name = "Kozakuran Jade Lager"
	boozepwr = 10 //A PALE imitation actual beer...
	taste_description = "mellow bitterness and a hint of green tea"
	color = "#d7dbbc"

/datum/reagent/consumable/ethanol/kgunsake
	drink_type = DRINKTYPE_WINE
	description = "A refined rice wine with a faint bluish hue. Served on ceremonial occasions and at the tables of Kozakuran nobility."
	name = "Kozakuran Moon Sake"
	boozepwr = 50
	taste_description = "dry sweetness"
	color = "#ccd7e0"
	quality = DRINK_GOOD

/datum/reagent/consumable/ethanol/kgunplum
	drink_type = DRINKTYPE_SPIRIT
	description = "A reddish-golden liqueur made from ripe eastern plums. Its pleasant sweetness makes it popular among commoners and merchants alike."
	name = "Kozakuran Plum Liqueur"
	boozepwr = 30
	taste_description = "a mix of sweet and sour"
	color = "#ddb99b"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/mead
	drink_type = DRINKTYPE_MEAD
	name = "Mead"
	description = "A warriors drink, though a cheap one."
	color = "#664300" // rgb: 102, 67, 0
	nutriment_factor = 1 * REAGENTS_METABOLISM
	boozepwr = 30
	quality = DRINK_NICE
	taste_description = "sweet, sweet alcohol"
	glass_icon_state = "meadglass"
	glass_name = "Mead"
	glass_desc = ""

/datum/reagent/consumable/ethanol/mead/spider
	color = "#660061"
	glows = TRUE


/datum/status_effect/buff/murkwine
	id = "Murk-Knowledge"
	alert_type = /atom/movable/screen/alert/status_effect/buff/drunkmurk
	effectedstats = list(STAT_INTELLIGENCE = 5)
	duration = 2 MINUTES

/datum/status_effect/buff/nocshine
	id = "Noc-Shine Strength"
	alert_type = /atom/movable/screen/alert/status_effect/buff/drunknoc
	effectedstats = list(STAT_STRENGTH = 1, STAT_ENDURANCE = 1)
	duration = 2 MINUTES

/atom/movable/screen/alert/status_effect/buff/drunkmurk
	name = "Marshwine Insight"
	desc = ""
	icon_state = "drunk"

/atom/movable/screen/alert/status_effect/buff/drunknoc
	name = "Nightsinger's Vigor"
	desc = ""
	icon_state = "drunk"

/datum/reagent/consumable/ethanol/murkwine // not Toilet wine
	drink_type = DRINKTYPE_WINE
	description = "A murky brew made from marshwater and swamp herbs gathered in the Mere of Dead Men. Its pungent aroma offers little reassurance regarding its quality."
	name = "Mere of Dead Men Marshwine"
	boozepwr = 50  // bubba's best
	taste_description = "hints of questionable choices--a bouquet of murkwater and pure ethanol"
	color = "#4b1e00"

/datum/reagent/consumable/ethanol/murkwine/on_mob_life(mob/living/carbon/M, efficiency)
	M.apply_status_effect(/datum/status_effect/buff/murkwine)
	M.adjust_stamina(0.1 * efficiency)
	..()
	. = 1

/datum/reagent/consumable/ethanol/murkwine/on_mob_end_metabolize(mob/living/M)
	M.remove_status_effect(/datum/status_effect/buff/murkwine)

/datum/reagent/consumable/ethanol/nocshine // wait, no, NOCSHINE
	drink_type = DRINKTYPE_SPIRIT
	description = "An unsettlingly potent spirit bearing a dark crescent upon its seal. It is said to invigorate the body, though its poisonous nature is no secret to those familiar with it."
	name = "Nightsinger's Draught"
	boozepwr = 70  // YEEEEEHAAAWWWWWW
	taste_description = "what might be my throat melting and nose hair burning"
	color = "#d8fbfd63"
	quality = DRINK_NICE


/datum/reagent/consumable/ethanol/nocshine/on_mob_life(mob/living/carbon/M, efficiency)
	M.apply_status_effect(/datum/status_effect/buff/nocshine)
	if(HAS_TRAIT(M, TRAIT_CRACKHEAD))
		M.adjustToxLoss(0.1 * efficiency, 0)
	else
		M.adjustToxLoss(0.75 * efficiency, 0)
	..()
	. = 1

/datum/reagent/consumable/ethanol/nocshine/on_mob_end_metabolize(mob/living/M)
	M.remove_status_effect(/datum/status_effect/buff/nocshine)

/datum/reagent/consumable/ethanol/luxwine // oh no.
	drink_type = DRINKTYPE_WINE
	name = "Luxintenebre" // lux left w/ sugar in a darkened place for quite some time... U could say... Light in Darkness.....
	description = "A fermented form of vitae, highly alcoholic, and with a particularly grim taste. Often sought out by the daring, foolhardy, and heretical..."
	boozepwr = 80 // THE END OF THE FUCKING WORLD.
	taste_description = "a green numbness, then a burning vigor in the heart" // heartburn (healing)
	color = "#86cca3"
	quality = DRINK_VERYGOOD // good stuff!

/datum/reagent/consumable/ethanol/luxwine/on_mob_life(mob/living/carbon/M, efficiency) // stolen healthpot code. i am shameless.
	M.apply_status_effect(/datum/status_effect/buff/lux_drank)
	if(volume > 0.99) // i have no clue if this works.
		M.adjustBruteLoss(-1*REM * efficiency, 0)
		M.adjustFireLoss(-1*REM * efficiency, 0)
	..()

/datum/reagent/consumable/ethanol/luxwine/on_mob_end_metabolize(mob/living/M)
	M.remove_status_effect(/datum/status_effect/buff/lux_drank)

/datum/reagent/consumable/ethanol/luxwine/aged
	name = "Aged Luxintenebre"
	boozepwr = 80
	taste_description = "a caressing dullness, then a fiery sensation in the heart"
	color = "#52c984"
	quality = DRINK_VERYGOOD
	age_path = /datum/reagent/consumable/ethanol/luxwine/delectable

/datum/reagent/consumable/ethanol/luxwine/aged/on_mob_life(mob/living/carbon/M, efficiency)
	if(volume > 0.99)
		M.adjustOrganLoss(ORGAN_SLOT_HEART, 0.05*REM * efficiency)
		M.adjustBruteLoss(-2*REM * efficiency, 0)
		M.adjustFireLoss(-2*REM * efficiency, 0)
	..()

/datum/reagent/consumable/ethanol/luxwine/delectable
	name = "Delectable Luxintenebre"
	boozepwr = 100
	taste_description = "a comforting warmth, then a searing wound in the heart"
	color = "#11db65"
	quality = DRINK_FANTASTIC
	age_path = null

/datum/reagent/consumable/ethanol/luxwine/delectable/on_mob_life(mob/living/carbon/M, efficiency)
	var/list/wCount = M.get_wounds()
	if(wCount.len > 0)
		M.heal_wounds(3) //at a motabalism of .5 U a tick this translates to 120WHP healing with 20 U Most wounds are unsewn 15-100. This is powerful on single wounds but rapidly weakens at multi wounds.
	if(volume > 0.99)
		M.adjustOrganLoss(ORGAN_SLOT_HEART, 0.25*REM * efficiency)
		M.adjustBruteLoss(-5*REM * efficiency, 0)
		M.adjustFireLoss(-5*REM * efficiency, 0)
	..()

/datum/reagent/consumable/ethanol/whipwine // dont ask
	drink_type = DRINKTYPE_WINE
	name = "Serpent's Blessing"
	description = "A brown herbal liquor bearing the likeness of a serpent entwined around a leaf. Its makers insist upon its restorative virtues, though few care to question the recipe."
	boozepwr = 10 // it's a whip. it's an actual whip.
	taste_description = "leather, bitter herbs, and regret" // what did you expect
	color = "#3a1d18"

/datum/reagent/consumable/ethanol/komuchisake // if you put this outside the lich dungeon i'll kill you
	drink_type = DRINKTYPE_WINE
	name = "Kozakuran Deathsake"
	description = "An aged eastern spirit sealed beneath an ornate golden skull. Strange medicinal herbs remain suspended within the liquid, hinting at an ancient and unusual recipe."
	boozepwr = 60 // ancient lichebrau...
	taste_description = "bitterness, pain, iron, and ancient mistakes" // what did you expect [2]
	color = "#553837"
	price_per_unit = 0.45

/datum/reagent/consumable/ethanol/huangjiu
	drink_type = DRINKTYPE_WINE
	description = "A golden rice wine from Shou Lung, valued for its rich sweetness and frequently used in traditional eastern cuisine."
	name = "Shou Huangjiu"
	boozepwr = 30
	taste_description = "a mix of sweet and sour"
	color = "#d8b84c"
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/baijiu
	drink_type = DRINKTYPE_SPIRIT
	description = "A powerful clear spirit distilled from fermented grain. A familiar companion to merchants, travellers and wandering swordsmen of Shou Lung."
	name = "Shou Baijiu"
	boozepwr = 60
	taste_description = "fiery and pungent alcohol with a hint of sweetness"
	color = "#f8fdfc"
	quality = DRINK_GOOD
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/yaojiu
	drink_type = DRINKTYPE_SPIRIT
	description = "A sweet rice wine infused with ginseng and aromatic medicinal herbs according to the traditions of eastern herbalists."
	name = "Shou Yaojiu"
	boozepwr = 50
	taste_description = "bittersweet alcohol with deep herbal notes"
	color = "#8C4B1F"
	quality = DRINK_VERYGOOD
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/shejiu
	drink_type = DRINKTYPE_SPIRIT
	description = "A potent rice wine containing a preserved serpent. Traditional Shou healers attribute restorative properties to this unusual preparation."
	name = "Shou Serpent Wine"
	boozepwr = 50
	taste_description = "musky and strong alcohol with a hint of gaminess"
	color = "#C49A6C"
	quality = DRINK_VERYGOOD
	price_per_unit = 0.3

/datum/reagent/consumable/ethanol/kgunshochu
	drink_type = DRINKTYPE_SPIRIT
	description = "A clear distilled rice spirit from Kozakura, distinguished by its dry taste and lingering warmth."
	name = "Kozakuran Shochu"
	boozepwr = 60
	taste_description = "dry, clean finish"
	color = "#F8FDFC"
	quality = DRINK_VERYGOOD
	price_per_unit = 0.3

#undef ALCOHOL_THRESHOLD_MODIFIER
#undef ALCOHOL_EXPONENT
