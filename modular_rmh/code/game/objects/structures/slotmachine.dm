#define SLOTMACHINE_MAX_BET 100
/// The best fixed prize, Three Sevens, pays the bet times this. The house must cover it before it takes a bet.
#define SLOTMACHINE_TOP_MULTIPLIER 12
/// Percent of every bet that feeds the jackpot.
#define SLOTMACHINE_JACKPOT_CUT 10
#define SLOTMACHINE_RATE_MIN 50
#define SLOTMACHINE_RATE_MAX 90
#define SLOTMACHINE_RATE_DEFAULT 80
/// Coins the cashbox keeps for prizes. Above twice this, the excess goes to the house.
#define SLOTMACHINE_FLOAT (SLOTMACHINE_MAX_BET * SLOTMACHINE_TOP_MULTIPLIER)
/// Coins left this long by a player who walked away fall out for the next one.
#define SLOTMACHINE_BET_ABANDON_TIME (30 SECONDS)
#define SLOTMACHINE_COIN_STACK 20
#define SLOTMACHINE_REEL_DELAY (1 SECONDS)

/// The Waterdeep Merchant's Guild till backs the machine and the Guild Banker manages it.
#define SLOTMACHINE_HOUSE_GUILD "guild"
/// The builder's bank account backs the machine and the builder manages it.
#define SLOTMACHINE_HOUSE_ACCOUNT "account"
/// Only the cashbox backs the machine. Whoever unlocks it with its key manages it.
#define SLOTMACHINE_HOUSE_CASHBOX "cashbox"

GLOBAL_VAR_INIT(slotmachine_lock_count, 0)

/obj/structure/fake_machine/slotmachine
	name = "slot machine"
	desc = "Wasting your amna with style. Tymora watches the reels."
	icon = 'modular_rmh/icons/obj/structures/slotmachine.dmi'
	icon_state = "slotmachine"
	base_icon_state = "slotmachine"
	density = TRUE
	anchored = TRUE
	verb_say = "chimes"
	light_outer_range = 3
	light_color = "#E58B16"
	/// Who covers the prizes and collects the takings, one of the SLOTMACHINE_HOUSE_* values.
	var/house = SLOTMACHINE_HOUSE_GUILD
	/// Mind of the builder whose account backs the machine.
	var/datum/weakref/owner_mind
	/// Name on the owner's plate.
	var/owner_name
	/// Percent of the coin wagered that the machine pays back over time, before the player's fortune.
	var/payout_rate = SLOTMACHINE_RATE_DEFAULT
	/// Coins held for prizes.
	var/cashbox = 0
	/// Coins for Three Sevens. A full bet wins all of it, a smaller bet wins its share.
	var/jackpot = 0
	/// Coins the current player has put in.
	var/bet = 0
	var/datum/weakref/bet_owner
	var/bet_touched_at = 0
	/// Prize already taken from the house for the spin in progress.
	var/pending_prize = 0
	var/datum/weakref/spinner
	var/spinning = FALSE
	/// Whether the lever animation plays.
	var/lever_down = FALSE
	/// Symbols shown on the three reels.
	var/list/reels = list("Seven", "Seven", "Seven")
	var/total_wagered = 0
	var/total_paid = 0
	/// Three of a kind pays the bet times this.
	var/static/list/payouts = list(
		"Seven" = SLOTMACHINE_TOP_MULTIPLIER,
		"Diamond" = 10,
		"Heart" = 8,
		"Cherry" = 8,
		"Bar" = 6,
		"Lemon" = 4,
		"Watermelon" = 2,
	)
	/// Coins the machine takes and pays out, largest first.
	var/static/list/coin_values = list(
		/obj/item/coin/platinum = 1000,
		/obj/item/coin/gold = 100,
		/obj/item/coin/electrum = 50,
		/obj/item/coin/silver = 10,
		/obj/item/coin/copper = 1,
	)
	var/static/list/accepted_coins

/obj/structure/fake_machine/slotmachine/Initialize(mapload)
	. = ..()
	if(!accepted_coins)
		accepted_coins = typecacheof(coin_values)
	update_appearance()

/obj/structure/fake_machine/slotmachine/Destroy()
	give_coins(bet + pending_prize + cashbox + jackpot)
	bet = 0
	pending_prize = 0
	cashbox = 0
	jackpot = 0
	bet_owner = null
	spinner = null
	owner_mind = null
	return ..()

