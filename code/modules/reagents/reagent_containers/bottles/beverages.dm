//////////////////////////
/// ALCOHOLIC BOTTLES ///
//////////////////////////

// BEER - Cheap, Plentiful, Saviours of Family Life
/obj/item/reagent_containers/glass/bottle/beer
	name = "bottle of Rivermist Smallbeer"
	desc = "A humble glass bottle with a wheat-ear mark and a hardened clay stopper. A humble, lightly fermented grain brew prepared by the local brewers of Rivermist Hollow. Cheap, mild and familiar to nearly every household."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "beer_2"
	custom_icon = TRUE
	fill_icon_thresholds = null
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 75)
	fancy = TRUE

/obj/item/reagent_containers/glass/bottle/beer/spottedhen
	name = "bottle of Golden Sands Basic"
	desc = "A bottle with a golden sun stamped upon its seal. A light Calishite lager with a clean, refreshing taste. A modest southern brew commonly found in merchants' taverns."
	icon_state = "beer_2"
	list_reagents = list(/datum/reagent/consumable/ethanol/spottedhen = 75)

/obj/item/reagent_containers/glass/bottle/beer/blackgoat
	name = "bottle of Golden Sands Orange"
	desc = "A bottle with an orange stamped upon its seal. A Calishite lager flavoured with oranges and currants, giving it a delicate sweetness and a pleasantly tart finish."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/blackgoat = 75)

/obj/item/reagent_containers/glass/bottle/beer/ratkept
	name = "bottle of Ratkeeper's Brew"
	desc = "A cloudy glass bottle etched with the likeness of a rat guarding a barrel. A suspiciously cloudy brew with a pungent scent of onions. An etching depicts a rat guarding a barrel as though it were a dragon's hoard."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/onion = 75)

/obj/item/reagent_containers/glass/bottle/beer/hagwoodbitter
	name = "bottle of Bitter Black"
	desc = "A dark bottle bearing the black dragon seal of an Arabel brewery. A dark, full-bodied stout from Arabel in Cormyr. Its roasted bitterness lingers long after the last sip."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/hagwoodbitter = 75)

/obj/item/reagent_containers/glass/bottle/beer/aurorian
	name = "bottle of Evereskan Herbal Ale"
	desc = "A slender bottle with a silver leaf upon its seal. A delicate elven ale brewed with fragrant woodland herbs. Light upon the tongue, with a subtle floral bitterness."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/aurorian = 75)

/obj/item/reagent_containers/glass/bottle/beer/fireleaf
	name = "bottle of Evermeet Fireleaf"
	desc = "A green bottle bearing a flaming leaf upon its seal. An unusual elven spirit distilled from leafy vegetables. Beneath its fresh herbal aroma lies a surprisingly sharp warmth."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/fireleaf= 75)

/obj/item/reagent_containers/glass/bottle/beer/butterhairs
	name = "bottle of Adbar Golden Ale"
	desc = "A stout bottle bearing the hammer and anvil mark of Citadel Adbar. A rich golden ale crafted by the dwarven brewers of Citadel Adbar. Its thick foam and hearty malt flavour speak of generations of craftsmanship."
	icon_state = "ale"
	list_reagents = list(/datum/reagent/consumable/ethanol/butterhairs = 75)

/obj/item/reagent_containers/glass/bottle/beer/stonebeardreserve
	name = "bottle of Mithral Hall Reserve"
	desc = "A stout bottle with a silver crown over a mountain stamped upon its seal. A celebrated dwarven ale matured in deep mountain cellars. Only a handful of casks are released each year, making it a prized possession among collectors."
	icon_state = "ale"
	list_reagents = list(/datum/reagent/consumable/ethanol/stonebeards = 75)

