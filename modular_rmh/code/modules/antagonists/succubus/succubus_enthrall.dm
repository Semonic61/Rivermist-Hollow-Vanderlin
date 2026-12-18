// Enthrall: harem team, thrall antag, consent flow, release.
// Consent flow mirrors the werewolf conversion prompt (pending flag, async tgui_alert, re-validate).

// --- Harem team -----------------------------------------------------------------------------------

/datum/team/succubus_harem
	name = "Harem"
	member_name = "thrall"
	var/datum/mind/mistress

/datum/antagonist/succubus
	var/datum/team/succubus_harem/harem

/datum/antagonist/succubus/get_team()
	return harem

/datum/antagonist/succubus/proc/ensure_harem()
	if(!harem)
		harem = new
		harem.mistress = owner
		harem.add_member(owner)
	return harem

/datum/antagonist/succubus/proc/count_thralls()
	var/count = 0
	for(var/datum/mind/member as anything in harem?.members)
		if(member != owner && member.has_antag_datum(/datum/antagonist/succubus_thrall))
			count++
	return count

// --- Harem Whisper: mind-to-mind speech within the harem -----------------------------------------

/mob/living/carbon/human
	/// Shared by the summoner and thrall versions of Harem Whisper.
	COOLDOWN_DECLARE(harem_whisper_cooldown)

/mob/living/carbon/human/proc/succubus_harem_whisper()
	set name = "Harem Whisper"
	set category = "RoleUnique.Succubus"

	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(src)
	if(!succubus_antag)
		return
	if(!succubus_antag.harem)
		to_chat(src, span_warning("No thrall is bound to me yet."))
		return
	succubus_antag.harem.prompt_harem_whisper(src)

/mob/living/carbon/human/proc/thrall_harem_whisper()
	set name = "Harem Whisper"
	set category = "RoleUnique.Thrall"

	var/datum/antagonist/succubus_thrall/thrall_datum = mind?.has_antag_datum(/datum/antagonist/succubus_thrall)
	thrall_datum?.harem?.prompt_harem_whisper(src)

/// Living harem members other than the speaker who can hear the bond.
/datum/team/succubus_harem/proc/get_whisper_listeners(mob/living/speaker)
	. = list()
	for(var/datum/mind/member as anything in members)
		var/mob/living/listener = member.current
		if(!istype(listener) || listener == speaker || listener.stat == DEAD)
			continue
		if(member != mistress && !member.has_antag_datum(/datum/antagonist/succubus_thrall))
			continue
		. += listener

/datum/team/succubus_harem/proc/prompt_harem_whisper(mob/living/carbon/human/speaker)
	if(speaker.stat != CONSCIOUS)
		return
	if(!COOLDOWN_FINISHED(speaker, harem_whisper_cooldown))
		to_chat(speaker, span_warning("The bond still hums with my last words."))
		return
	if(!length(get_whisper_listeners(speaker)))
		to_chat(speaker, span_warning("No one bound to me is left to hear."))
		return
	var/message = tgui_input_text(speaker, "What shall I whisper through the bond?", "Harem Whisper", max_length = 200)
	if(!message || QDELETED(src) || QDELETED(speaker) || speaker.stat != CONSCIOUS || !COOLDOWN_FINISHED(speaker, harem_whisper_cooldown))
		return
	COOLDOWN_START(speaker, harem_whisper_cooldown, SUCCUBUS_HAREM_WHISPER_COOLDOWN)
	var/speaker_label = speaker.mind == mistress ? "My summoner" : speaker.real_name
	for(var/mob/living/listener as anything in get_whisper_listeners(speaker))
		to_chat(listener, span_love("<b>[speaker_label]</b> whispers through the bond: \"[message]\""))
	to_chat(speaker, span_love("I whisper through the bond: \"[message]\""))
	log_game("HAREM WHISPER: [key_name(speaker)]: [message]")

// --- Thrall antag datum ---------------------------------------------------------------------------

