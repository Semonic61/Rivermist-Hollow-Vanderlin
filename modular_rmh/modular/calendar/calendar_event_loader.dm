#define CALENDAR_EVENTS_FILE "strings/calendar_events.json"

/// Festivals read from the calendar file. Null until get_calendar_events() first runs.
GLOBAL_LIST(calendar_events)

/// The loaded festivals. Reads the calendar file on the first call.
/proc/get_calendar_events()
	if(isnull(GLOB.calendar_events))
		GLOB.calendar_events = load_calendar_events()
	return GLOB.calendar_events

/// Reads the calendar file and returns its valid festivals. Invalid entries and repeated ids are logged and skipped.
/proc/load_calendar_events()
	var/list/events = list()
	if(!fexists(CALENDAR_EVENTS_FILE))
		log_world("Calendar: no festival file at [CALENDAR_EVENTS_FILE].")
		return events
	var/list/parsed = safe_json_decode(file2text(CALENDAR_EVENTS_FILE))
	if(!islist(parsed))
		log_world("Calendar: could not parse [CALENDAR_EVENTS_FILE].")
		return events
	var/list/seen_ids = list()
	var/entry_number = 0
	for(var/entry in parsed)
		entry_number++
		var/datum/calendar_event/event = new
		if(!event.load_from_list(entry))
			log_world("Calendar: skipped invalid festival entry [entry_number] (id: [event.id || "none"]).")
			qdel(event)
			continue
		if(seen_ids[event.id])
			log_world("Calendar: skipped festival entry [entry_number], id '[event.id]' is already used.")
			qdel(event)
			continue
		seen_ids[event.id] = TRUE
		events += event
	return events

/proc/get_calendar_events_for_month(month_number)
	var/list/matches = list()
	for(var/datum/calendar_event/event as anything in get_calendar_events())
		if(event.recur_month == month_number)
			matches += event
	return matches

/proc/get_calendar_events_for_day(month_number, day_of_month)
	var/list/matches = list()
	for(var/datum/calendar_event/event as anything in get_calendar_events())
		if(event.covers_day(month_number, day_of_month))
			matches += event
	return matches

/// Titles of the festivals held today.
/proc/get_active_calendar_event_titles()
	var/list/parts = resolve_ic_date_parts(get_round_day_number())
	var/list/titles = list()
	for(var/datum/calendar_event/event as anything in get_calendar_events_for_day(parts[2], parts[1]))
		titles += event.title
	return titles

/// "first" to "tenth" for 1 to 10, then "11th", "12th", "21st" and so on.
/proc/get_event_day_ordinal(index)
	var/static/list/ordinals = list(
		"first", "second", "third", "fourth", "fifth",
		"sixth", "seventh", "eighth", "ninth", "tenth",
	)
	if(index >= 1 && index <= length(ordinals))
		return ordinals[index]
	var/suffix = "th"
	var/last_two = MODULUS(index, 100)
	if(last_two < 11 || last_two > 13)
		switch(MODULUS(index, 10))
			if(1)
				suffix = "st"
			if(2)
				suffix = "nd"
			if(3)
				suffix = "rd"
	return "[index][suffix]"

#undef CALENDAR_EVENTS_FILE
