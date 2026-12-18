
/obj/structure/fermentation_keg/blackgoat
	desc = "A barrel of Golden Sands Orange. A Calishite lager flavoured with oranges and currants, giving it a delicate sweetness and a pleasantly tart finish."

/obj/structure/fermentation_keg/blackgoat/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/blackgoat,900)

/obj/structure/fermentation_keg/hagwoodbitter
	desc = "A barrel of Bitter Black. A dark, full-bodied stout from Arabel in Cormyr. Its roasted bitterness lingers long after the last sip."

/obj/structure/fermentation_keg/hagwoodbitter/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/hagwoodbitter,900)



/obj/structure/fermentation_keg/jagt
	desc = "A barrel of Rashemi Hunter's Bitter. A dark herbal spirit traditionally carried by Rashemi hunters. Its fierce warmth and bitter roots make it a popular remedy in the tales of northern woodsmen."

/obj/structure/fermentation_keg/jagt/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/jagdtrunk,900)

/obj/structure/fermentation_keg/sourwine
	desc = "A barrel of Westgate Sour. A harsh, unusually sour wine sold by the less reputable merchants of Westgate. Commonly diluted with mineral water before serving."

/obj/structure/fermentation_keg/sourwine/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/sourwine,900)

/obj/structure/fermentation_keg/whitewine
	desc = "A barrel of Amnian Dessert Wine. A sweet wine from the vineyards of Amn, best enjoyed slowly after a generous meal."

/obj/structure/fermentation_keg/whitewine/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/whitewine,900)

/obj/structure/fermentation_keg/redwine
	desc = "A barrel of Farlindell Red. A red wine from the halfling vineyards of Tethyr's Purple Hills, carrying the pleasant character of the southern countryside."

/obj/structure/fermentation_keg/redwine/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/redwine,900)


/obj/structure/fermentation_keg/onion
	desc = "A barrel of Ratkeeper's Brew. A suspiciously cloudy brew with a pungent scent of onions. Its label depicts a rat guarding a barrel as though it were a dragon's hoard."

/obj/structure/fermentation_keg/onion/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/onion,900)

/obj/structure/fermentation_keg/saigamilk
	desc = "A barrel of Tuigan Saiga Kumiss. A sour, lightly salted drink made from fermented saiga milk. A regional variation of the kumiss favoured by nomadic Tuigan tribes."

/obj/structure/fermentation_keg/saigamilk/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/saigamilk,900)

/obj/structure/fermentation_keg/kgsunsake
	desc = "A barrel of Kozakuran Moon Sake. A refined rice wine with a faint bluish hue. Served on ceremonial occasions and at the tables of Kozakuran nobility."

/obj/structure/fermentation_keg/kgsunsake/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/kgunsake,900)


/obj/structure/fermentation_keg/avarrice
	desc = "A barrel of Shou Frontier Rice Wine. A cloudy rice wine traded along the eastern caravan routes. Its rustic flavour reflects the meeting of settled eastern cultures and the nomadic steppes."

/obj/structure/fermentation_keg/avarrice/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/avarrice,900)


/obj/structure/fermentation_keg/gronmead
	desc = "A barrel of Rashemi Red Mead. A deep crimson honey-wine enriched with wild berries gathered in the northern highlands of Rashemen."

/obj/structure/fermentation_keg/gronmead/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/gronnmead,900)

/obj/structure/fermentation_keg/coffee
	desc = "A barrel with the mark of a brewed cup of coffee.  A strong, bitter drink that rejuvenates the body and mind."

/obj/structure/fermentation_keg/coffee/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/caffeine/coffee, 900)

/obj/structure/fermentation_keg/tea
	desc = "A barrel with several Kazengunese characters on it indicating the vintage of the tea within. A mild, refreshing drink that calms the mind and body. Hopefully its quality is \
	still intact after being stored in a barrel."

/obj/structure/fermentation_keg/tea/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/caffeine/tea, 900)
