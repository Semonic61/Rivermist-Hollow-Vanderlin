#define CITY_STOCK_MAX_UNITS 10000
#define CITY_INTAKE_BATCH_SIZE 64
// The remaining shelf life of perishable goods must be at least this fraction of the normal lifetime.
#define CITY_STOCK_MIN_FRESHNESS 0.9
// A newly created seed varies by up to ten points from its species' starting traits.
#define CITY_SEED_STARTING_VARIATION 10
// Match the reagent holder's precision when comparing initialized volumes.
#define CITY_REAGENT_VOLUME_TOLERANCE 0.0001

/// Round-start compatibility switch. Existing on-map inventories stay physical when disabled.
/datum/config_entry/flag/rmh_virtual_city_stockpile
	config_entry_value = TRUE

/datum/stock/stockpile
	/// Trade settles against imported units first to prevent profitable remote round trips.
	var/city_imported_units = 0
	var/city_imported_cost = 0
	/// Zero keeps the original reserve-priced automatic batches for the four essentials.
	var/auto_import_premium_percent = 0

/datum/stock/stockpile/proc/accepts_units(quantity)
	return !city_stock_busy && rmh_city_integer(quantity, 1, CITY_STOCK_MAX_UNITS) && city_amount + quantity <= city_limit

/datum/stock/stockpile/proc/has_units(quantity)
	return !city_stock_busy && rmh_city_integer(quantity, 1, CITY_STOCK_MAX_UNITS) && city_amount >= quantity

/datum/stock/stockpile/proc/set_city_limit(new_limit)
	if(city_stock_busy || !rmh_city_integer(new_limit, max(1, city_amount), CITY_STOCK_MAX_UNITS))
		return FALSE
	city_limit = new_limit
	return TRUE

/datum/stock/stockpile/proc/quote_deposit(quantity)
	var/regular_units = clamp(oversupply_amount - city_amount, 0, quantity)
	return payout_price * regular_units + oversupply_payout * (quantity - regular_units)

/datum/stock/stockpile/proc/admission_units(obj/item/item)
	if(QDELETED(item) || !accept_enabled || !check_item(item))
		return 0
	var/quantity = 1
	if(istype(item, /obj/item/natural/bundle))
		var/obj/item/natural/bundle/bundle = item
		if(bundle.stacktype != item_type || bundle.stacktype != initial(bundle.stacktype) || !rmh_city_integer(bundle.amount, 1, initial(bundle.maxamount)))
			return 0
		quantity = bundle.amount
	else if(item.type != item_type)
		return 0
	if(!rmh_city_standard_goods(item))
		return 0
	return quantity

/// Paid and free City intake share the same validation, inventory transfer and stock commit.
/datum/stock/stockpile/proc/deposit_units(obj/item/item, mob/user, obj/structure/fake_machine/terminal, paid)
	if(paid && !QDELETED(item) && item.has_city_trade_origin())
		return null
	var/quantity = admission_units(item)
	if(!accepts_units(quantity))
		return null
	var/payout = paid ? quote_deposit(quantity) : 0
	if(payout && !SStreasury.can_pay_city_intake(user, payout))
		return null
	city_stock_busy = TRUE
	var/turf/origin = get_turf(item)
	var/was_held = item.loc == user
	var/secured = rmh_city_secure_item(item, user, terminal)
	var/valid = secured && !QDELETED(terminal) && !QDELETED(user) && admission_units(item) == quantity
	var/returned_city_goods = valid && item.has_city_trade_origin()
	if(paid && returned_city_goods)
		valid = FALSE
	if(valid && payout)
		valid = SStreasury.give_money_account(payout, user, "City stock intake: [name]", transaction_type = "city_stock_payout")
	if(!valid)
		rmh_city_restore_item(item, user, origin, was_held)
		city_stock_busy = FALSE
		return null

	city_amount += quantity
	if(returned_city_goods)
		// Redonation adds units, without turning a returned City good into locally sourced export credit.
		city_imported_units += quantity
	qdel(item)
	city_stock_busy = FALSE
	if(payout)
		record_round_statistic(STATS_STOCKPILE_EXPANSES, payout)
	return list("quantity" = quantity, "payout" = payout)

