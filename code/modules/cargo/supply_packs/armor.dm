// PRICESHEET: (this prices are based on aprox 1.5X before tax of prices of the player market at 11/08/25 )
// Leather = 20 per
// Iron = 30 per
// Steel = 50 per
// Wood = betwen 10-20
// essential items can be discounted because nobody even makes those anyways.
// any item can be little more or less , this is just a reference to not outcompete the smiths.

/datum/supply_pack/armor
	group = "Armor"
	crate_name = "merchant guild's crate"
	crate_type = /obj/structure/closet/crate/chest/merchant
	allowed_start = FALSE

//RMH EDITED START
// Armour is grouped by what the piece is actually built out of, so each vendor
// can stock only its own trade:
//   Armor(Light) - cloth and/or leather, no metal at all. Tailor's goods.
//   Armor(Iron)  - anything that needs an iron bar on the anvil, even when it
//                  also uses leather or cloth (splint, chain, etc). Smith's goods.
//   Armor(Steel) - the smith's higher tier, unchanged.

// CLOTH & LEATHER GEAR

/datum/supply_pack/armor/light
	group = "Armor(Light)"

// ARMOR

/datum/supply_pack/armor/light/lightleather_armor
	name = "Leather Armor"
	cost = 15
	contains = /obj/item/clothing/armor/leather

/datum/supply_pack/armor/light/studleather
	name = "Hardened Leather Armor"
	cost = 50
	contains = /obj/item/clothing/armor/leather/advanced

/datum/supply_pack/armor/light/lakkarianarmor
	name = "Padded Jupon"
	cost = 45
	contains = /obj/item/clothing/armor/gambeson/heavy/lakkarijupon

/datum/supply_pack/armor/light/stepperobes
	name = "Steppe Robes"
	cost = 25
	contains = /obj/item/clothing/armor/gambeson/light/steppe

/datum/supply_pack/armor/light/steppehidearmor
	name = "Steppe Hide Armor"
	cost = 28
	contains = /obj/item/clothing/armor/leather/hide/steppe

/datum/supply_pack/armor/light/shamaniccoat
	name = "Shamanic Coat"
	cost = 30
	contains = /obj/item/clothing/armor/leather/heavy/atgervi

// ARMS

/datum/supply_pack/armor/light/leather_bracers
	name = "Leather Bracers"
	cost = 15
	contains = /obj/item/clothing/wrists/bracers/leather

/datum/supply_pack/armor/light/heavy_gloves
	name = "Heavy Leather Gloves"
	cost = 20
	contains = /obj/item/clothing/gloves/angle

// IRON GEAR

/datum/supply_pack/armor/iron
	group = "Armor(Iron)"

// HELMETS

/datum/supply_pack/armor/iron/skullcap
	name = "Skullcap Helmet"
	cost = 25
	contains = /obj/item/clothing/head/helmet/skullcap

/datum/supply_pack/armor/iron/poth
	name = "Pot Helmet"
	cost = 25
	contains = /obj/item/clothing/head/helmet/ironpot

/datum/supply_pack/armor/iron/lakkariancap
	name = "Crowned Cap"
	cost = 45
	contains = /obj/item/clothing/head/helmet/ironpot/lakkariancap

/datum/supply_pack/armor/iron/kettle_iron
	name = "Iron Kettle Helmet"
	cost = 25
	contains = /obj/item/clothing/head/helmet/kettle/iron

/datum/supply_pack/armor/iron/coppergatehelm
	name = "Watch coppergate helm"
	cost = 150
	contains = /obj/item/clothing/head/helmet/decorativecoppergate

// MASK COIF NECK

/datum/supply_pack/armor/iron/imask
	name = "Iron Facemask"
	cost = 25
	contains = /obj/item/clothing/face/facemask

/datum/supply_pack/armor/iron/chaincoif_iron
	name = "Iron Chain Coif"
	cost = 25
	contains = /obj/item/clothing/neck/chaincoif/iron

/datum/supply_pack/armor/iron/gorget
	name = "Iron Gorget"
	cost = 25
	contains = /obj/item/clothing/neck/gorget

// ARMOR

/datum/supply_pack/armor/iron/splint
	name = "Splint Armor"
	cost = 45
	contains = /obj/item/clothing/armor/leather/splint