/obj/structure/fake_machine/slotmachine/OnCrafted(dirin, mob/user)
	. = ..()
	can_add_lock = FALSE
	resistance_flags &= ~INDESTRUCTIBLE
	var/account_key = SStreasury.resolve_bank_account_key(user)
	if(ishuman(user) && user.mind && account_key && (account_key in SStreasury.bank_accounts))
		house = SLOTMACHINE_HOUSE_ACCOUNT
		owner_mind = WEAKREF(user.mind)
		owner_name = user.real_name
		to_chat(user, span_notice("I tie [src] to my bank account. Its takings go to the bank, and the bank covers the prizes its cashbox cannot."))
		return

	house = SLOTMACHINE_HOUSE_CASHBOX
	var/lock_id = "slotmachine[++GLOB.slotmachine_lock_count]"
	var/datum/lock/key/cashbox_lock = new(src, list(lock_id))
	cashbox_lock.set_pick_difficulty(4)
	cashbox_lock.lock()
	lock = cashbox_lock
	var/obj/item/key/slotmachine/key = new(get_turf(src))
	key.lockids = list(lock_id)
	if(user)
		user.put_in_hands(key)
		to_chat(user, span_notice("With no account at the bank, [src] keeps its takings in a locked cashbox. This key opens it."))

/obj/structure/fake_machine/slotmachine/update_icon_state()
	icon_state = lever_down ? "[base_icon_state]_pull" : base_icon_state
	return ..()

/obj/structure/fake_machine/slotmachine/update_overlays()
	. = ..()
	var/offset = -6
	for(var/symbol in reels)
		var/mutable_appearance/reel = mutable_appearance(icon, "slot_[symbol]")
		reel.pixel_x = offset
		. += reel
		offset += 6

/obj/structure/fake_machine/slotmachine/examine(mob/user)
	. = ..()
	var/list/prize_text = list()
	for(var/symbol in payouts)
		prize_text += "[symbol] [payouts[symbol]]"
	. += span_info("Three of a kind pays the bet times: [jointext(prize_text, ", ")]. Three Sevens also win a share of the jackpot.")
	. += span_info("The jackpot holds [jackpot] amna. A bet of [SLOTMACHINE_MAX_BET] amna wins all of it.")
	var/max_bet = get_max_bet()
	if(max_bet)
		. += span_info("It takes bets of up to [max_bet] amna.")
	else
		. += span_warning("Its house has no coin to cover a bet.")
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			. += span_info("It bears the seal of the Waterdeep Merchant's Guild.")
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			. += span_info("A brass plate names [owner_name] as its owner.")
	if(bet && bet_owner?.resolve() == user)
		. += span_info("My bet is [bet] amna.")
	if(can_manage(user))
		. += span_notice("It pays back about [payout_rate]% of what it takes. Its cashbox holds [cashbox] amna. I can right-click it with an empty hand to manage it.")

/obj/structure/fake_machine/slotmachine/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!istype(tool, /obj/item/coin))
		return NONE
	if(spinning)
		to_chat(user, span_warning("The reels are still turning."))
		return ITEM_INTERACT_BLOCKING
	if(!is_type_in_typecache(tool, accepted_coins))
		to_chat(user, span_warning("[src] only takes the realm's coin."))
		return ITEM_INTERACT_BLOCKING
	if(!bet_is_free_for(user))
		to_chat(user, span_warning("Someone else's coins are in [src]."))
		return ITEM_INTERACT_BLOCKING

	var/obj/item/coin/coins = tool
	var/value = coins.get_real_price()
	var/max_bet = get_max_bet()
	if(!max_bet)
		say("The house has no coin to cover a bet.")
		return ITEM_INTERACT_BLOCKING
	if(bet + value > max_bet)
		to_chat(user, span_warning("[src] takes bets of up to [max_bet] amna. My bet is [bet] amna and these coins are worth [value]."))
		return ITEM_INTERACT_BLOCKING

	bet += value
	bet_owner = WEAKREF(user)
	bet_touched_at = world.time
	qdel(coins)
	add_fingerprint(user)
	to_chat(user, span_notice("I put [value] amna into [src]. My bet is [bet] amna."))
	return ITEM_INTERACT_SUCCESS

