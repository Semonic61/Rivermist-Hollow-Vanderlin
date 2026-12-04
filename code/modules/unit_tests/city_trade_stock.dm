/datum/unit_test/city_trade_stock
	abstract_type = /datum/unit_test/city_trade_stock
	var/previous_flag
	var/mode_saved = FALSE

/datum/unit_test/city_trade_stock/Destroy()
	if(mode_saved)
		SStreasury.city_virtual_enabled = previous_flag
	return ..()

/datum/unit_test/city_trade_stock/proc/use_virtual_city(enabled)
	if(!mode_saved)
		previous_flag = SStreasury.city_virtual_enabled
		mode_saved = TRUE
	SStreasury.city_virtual_enabled = enabled

/datum/unit_test/city_trade_stock/amounts_and_limits/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/stone/stock = allocate(/datum/stock/stockpile/stone)
	TEST_ASSERT_EQUAL(stock.get_held_count(), initial(stock.held_items), "Virtual CITY starts with the declared initial count.")
	TEST_ASSERT(!length(stock.tracked_items) && !length(stock.pending_items), "Virtual CITY must not allocate an original for each starting unit.")

	stock.oversupply_amount = stock.get_held_count() + 1
	stock.payout_price = 4
	stock.oversupply_payout = 1
	TEST_ASSERT_EQUAL(stock.quote_deposit(3), 6, "Only the first unit should receive the regular rate when a batch crosses oversupply.")
	TEST_ASSERT(!stock.set_city_limit(stock.get_held_count() - 1), "Lowering capacity below the existing quantity must fail.")
	TEST_ASSERT(stock.set_city_limit(stock.get_held_count() + 1), "A limit above existing stock is valid.")
	TEST_ASSERT(!stock.accepts_units(2), "A batch crossing the limit must be refused as one operation.")
	TEST_ASSERT(!stock.accepts_units(0.5), "Only positive whole units can enter CITY.")

	use_virtual_city(FALSE)
	var/datum/stock/stockpile/stone/legacy_stock = allocate(/datum/stock/stockpile/stone)
	var/obj/item/natural/stone/physical_stone = allocate(/obj/item/natural/stone)
	var/previous = legacy_stock.get_held_count()
	TEST_ASSERT(legacy_stock.register_item(physical_stone), "Legacy round must still register physical items.")
	TEST_ASSERT_EQUAL(legacy_stock.get_held_count(), previous + 1, "The legacy branch reads physical stock.")