/obj/item/reagent_containers/glass/bottle/beer/voddena
	name = "bottle of Adbar Forgefire"
	desc = "A heavy bottle bearing the burning forge mark of an Adbar distillery. A fiercely potent dwarven spirit infused with warming spices. Its makers claim that a single sip is enough to rekindle a dying forge."
	icon_state = "beer_2"
	list_reagents = list(/datum/reagent/consumable/ethanol/voddena = 45)

// WINES - Expensive, Nobleblooded
/obj/item/reagent_containers/glass/bottle/wine
	name = "bottle of Amnian Table Wine"
	desc = "A glass bottle marked with a bunch of grapes and sealed with red clay. An ordinary red wine produced from the vineyards of Amn. A familiar companion to meals in both taverns and merchant households."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "red_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	list_reagents = list(/datum/reagent/consumable/ethanol/wine = 75)
	fancy = TRUE

/obj/item/reagent_containers/glass/bottle/wine/sourwine
	name = "bottle of Westgate Sour"
	desc = "A bottle bearing a black ink seal from a Westgate wine merchant. A harsh, unusually sour wine sold by the less reputable merchants of Westgate. Commonly diluted with mineral water before serving."
	icon_state = "red_wine"
	list_reagents = list(/datum/reagent/consumable/ethanol/sourwine = 75)

/obj/item/reagent_containers/glass/bottle/redwine
	name = "bottle of Farlindell Red"
	desc = "A bottle bearing a vine mark from the vineyards of Tethyr. A red wine from the halfling vineyards of Tethyr's Purple Hills, carrying the pleasant character of the southern countryside."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "otavan_red"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/redwine = 75)

/obj/item/reagent_containers/glass/bottle/whitewine
	name = "bottle of Amnian Dessert Wine"
	desc = "A green glass bottle bearing the seal of an Amnian wine merchant. A sweet wine from the vineyards of Amn, best enjoyed slowly after a generous meal."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "white_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/whitewine = 75)

/obj/item/reagent_containers/glass/bottle/elfred
	name = "bottle of Elverquisst"
	desc = "An elegant bottle with a silver seal bearing the likeness of the sun. A magnificent ruby-coloured elven vintage, said to capture the essence of sunlight and summer fruits. A delicacy worthy of the finest noble tables."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "elven_red"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/elfred = 75)

/obj/item/reagent_containers/glass/bottle/elfblue
	name = "bottle of Silverymoon Blue"
	desc = "An elegant blue bottle bearing a silver crescent upon its seal. An exquisite wine with a distinctive azure tint, imported from the renowned city of Silverymoon. A bottle of this vintage would grace any noble banquet."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "valmora_blue"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/elfblue = 75)

/obj/item/reagent_containers/glass/bottle/tiefling_wine
	name = "bottle of Infernal Bloodwine"
	desc = "A dark glass bottle bearing a pair of crimson horns upon its seal. A peculiar blood-red vintage with a faint inner glow. Its rich flavour is followed by an intense, almost infernal warmth. A controversial delicacy among wealthy collectors."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "red_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/tiefling/aged = 45)

/obj/item/reagent_containers/glass/bottle/jagdtrunk
	name = "bottle of Rashemi Hunter's Bitter"
	desc = "A dark bottle bearing the mark of a Rashemi hunter. A dark herbal spirit traditionally carried by Rashemi hunters. Its fierce warmth and bitter roots make it a popular remedy in the tales of northern woodsmen."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "red_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/jagdtrunk = 48)

/obj/item/reagent_containers/glass/bottle/apfelweinheim
	name = "bottle of Vilhon Cider"
	desc = "A stout bottle bearing an apple and pear upon its seal. A fragrant fruit cider from the lands surrounding the Vilhon Reach, blending the sweetness of pears with the crispness of apples and other orchard fruits."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "ale"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/apfelweinheim = 48)

/obj/item/reagent_containers/glass/bottle/rtoper
	name = "bottle of Trollbark Cider"
	desc = "A stout bottle bearing the mark of a woodland cider press. An exceptionally tart cider produced near the Trollbark Forest. Local brewers claim that ageing their barrels in damp woodland cellars gives the drink its peculiar character."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "ale"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/rtoper = 48)