/obj/structure/fake_machine/slotmachine/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(.)
		return
	. = TRUE
	if(spinning)
		to_chat(user, span_warning("The reels are still turning."))
		return
	if(!bet_is_free_for(user))
		to_chat(user, span_warning("Someone else's coins are in [src]."))
		return
	var/max_bet = get_max_bet()
	if(!bet)
		if(max_bet)
			to_chat(user, span_notice("The jackpot holds [jackpot] amna. [src] takes bets of 1 to [max_bet] amna."))
		else
			to_chat(user, span_warning("The jackpot holds [jackpot] amna, but the house has no coin to cover a bet."))
		return
	if(bet > max_bet)
		say("The house cannot cover a bet of [bet] amna. Take some coins back.")
		return
	start_spin(user)

/obj/structure/fake_machine/slotmachine/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	. = SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(spinning)
		to_chat(user, span_warning("The reels are still turning."))
		return
	if(bet && bet_owner?.resolve() == user)
		to_chat(user, span_notice("I take my [bet] amna back out of [src]."))
		give_coins(bet, user)
		clear_bet()
		return
	if(can_manage(user))
		INVOKE_ASYNC(src, PROC_REF(manage), user)
		return
	to_chat(user, span_warning("I have no coins in [src]."))

/// TRUE if the coins in the machine belong to this user or to nobody. Coins left by a player who walked away fall out.
/obj/structure/fake_machine/slotmachine/proc/bet_is_free_for(mob/user)
	if(!bet)
		return TRUE
	var/mob/better = bet_owner?.resolve()
	if(better == user)
		return TRUE
	if(!QDELETED(better) && (better.Adjacent(src) || world.time < bet_touched_at + SLOTMACHINE_BET_ABANDON_TIME))
		return FALSE
	visible_message(span_notice("[src] spits out [bet] amna someone left in it."))
	give_coins(bet)
	clear_bet()
	return TRUE

/obj/structure/fake_machine/slotmachine/proc/clear_bet()
	bet = 0
	bet_owner = null

/obj/structure/fake_machine/slotmachine/proc/start_spin(mob/living/user)
	var/fortune_total = 10
	var/natural = null
	if(isliving(user))
		var/die = rand(1, 20)
		fortune_total = die + stat_roll_modifier(user.get_stat(STATKEY_LCK)) + user.get_roll_trait_effect(STATKEY_LCK)
		natural = natural_roll_outcome(die)

	var/list/result = roll_reels(fortune_total, natural)
	var/symbol = (result[1] == result[2] && result[2] == result[3]) ? result[1] : null

	// The outcome and the money are settled now; the reels only reveal it.
	var/wager = bet
	clear_bet()
	settle_spin(wager, symbol)

	spinner = WEAKREF(user)
	spinning = TRUE
	lever_down = TRUE
	for(var/i in 1 to length(reels))
		reels[i] = "spin"
	update_appearance()
	add_fingerprint(user)
	say("[wager] amna on the reels. Tymora watch over you!")
	playsound(src, 'sound/misc/letsgogambling.ogg', 50, TRUE)
	for(var/i in 1 to length(result))
		addtimer(CALLBACK(src, PROC_REF(stop_reel), i, result[i]), SLOTMACHINE_REEL_DELAY * i)
	addtimer(CALLBACK(src, PROC_REF(finish_spin), fortune_total, natural, symbol), SLOTMACHINE_REEL_DELAY * length(result) + 0.5 SECONDS)

/// Takes the wager into the cashbox and jackpot, and sets aside the prize for a three of a kind of symbol.
/obj/structure/fake_machine/slotmachine/proc/settle_spin(wager, symbol)
	var/jackpot_cut = floor(wager * SLOTMACHINE_JACKPOT_CUT / 100)
	jackpot += jackpot_cut
	cashbox += wager - jackpot_cut
	total_wagered += wager
	if(!symbol)
		return
	pending_prize = take_prize(wager * payouts[symbol])
	if(symbol == "Seven")
		var/pot_prize = floor(jackpot * wager / SLOTMACHINE_MAX_BET)
		jackpot -= pot_prize
		pending_prize += pot_prize

/**
 * Rolls three reels. Each reel after the first repeats the one before it often enough that, over many spins,
 * the machine pays back its payout rate, shifted one percent for each point of the player's fortune roll above
 * or below the average of 10.5.
 */
