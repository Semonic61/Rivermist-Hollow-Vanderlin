#define TRAIT_CITY_TRADE_ORIGIN "rmh_city_trade_origin"
#define CITY_TRADE_ORIGIN_SOURCE "rmh_city_trade"

/// City-issued goods remain available for use and physical trade, with no public buyback or airlift payout.
/obj/item/proc/mark_city_trade_origin()
	ADD_TRAIT(src, TRAIT_CITY_TRADE_ORIGIN, CITY_TRADE_ORIGIN_SOURCE)

/obj/item/proc/has_city_trade_origin()
	return HAS_TRAIT(src, TRAIT_CITY_TRADE_ORIGIN)

/// Retain provenance when repacking or directly refining the same commodity.
/obj/item/proc/inherit_city_trade_origin(atom/movable/original)
	if(!isitem(original))
		return
	var/obj/item/original_item = original
	if(original_item.has_city_trade_origin())
		mark_city_trade_origin()

/// A storage container can be exported once its city-issued cargo is removed.
/proc/rmh_trade_has_city_cargo(atom/movable/load)
	if(isitem(load))
		var/obj/item/item = load
		if(item.has_city_trade_origin())
			return TRUE
	for(var/atom/movable/content as anything in load.contents)
		if(rmh_trade_has_city_cargo(content))
			return TRUE
	return FALSE

#undef TRAIT_CITY_TRADE_ORIGIN
#undef CITY_TRADE_ORIGIN_SOURCE
