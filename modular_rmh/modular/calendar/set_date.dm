/client/proc/cmd_admin_set_ic_date()
	set category = "Debug"
	set name = "Set IC Date"
	set desc = "Moves the calendar date to a chosen month and day. The date keeps advancing from there."

	if(!check_rights(R_DEBUG))
		return

	var/choice = alert(src, "Current date: [get_ic_date_as_string()]", "Set IC Date", "Set Custom Date", "Clear Override", "Cancel")

	if(choice == "Clear Override")
		if(!GLOB.date_override_enabled)
			to_chat(src, span_notice("No date override is set."))
			return
		GLOB.date_override_enabled = FALSE
		GLOB.date_override_offset = 0
		SSParticleWeather.update_seasonal_forecast()
		log_admin("[key_name(usr)] cleared the IC date override.")
		message_admins(span_adminnotice("[key_name_admin(usr)] cleared the IC date override. Date is now: [get_ic_date_as_string()]"))
		SSblackbox.record_feedback("tally", "admin_verb", 1, "Set IC Date - Clear")
		return

	if(choice != "Set Custom Date")
		return

	var/list/month_names = list()
	for(var/month in 1 to CALENDAR_MONTHS_PER_YEAR)
		var/festival_day = get_festival_day_name(month)
		month_names["[month] - [get_month_number_to_text(month)] ([get_season_phase_from_month(month)] [get_season_from_month(month)])[festival_day ? ", then [festival_day]" : ""]"] = month

	var/month_choice = input(src, "Select the month:", "Set IC Date - Month") as null|anything in month_names
	if(!month_choice)
		return
	var/target_month = month_names[month_choice]

	var/target_festival = get_festival_day_name(target_month)
	var/day_prompt = "Enter the day of the month (1-[CALENDAR_DAYS_IN_MONTH])"
	if(target_festival)
		day_prompt += ", or [CALENDAR_FESTIVAL_DAY] for [target_festival]"
	var/target_day = input(src, "[day_prompt]:", "Set IC Date - Day", 1) as null|num
	if(isnull(target_day))
		return
	target_day = clamp(round(target_day), 1, get_days_in_month(target_month))

	// Offset from the unshifted date of today to the chosen day of the year.
	var/offset = get_day_of_year(target_month, target_day) - get_unshifted_day_of_year(get_round_day_number())

	GLOB.date_override_enabled = TRUE
	GLOB.date_override_offset = offset
	SSParticleWeather.update_seasonal_forecast()

	log_admin("[key_name(usr)] set the IC date override to [get_day_and_month_text(target_day, target_month)] (offset: [offset] days).")
	message_admins(span_adminnotice("[key_name_admin(usr)] set the IC date. New date: [get_ic_date_as_string()]"))
	to_chat(src, span_notice("The date will advance normally from here as days pass."))
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set IC Date")