/obj/structure/fake_machine/slotmachine/proc/roll_reels(fortune_total, natural)
	var/target = (payout_rate + fortune_total - 10.5) / 100
	if(natural == TRUE)
		target += 0.1
	else if(natural == FALSE)
		target -= 0.1
	var/symbol_count = length(payouts)
	var/payout_sum = 0
	for(var/symbol in payouts)
		payout_sum += payouts[symbol]
	// Three of one symbol comes up with chance repeat^2 / symbol_count, so a spin returns on average
	// the jackpot cut plus repeat^2 * payout_sum / symbol_count.
	var/repeat = sqrt(max(target - SLOTMACHINE_JACKPOT_CUT / 100, 0) * symbol_count / payout_sum)
	// A reel repeats on purpose with this chance, and by luck one time in symbol_count otherwise.
	var/forced_chance = clamp((repeat - 1 / symbol_count) / (1 - 1 / symbol_count), 0, 1) * 100
	var/list/result = list()
	var/previous
	for(var/i in 1 to 3)
		var/symbol = (previous && prob(forced_chance)) ? previous : pick(payouts)
		result += symbol
		previous = symbol
	return result

/obj/structure/fake_machine/slotmachine/proc/stop_reel(index, symbol)
	reels[index] = symbol
	lever_down = FALSE
	update_appearance()
	visible_message(span_notice("The reel stops at... [symbol]!"))
	playsound(src, 'modular_rmh/sound/machines/ping.ogg', 50, TRUE)

/obj/structure/fake_machine/slotmachine/proc/finish_spin(fortune_total, natural, symbol)
	if(!spinning)
		return
	spinning = FALSE
	var/mob/living/player = spinner?.resolve()
	spinner = null
	var/prize = pending_prize
	pending_prize = 0
	if(prize)
		total_paid += prize
		playsound(src, 'modular_rmh/sound/machines/jackpot.ogg', 50, TRUE)
		say(win_message(prize, fortune_total, natural, symbol))
		give_coins(prize, player)
	else
		playsound(src, 'sound/misc/machineno.ogg', 50, TRUE)
		say(lose_message(fortune_total, natural))
	bank_excess()

/obj/structure/fake_machine/slotmachine/proc/win_message(prize, fortune_total, natural, symbol)
	if(symbol == "Seven")
		if(natural == TRUE)
			return "JACKPOT! Tymora herself spins the reels for you! [prize] amna!"
		if(fortune_total >= 18)
			return "JACKPOT! Fortune smiles so brightly the machine nearly bursts! [prize] amna!"
		if(fortune_total <= 6)
			return "JACKPOT! Even the unluckiest dog can find a bone. [prize] amna!"
		return "JACKPOT! [prize] amna!"
	if(natural == TRUE)
		return "Tymora herself spins the reels for you! [prize] amna!"
	if(fortune_total >= 16)
		return "Tymora favors you! [prize] amna!"
	if(fortune_total >= 12)
		return "Lady Luck nods. [prize] amna!"
	if(fortune_total <= 5)
		return "Somehow... you still won [prize] amna. A miracle."
	return "Three of a kind! [prize] amna!"

/obj/structure/fake_machine/slotmachine/proc/lose_message(fortune_total, natural)
	if(natural == FALSE)
		return "The reels spit in your face. Better luck never."
	if(fortune_total <= 4)
		return "Your fortune is a dry well. Sorry..."
	if(fortune_total <= 8)
		return "The odds were never in your favor. Maybe next time."
	if(fortune_total >= 16)
		return "Even strong fortune couldn't force these reels. Cruel."
	return "Sorry, maybe next time."

/// The largest bet the machine can cover with its cashbox and its house.
/obj/structure/fake_machine/slotmachine/proc/get_max_bet()
	return clamp(floor((cashbox + get_house_reserve()) / SLOTMACHINE_TOP_MULTIPLIER), 0, SLOTMACHINE_MAX_BET)

/// The merchant's own GOLDFACE, whose budget is the guild's till.
/obj/structure/fake_machine/slotmachine/proc/get_guild_till()
	for(var/obj/structure/fake_machine/merchantvend/vendor as anything in GLOB.goldface_vendors)
		if(!vendor.is_public)
			return vendor
	return null

/obj/structure/fake_machine/slotmachine/proc/get_owner()
	var/datum/mind/mind = owner_mind?.resolve()
	var/mob/living/carbon/human/owner = mind?.current
	if(!istype(owner) || QDELETED(owner))
		return null
	return owner

/// Coins the house can put toward prizes beyond the cashbox.
/obj/structure/fake_machine/slotmachine/proc/get_house_reserve()
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			var/obj/structure/fake_machine/merchantvend/till = get_guild_till()
			return till ? max(till.budget, 0) : 0
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			var/mob/living/carbon/human/owner = get_owner()
			if(!owner)
				return 0
			var/account_key = SStreasury.resolve_bank_account_key(owner)
			if(!(account_key in SStreasury.bank_accounts))
				return 0
			return max(0, min(SStreasury.bank_accounts[account_key], SStreasury.treasury_value))
	return 0

