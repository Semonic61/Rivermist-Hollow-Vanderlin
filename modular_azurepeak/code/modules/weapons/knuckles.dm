// Knuckles ported from Azure Peak, rebuilt on the local /obj/item/weapon/knuckles.
// Steel, Aonic (exotic) and "close caress" knuckles already exist locally and are not repeated here.

/obj/item/weapon/knuckles/bronze
	name = "bronze knuckles"
	desc = "A mean looking pair of bronze knuckles. Mildly heavier than its steel counterpart, making it a solid defensive option, if less wieldy."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "bronzeknuckle"
	force = DAMAGE_KNUCKLES - 2
	wdefense = AVERAGE_PARRY
	melting_material = /datum/material/bronze

/obj/item/weapon/knuckles/bronze/construct
	name = "construct knuckles"
	desc = "A vicious pair of bronze knuckles designed specifically for constructs. There is a terrifying, hollow spike in the center of the grip. There doesn't seem to be a way to wield it without impaling yourself."
	color = "#5f1414"
	max_integrity = INTEGRITY_STRONGEST
	anvilrepair = /datum/attribute/skill/craft/engineering

/obj/item/weapon/knuckles/bronze/construct/pickup(mob/living/user)
	if(!HAS_TRAIT(user, TRAIT_BLOODLOSS_IMMUNE))
		to_chat(user, span_danger("I try to grip the knuckles. The spike sinks deep into my hand and drinks of my blood!"))
		user.adjustBruteLoss(15)
		user.Stun(40)
		playsound(get_turf(user), 'sound/misc/drink_blood.ogg', 100)
	return ..()

/obj/item/weapon/knuckles/iron
	name = "iron knuckles"
	desc = "A mean looking pair of iron knuckles, not that good in quality but they do the job."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "ironknuckle"
	force = DAMAGE_KNUCKLES - 3
	max_integrity = INTEGRITY_STANDARD
	melting_material = /datum/material/iron

/obj/item/weapon/knuckles/silver
	name = "silver knuckles"
	desc = "A simple piece of harm that has been molded from pure silver, and further studded to stop errant strikes dead in their tracks. Though ostensibly holy, these heftsome knuckleweights are more strongly associated with underground pugilistic tournaments; a solid right hook could drive more-than-enough force to blow a yeoman's jaw clean off."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "silverknuckle"
	melting_material = /datum/material/silver

/obj/item/weapon/knuckles/silver/Initialize(mapload)
	. = ..()
	enchant(/datum/enchantment/silver)

/obj/item/weapon/knuckles/blacksteel
	name = "blacksteel knuckles"
	desc = "Take that, taste the pain!"
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "bsknuckle"
	force = DAMAGE_KNUCKLES + 2
	max_integrity = INTEGRITY_STRONGEST
	melting_material = /datum/material/blacksteel

/obj/item/weapon/knuckles/ancient
	name = "ancient knuckles"
	desc = "A set of knuckles made of ancient metals, polished back to their old shine."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "aknuckle"
	melting_material = null

/obj/item/weapon/knuckles/decrepit
	name = "decrepit knuckles"
	desc = "A set of knuckles made of ancient metals, pitted and worn thin by the ages."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "aknuckle"
	force = DAMAGE_KNUCKLES - 4
	max_integrity = INTEGRITY_WORST
	melting_material = null

/obj/item/weapon/knuckles/elegant
	name = "elegant knuckles"
	desc = "An elegant pair of knuckledusters for an elegant wielder."
	icon = 'modular_azurepeak/icons/clothing/donor_weapons.dmi'
	icon_state = "donator_knuckle"

/obj/item/weapon/knuckles/enduring
	name = "enduring knuckles"
	desc = "A simple piece of harm molded in a mixture of steel and silver, finished with three stumps - Ao's crown. Its holy blessing faded long ago, but the steel endures."
	icon = 'modular_azurepeak/icons/clothing/unarmed32.dmi'
	icon_state = "opsyknuckle"

/obj/item/weapon/knuckles/psydon/penance
	name = "\"Penance\""
	desc = "Forged in the workshops of Amn from silver-blessed steel, these brutal knuckles were carried by an inquisitor who made a practice of delivering judgement without drawing a blade. The three crowned studs bear the mark of Ao, and each blow is said to serve as a reminder that faith need not wield a sword to break the bones of the wicked."
	icon = 'modular_twilightaxis/icons/clothing/32.dmi'
	icon_state = "psyknuckle"
