/**
 * Status Effects: one mob's status effects with the time each has left, and buttons to apply,
 * retime and remove them.
 *
 * Opened by the "Status Effects" verb: the GM... right-click entry, the Admin Menu and the
 * View Variables dropdown of a living mob. Every change is logged and told to admins.
 */

/// Effect families for the panel's filter. First matching root wins.
/proc/admin_status_effect_kinds()
	var/static/list/kinds = list(
		"buff" = list("name" = "Buffs", "root" = /datum/status_effect/buff),
		"debuff" = list("name" = "Debuffs", "root" = /datum/status_effect/debuff),
		"incapacitating" = list("name" = "Stuns and sleep", "root" = /datum/status_effect/incapacitating),
		"other" = list("name" = "Other", "root" = null),
	)
	return kinds

/proc/admin_status_effect_kind(effect_type)
	var/list/kinds = admin_status_effect_kinds()
	for(var/kind_id in kinds)
		var/root = kinds[kind_id]["root"]
		if(root && ispath(effect_type, root))
			return kind_id
	return "other"

/// The name an admin knows an effect by: its alert's name when it has a real one, else its id.
/proc/admin_status_effect_name(datum/status_effect/effect_type)
	var/atom/movable/screen/alert/status_effect/alert_type = initial(effect_type.alert_type)
	if(alert_type)
		var/alert_name = initial(alert_type.name)
		if(alert_name && alert_name != /atom/movable/screen/alert/status_effect::name && alert_name != /atom/movable/screen/alert::name)
			return alert_name
	return initial(effect_type.id)

/// Every status effect an admin can apply, built from initial() values only.
/proc/admin_status_effect_catalog()
	var/static/list/catalog
	if(catalog)
		return catalog
	catalog = list()
	for(var/datum/status_effect/effect_type as anything in subtypesof(/datum/status_effect))
		if(IS_ABSTRACT(effect_type))
			continue
		catalog += list(list(
			"path" = "[effect_type]",
			"name" = admin_status_effect_name(effect_type),
			"id" = initial(effect_type.id),
			"kind" = admin_status_effect_kind(effect_type),
			"duration" = initial(effect_type.duration),
			"alert" = initial(effect_type.alert_type) ? 1 : 0,
		))
	sortTim(catalog, GLOBAL_PROC_REF(cmp_admin_status_effects))
	return catalog

/proc/cmp_admin_status_effects(list/a, list/b)
	return sorttext(b["name"], a["name"]) || sorttext(b["path"], a["path"])

/// Status effect type for [path_text], or null when it is not one an admin may apply.
/proc/resolve_admin_status_effect(path_text)
	var/datum/status_effect/effect_type = text2path("[path_text]")
	if(!ispath(effect_type, /datum/status_effect) || effect_type == /datum/status_effect || IS_ABSTRACT(effect_type))
		return null
	return effect_type

/datum/admin_status_panel
	var/owner_ckey
	var/datum/weakref/target_ref
	var/status_message
	var/status_type = "info"

/datum/admin_status_panel/New(client/owner, mob/living/target)
	. = ..()
	owner_ckey = owner?.ckey
	target_ref = WEAKREF(target)

/datum/admin_status_panel/Destroy()
	SStgui.close_uis(src)
	target_ref = null
	return ..()

/datum/admin_status_panel/proc/can_access(mob/user)
	return user?.client && owner_ckey && user.ckey == owner_ckey && check_rights_for(user.client, R_FUN)

/datum/admin_status_panel/proc/get_target()
	var/mob/living/target = target_ref?.resolve()
	return QDELETED(target) ? null : target

/datum/admin_status_panel/ui_state(mob/user)
	return GLOB.always_state

/datum/admin_status_panel/ui_status(mob/user, datum/ui_state/state)
	return can_access(user) ? UI_INTERACTIVE : UI_CLOSE

