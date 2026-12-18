/// Proof of a cleared lair, dropped by its last guardian while a Delve contract names the lair.
/obj/item/delve_trophy
	name = "lair trophy"
	desc = "Proof that a lair has been cleared."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "fang1"
	w_class = WEIGHT_CLASS_SMALL
	sellprice = 0
	/// REF text of the entrance whose dungeon dropped this trophy.
	var/entrance_key
	/// Plain text naming that entrance and the area it stands in.
	var/entrance_text = ""

/obj/item/delve_trophy/proc/bind_to_entrance(key, location_text)
	entrance_key = key
	entrance_text = location_text

/obj/item/delve_trophy/examine(mob/user)
	. = ..()
	if(entrance_text)
		. += span_notice("Taken from the lair below [entrance_text]. The guild ledger accepts it with a Delve contract for that lair.")

/obj/item/delve_trophy/wolf_den
	name = "wolf den alpha's fang"
	desc = "A long yellowed fang pulled from the jaw of a den's pack leader."
	icon_state = "fang1"

/obj/item/delve_trophy/spider_nursery
	name = "nursery broodmother's mandible"
	desc = "A hooked black mandible, still beaded with dried venom."
	icon_state = "mandible-carrion"

/obj/item/delve_trophy/bandit_hideout
	name = "bandit chief's signet"
	desc = "A heavy, scratched signet a hideout's chief pressed into stolen wax."
	icon = 'icons/roguetown/clothing/rings.dmi'
	icon_state = "signet"

/obj/item/delve_trophy/ratfolk_camp
	name = "ratfolk chieftain's tail ring"
	desc = "A greasy brass ring worn round the tail of a warren's chieftain."
	icon = 'icons/roguetown/clothing/rings.dmi'
	icon_state = "ring_a"

/obj/item/delve_trophy/bear_den
	name = "dire bear's great claw"
	desc = "A claw as long as a man's finger, torn from a den's dire bear."
	icon_state = "fang_1"

/obj/item/delve_trophy/werewolf_shrine
	name = "moon shrine werewolf's fang"
	desc = "A fang gone pale as moonlight, taken from the beast that kept the shrine."
	icon_state = "fang2"