/datum/unit_test/city_trade_stock/stock_conservation/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/stone/stock = allocate(/datum/stock/stockpile/stone)
	var/obj/structure/fake_machine/stockpile/machine = allocate(/obj/structure/fake_machine/stockpile)
	var/mob/living/carbon/human/customer = allocate(/mob/living/carbon/human)
	var/turf/destination = get_turf(machine)
	var/obj/item/natural/stone/original = allocate(/obj/item/natural/stone, destination, FALSE)
	var/opening_quantity = stock.get_held_count()
	var/opening_treasury = SStreasury.treasury_value
	TEST_ASSERT(!stock.deposit_units(original, customer, machine, TRUE), "Paid intake without a bank account must fail.")
	TEST_ASSERT(!QDELETED(original) && original.loc == destination, "Rejected payout leaves the original in place.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), opening_quantity, "Rejected payout must not change quantity.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, opening_treasury, "Rejected payout must not touch the Treasury.")

	original.name = "engraved stone"
	TEST_ASSERT(!stock.deposit_units(original, customer, machine, FALSE), "Distinctive goods cannot be converted into ordinary equivalents.")
	original.name = initial(original.name)
	original.throwforce++
	TEST_ASSERT(!stock.admission_units(original), "A stone with extra throwing damage must remain a physical original.")
	original.throwforce--
	TEST_ASSERT(stock.deposit_units(original, customer, machine, FALSE), "Donation accepts a standard resource without an account.")
	TEST_ASSERT(QDELETED(original), "Successful donation consumes the original exactly once.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), opening_quantity + 1, "Donation contributes one virtual unit.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, opening_treasury, "Donation does not touch the Treasury.")

	stock.city_amount = 1
	TEST_ASSERT(!stock.withdraw_city_unit(null), "Invalid destinations must fail without decrementing stock.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), 1, "A failed purchase leaves the last unit available.")
	var/obj/item/natural/stone/delivered = stock.withdraw_city_unit(destination)
	TEST_ASSERT(delivered && delivered.loc == destination, "A withdrawal produces the standard item exactly once.")
	TEST_ASSERT_EQUAL(delivered.name, initial(delivered.name), "A City stone must not roll a collectible or magical name.")
	TEST_ASSERT_EQUAL(delivered.throwforce, initial(delivered.throwforce), "Reselling City stone must not reroll increased throwforce.")
	TEST_ASSERT_EQUAL(stock.admission_units(delivered), 1, "The exact, normally scaled stone dispensed by City is a standard unit.")
	TEST_ASSERT(delivered.has_city_trade_origin(), "A City withdrawal marks the dispatched object before it enters the world.")
	TEST_ASSERT(!stock.withdraw_city_unit(destination), "A second withdrawal cannot buy the last unit again.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), 0, "Exhaustion should stop at zero.")

/obj/item/natural/stone/city_delivery_failure

/obj/item/natural/stone/city_delivery_failure/forceMove(atom/destination)
	return FALSE

/datum/unit_test/city_trade_stock/failed_delivery/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/stone/stock = allocate(/datum/stock/stockpile/stone)
	stock.item_type = /obj/item/natural/stone/city_delivery_failure
	var/initial_quantity = stock.get_held_count()
	TEST_ASSERT(!stock.withdraw_city_unit(run_loc_floor_bottom_left), "A failed move cannot confirm delivery.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), initial_quantity, "A failed move restores the reserved City unit.")

/datum/unit_test/city_trade_stock/teardown_refund/Run()
	var/obj/structure/fake_machine/stockpile_withdraw/machine = allocate(/obj/structure/fake_machine/stockpile_withdraw)
	var/turf/destination = get_turf(machine)
	var/datum/withdraw_tab/cash = machine.withdraw_tab
	cash.budget = 37
	cash.transaction_active = TRUE
	qdel(machine)
	TEST_ASSERT(!QDELETED(cash), "The cash datum must survive a terminal deletion during delivery.")
	TEST_ASSERT_EQUAL(cash.budget, 37, "Teardown must wait for the in-flight reservation.")
	cash.budget += 3
	cash.complete_transaction()
	TEST_ASSERT(QDELETED(cash), "The detached cash datum must be destroyed after settlement.")
	var/change = 0
	for(var/obj/item/coin/stack in destination)
		change += stack.get_real_price()
	TEST_ASSERT_EQUAL(change, 40, "Teardown returns the complete balance exactly once after a failed reservation.")

/datum/unit_test/city_trade_stock/paid_intake
	var/mob/recipient
	var/treasury_before
	var/finance_entries_before
	var/log_entries_before
	var/expenses_before
	var/list/stockpile_datums_before

/datum/unit_test/city_trade_stock/paid_intake/Destroy()
	if(stockpile_datums_before)
		SStreasury.stockpile_datums = stockpile_datums_before
	if(recipient)
		SStreasury.bank_accounts -= recipient
		if(recipient.mind)
			SStreasury.bank_account_owner_by_mind -= recipient.mind
		SStreasury.treasury_value = treasury_before
		SStreasury.finance_ledger.Cut(finance_entries_before + 1)
		SStreasury.log_entries.Cut(log_entries_before + 1)
		GLOB.vanderlin_round_stats[STATS_STOCKPILE_EXPANSES] = expenses_before
		recipient = null
	return ..()

/datum/unit_test/city_trade_stock/paid_intake/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/grain/stock = allocate(/datum/stock/stockpile/grain)
	stockpile_datums_before = SStreasury.stockpile_datums
	SStreasury.stockpile_datums = list(stock)
	var/obj/structure/fake_machine/stockpile/machine = allocate(/obj/structure/fake_machine/stockpile)
	recipient = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/food/snacks/produce/grain/wheat/original = allocate(/obj/item/reagent_containers/food/snacks/produce/grain/wheat, get_turf(machine))
	original.source_genetics = allocate(/datum/plant_genetics)
	original.source_genetics.yield_trait += 20
	original.set_quality(2)
	var/opening_quantity = stock.get_held_count()
	treasury_before = SStreasury.treasury_value
	finance_entries_before = length(SStreasury.finance_ledger)
	log_entries_before = length(SStreasury.log_entries)
	expenses_before = GLOB.vanderlin_round_stats[STATS_STOCKPILE_EXPANSES]
	SStreasury.bank_accounts[recipient] = 3
	SStreasury.treasury_value = 10
	stock.payout_price = 4
	TEST_ASSERT(recipient.put_in_active_hand(original), "The seller holds harvested wheat.")
	TEST_ASSERT(machine.attackby(original, recipient, list()), "Applying a fresh harvest to the terminal should handle the sale.")
	TEST_ASSERT(QDELETED(original), "The stockpile accepts the harvested original despite normal quality and trait variation.")
	TEST_ASSERT(!stock.deposit_units(original, recipient, machine, TRUE), "A consumed item cannot be submitted again.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 6, "The Treasury is debited exactly the quoted amount.")
	TEST_ASSERT_EQUAL(SStreasury.bank_accounts[recipient], 7, "The account is credited exactly once.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), opening_quantity + 1, "The original funds only one virtual unit.")
	var/obj/item/reagent_containers/food/snacks/produce/grain/wheat/withdrawn = allocate(/obj/item/reagent_containers/food/snacks/produce/grain/wheat, get_turf(machine))
	withdrawn.mark_city_trade_origin()
	TEST_ASSERT(!stock.deposit_units(withdrawn, recipient, machine, TRUE), "Paid intake rejects a purchased City good even with an affordable, valid account.")
	TEST_ASSERT(!QDELETED(withdrawn), "A rejected paid submission leaves the original intact.")
	TEST_ASSERT(stock.deposit_units(withdrawn, recipient, machine, FALSE), "City-origin goods can still be donated.")
	TEST_ASSERT_EQUAL(stock.city_imported_units, 1, "A returned City resource keeps its trade provenance in the stock balance.")
	TEST_ASSERT_EQUAL(stock.city_imported_cost, 0, "A donation does not mint a paid export cost basis.")
	TEST_ASSERT_EQUAL(SStreasury.bank_accounts[recipient], 7, "Donating a City good does not pay another bounty.")

	SStreasury.treasury_value = 20
	var/obj/item/held = allocate(stock.item_type, get_turf(machine))
	TEST_ASSERT(recipient.put_in_active_hand(held), "The seller holds an unrelated original during bulk intake.")
	var/obj/item/first_floor_good = allocate(stock.item_type, get_turf(machine))
	var/obj/item/second_floor_good = allocate(stock.item_type, get_turf(machine))
	TEST_ASSERT_EQUAL(machine.attackby_secondary(held, recipient, list()), SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN, "Right-click with an occupied hand should perform a floor sale.")
	TEST_ASSERT(QDELETED(first_floor_good) && QDELETED(second_floor_good), "Bulk intake accepts both eligible originals on the terminal's tile.")
	TEST_ASSERT_EQUAL(recipient.get_active_held_item(), held, "Right-click only sells from the floor.")
	TEST_ASSERT_EQUAL(SStreasury.bank_accounts[recipient], 15, "Bulk intake pays for both floor goods.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), opening_quantity + 4, "Both floor goods are added to stock.")

/datum/unit_test/city_trade_stock/item_normalization/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/grain/grain = allocate(/datum/stock/stockpile/grain)
	var/obj/item/reagent_containers/food/snacks/produce/grain/wheat/wheat = allocate(/obj/item/reagent_containers/food/snacks/produce/grain/wheat)
	TEST_ASSERT_EQUAL(grain.admission_units(wheat), 1, "An untouched wheat grain is an ordinary unit.")
	wheat.reagents.remove_reagent(/datum/reagent/consumable/nutriment, 1)
	TEST_ASSERT(!grain.admission_units(wheat), "Grain with reduced nutriment cannot be refreshed by City stock.")
	wheat.reagents.add_reagent(/datum/reagent/consumable/nutriment, 1)
	wheat.reagents.add_reagent(/datum/reagent/water, 1)
	TEST_ASSERT(!grain.admission_units(wheat), "Grain with an additional reagent cannot enter City stock.")
	wheat.reagents.remove_reagent(/datum/reagent/water, 1)
	TEST_ASSERT_EQUAL(grain.admission_units(wheat), 1, "Restoring the original reagent composition makes grain eligible again.")
	wheat.update_integrity(wheat.max_integrity - 1)
	TEST_ASSERT(!grain.admission_units(wheat), "The scaled maximum must not hide damage.")
	wheat.update_integrity(wheat.max_integrity)
	wheat.modify_max_integrity(wheat.max_integrity + 1)
	wheat.update_integrity(wheat.max_integrity)
	TEST_ASSERT(!grain.admission_units(wheat), "An enhanced maximum must not be accepted as ordinary integrity.")
	wheat.modify_max_integrity(wheat.max_integrity - 1)
	wheat.update_integrity(wheat.max_integrity)
	wheat.bitecount = 1
	TEST_ASSERT(!grain.admission_units(wheat), "Bitten food must not be refreshed by virtual stock.")
	wheat.bitecount = 0
	wheat.source_genetics = allocate(/datum/plant_genetics)
	wheat.source_genetics.variety_name = "test cultivar"
	TEST_ASSERT(!grain.admission_units(wheat), "A named cultivar must remain a physical original.")

	var/datum/stock/stockpile/salt/salt_stock = allocate(/datum/stock/stockpile/salt)
	var/obj/item/reagent_containers/powder/salt/salt = allocate(/obj/item/reagent_containers/powder/salt)
	TEST_ASSERT_EQUAL(salt_stock.admission_units(salt), 1, "A standard powder with declared reagents should be accepted.")
	salt.reagents.clear_reagents()
	TEST_ASSERT(!salt_stock.admission_units(salt), "An emptied powder must not be refilled by virtual stock.")

	var/datum/stock/stockpile/cloth/cloth = allocate(/datum/stock/stockpile/cloth)
	var/obj/item/natural/bundle/cloth/bundle = allocate(/obj/item/natural/bundle/cloth)
	TEST_ASSERT_EQUAL(cloth.admission_units(bundle), bundle.amount, "A valid bundle is counted in commodity units.")
	bundle.amount = 0
	TEST_ASSERT(!cloth.admission_units(bundle), "Invalid bundle counts must be rejected.")

/datum/unit_test/city_trade_stock/daily_import
	var/list/previous_settings

/datum/unit_test/city_trade_stock/daily_import/Destroy()
	if(previous_settings)
		SStreasury.stockpile_datums = previous_settings["stocks"]
		SStreasury.city_auto_import_history = previous_settings["history"]
		SStreasury.city_auto_import_enabled = previous_settings["enabled"]
		SStreasury.city_auto_import_reserve = previous_settings["reserve"]
		SStreasury.city_auto_import_cap = previous_settings["cap"]
		SStreasury.city_auto_import_spent = previous_settings["spent"]
		SStreasury.city_auto_import_day = previous_settings["day"]
		SStreasury.treasury_value = previous_settings["treasury"]
		SStreasury.queens_tax = previous_settings["queens_tax"]
		SStreasury.finance_ledger.Cut(previous_settings["finance_length"] + 1)
		SStreasury.log_entries.Cut(previous_settings["log_length"] + 1)
		GLOB.vanderlin_round_stats[STATS_STOCKPILE_IMPORTS_VALUE] = previous_settings["import_stats"]
	return ..()

/datum/unit_test/city_trade_stock/daily_import/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/grain/stock = allocate(/datum/stock/stockpile/grain)
	previous_settings = list(
		"stocks" = SStreasury.stockpile_datums,
		"history" = SStreasury.city_auto_import_history,
		"enabled" = SStreasury.city_auto_import_enabled,
		"reserve" = SStreasury.city_auto_import_reserve,
		"cap" = SStreasury.city_auto_import_cap,
		"spent" = SStreasury.city_auto_import_spent,
		"day" = SStreasury.city_auto_import_day,
		"treasury" = SStreasury.treasury_value,
		"queens_tax" = SStreasury.queens_tax,
		"finance_length" = length(SStreasury.finance_ledger),
		"log_length" = length(SStreasury.log_entries),
		"import_stats" = GLOB.vanderlin_round_stats[STATS_STOCKPILE_IMPORTS_VALUE],
	)
	SStreasury.stockpile_datums = list(stock)
	SStreasury.city_auto_import_history = null
	SStreasury.city_auto_import_enabled = TRUE
	SStreasury.city_auto_import_reserve = 0
	SStreasury.city_auto_import_cap = 0
	SStreasury.city_auto_import_day = 0
	SStreasury.treasury_value = 200
	SStreasury.queens_tax = 0.15
	stock.auto_enabled = TRUE
	stock.city_limit = stock.get_held_count() + 1
	var/stock_before = stock.get_held_count()
	SStreasury.run_city_auto_import(1)
	TEST_ASSERT_EQUAL(stock.get_held_count(), stock_before, "The daily cap prevents an automatic import.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 200, "Skipped orders spend nothing.")

	SStreasury.city_auto_import_cap = 100
	SStreasury.run_city_auto_import(1)
	TEST_ASSERT_EQUAL(stock.get_held_count(), stock_before, "The same dawn cannot be processed twice.")
	SStreasury.run_city_auto_import(2)
	TEST_ASSERT_EQUAL(stock.get_held_count(), stock.city_limit, "Only the unit within remaining capacity is imported.")
	TEST_ASSERT(SStreasury.city_auto_import_spent > 0, "A partial order must have a positive price.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 200 - SStreasury.city_auto_import_spent, "The delivered import is charged exactly once.")

	SStreasury.city_auto_import_reserve = SStreasury.treasury_value
	stock.city_limit++
	SStreasury.run_city_auto_import(3)
	TEST_ASSERT_EQUAL(stock.get_held_count(), stock_before + 1, "The protected Treasury reserve prevents another order.")

	var/datum/stock/stockpile/catalog/material/clay/clay = allocate(/datum/stock/stockpile/catalog/material/clay)
	TEST_ASSERT(clay.auto_eligible && !clay.auto_enabled, "Expanded goods can opt into auto-import without spending at round start.")
	TEST_ASSERT_EQUAL(clay.quote_city_import(clay.importexport_amt), 23, "A clay import quotes one full lot at its published baseline.")
	TEST_ASSERT_EQUAL(clay.quote_city_import(2, automatic = TRUE), 7, "The 50 percent premium rounds once for the whole partial order.")
	SStreasury.stockpile_datums += clay
	SStreasury.city_auto_import_reserve = 0
	stock.auto_enabled = FALSE
	clay.auto_enabled = TRUE
	clay.city_limit = 2
	var/funds_before = SStreasury.treasury_value
	SStreasury.run_city_auto_import(4)
	TEST_ASSERT_EQUAL(clay.get_held_count(), 2, "Expanded auto-import accepts the capacity-limited partial order.")
	TEST_ASSERT_EQUAL(SStreasury.city_auto_import_spent, 7, "The expanded quote is the charged amount and counts once toward the daily cap.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, funds_before - 7, "The expanded auto-import debits the quoted total.")

/datum/unit_test/city_trade_stock/remote_market
	var/list/previous_finance

/datum/unit_test/city_trade_stock/remote_market/Destroy()
	if(previous_finance)
		SStreasury.treasury_value = previous_finance["treasury"]
		SStreasury.queens_tax = previous_finance["queens_tax"]
		SStreasury.finance_ledger.Cut(previous_finance["finance_length"] + 1)
		SStreasury.log_entries.Cut(previous_finance["log_length"] + 1)
		GLOB.vanderlin_round_stats[STATS_STOCKPILE_IMPORTS_VALUE] = previous_finance["import_stats"]
		GLOB.vanderlin_round_stats[STATS_STOCKPILE_EXPORTS_VALUE] = previous_finance["export_stats"]
	return ..()

/datum/unit_test/city_trade_stock/remote_market/Run()
	use_virtual_city(TRUE)
	var/datum/stock/stockpile/wood/stock = allocate(/datum/stock/stockpile/wood)
	previous_finance = list(
		"treasury" = SStreasury.treasury_value,
		"queens_tax" = SStreasury.queens_tax,
		"finance_length" = length(SStreasury.finance_ledger),
		"log_length" = length(SStreasury.log_entries),
		"import_stats" = GLOB.vanderlin_round_stats[STATS_STOCKPILE_IMPORTS_VALUE],
		"export_stats" = GLOB.vanderlin_round_stats[STATS_STOCKPILE_EXPORTS_VALUE],
	)
	SStreasury.queens_tax = 0.15
	SStreasury.treasury_value = 200
	stock.city_amount = 0
	stock.demand = 10
	var/quantity = stock.importexport_amt
	var/import_price = stock.quote_city_import(quantity)
	TEST_ASSERT(!stock.import_city_units(0, import_price), "Zero quantity cannot charge for a manual import.")
	TEST_ASSERT(!stock.import_city_units(quantity - 1, import_price), "A manual import cannot forge a smaller quantity.")
	TEST_ASSERT(!stock.import_city_units(quantity, import_price - 1), "A stale or forged manual price cannot purchase stock.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 200, "Rejected imports have no monetary side effects.")

	TEST_ASSERT(stock.import_city_units(quantity, import_price), "A valid ordinary manual batch settles immediately.")
	TEST_ASSERT_EQUAL(stock.get_held_count(), quantity, "A paid batch enters the numeric stock.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 200 - import_price, "The treasury pays exactly the quoted price.")
	stock.demand = 200
	var/market_price = stock.get_export_price()
	var/export_price = stock.quote_city_export(quantity)
	TEST_ASSERT(market_price > import_price, "The fixture must exercise a demand change large enough to expose arbitrage.")
	TEST_ASSERT_EQUAL(export_price, import_price, "Remote re-export cannot pay above the imported batch's actual cost.")
	TEST_ASSERT(!stock.export_city_batch(quantity - 1, export_price), "Export rejects a forged smaller quantity.")
	TEST_ASSERT(!stock.export_city_batch(quantity, market_price), "The current market price alone cannot bypass the paid-cost limit.")
	TEST_ASSERT(stock.export_city_batch(quantity, export_price), "Export accepts its published, cost-limited lot quote.")
	TEST_ASSERT_EQUAL(SStreasury.treasury_value, 200, "A remote round trip at later high demand cannot mint treasury funds.")
	TEST_ASSERT_EQUAL(stock.city_imported_units, 0, "The exported lot leaves no imported units.")
	TEST_ASSERT_EQUAL(stock.city_imported_cost, 0, "The exported lot leaves no usable cost basis.")