/datum/supply_pack/armor/iron/icuirass
	name = "Iron Cuirass"
	cost = 50
	contains = /obj/item/clothing/armor/cuirass/iron

/datum/supply_pack/armor/iron/ihalf_plate
	name = "Iron Half-plate"
	cost = 65
	contains = /obj/item/clothing/armor/plate/iron

/datum/supply_pack/armor/iron/ifull_plate
	name = "Iron Plate Armor"
	cost = 80
	contains = /obj/item/clothing/armor/plate/full/iron

/datum/supply_pack/armor/steel/wardenhelm
	name = "Warden's Helmet"
	cost = 100
	contains = /obj/item/clothing/head/helmet/visored/warden

// SHIRT ARMOR

/datum/supply_pack/armor/iron/chainmail_iron
	name = "Iron Chainmail"
	cost = 39
	contains = /obj/item/clothing/armor/chainmail/iron

/datum/supply_pack/armor/iron/haukberk
	name = "Iron hauberk"
	cost = 50
	contains = /obj/item/clothing/armor/chainmail/hauberk/iron

// ARMS

/datum/supply_pack/armor/iron/bracers
	name = "Iron Vambraces"
	cost = 25
	contains = /obj/item/clothing/wrists/bracers/iron

/datum/supply_pack/armor/iron/chain_gloves_iron
	name = "Iron Chain Gloves"
	cost = 25
	contains = /obj/item/clothing/gloves/chain/iron

/datum/supply_pack/armor/iron/plate_gloves_iron
	name = "Iron Plate Gauntlets"
	cost = 25
	contains = /obj/item/clothing/gloves/plate/iron

// PANTS

/datum/supply_pack/armor/iron/chainlegs_iron
	name = "Iron Chain Chausses"
	cost = 25
	contains = /obj/item/clothing/pants/chainlegs/iron

/datum/supply_pack/armor/iron/chainkilt_iron
	name = "Iron Chain Kilt"
	cost = 25
	contains = /obj/item/clothing/pants/chainlegs/kilt/iron

/datum/supply_pack/armor/iron/platelegs_iron
	name = "Iron Plated Chausses"
	cost = 30
	contains = /obj/item/clothing/pants/platelegs/iron

// BOOTS

/datum/supply_pack/armor/iron/light_armor_boots
	name = "Iron Boots"
	cost = 25
	contains = /obj/item/clothing/shoes/boots/armor/light

/datum/supply_pack/armor/iron/maille_boots_iron
	name = "Iron Chainmail Boots"
	cost = 25
	contains = /obj/item/clothing/shoes/boots/armor/ironmaille
//RMH EDITED END

// STEEL GEAR

/datum/supply_pack/armor/steel
	group = "Armor(Steel)"

// HELMETS
/datum/supply_pack/armor/steel/hounskull
	name = "Hounskull Helmet"
	cost = 90
	contains = /obj/item/clothing/head/helmet/visored/hounskull

/datum/supply_pack/armor/steel/zplatehelm
	name = "Zakhara Plate Helm"
	cost = 90
	contains = /obj/item/clothing/head/rare/zaladplate

/datum/supply_pack/armor/steel/zsallet
	name = "Zakhara Sallet"
	cost = 60
	contains = /obj/item/clothing/head/helmet/sallet/zalad

/datum/supply_pack/armor/steel/nasalh
	name = "Nasal Helmet"
	cost = 45
	contains = /obj/item/clothing/head/helmet/nasal

/datum/supply_pack/armor/steel/sallet
	name = "Sallet Helmet"
	cost = 45
	contains = /obj/item/clothing/head/helmet/sallet

/datum/supply_pack/armor/steel/visorsallet
	name = "Visored Sallet"
	cost = 90
	contains = /obj/item/clothing/head/helmet/visored/sallet

/datum/supply_pack/armor/steel/buckethelm
	name = "Great Helm"
	cost = 55
	contains = /obj/item/clothing/head/helmet/heavy/bucket

/datum/supply_pack/armor/steel/pegasushelm
	name = "Pegasus Knight Helm"
	cost = 60
	contains = /obj/item/clothing/head/helmet/pegasusknight

/datum/supply_pack/armor/steel/elvenhelm
	name = "Elf Sallet"
	cost = 90
	contains = /obj/item/clothing/head/helmet/sallet/elven