/datum/stock/stockpile/proc/withdraw_city_unit(turf/destination)
	if(withdraw_disabled || !has_units(1) || !rmh_city_valid_turf(destination) || !ispath(item_type, /obj/item))
		return null
	city_stock_busy = TRUE
	var/obj/item/item
	if(item_type == /obj/item/natural/stone)
		item = new /obj/item/natural/stone(null, FALSE)
	else
		item = new item_type()
	if(!QDELETED(item) && !item.loc)
		item.mark_city_trade_origin()
		item.forceMove(destination)
	if(QDELETED(item) || item.loc != destination)
		if(!QDELETED(item))
			qdel(item)
		city_stock_busy = FALSE
		return null
	remove_city_units(1)
	city_stock_busy = FALSE
	return item

/datum/stock/stockpile/proc/projected_auto_quantity()
	return max(0, min(auto_batch, importexport_amt, auto_floor - city_amount, city_limit - city_amount))

/datum/stock/stockpile/proc/quote_city_import(quantity, automatic = FALSE)
	if(!rmh_city_integer(importexport_amt, 1, CITY_STOCK_MAX_UNITS) || !rmh_city_integer(quantity, 1, importexport_amt))
		return null
	if(!automatic)
		return quantity == importexport_amt ? get_import_price() : null
	if(!auto_eligible)
		return null
	if(auto_import_premium_percent)
		return CEILING(get_import_price() * quantity * (100 + auto_import_premium_percent) / (100 * importexport_amt), 1)
	var/import_total = CEILING(get_import_price() * quantity / importexport_amt, 1)
	var/export_total = CEILING(get_export_price() * quantity / importexport_amt, 1)
	return max(import_total, export_total, 1)

/datum/stock/stockpile/proc/import_city_units(quantity, expected_price, automatic = FALSE)
	if(!accepts_units(quantity) || !rmh_city_integer(expected_price, 1, SStreasury.treasury_value))
		return FALSE
	if(expected_price != quote_city_import(quantity, automatic))
		return FALSE
	if(automatic && (!SStreasury.city_auto_import_enabled || !auto_enabled || quantity != projected_auto_quantity()))
		return FALSE
	if(automatic && (SStreasury.city_auto_import_spent + expected_price > SStreasury.city_auto_import_cap || SStreasury.treasury_value - expected_price < SStreasury.city_auto_import_reserve))
		return FALSE
	var/source = automatic ? "City auto-import" : "City manual import"
	city_amount += quantity
	city_imported_units += quantity
	city_imported_cost += expected_price
	SStreasury.give_money_treasury(-expected_price, "[source]: [quantity] [name]")
	record_round_statistic(STATS_STOCKPILE_IMPORTS_VALUE, expected_price)
	if(automatic)
		SStreasury.city_auto_import_spent += expected_price
	raise_demand()
	return TRUE

/datum/stock/stockpile/proc/quote_city_export(quantity)
	if(!rmh_city_integer(quantity, 1, CITY_STOCK_MAX_UNITS) || quantity != importexport_amt)
		return null
	var/market_price = get_export_price()
	var/imported_quantity = min(quantity, city_imported_units)
	if(!imported_quantity)
		return market_price
	var/imported_market_value = floor(market_price * imported_quantity / quantity)
	return market_price - max(0, imported_market_value - imported_cost_share(imported_quantity))

/datum/stock/stockpile/proc/imported_cost_share(quantity)
	if(!quantity || !city_imported_units)
		return 0
	if(quantity == city_imported_units)
		return city_imported_cost
	return floor(city_imported_cost * quantity / city_imported_units)

/datum/stock/stockpile/proc/remove_city_units(quantity)
	var/imported_quantity = min(quantity, city_imported_units)
	city_imported_cost -= imported_cost_share(imported_quantity)
	city_imported_units -= imported_quantity
	city_amount -= quantity

/datum/stock/stockpile/proc/export_city_batch(quantity, expected_price)
	var/quote = quote_city_export(quantity)
	if(!has_units(quantity) || !isnum(quote) || !isnum(expected_price) || expected_price != quote)
		return FALSE
	remove_city_units(quantity)
	if(expected_price)
		SStreasury.give_money_treasury(expected_price, "City export: [quantity] [name]")
		record_round_statistic(STATS_STOCKPILE_EXPORTS_VALUE, expected_price)
	lower_demand()
	return TRUE

/proc/rmh_city_integer(value, minimum, maximum)
	return isnum(value) && value >= minimum && value <= maximum && value == round(value)

