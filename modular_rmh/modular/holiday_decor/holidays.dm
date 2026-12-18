/// Holiday id to its /datum/decor_holiday.
GLOBAL_LIST_INIT(decor_holidays, init_decor_holidays())
/// Set by the admin verb until the world restarts: HOLIDAY_DECOR_AUTO, HOLIDAY_DECOR_OFF or a holiday id. Null follows the config.
GLOBAL_VAR(holiday_decor_override)
/// Every holiday marker in the world.
GLOBAL_LIST_EMPTY(holiday_decor_markers)

/// A stretch of real-world days during which the map's holiday markers show their decorations.
/datum/decor_holiday
	/// Short name used by markers, the config and the admin verb.
	var/id
	/// Name shown to admins.
	var/name
	/// Shown to everyone when the game starts during the holiday. Null shows nothing.
	var/greeting
	var/begin_month
	var/begin_day
	var/end_month
	var/end_day

/// Whether a real-world day falls inside the holiday. The stretch may run over the new year.
/datum/decor_holiday/proc/covers_date(month, day)
	var/date = month * 100 + day
	var/first = begin_month * 100 + begin_day
	var/last = end_month * 100 + end_day
	if(first <= last)
		return date >= first && date <= last
	return date >= first || date <= last

/datum/decor_holiday/winter
	id = DECOR_HOLIDAY_WINTER
	name = "Winter holidays"
	greeting = "Happy winter holidays!"
	begin_month = 12
	begin_day = 20
	end_month = 1
	end_day = 7

/proc/init_decor_holidays()
	. = list()
	for(var/holiday_type in subtypesof(/datum/decor_holiday))
		var/datum/decor_holiday/holiday = new holiday_type()
		.[holiday.id] = holiday

/// HOLIDAY_DECOR_AUTO, HOLIDAY_DECOR_OFF or the id of a holiday forced on. The admin's choice wins over the config.
/proc/get_holiday_decor_mode()
	var/mode = GLOB.holiday_decor_override || LOWER_TEXT(CONFIG_GET(string/holiday_decor))
	if(mode == HOLIDAY_DECOR_OFF || GLOB.decor_holidays[mode])
		return mode
	return HOLIDAY_DECOR_AUTO

/// Whether the markers of a holiday show their decorations now.
/proc/is_decor_holiday_active(id)
	var/mode = get_holiday_decor_mode()
	if(mode != HOLIDAY_DECOR_AUTO)
		return mode == id
	var/datum/decor_holiday/holiday = GLOB.decor_holidays[id]
	return holiday ? holiday.covers_date(get_real_month(), get_real_day()) : FALSE

/// Greetings of the holidays that run now.
/proc/get_decor_holiday_greetings()
	. = list()
	for(var/id in GLOB.decor_holidays)
		var/datum/decor_holiday/holiday = GLOB.decor_holidays[id]
		if(holiday.greeting && is_decor_holiday_active(id))
			. += holiday.greeting

/// Greets everyone with the holidays that run now. Called once, as the game starts.
/proc/greet_decor_holidays()
	for(var/greeting in get_decor_holiday_greetings())
		to_chat(world, span_purple("<b>[greeting]</b>"))

/// Has every marker put its decoration up or take it down, and every object with a holiday look redraw, to match the holidays that run now.
/proc/refresh_holiday_decor()
	for(var/obj/effect/abstract/holiday_decor/marker as anything in GLOB.holiday_decor_markers)
		marker.refresh()
		CHECK_TICK
	for(var/obj/dressed as anything in GLOB.holiday_look_objects)
		dressed.update_appearance(UPDATE_ICON)
		CHECK_TICK

/client/proc/cmd_admin_set_holiday_decor()
	set category = "GameMaster"
	set name = "Set Holiday Decorations"
	set desc = "Puts up or takes down the decorations of the map's holiday markers until the world restarts."

	if(!holder)
		return
	var/list/modes = list("By the real date" = HOLIDAY_DECOR_AUTO, "None" = HOLIDAY_DECOR_OFF)
	for(var/id in GLOB.decor_holidays)
		var/datum/decor_holiday/holiday = GLOB.decor_holidays[id]
		modes["[holiday.name] ([holiday.begin_day].[holiday.begin_month] to [holiday.end_day].[holiday.end_month])"] = id
	var/choice = browser_input_list(src, "Which holiday decorations should stand?", "Holiday Decorations", modes)
	if(!choice || !holder)
		return
	GLOB.holiday_decor_override = modes[choice]
	refresh_holiday_decor()

	var/standing = 0
	for(var/obj/effect/abstract/holiday_decor/marker as anything in GLOB.holiday_decor_markers)
		if(marker.decoration)
			standing++
	log_admin("[key_name(usr)] set the holiday decorations to: [choice].")
	message_admins(span_adminnotice("[key_name_admin(usr)] set the holiday decorations to: [choice]. [standing] of [length(GLOB.holiday_decor_markers)] markers show a decoration."))
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set Holiday Decorations")