/// Moves coins from the cashbox to the house. Returns TRUE if the house took them.
/obj/structure/fake_machine/slotmachine/proc/deposit_to_house(amount)
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			var/obj/structure/fake_machine/merchantvend/till = get_guild_till()
			if(!till)
				return FALSE
			till.budget += amount
			return TRUE
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			var/mob/living/carbon/human/owner = get_owner()
			return owner && islist(SStreasury.generate_money_account(amount, owner))
	return FALSE

/// Takes coins from the house. Returns TRUE if the house had them.
/obj/structure/fake_machine/slotmachine/proc/withdraw_from_house(amount)
	if(amount > get_house_reserve())
		return FALSE
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			var/obj/structure/fake_machine/merchantvend/till = get_guild_till()
			till.budget -= amount
			return TRUE
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			return SStreasury.withdraw_money_account(amount, get_owner())
	return FALSE

/// Takes a prize from the cashbox, then from the house. Returns how much it got.
/obj/structure/fake_machine/slotmachine/proc/take_prize(amount)
	var/from_cashbox = min(cashbox, amount)
	cashbox -= from_cashbox
	var/rest = amount - from_cashbox
	if(rest && !withdraw_from_house(rest))
		return from_cashbox
	return amount

/// Sends the cashbox's coins above the float to the house, so the house collects the takings in large sums.
/obj/structure/fake_machine/slotmachine/proc/bank_excess()
	if(cashbox <= SLOTMACHINE_FLOAT * 2)
		return
	var/amount = cashbox - SLOTMACHINE_FLOAT
	if(deposit_to_house(amount))
		cashbox -= amount

/obj/structure/fake_machine/slotmachine/proc/can_manage(mob/user)
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			var/mob/living/carbon/human/human_user = user
			return istype(human_user) && human_user.job && istype(SSjob.GetJob(human_user.job), /datum/job/waterdeep_banker)
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			return user.mind && user.mind == owner_mind?.resolve()
		if(SLOTMACHINE_HOUSE_CASHBOX)
			return lock_check(TRUE) && !locked()
	return FALSE

/obj/structure/fake_machine/slotmachine/proc/house_summary()
	switch(house)
		if(SLOTMACHINE_HOUSE_GUILD)
			var/obj/structure/fake_machine/merchantvend/till = get_guild_till()
			return till ? "The guild till holds [till.budget] amna." : "There is no guild till to draw on."
		if(SLOTMACHINE_HOUSE_ACCOUNT)
			return get_owner() ? "The bank can cover [get_house_reserve()] amna." : "The owner's account cannot be reached."
	return "Nothing but the cashbox covers the prizes."

/obj/structure/fake_machine/slotmachine/proc/manage(mob/living/user)
	var/list/options = list(
		"Set the payout rate ([payout_rate]%)" = "rate",
		"Take coins from the cashbox ([cashbox] amna)" = "take",
		"Put the coins I hold into the cashbox" = "give",
		"Put the coins I hold into the jackpot" = "fund",
		"Move coins from the cashbox into the jackpot" = "move",
	)
	var/summary = "The cashbox holds [cashbox] amna and the jackpot [jackpot] amna. [house_summary()] Taken in: [total_wagered] amna. Paid out: [total_paid] amna."
	var/choice = tgui_input_list(user, summary, capitalize(name), options)
	if(!choice || !can_still_manage(user))
		return
	switch(options[choice])
		if("rate")
			var/new_rate = tgui_input_number(user, "How much of what it takes should [src] pay back, in percent? A lower rate keeps more for the house.", "Payout rate", payout_rate, SLOTMACHINE_RATE_MAX, SLOTMACHINE_RATE_MIN)
			if(isnull(new_rate) || !can_still_manage(user))
				return
			payout_rate = clamp(round(new_rate), SLOTMACHINE_RATE_MIN, SLOTMACHINE_RATE_MAX)
			to_chat(user, span_notice("I set [src] to pay back about [payout_rate]%."))
		if("take")
			if(!cashbox)
				to_chat(user, span_warning("The cashbox is empty."))
				return
			var/amount = tgui_input_number(user, "How many amna to take? The cashbox holds [cashbox].", "Cashbox", cashbox, cashbox, 0)
			if(!amount || !can_still_manage(user))
				return
			amount = min(round(amount), cashbox)
			cashbox -= amount
			give_coins(amount, user)
			to_chat(user, span_notice("I take [amount] amna from the cashbox of [src]."))
		if("give")
			var/value = take_held_coins(user)
			if(!value)
				to_chat(user, span_warning("I need to hold the realm's coin."))
				return
			cashbox += value
			to_chat(user, span_notice("I put [value] amna into the cashbox of [src]."))
		if("fund")
			var/value = take_held_coins(user)
			if(!value)
				to_chat(user, span_warning("I need to hold the realm's coin."))
				return
			add_to_jackpot(value)
			to_chat(user, span_notice("I put [value] amna into the jackpot of [src]. Only Three Sevens will take it out again."))
		if("move")
			if(!cashbox)
				to_chat(user, span_warning("The cashbox is empty."))
				return
			var/amount = tgui_input_number(user, "How many amna to move from the cashbox into the jackpot? Only Three Sevens will take them out again.", "Jackpot", cashbox, cashbox, 0)
			if(!amount || !can_still_manage(user))
				return
			amount = min(round(amount), cashbox)
			cashbox -= amount
			add_to_jackpot(amount)
			to_chat(user, span_notice("I move [amount] amna from the cashbox of [src] into its jackpot."))