/datum/supply_pack/armor/steel/atgervihelm
	name = "Atgervi Helm"
	cost = 60
	contains = /obj/item/clothing/head/helmet/bascinet/atgervi

/datum/supply_pack/armor/steel/steppehelm
	name = "Steppe Bascinet"
	cost = 55
	contains = /obj/item/clothing/head/helmet/bascinet/steppe

// MASK COIF NECK

/datum/supply_pack/armor/steel/smask
	name = "Steel Facemask"
	cost = 45
	contains = /obj/item/clothing/face/facemask/steel

/datum/supply_pack/armor/steel/steppemask
	name = "Steppe Mask"
	cost = 55
	contains = /obj/item/clothing/face/facemask/steel/steppe

/datum/supply_pack/armor/steel/beastmask
	name = "Steppe Beast Mask"
	cost = 55
	contains = /obj/item/clothing/face/facemask/steel/steppebeast

/datum/supply_pack/armor/steel/chaincoif_steel
	name = "Steel Chain Coif"
	cost = 45
	contains = /obj/item/clothing/neck/chaincoif

// ARMOR

/datum/supply_pack/armor/steel/slamellar
	name = "Steel Lamellar"
	cost = 100
	contains = /obj/item/clothing/armor/medium/scale/steppe

/datum/supply_pack/armor/steel/zplatearmor
	name = "Zakhara Plate"
	cost = 140
	contains = /obj/item/clothing/armor/rare/zaladplate

/datum/supply_pack/armor/steel/cuirass
	name = "Steel Cuirass"
	cost = 55
	contains = /obj/item/clothing/armor/cuirass

/datum/supply_pack/armor/steel/brigandine
	name = "Brigandine"
	cost = 125
	contains = /obj/item/clothing/armor/brigandine

/datum/supply_pack/armor/steel/coatofplates
	name = "Coat Of Plates"
	cost = 150
	contains = /obj/item/clothing/armor/brigandine/coatplates

/datum/supply_pack/armor/steel/half_plate // so heavy users have something to buy
	name = "Steel Half-plate"
	cost = 125
	contains = /obj/item/clothing/armor/plate

/datum/supply_pack/armor/steel/elvenplate
	name = "Elven Cuirass"
	cost = 80
	contains = /obj/item/clothing/armor/cuirass/rare/elven

// SHIRT ARMOR

/datum/supply_pack/armor/steel/atgervichest
	name = "Atgervi Hauberk"
	cost = 95
	contains = /obj/item/clothing/armor/chainmail/hauberk/atgervi

/datum/supply_pack/armor/steel/chainmail
	name = "Steel Chainmail"
	cost = 50
	contains = /obj/item/clothing/armor/chainmail

/datum/supply_pack/armor/steel/chainmail_hauberk
	name = "Hauberk"
	cost = 90
	contains = /obj/item/clothing/armor/chainmail/hauberk

// ARMS

/datum/supply_pack/armor/steel/bracers
	name = "Steel Bracers"
	cost = 45
	contains = /obj/item/clothing/wrists/bracers

/datum/supply_pack/armor/steel/zplategloves
	name = "Zakhara Plate Gloves"
	cost = 55
	contains = /obj/item/clothing/gloves/rare/zaladplate

/datum/supply_pack/armor/steel/plate_gloves
	name = "Heavy Plate Gloves"
	cost = 50
	contains = /obj/item/clothing/gloves/plate

/datum/supply_pack/armor/steel/atgervigloves
	name = "Atgervi Gloves"
	cost = 55
	contains = /obj/item/clothing/gloves/plate/atgervi

// PANTS

/datum/supply_pack/armor/steel/chainlegs_steel
	name = "Steel Chain Chausses"
	cost = 55
	contains = /obj/item/clothing/pants/chainlegs

/datum/supply_pack/armor/steel/chainkilt_steel
	name = "Steel Chain Kilt"
	cost = 55
	contains = /obj/item/clothing/pants/chainlegs/kilt

// BOOTS

/datum/supply_pack/armor/steel/steel_boots
	name = "Plate Boots"
	cost = 50
	contains = /obj/item/clothing/shoes/boots/armor

/datum/supply_pack/armor/steel/zplateboots
	name = "Zakhara Plate Boots"
	cost = 55
	contains = /obj/item/clothing/shoes/boots/rare/zaladplate