/datum/admin_status_panel/ui_interact(mob/user, datum/tgui/ui)
	if(!can_access(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AdminStatusEffects", "Status Effects")
		ui.open()

/datum/admin_status_panel/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/admin_status_panel/ui_static_data(mob/user)
	if(!can_access(user))
		return list()
	var/list/kinds = list()
	var/list/kind_data = admin_status_effect_kinds()
	for(var/kind_id in kind_data)
		kinds += list(list("id" = kind_id, "name" = kind_data[kind_id]["name"]))
	return list("catalog" = admin_status_effect_catalog(), "kinds" = kinds)

/datum/admin_status_panel/ui_data(mob/user)
	if(!can_access(user))
		return list()
	var/mob/living/target = get_target()
	var/list/active = list()
	for(var/datum/status_effect/effect as anything in target?.status_effects)
		if(QDELETED(effect))
			continue
		active += list(list(
			"ref" = REF(effect),
			"path" = "[effect.type]",
			"name" = admin_status_effect_name(effect.type),
			"id" = effect.id,
			"kind" = admin_status_effect_kind(effect.type),
			"time_left" = effect.time_left(),
			"alert" = effect.linked_alert ? 1 : 0,
		))
	return list(
		"target_name" = target ? target.name : "Target unavailable",
		"target_key" = target?.key,
		"target_valid" = !!target,
		"active" = active,
		"status_message" = status_message,
		"status_type" = status_type,
	)

/datum/admin_status_panel/proc/set_status(text, type = "info")
	status_message = text
	status_type = type

/datum/admin_status_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!can_access(user))
		return FALSE
	var/mob/living/target = get_target()
	if(!target)
		set_status("The target is gone. Open the panel again.", "bad")
		return TRUE
	switch(action)
		if("apply")
			return apply_effect(user, target, params["path"], text2num("[params["seconds"]]"))
		if("remove")
			return remove_effect(user, target, find_effect(target, params["ref"]))
		if("set_time")
			return set_effect_time(user, target, find_effect(target, params["ref"]), text2num("[params["seconds"]]"))
		if("add_time")
			return add_effect_time(user, target, find_effect(target, params["ref"]), text2num("[params["seconds"]]"))
		if("remove_all")
			return remove_all(user, target)
	return FALSE

/// The effect of [target] with the reference [ref], or null.
/datum/admin_status_panel/proc/find_effect(mob/living/target, ref)
	var/datum/status_effect/effect = locate(ref) in target.status_effects
	return QDELETED(effect) ? null : effect

/datum/admin_status_panel/proc/note_change(mob/user, mob/living/target, text)
	log_admin("[key_name(user)] [text] [key_name(target)].")
	message_admins("[key_name_admin(user)] [text] [key_name_admin(target)].")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Status Effect Panel")

/// [seconds] above zero overrides the effect's own duration.
/datum/admin_status_panel/proc/apply_effect(mob/user, mob/living/target, path_text, seconds)
	var/effect_type = resolve_admin_status_effect(path_text)
	if(!effect_type)
		set_status("That is not a status effect.", "bad")
		return TRUE
	var/name = admin_status_effect_name(effect_type)
	var/datum/status_effect/existing = target.has_status_effect(effect_type)
	var/datum/status_effect/applied = target.apply_status_effect(effect_type, seconds > 0 ? seconds SECONDS : null)
	if(!applied)
		if(existing && !QDELETED(existing))
			set_status("[target.name] already has [name]; it was refreshed if it can be.", "info")
		else
			set_status("[name] could not be applied to [target.name].", "bad")
		return TRUE
	note_change(user, target, "applied the status effect [effect_type][seconds > 0 ? " for [seconds] seconds" : ""] to")
	set_status("Applied [name] to [target.name].", "good")
	return TRUE

/datum/admin_status_panel/proc/remove_effect(mob/user, mob/living/target, datum/status_effect/effect)
	if(!effect)
		set_status("That effect has already ended.", "info")
		return TRUE
	var/name = admin_status_effect_name(effect.type)
	var/effect_type = effect.type
	qdel(effect)
	note_change(user, target, "removed the status effect [effect_type] from")
	set_status("Removed [name] from [target.name].", "good")
	return TRUE

/// [seconds] of -1 makes the effect endless.
/datum/admin_status_panel/proc/set_effect_time(mob/user, mob/living/target, datum/status_effect/effect, seconds)
	if(!effect)
		set_status("That effect has already ended.", "info")
		return TRUE
	if(!isnum(seconds) || (seconds != -1 && seconds <= 0))
		set_status("Give a time in seconds, or make it endless.", "bad")
		return TRUE
	effect.admin_set_time_left(seconds == -1 ? -1 : seconds SECONDS)
	var/name = admin_status_effect_name(effect.type)
	note_change(user, target, seconds == -1 ? "made the status effect [effect.type] endless on" : "set the status effect [effect.type] to [seconds] seconds left on")
	set_status(seconds == -1 ? "[name] no longer ends on its own." : "[name] now ends in [format_countdown(seconds SECONDS)].", "good")
	return TRUE

/// Adds [seconds] to the time left, or takes it away when negative. Running out removes the effect.
/datum/admin_status_panel/proc/add_effect_time(mob/user, mob/living/target, datum/status_effect/effect, seconds)
	if(!effect)
		set_status("That effect has already ended.", "info")
		return TRUE
	if(!isnum(seconds) || !seconds)
		return FALSE
	var/time_left = effect.time_left()
	if(time_left == -1)
		set_status("[admin_status_effect_name(effect.type)] is endless. Set a time first.", "info")
		return TRUE
	var/new_time_left = time_left + seconds SECONDS
	if(new_time_left <= 0)
		return remove_effect(user, target, effect)
	return set_effect_time(user, target, effect, new_time_left / (1 SECONDS))

/datum/admin_status_panel/proc/remove_all(mob/user, mob/living/target)
	var/removed = 0
	for(var/datum/status_effect/effect as anything in target.status_effects?.Copy())
		if(!QDELETED(effect))
			qdel(effect)
			removed++
	if(!removed)
		set_status("[target.name] has no status effects.", "info")
		return TRUE
	note_change(user, target, "removed all [removed] status effects from")
	set_status("Removed [removed] status effects from [target.name].", "good")
	return TRUE

/client/proc/status_effect_panel(mob/living/target in GLOB.mob_list)
	set category = "GameMaster.Fun"
	set name = "Status Effects"
	set popup_menu = FALSE // reached through the Admin.../GM.../Debug... right-click entries
	set desc = "See a mob's status effects and the time they have left; apply, retime or remove them."

	open_status_effect_panel(target)

/// Opens the Status Effects panel on a living mob for this admin.
/client/proc/open_status_effect_panel(mob/living/target)
	if(!check_rights(R_FUN))
		return
	if(!isliving(target) || QDELETED(target))
		to_chat(src, span_warning("Status effects only exist on living mobs."))
		return
	var/datum/admin_status_panel/panel = new(src, target)
	panel.ui_interact(mob)