/proc/rmh_city_standard_goods(obj/item/item)
	if(item.flags_1 & ADMIN_SPAWNED_1 || item.item_flags & (DROPDEL|IN_STORAGE) || HAS_TRAIT(item, TRAIT_NODROP))
		return FALSE
	if(item.anchored || item.obj_broken || item.name != initial(item.name) || length(item.contents) || item.recipe_quality != initial(item.recipe_quality))
		return FALSE
	if(item.heat != initial(item.heat) || item.melting_material != initial(item.melting_material))
		return FALSE
	if(item.uses_integrity)
		var/base_integrity = initial(item.max_integrity)
		var/scaled_integrity = item.integrity_scaled ? base_integrity * item.get_integrity_multiplier(base_integrity) : base_integrity
		if(item.max_integrity != scaled_integrity || item.get_integrity() != item.max_integrity)
			return FALSE
	if(length(item.enchantments))
		if(item.type != /obj/item/ore/silver && item.type != /obj/item/ingot/silver)
			return FALSE
		if(length(item.enchantments) != 1 || !SSenchantment.has_enchantment(item, /datum/enchantment/silver))
			return FALSE
	var/obj/item/natural/natural = item
	if(istype(natural) && natural.quality != initial(natural.quality))
		return FALSE
	var/obj/item/natural/stone/stone = item
	if(istype(stone))
		if(stone.magic_power || stone.magicstone || stone.throwforce != initial(stone.throwforce))
			return FALSE
		if(length(stone.possible_item_intents) != 1 || !(/datum/intent/hit in stone.possible_item_intents))
			return FALSE
	var/obj/item/grown/log/tree/log = item
	if(istype(log) && log.quality != initial(log.quality))
		return FALSE
	var/obj/item/ore/ore = item
	if(istype(ore) && (ore.mill_yield_bonus != initial(ore.mill_yield_bonus) || ore.melt_amount != initial(ore.melt_amount)))
		return FALSE
	var/obj/item/ingot/ingot = item
	if(istype(ingot) && (ingot.currecipe || ingot.smelted != initial(ingot.smelted) || ingot.melt_amount != initial(ingot.melt_amount)))
		return FALSE
	var/obj/item/reagent_containers/container = item
	if(istype(container))
		if(!rmh_city_standard_reagents(container))
			return FALSE
	else if(item.reagents?.total_volume)
		return FALSE
	var/obj/item/reagent_containers/food/snacks/food = item
	if(istype(food))
		if(food.bitecount || food.modified || food.dry != initial(food.dry) || food.burning || food.cooking || food.rotprocess != initial(food.rotprocess))
			return FALSE
		if(food.nutrition != initial(food.nutrition) || food.vitamin != initial(food.vitamin) || food.ingredient_size != initial(food.ingredient_size) || food.bitesize != initial(food.bitesize) || food.slices_num != initial(food.slices_num))
			return FALSE
		if(food.rotprocess && food.rotprocess + food.warming < food.rotprocess * CITY_STOCK_MIN_FRESHNESS)
			return FALSE
	var/obj/item/reagent_containers/food/snacks/produce/produce = item
	if(istype(produce) && !rmh_city_standard_produce(produce))
		return FALSE
	return TRUE

/proc/rmh_city_standard_reagents(obj/item/reagent_containers/container)
	// This is the instance's reagent recipe. Mixing changes the separate holder.
	var/list/declared_reagents = container.list_reagents
	var/list/expected_reagents = declared_reagents
	var/obj/item/reagent_containers/food/snacks/food = container
	if(istype(food) && initial(food.nutrition))
		// Snacks add their nutritional reagents before the declared list at initialization.
		expected_reagents = islist(declared_reagents) ? declared_reagents.Copy() : list()
		var/food_yield = SOLID_FOOD_NUTRITION(initial(food.nutrition))
		var/vitamin_fraction = initial(food.vitamin)
		var/nutriment = food_yield * (1 - vitamin_fraction)
		if(nutriment > 0)
			expected_reagents[/datum/reagent/consumable/nutriment] += nutriment
		if(vitamin_fraction > 0)
			expected_reagents[/datum/reagent/consumable/nutriment/vitamin] += food_yield * vitamin_fraction
	var/list/actual_reagents = container.reagents?.reagent_list
	if(length(expected_reagents) != length(actual_reagents))
		return FALSE
	for(var/datum/reagent/reagent as anything in actual_reagents)
		var/expected_volume = expected_reagents[reagent.type]
		if(!isnum(expected_volume) || abs(reagent.volume - expected_volume) > CITY_REAGENT_VOLUME_TOLERANCE)
			return FALSE
	return TRUE