/obj/item/reagent_containers/glass/bottle/nred
	name = "bottle of Old One Eye"
	desc = "A stout bottle marked with the likeness of a one-eyed giant. A reddish brew from the Vilhon region with a sharp, lingering finish. Its containers are marked with the likeness of a one-eyed giant."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "ale"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/nred = 48)

/obj/item/reagent_containers/glass/bottle/gronnmead
	name = "bottle of Rashemi Red Mead"
	desc = "A bottle with a bear stamped upon its seal. A deep crimson honey-wine enriched with wild berries gathered in the northern highlands of Rashemen."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "red_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/gronnmead = 48)

/obj/item/reagent_containers/glass/bottle/avarmead
	name = "bottle of Tuigan Golden Mead"
	desc = "A round bottle bearing a simple honeycomb mark. A strong golden honey-wine carried by merchants across the Endless Waste. Sweet upon the tongue, yet deceptively potent."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "plum_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/avarmead = 48)

/obj/item/reagent_containers/glass/bottle/avarrice
	name = "bottle of Shou Frontier Rice Wine"
	desc = "A bottle bearing a simple caravan mark upon its seal. A cloudy rice wine traded along the eastern caravan routes. Its rustic flavour reflects the meeting of settled eastern cultures and the nomadic steppes."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "white_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/avarrice = 48)

/obj/item/reagent_containers/glass/bottle/saigamilk
	name = "bottle of Tuigan Saiga Kumiss"
	desc = "A round bottle bearing the mark of a running saiga. A sour, lightly salted drink made from fermented saiga milk. A regional variation of the kumiss favoured by nomadic Tuigan tribes."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "plum_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/saigamilk = 48)

/obj/item/reagent_containers/glass/bottle/kgunlager
	name = "bottle of Kozakuran Jade Lager"
	desc = "A green bottle bearing a golden crane upon its seal. A pale eastern lager brewed in the islands of Kozakura and refined with green tea, leaving a gentle herbal finish."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "beer"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/kgunlager = 48)

/obj/item/reagent_containers/glass/bottle/kgunsake
	name = "bottle of Kozakuran Moon Sake"
	desc = "A bottle bearing a golden crane beneath a crescent moon upon its seal. A refined rice wine with a faint bluish hue. Served on ceremonial occasions and at the tables of Kozakuran nobility."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "white_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/kgunsake = 48)

/obj/item/reagent_containers/glass/bottle/kgunplum
	name = "bottle of Kozakuran Plum Liqueur"
	desc = "A round bottle bearing a golden crane and a plum upon its seal. A reddish-golden liqueur made from ripe eastern plums. Its pleasant sweetness makes it popular among commoners and merchants alike."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "plum_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/kgunplum = 48)

/obj/item/reagent_containers/glass/bottle/kgunshochu
	name = "bottle of Kozakuran Shochu"
	desc = "A bottle bearing a golden crane upon its seal. A clear distilled rice spirit from Kozakura, distinguished by its dry taste and lingering warmth."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "rice_wine"
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/kgunshochu = 48)

// Shou Lung drinks
/obj/item/reagent_containers/glass/bottle/black/huangjiu
	name = "pot of Shou Huangjiu"
	desc = "A glazed wine pot bearing a red eastern dragon upon its seal. A golden rice wine from Shou Lung, valued for its rich sweetness and frequently used in traditional eastern cuisine."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/huangjiu = 48)

/obj/item/reagent_containers/glass/bottle/black/baijiu
	name = "pot of Shou Baijiu"
	desc = "A glazed wine pot bearing a red eastern dragon upon its seal. A powerful clear spirit distilled from fermented grain. A familiar companion to merchants, travellers and wandering swordsmen of Shou Lung."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/baijiu = 48)