/datum/antagonist/succubus_thrall
	name = "Enthralled"
	roundend_category = "Other Villains"
	antagpanel_category = "Villain"
	show_in_antagpanel = TRUE
	// PLACEHOLDER HUD: vampire icons until succubus art exists
	antag_hud_type = ANTAG_HUD_VAMPIRE
	antag_hud_name = "vamp"
	var/datum/mind/mistress_mind
	var/datum/team/succubus_harem/harem
	/// Blessed water metabolized while bound. A full SUCCUBUS_THRALL_BLESSED_WATER_DOSE breaks the bond.
	var/blessed_water_absorbed = 0

/datum/antagonist/succubus_thrall/get_team()
	return harem

/datum/antagonist/succubus_thrall/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/body = mob_override || owner?.current
	if(istype(body))
		add_verb(body, /mob/living/carbon/human/proc/thrall_harem_whisper)

/datum/antagonist/succubus_thrall/remove_innate_effects(mob/living/mob_override)
	var/mob/living/body = mob_override || owner?.current
	if(istype(body))
		remove_verb(body, /mob/living/carbon/human/proc/thrall_harem_whisper)
	return ..()

/// Blessed water in a thrall's blood burns at the bond. A full dose breaks it, and the freed thrall keeps their memories.
/datum/antagonist/succubus_thrall/proc/absorb_blessed_water(amount)
	var/mob/living/body = owner?.current
	if(amount <= 0 || !istype(body))
		return
	blessed_water_absorbed += amount
	if(blessed_water_absorbed < SUCCUBUS_THRALL_BLESSED_WATER_DOSE)
		if(prob(25))
			to_chat(body, span_warning("Something in my blood burns at the sweet bond coiled around my heart."))
		return
	var/datum/mind/thrall_mind = owner
	var/datum/mind/summoner_mind = mistress_mind
	var/datum/antagonist/succubus/summoner = summoner_mind?.has_antag_datum(/datum/antagonist/succubus)
	body.visible_message(
		span_boldwarning("Rose-violet steam pours from [body]'s skin as [body.p_they()] shudder[body.p_s()] violently!"),
		span_userdanger("The blessed water burns the bond out of my heart!"),
	)
	// Removing the datum deletes src, so only locals are used past this point.
	if(summoner)
		summoner.unenthrall(thrall_mind, keep_memories = TRUE)
	else
		thrall_mind.remove_antag_datum(/datum/antagonist/succubus_thrall)
	var/mob/living/summoner_body = summoner_mind?.current
	if(summoner_body)
		to_chat(summoner_body, span_userdanger("A bond snaps inside me — [body.real_name] was torn from me!"))

/datum/antagonist/succubus_thrall/on_gain()
	var/datum/objective/serve = new
	serve.owner = owner
	serve.explanation_text = "Aid and protect my summoner, preserve their secrets, and further their plans. I retain my own agency; preferences and server rules still bind every command."
	objectives += serve
	return ..()

/datum/antagonist/succubus_thrall/greet()
	to_chat(owner.current, span_userdanger("A sweet bond bends my loyalty toward my summoner. Their secrets are sacred, but my choices remain my own."))
	if(mistress_mind?.current)
		to_chat(owner.current, span_love("My summoner is [mistress_mind.current.real_name]. I must aid them, cover for them, and bring them what they hunger for."))
	to_chat(owner.current, span_boldnotice("Enthrallment does not waive my ERP preferences, remove my character agency, or require me to follow rule-breaking or preference-violating orders."))
	owner.announce_objectives()
	return ..()

/datum/antagonist/succubus_thrall/Destroy()
	harem?.remove_member(owner)
	harem = null
	mistress_mind = null
	return ..()

// --- Eligibility + consent flow -------------------------------------------------------------------

/mob/living/carbon/human
	var/tmp/succubus_enthrall_prompt_pending = FALSE