/proc/rmh_city_standard_produce(obj/item/reagent_containers/food/snacks/produce/produce)
	if(produce.seed != initial(produce.seed))
		return FALSE
	var/datum/plant_genetics/genetics = produce.source_genetics
	if(!genetics)
		return TRUE
	if(genetics.variety_name || genetics.seed_identity_modifier || genetics.parent_a || genetics.parent_b)
		return FALSE
	var/obj/item/neuFarm/seed/seed_path = produce.seed
	if(!ispath(seed_path, /obj/item/neuFarm/seed))
		return FALSE
	var/datum/plant_def/species = GLOB.plant_defs[initial(seed_path.plant_def_type)]
	if(!species)
		return FALSE
	var/static/list/commodity_traits = list("yield_trait", "disease_resistance", "quality_trait", "growth_speed", "water_efficiency", "cold_resistance")
	var/static/list/standard_by_species = list()
	var/list/standard_traits = standard_by_species[species.type]
	if(!standard_traits)
		var/datum/plant_genetics/standard = new()
		standard.yield_trait = initial(standard.yield_trait)
		standard.disease_resistance = initial(standard.disease_resistance)
		standard.quality_trait = initial(standard.quality_trait)
		standard.growth_speed = initial(standard.growth_speed)
		standard.water_efficiency = initial(standard.water_efficiency)
		standard.cold_resistance = initial(standard.cold_resistance)
		species.set_genetic_tendencies(standard)
		standard_traits = list()
		for(var/trait in commodity_traits)
			standard_traits[trait] = standard.vars[trait]
		standard_by_species[species.type] = standard_traits
		qdel(standard)
	for(var/trait in commodity_traits)
		if(abs(genetics.vars[trait] - standard_traits[trait]) > CITY_SEED_STARTING_VARIATION)
			return FALSE
	return TRUE

/proc/rmh_city_valid_turf(turf/destination)
	return istype(destination, /turf/open) && !destination.density

/proc/rmh_city_secure_item(obj/item/item, mob/user, obj/structure/fake_machine/terminal)
	if(QDELETED(item) || item.anchored || item.item_flags & DROPDEL || HAS_TRAIT(item, TRAIT_NODROP))
		return FALSE
	if(item.loc == user)
		if(!user.get_held_index_of_item(item) || !user.transferItemToLoc(item))
			return FALSE
	else if(item.loc == get_turf(terminal))
		item.moveToNullspace()
	else
		return FALSE
	return !QDELETED(item) && !item.loc

/proc/rmh_city_restore_item(obj/item/item, mob/user, turf/origin, was_held)
	if(QDELETED(item) || item.loc)
		return
	if(was_held && !QDELETED(user) && user.put_in_hands(item, merge_stacks = FALSE))
		return
	if(origin)
		item.forceMove(origin)

/datum/controller/subsystem/treasury
	var/city_virtual_enabled = FALSE
	var/list/city_trade_managers
	var/list/city_inflight_items

/datum/controller/subsystem/treasury/proc/can_pay_city_intake(mob/user, payout)
	var/account_key = resolve_bank_account_key(user)
	return payout <= treasury_value && (account_key in bank_accounts)

/datum/controller/subsystem/treasury/proc/find_city_trade_stock(stock_id)
	if(!istext(stock_id))
		return null
	for(var/datum/stock/stock as anything in stockpile_datums)
		if(stock.city_trade_id == stock_id)
			return stock
	return null

/datum/controller/subsystem/treasury/proc/refresh_city_trade_uis()
	for(var/obj/structure/fake_machine/machine as anything in SSroguemachine.stock_machines)
		SStgui.update_uis(machine)
	for(var/obj/structure/fake_machine/steward/terminal as anything in city_trade_managers)
		SStgui.update_uis(terminal)