/obj/item/reagent_containers/glass/bottle/black/yaojiu
	name = "pot of Shou Yaojiu"
	desc = "A glazed wine pot bearing a red dragon and medicinal herb markings. A sweet rice wine infused with ginseng and aromatic medicinal herbs according to the traditions of eastern herbalists."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/yaojiu = 48)

/obj/item/reagent_containers/glass/bottle/black/shejiu
	name = "pot of Shou Serpent Wine"
	desc = "A glazed wine pot bearing a red dragon and serpent upon its seal. A potent rice wine containing a preserved serpent. Traditional Shou healers attribute restorative properties to this unusual preparation."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/shejiu = 48)

/obj/item/reagent_containers/glass/bottle/black/murkwine
	name = "pot of Mere of Dead Men Marshwine"
	desc = "A glazed wine pot bearing the mark of a marshland brewery. A murky brew made from marshwater and swamp herbs gathered in the Mere of Dead Men. Its pungent aroma offers little reassurance regarding its quality."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/murkwine = 48)

/obj/item/reagent_containers/glass/bottle/black/nocshine
	name = "pot of Nightsinger's Draught"
	desc = "A glazed wine pot bearing a black disc edged in violet upon its seal. An unsettlingly potent spirit bearing a dark crescent upon its seal. It is said to invigorate the body, though its poisonous nature is no secret to those familiar with it."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/nocshine = 48)

/obj/item/reagent_containers/glass/bottle/black/whipwine
	name = "pot of Serpent's Blessing"
	desc = "A brown glazed wine pot bearing a serpent entwined around a leaf. A brown herbal liquor bearing the likeness of a serpent entwined around a leaf. Its makers insist upon its restorative virtues, though few care to question the recipe."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/whipwine = 48)

/obj/item/reagent_containers/glass/bottle/black/komuchisake
	name = "pot of Kozakuran Deathsake"
	desc = "An ancient glazed wine pot bearing an ornate golden skull upon its seal. An aged eastern spirit sealed beneath an ornate golden skull. Strange medicinal herbs remain suspended within the liquid, hinting at an ancient and unusual recipe."
	fancy = TRUE
	list_reagents = list(/datum/reagent/consumable/ethanol/komuchisake = 48)

		//////////////////////////
		/// CLAY BOTTLES ///
		//////////////////////////

/obj/item/reagent_containers/glass/bottle/claybottle/wine
	name = "clay bottle of Amnian Table Wine"
	desc = "A clay bottle filled with common Amnian red wine, sealed with a red clay stopper."
	list_reagents = list(/datum/reagent/consumable/ethanol/wine = 65)

/obj/item/reagent_containers/glass/bottle/claybottle/water
	desc = "A clay bottle with no markings."
	list_reagents = list(/datum/reagent/water = 65)

/obj/item/reagent_containers/glass/bottle/claybottle/beer
	name = "clay bottle of Rivermist Smallbeer"
	desc = "A humble clay bottle containing a locally brewed smallbeer from Rivermist Hollow."
	list_reagents = list(/datum/reagent/consumable/ethanol = 65)

/obj/item/reagent_containers/glass/bottle/claybottle/nred
	name = "clay bottle of Old One Eye"
	desc = "A clay bottle of Old One Eye, marked with the likeness of a cyclops."
	list_reagents = list(/datum/reagent/consumable/ethanol/nred = 65)

/obj/item/reagent_containers/glass/bottle/claybottle/gronnmead
	name = "clay bottle of Rashemi Red Mead"
	desc = "A clay bottle containing deep red Rashemi honey-wine, enriched with wild berries."
	list_reagents = list(/datum/reagent/consumable/ethanol/gronnmead = 65)

/obj/item/reagent_containers/glass/bottle/claybottle/whitewine
	name = "clay bottle of Amnian Dessert Wine"
	desc = "A clay bottle of sweet Amnian dessert wine, sealed for transport."
	list_reagents = list(/datum/reagent/consumable/ethanol/whitewine = 65)