/// Takes the realm's coin from the user's hands. Returns its value, or 0 if they hold none.
/obj/structure/fake_machine/slotmachine/proc/take_held_coins(mob/living/user)
	var/obj/item/coin/coins = user.get_active_held_item()
	if(!istype(coins) || !is_type_in_typecache(coins, accepted_coins))
		coins = user.get_inactive_held_item()
	if(!istype(coins) || !is_type_in_typecache(coins, accepted_coins))
		return 0
	var/value = coins.get_real_price()
	qdel(coins)
	return value

/obj/structure/fake_machine/slotmachine/proc/add_to_jackpot(amount)
	if(amount <= 0)
		return
	jackpot += amount
	say("The jackpot rises to [jackpot] amna!")

/obj/structure/fake_machine/slotmachine/proc/can_still_manage(mob/living/user)
	return !QDELETED(src) && !QDELETED(user) && user.Adjacent(src) && can_manage(user)

/// Pays coins out of the machine, into the receiver's hands if they stand at it.
/obj/structure/fake_machine/slotmachine/proc/give_coins(amount, mob/living/receiver)
	var/turf/drop_turf = get_turf(src)
	if(amount <= 0 || !drop_turf)
		return
	var/hand_over = isliving(receiver) && !QDELETED(receiver) && receiver.Adjacent(src)
	for(var/coin_type in coin_values)
		var/value = coin_values[coin_type]
		var/count = floor(amount / value)
		amount -= count * value
		while(count > 0)
			var/stack = min(count, SLOTMACHINE_COIN_STACK)
			count -= stack
			var/obj/item/coin/coins = new coin_type(drop_turf, stack)
			if(hand_over)
				receiver.put_in_hands(coins)

/obj/item/key/slotmachine
	name = "slot machine key"
	desc = "A small brass key for the cashbox of a slot machine."

/datum/blueprint_recipe/engineering/slotmachine
	name = "slot machine"
	desc = "A game of chance. Its takings go to its builder's bank account; without one, they stay in a cashbox opened by the key it comes with."
	result_type = /obj/structure/fake_machine/slotmachine
	required_materials = list(
		/obj/item/natural/wood/plank = 2,
		/obj/item/ingot/iron = 2,
		/obj/item/gear/metal = 2,
	)
	craftdiff = 3

#undef SLOTMACHINE_MAX_BET
#undef SLOTMACHINE_TOP_MULTIPLIER
#undef SLOTMACHINE_JACKPOT_CUT
#undef SLOTMACHINE_RATE_MIN
#undef SLOTMACHINE_RATE_MAX
#undef SLOTMACHINE_RATE_DEFAULT
#undef SLOTMACHINE_FLOAT
#undef SLOTMACHINE_BET_ABANDON_TIME
#undef SLOTMACHINE_COIN_STACK
#undef SLOTMACHINE_REEL_DELAY
#undef SLOTMACHINE_HOUSE_GUILD
#undef SLOTMACHINE_HOUSE_ACCOUNT
#undef SLOTMACHINE_HOUSE_CASHBOX