/datum/antagonist/succubus/proc/can_enthrall(mob/living/carbon/human/target)
	if(!istype(target) || !target.mind || target == owner?.current)
		return FALSE
	if(!target.has_erp_pref(/datum/erp_preference/boolean/enthrallable))
		return FALSE // warded will
	if(IS_SUCCUBUS(target) || target.mind.has_antag_datum(/datum/antagonist/succubus_thrall))
		return FALSE
	if((partner_harvests[get_succubus_partner_id(target.mind)] || 0) < SUCCUBUS_ENTHRALL_MIN_HARVESTS)
		return FALSE // not yet steeped enough
	if(essence < SUCCUBUS_COST_ENTHRALL)
		return FALSE
	if(count_thralls() >= SUCCUBUS_THRALL_CAP)
		return FALSE
	return TRUE

/datum/antagonist/succubus/proc/offer_enthrallment(mob/living/carbon/human/target)
	if(target.succubus_enthrall_prompt_pending)
		if(owner?.current)
			to_chat(owner.current, span_warning("Their will is already being tested."))
		return FALSE
	if(!target.client)
		if(owner?.current)
			to_chat(owner.current, span_warning("Their mind is vacant; there is nothing to bind."))
		return FALSE
	target.succubus_enthrall_prompt_pending = TRUE
	INVOKE_ASYNC(src, PROC_REF(prompt_enthrallment), WEAKREF(target))
	if(owner?.current)
		to_chat(owner.current, span_love("I press my will against [target.real_name]'s..."))
	return TRUE

/datum/antagonist/succubus/proc/prompt_enthrallment(datum/weakref/target_ref)
	var/mob/living/carbon/human/target = target_ref?.resolve()
	if(!istype(target))
		return FALSE
	var/mistress_name = owner?.current?.real_name || "the demon"
	var/choice = tgui_alert(target, "[mistress_name]'s essence coils through my veins, offering a supernatural bond.\n\nAccepting makes me a loyal thrall, but I keep full control of my character. The bond cannot override my ERP preferences, server rules, or my right to refuse preference-violating play.", "Accept Enthrallment", list("Accept the Bond", "Refuse"), SUCCUBUS_ENTHRALL_PROMPT_TIMEOUT)
	// Clear the flag only while target is still valid (writing it on a hard-deleted target runtimes)
	if(!QDELETED(target))
		target.succubus_enthrall_prompt_pending = FALSE

	if(QDELETED(target) || QDELETED(src))
		return FALSE
	if(choice != "Accept the Bond")
		to_chat(target, span_notice("I hold fast against the sweet pressure."))
		if(owner?.current)
			to_chat(owner.current, span_warning("[target.real_name] resists my binding. Stubborn thing."))
		return FALSE
	// Re-validate: the prompt window is long
	if(!can_enthrall(target))
		if(owner?.current)
			to_chat(owner.current, span_warning("The moment has passed; the binding slips away unfinished."))
		return FALSE
	return complete_enthrallment(target)

/datum/antagonist/succubus/proc/complete_enthrallment(mob/living/carbon/human/target)
	ensure_harem()
	var/datum/antagonist/succubus_thrall/thrall_datum = new
	thrall_datum.mistress_mind = owner
	thrall_datum.harem = harem
	harem.add_member(target.mind)
	target.mind.add_antag_datum(thrall_datum)
	adjust_essence(-SUCCUBUS_COST_ENTHRALL)
	record_contract_progress(/datum/contract_goal/succubus/accepted_bond)
	if(owner?.current)
		to_chat(owner.current, span_love("[target.real_name] accepts my bond. My harem grows."))
	return TRUE

