/// A festival that recurs on the same days of the same month every year. A festival day between months is day 31 of the month before it.
/datum/calendar_event
	var/id
	var/calendar_system = "harptos"
	var/recur_month
	var/recur_day
	var/duration_days = 1
	var/title
	var/desc
	/// Announced on every day of the festival that has no line in reminders.
	var/reminder
	/// One announcement per festival day, in order.
	var/list/reminders
	var/color_tag = "#7c5b10"

/// Fills the festival from one decoded JSON entry. Returns TRUE if the result is valid.
/datum/calendar_event/proc/load_from_list(list/entry)
	if(!islist(entry))
		return FALSE
	id = entry["id"]
	if(entry["calendar_system"])
		calendar_system = entry["calendar_system"]
	recur_month = text2num("[entry["recur_month"]]")
	recur_day = text2num("[entry["recur_day"]]")
	if(!isnull(entry["duration_days"]))
		duration_days = text2num("[entry["duration_days"]]")
	title = entry["title"]
	desc = entry["desc"]
	if(entry["reminder"])
		reminder = entry["reminder"]
	if(islist(entry["reminders"]))
		reminders = entry["reminders"]
	if(entry["color_tag"])
		color_tag = entry["color_tag"]
	return is_valid()

/// The festival needs an id and a title, and all its days must fall inside its month or on the festival day after it.
/datum/calendar_event/proc/is_valid()
	if(!istext(id) || !length(id) || !istext(title) || !length(title))
		return FALSE
	if(!isnum(recur_month) || recur_month != round(recur_month) || recur_month < 1 || recur_month > CALENDAR_MONTHS_PER_YEAR)
		return FALSE
	if(!isnum(recur_day) || recur_day != round(recur_day) || recur_day < 1 || recur_day > get_days_in_month(recur_month))
		return FALSE
	if(!isnum(duration_days) || duration_days != round(duration_days) || duration_days < 1)
		return FALSE
	if(recur_day + duration_days - 1 > get_days_in_month(recur_month))
		return FALSE
	return TRUE

/datum/calendar_event/proc/covers_day(month, day)
	if(month != recur_month)
		return FALSE
	return day >= recur_day && day < recur_day + duration_days

/// Which day of the festival the date is, starting at 1, or 0 if the festival does not cover it.
/datum/calendar_event/proc/day_index(month, day)
	if(!covers_day(month, day))
		return 0
	return day - recur_day + 1

/// The announcement for the date: its line in reminders if there is one, else reminder. Null outside the festival.
/datum/calendar_event/proc/get_reminder_for_day(month, day)
	var/index = day_index(month, day)
	if(!index)
		return null
	if(length(reminders) >= index && reminders[index])
		return reminders[index]
	return reminder

/datum/calendar_event/proc/to_ui_list()
	return list(
		"id" = id,
		"calendar_system" = calendar_system,
		"month" = recur_month,
		"day" = recur_day,
		"duration_days" = duration_days,
		"title" = title,
		"desc" = desc,
		"color_tag" = color_tag,
	)
