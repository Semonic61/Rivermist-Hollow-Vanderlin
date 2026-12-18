/// Announces every festival held today over the SCOM, with the day of the festival and its reminder.
/proc/calendar_announce_dawn()
	set waitfor = FALSE
	var/list/parts = resolve_ic_date_parts(get_round_day_number())
	var/day = parts[1]
	var/month = parts[2]
	for(var/datum/calendar_event/event as anything in get_calendar_events_for_day(month, day))
		var/line
		if(event.duration_days > 1)
			line = "The [get_event_day_ordinal(event.day_index(month, day))] day of [event.title]."
		else
			line = "This day is [event.title]."
		var/reminder_line = event.get_reminder_for_day(month, day)
		if(reminder_line)
			line += " [reminder_line]"
		scom_announce(line)