/// Release a thrall. keep_memories = TRUE is the exorcism path: the freed thrall
/// remembers everything — a walking deduction bomb.
/datum/antagonist/succubus/proc/unenthrall(datum/mind/thrall_mind, keep_memories = TRUE)
	var/datum/antagonist/succubus_thrall/thrall_datum = thrall_mind?.has_antag_datum(/datum/antagonist/succubus_thrall)
	if(!thrall_datum)
		return FALSE
	var/mob/living/freed = thrall_mind.current
	thrall_mind.remove_antag_datum(/datum/antagonist/succubus_thrall)
	if(freed)
		if(keep_memories)
			to_chat(freed, span_boldwarning("The fog lifts — and I remember EVERYTHING. Their faces. Their hungers. What I did in their service."))
		else
			to_chat(freed, span_warning("The fog lifts, taking its secrets with it. What... was I doing?"))
	return TRUE

// --- Enthrall spell -------------------------------------------------------------------------------

/datum/action/cooldown/spell/succubus_enthrall
	name = "Enthrall"
	desc = "Offer a lover a supernatural bond. They must be steeped in your essence, and they must freely accept."
	has_visual_effects = FALSE
	antimagic_flags = NONE
	spell_flags = SPELL_IGNORE_SPELLBLOCK
	associated_skill = null
	self_cast_possible = FALSE
	cast_range = 1
	charge_required = FALSE
	cooldown_time = 30 SECONDS

/datum/action/cooldown/spell/succubus_enthrall/is_valid_target(atom/cast_on)
	. = ..()
	if(!.)
		return FALSE
	return ishuman(cast_on)

/datum/action/cooldown/spell/succubus_enthrall/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/mob/living/carbon/human/target = cast_on
	if(!istype(target))
		return
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	if(!succubus_antag)
		return . | SPELL_CANCEL_CAST
	if(succubus_antag.can_enthrall(target))
		return
	// Succubus-only failure whispers; the target hears nothing
	if(!target.has_erp_pref(/datum/erp_preference/boolean/enthrallable))
		to_chat(owner, span_notice("Their will is anchored beyond my reach."))
	else if((succubus_antag.partner_harvests[get_succubus_partner_id(target.mind)] || 0) < SUCCUBUS_ENTHRALL_MIN_HARVESTS)
		to_chat(owner, span_notice("They are not yet steeped enough in me."))
	else if(succubus_antag.count_thralls() >= SUCCUBUS_THRALL_CAP)
		to_chat(owner, span_warning("I cannot hold another will; my harem is full."))
	else if(succubus_antag.essence < SUCCUBUS_COST_ENTHRALL)
		to_chat(owner, span_warning("I lack the essence to forge such a bond."))
	else
		to_chat(owner, span_warning("Their will cannot be bound."))
	return . | SPELL_CANCEL_CAST

/datum/action/cooldown/spell/succubus_enthrall/cast(mob/living/carbon/human/cast_on)
	. = ..()
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	if(!succubus_antag || !istype(cast_on))
		return
	// Essence is charged only on an accepted surrender (complete_enthrallment), never a refusal
	succubus_antag.offer_enthrallment(cast_on)

// --- Admin ----------------------------------------------------------------------------------------

/datum/antagonist/succubus/get_admin_commands()
	. = ..()
	.["Release Thrall"] = CALLBACK(src, PROC_REF(admin_release_thrall))
	.["Rift: Debug Control"] = CALLBACK(src, PROC_REF(admin_debug_rift))

/datum/antagonist/succubus/proc/admin_release_thrall(mob/admin)
	var/list/thrall_minds = list()
	for(var/datum/mind/member as anything in harem?.members)
		if(member != owner && member.has_antag_datum(/datum/antagonist/succubus_thrall))
			// Disambiguate same-named thralls so none is unreachable in the picker
			var/label = member.name || "[member]"
			while(thrall_minds[label])
				label += "*"
			thrall_minds[label] = member
	if(!length(thrall_minds))
		to_chat(admin, span_notice("No thralls to release."))
		return
	var/choice = input(admin, "Release which thrall? (Memories are kept — the exorcism path.)", "Release Thrall") as null|anything in thrall_minds
	if(!choice)
		return
	unenthrall(thrall_minds[choice], keep_memories = TRUE)
	message_admins("[key_name_admin(admin)] released a thrall of [key_name_admin(owner)].")
