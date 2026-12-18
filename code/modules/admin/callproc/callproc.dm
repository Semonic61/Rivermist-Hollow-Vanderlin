/client/proc/callproc()
	set category = "Debug.Core"
	set name = "Advanced ProcCall"
	set waitfor = FALSE
	callproc_blocking()

/client/proc/callproc_blocking(list/get_retval)
	if(!check_rights(R_DEBUG))
		return

	var/datum/target
	var/targetselected = FALSE
	var/returnval

	switch(alert("Proc owned by something?",,"Yes","No"))
		if("Yes")
			targetselected = TRUE
			var/list/value = vv_get_value(default_class = VV_ATOM_REFERENCE, classes = list(VV_ATOM_REFERENCE, VV_DATUM_REFERENCE, VV_MOB_REFERENCE, VV_CLIENT, VV_MARKED_DATUM, VV_TEXT_LOCATE, VV_PROCCALL_RETVAL))
			if (!value["class"] || !value["value"])
				return
			target = value["value"]
			if(!istype(target))
				to_chat(usr, "<span class='danger'>Invalid target.</span>")
				return
		if("No")
			target = null
			targetselected = FALSE

	var/procpath = input("Proc path, eg: /proc/fake_blood","Path:", null) as text|null
	if(!procpath)
		return

	//strip away everything but the proc name
	var/list/proclist = splittext(procpath, "/")
	if (!length(proclist))
		return

	var/procname = proclist[proclist.len]
	var/proctype = ("verb" in proclist) ? "verb" :"proc"

	if(targetselected)
		if(!hascall(target, procname))
			to_chat(usr, "<span class='warning'>Error: callproc(): type [target.type] has no [proctype] named [procpath].</span>")
			return
	else
		procpath = "/[proctype]/[procname]"
		if(!text2path(procpath))
			to_chat(usr, "<span class='warning'>Error: callproc(): [procpath] does not exist.</span>")
			return

	var/list/lst = get_callproc_args()
	if(!lst)
		return

	if(targetselected)
		if(!target)
			to_chat(usr, "<font color='red'>Error: callproc(): owner of proc no longer exists.</font>")
			return
		var/msg = "[key_name(src)] called [target]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"]."
		log_admin(msg)
		message_admins(msg)				//Proccall announce removed.
		admin_ticket_log(target, msg)
		returnval = WrapAdminProcCall(target, procname, lst) // Pass the lst as an argument list to the proc
	else
		//this currently has no hascall protection. wasn't able to get it working.
		log_admin("[key_name(src)] called [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].")
		message_admins("[key_name(src)] called [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].")			//Proccall announce removed.
		returnval = WrapAdminProcCall(GLOBAL_PROC, procname, lst) // Pass the lst as an argument list to the proc
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Advanced ProcCall") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
	if(get_retval)
		get_retval += returnval
	. = get_callproc_returnval(returnval, procname)
	if(.)
		to_chat(usr, .)

GLOBAL_VAR(AdminProcrequester)
GLOBAL_PROTECT(AdminProcrequester)
GLOBAL_VAR_INIT(AdminProcCallCount, 0)
GLOBAL_PROTECT(AdminProcCallCount)
GLOBAL_VAR(LastAdminCalledTargetRef)
GLOBAL_PROTECT(LastAdminCalledTargetRef)
GLOBAL_VAR(LastAdminCalledTarget)
GLOBAL_PROTECT(LastAdminCalledTarget)
GLOBAL_VAR(LastAdminCalledProc)
GLOBAL_PROTECT(LastAdminCalledProc)

/// TRUE if a callback sits anywhere in the argument list, nested lists and keys included.
/proc/admin_proc_arguments_have_callback(list/arguments)
	if(!length(arguments))
		return FALSE
	var/list/pending = list(arguments)
	var/list/seen = list()
	seen[arguments] = TRUE
	for(var/index = 1; index <= length(pending); index++)
		var/list/current = pending[index]
		for(var/key in current)
			var/value = IS_VALID_ASSOC_KEY(key) ? current[key] : null
			if(istype(key, /datum/callback) || istype(value, /datum/callback))
				return TRUE
			if(islist(key) && !seen[key])
				seen[key] = TRUE
				pending += list(key)
			if(islist(value) && !seen[value])
				seen[value] = TRUE
				pending += list(value)
	return FALSE