/// Standard resources are normalized. Bounties retain their originals and remain physically delivered.
/obj/structure/fake_machine/proc/city_intake(obj/item/item, mob/user, paid, announce = TRUE)
	if(QDELETED(item) || !ishuman(user) || !user.can_perform_action(src, NEED_DEXTERITY|FORBID_TELEKINESIS_REACH) || obj_broken)
		return null
	if(item.flags_1 & ADMIN_SPAWNED_1 || istype(item, /obj/item/coin) || (item in SStreasury.city_inflight_items))
		return null
	if(paid && item.has_city_trade_origin())
		if(announce)
			say("The City does not pay bounties on goods withdrawn from its stockpile.")
		return null
	LAZYADD(SStreasury.city_inflight_items, item)
	var/list/result
	var/datum/stock/matched_stock
	var/obj/item/natural/bundle/bundle = item
	var/item_path = istype(bundle) ? bundle.stacktype : item.type
	for(var/datum/stock/stockpile/stock in SStreasury.stockpile_datums)
		if(stock.item_type == item_path)
			matched_stock = stock
			result = stock.deposit_units(item, user, src, paid)
			break
	if(!matched_stock)
		for(var/datum/stock/bounty/bounty in SStreasury.stockpile_datums)
			if(!istype(item, bounty.item_type) || !bounty.check_item(item))
				continue
			matched_stock = bounty
			result = bounty.transport_bounty(item, user, src, paid)
			break
	LAZYREMOVE(SStreasury.city_inflight_items, item)
	if(!result)
		if(announce)
			say(matched_stock ? "Could not accept this item. Check the stock limit, condition and payment account." : "This is not a stockpile item or bounty.")
		return null
	if(announce)
		stock_announce("[result["quantity"]] [matched_stock.name] received.")
	return result

/obj/structure/fake_machine/proc/city_bulk_intake(mob/user, paid)
	var/turf/destination = get_turf(src)
	var/list/prepared = list()
	for(var/obj/item/item in destination)
		prepared += item
		if(length(prepared) >= CITY_INTAKE_BATCH_SIZE)
			break
	var/units = 0
	var/payout = 0
	for(var/obj/item/item as anything in prepared)
		var/list/result = city_intake(item, user, paid, announce = FALSE)
		if(result)
			units += result["quantity"]
			payout += result["payout"]
	if(!units)
		say("No goods accepted.")
		return
	if(paid)
		say("Accepted [units] units for [payout] amna.")
	else
		say("Accepted [units] donated units.")
	playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
	SStreasury.refresh_city_trade_uis()

/datum/stock/bounty
	var/collected_count = 0

/datum/stock/bounty/get_held_count()
	return collected_count

/datum/stock/bounty/proc/transport_bounty(obj/item/item, mob/user, obj/structure/fake_machine/terminal, paid)
	if(QDELETED(item) || (paid && item.has_city_trade_origin()))
		return null
	var/turf/destination = rmh_city_find_delivery_turf(transport_item)
	var/payout = paid ? get_payout_price(item) : 0
	if(!destination || (payout && !SStreasury.can_pay_city_intake(user, payout)))
		return null
	var/turf/origin = get_turf(item)
	var/was_held = item.loc == user
	if(!rmh_city_secure_item(item, user, terminal))
		rmh_city_restore_item(item, user, origin, was_held)
		return null
	item.forceMove(destination)
	var/delivered = !QDELETED(item) && item.loc == destination && (!paid || !item.has_city_trade_origin())
	if(!delivered || (payout && !SStreasury.give_money_account(payout, user, "Bounty: [name]", transaction_type = "city_bounty_payout")))
		if(!QDELETED(item) && item.loc == destination)
			item.moveToNullspace()
		rmh_city_restore_item(item, user, origin, was_held)
		return null
	collected_count++
	if(payout)
		record_round_statistic(STATS_STOCKPILE_EXPANSES, payout)
	return list("quantity" = 1, "payout" = payout)

/proc/rmh_city_find_delivery_turf(area_type)
	var/area/delivery_area = GLOB.areas_by_type[area_type]
	if(!delivery_area)
		return null
	var/list/eligible = list()
	for(var/turf/tile in delivery_area.get_turfs_from_all_zlevels())
		if(rmh_city_valid_turf(tile))
			eligible += tile
	if(length(eligible))
		return pick(eligible)
	return null

#undef CITY_STOCK_MAX_UNITS
#undef CITY_INTAKE_BATCH_SIZE
#undef CITY_STOCK_MIN_FRESHNESS
#undef CITY_SEED_STARTING_VARIATION
#undef CITY_REAGENT_VOLUME_TOLERANCE