/// Runs a proc for an admin tool (proccall, SDQL, the console) with admin-call protections.
/// Callbacks are refused: a stored callback runs later, outside these checks.
/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	var/static/list/restricted_global_procs = list("___callbacknew", "___callbackvarset")
	var/proc_text = "[procname]"
	var/proc_name = copytext(proc_text, findlasttext(proc_text, "/") + 1)
	var/lower_proc_name = LOWER_TEXT(proc_name)
	if(target == GLOBAL_PROC && (lower_proc_name in restricted_global_procs))
		to_chat(usr, span_warning("Calling [html_encode(proc_name)]() from admin tools is not allowed."))
		return
	if(target && lower_proc_name == "del")
		to_chat(usr, span_warning("Calling Del() is not allowed."))
		return

	if(target != GLOBAL_PROC && !target.CanProcCall(proc_name))
		to_chat(usr, span_warning("Proccall on [target.type]/proc/[html_encode(proc_name)] is disallowed!"))
		return
	if(admin_proc_arguments_have_callback(arguments))
		to_chat(usr, span_warning("Callbacks can't be passed as arguments to an admin proccall."))
		return
	var/current_requester = GLOB.AdminProcrequester
	var/ckey = usr?.client?.ckey || current_requester
	if(!ckey)
		return
	if(current_requester && current_requester != ckey)
		to_chat(usr, span_adminnotice("Another set of admin called procs are still running. Try again later."))
		return
	GLOB.LastAdminCalledProc = proc_name
	if(target != GLOBAL_PROC)
		GLOB.LastAdminCalledTargetRef = REF(target)
	GLOB.AdminProcrequester = ckey
	++GLOB.AdminProcCallCount
	// A runtime in the called proc must still release the requester.
	var/exception/call_error
	try
		. = world.WrapAdminProcCall(target, target == GLOBAL_PROC ? proc_name : procname, arguments)
	catch(var/exception/error)
		call_error = error
	if(--GLOB.AdminProcCallCount == 0)
		GLOB.AdminProcrequester = null
	if(call_error)
		throw call_error

//adv proc call this, ya nerds
/world/proc/WrapAdminProcCall(datum/target, procname, list/arguments)
	if(target == GLOBAL_PROC)
		return call("/proc/[procname]")(arglist(arguments))
	else if(target != world)
		return call(target, procname)(arglist(arguments))
	else
		log_admin("[key_name(usr)] attempted to call world/proc/[procname] with arguments: [english_list(arguments)]")

/// TRUE inside an admin proccall made by usr.
/// include_unattributed also returns TRUE when usr has no client and any admin proccall is running.
/proc/IsAdminAdvancedProcCall(include_unattributed = FALSE)
#ifdef TESTING
	return FALSE
#else
	if(usr?.client)
		return GLOB.AdminProcrequester == usr.client.ckey
	return include_unattributed && GLOB.AdminProcCallCount > 0
#endif

/client/proc/callproc_datum(datum/A as null|area|mob|obj|turf)
	set category = "Debug.Core"
	set name = "Atom ProcCall"
	set popup_menu = FALSE // reached through the Admin.../GM.../Debug... right-click entries
	set waitfor = 0

	if(!check_rights(R_DEBUG))
		return

	var/procname = input("Proc name, eg: fake_blood","Proc:", null) as text|null
	if(!procname)
		return
	if(!hascall(A,procname))
		to_chat(usr, "<font color='red'>Error: callproc_datum(): type [A.type] has no proc named [procname].</font>")
		return
	var/list/lst = get_callproc_args()
	if(!lst)
		return

	if(!A || !IsValidSrc(A))
		to_chat(usr, "<span class='warning'>Error: callproc_datum(): owner of proc no longer exists.</span>")
		return
	log_admin("[key_name(src)] called [A]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"].")
	var/msg = "[key_name(src)] called [A]'s [procname]() with [lst.len ? "the arguments [list2params(lst)]":"no arguments"]."
	message_admins(msg)
	admin_ticket_log(A, msg)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Atom ProcCall") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

	var/returnval = WrapAdminProcCall(A, procname, lst) // Pass the lst as an argument list to the proc
	. = get_callproc_returnval(returnval,procname)
	if(.)
		to_chat(usr, .)

/client/proc/get_callproc_args()
	var/argnum = input("Number of arguments","Number:",0) as num|null
	if(isnull(argnum))
		return

	. = list()
	var/list/named_args = list()
	while(argnum--)
		var/named_arg = input("Leave blank for positional argument. Positional arguments will be considered as if they were added first.", "Named argument") as text|null
		var/value = vv_get_value(restricted_classes = list(VV_RESTORE_DEFAULT))
		if (!value["class"])
			return
		if(named_arg)
			named_args[named_arg] = value["value"]
		else
			. += value["value"]
	if(LAZYLEN(named_args))
		. += named_args

/// Formats a proccall result for chat. Values are encoded: they can hold player text.
/client/proc/get_callproc_returnval(returnval,procname)
	. = ""
	procname = html_encode("[procname]")
	if(islist(returnval))
		var/list/returnedlist = returnval
		. = "<font color='blue'>"
		if(returnedlist.len)
			var/assoc_check = returnedlist[1]
			if(istext(assoc_check) && (returnedlist[assoc_check] != null))
				. += "[procname] returned an associative list:"
				for(var/key in returnedlist)
					. += "\n[html_encode("[key]")] = [html_encode("[returnedlist[key]]")]"

			else
				. += "[procname] returned a list:"
				for(var/elem in returnedlist)
					. += "\n[html_encode("[elem]")]"
		else
			. = "[procname] returned an empty list"
		. += "</font>"

	else
		. = "<font color='blue'>[procname] returned: [!isnull(returnval) ? html_encode("[returnval]") : "null"]</font>"
