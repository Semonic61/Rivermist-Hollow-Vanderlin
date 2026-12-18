// Phobia reactions: what a frightened character does. Each phobia picks its own set.

/// Reaction id = reaction, in display order.
GLOBAL_LIST_INIT(phobia_reactions, init_phobia_reactions())

/// Emotes a phobia may play, in display order: key = name.
GLOBAL_LIST_INIT(phobia_emote_keys, list(
	"tremble" = "Tremble",
	"whimper" = "Whimper",
	"cry" = "Cry",
	"scream" = "Scream",
	"gasp" = "Gasp",
	"gulp" = "Gulp",
	"pale" = "Go pale",
	"blink_r" = "Blink rapidly",
	"grimace" = "Grimace",
	"mumble" = "Mumble",
	"flinch" = "Flinch",
	"cower" = "Cower",
	"back_away" = "Back away",
	"cover_face" = "Cover face",
	"clutch_chest" = "Clutch chest",
))

/// Emotes with no standard emote behind them: key = line, where "their" becomes the owner's pronoun.
GLOBAL_LIST_INIT(phobia_emote_lines, list(
	"flinch" = "flinches.",
	"cower" = "cowers, shrinking back.",
	"back_away" = "backs away slowly.",
	"cover_face" = "covers their face with their hands.",
	"clutch_chest" = "clutches their chest.",
))

/// Old emote key = the emote it became. Old keys missing here are dropped.
GLOBAL_LIST_INIT(phobia_emote_aliases, list(
	"shiver" = "tremble",
))

/// Old reaction id = the reaction it became.
GLOBAL_LIST_INIT(phobia_reaction_aliases, list(
	"stumble" = "hesitation",
))

/proc/init_phobia_reactions()
	var/list/reactions = list()
	for(var/datum/phobia_reaction/reaction_type as anything in subtypesof(/datum/phobia_reaction))
		if(IS_ABSTRACT(reaction_type))
			continue
		var/datum/phobia_reaction/reaction = new reaction_type()
		reactions[reaction.id] = reaction
	return reactions

/// Shows [text] as [owner]'s own emote, the same as typing it with "me". Runs the emote datum
/// directly: mob/emote() would also clear a manual AFK flag and skip the line during the emote cooldown.
/proc/phobia_emote(mob/living/carbon/human/owner, text)
	var/datum/emote/living/custom/custom_emote = locate() in GLOB.emote_list["me"]
	custom_emote?.run_emote(owner, trim(copytext_char(sanitize(text), 1, MAX_MESSAGE_LEN)), EMOTE_VISIBLE, TRUE)

/// Plays the phobia emote [emote_key] for [owner].
/proc/phobia_play_emote(mob/living/carbon/human/owner, emote_key)
	var/line = GLOB.phobia_emote_lines[emote_key]
	if(line)
		phobia_emote(owner, replacetext(line, "their", owner.p_their()))
	else
		owner.emote(emote_key, forced = TRUE)

/// Drops what [owner] holds in the active hand. Returns the item or null.
/proc/phobia_drop_held(mob/living/carbon/human/owner)
	var/obj/item/held = owner.get_active_held_item()
	if(held && owner.dropItemToGround(held))
		return held
	return null

/datum/phobia_reaction
	abstract_type = /datum/phobia_reaction
	var/id
	var/name
	var/desc
	/// PHOBIA_TRIGGER_* flags this reaction may answer to.
	var/allowed_triggers = PHOBIA_TRIGGER_ALL
	/// Flags set when the reaction is switched on in one click.
	var/default_triggers = PHOBIA_TRIGGER_SIGHT | PHOBIA_TRIGGER_EXAMINE
	/// Own repeat delay. The phobia's delay applies when it is longer.
	var/min_cooldown = 0
	/// Runs on every examine, ignoring the delays. Only for reactions that cost nothing.
	var/free_on_examine = FALSE
	/// Stuns, knocks down or knocks out: shares the holder's lock with every such reaction.
	var/hard_cc = FALSE
	/// PHOBIA_SEVERITY_*: how much the reaction hinders, for the phobia's quirk points.
	var/severity = PHOBIA_SEVERITY_FLAVOUR

/// Does the reaction. [reason] is what scared [owner]: a thing in view, a turf, or null.
/datum/phobia_reaction/proc/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	return

/datum/phobia_reaction/close_eyes
	id = "close_eyes"
	severity = PHOBIA_SEVERITY_MILD
	name = "Shut eyes"
	desc = "Squeezes their eyes shut and keeps them closed until you open them."
	min_cooldown = 20 SECONDS
	free_on_examine = TRUE

/datum/phobia_reaction/close_eyes/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	if(owner.eyesclosed)
		return
	phobia_emote(owner, "squeezes [owner.p_their()] eyes shut.")
	owner.set_eyes_closed(TRUE)

/datum/phobia_reaction/avert_gaze
	id = "avert_gaze"
	name = "Avert gaze"
	desc = "When examining it, looks away and turns their back."
	allowed_triggers = PHOBIA_TRIGGER_EXAMINE
	default_triggers = PHOBIA_TRIGGER_EXAMINE
	free_on_examine = TRUE

/datum/phobia_reaction/avert_gaze/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	if(!reason)
		return
	phobia_emote(owner, "averts [owner.p_their()] gaze from \the [reason].")
	var/away = get_dir(owner, reason)
	if(away)
		// Examining turns the owner toward the target right after this signal, so turn away a tick later.
		addtimer(CALLBACK(owner, TYPE_PROC_REF(/atom, setDir), turn(away, 180)), 1)

/datum/phobia_reaction/shiver
	id = "shiver"
	name = "Shiver"
	desc = "Shivers for a few seconds."
	min_cooldown = 10 SECONDS
	free_on_examine = TRUE

/datum/phobia_reaction/shiver/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	owner.emote("shiver", forced = TRUE)
	owner.set_jitter_if_lower(6 SECONDS)

/datum/phobia_reaction/stutter
	id = "stutter"
	name = "Stutter"
	desc = "Stammers for a while."
	default_triggers = PHOBIA_TRIGGER_SIGHT | PHOBIA_TRIGGER_HEARING
	free_on_examine = TRUE

/datum/phobia_reaction/stutter/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	if(owner.stuttering < 8)
		to_chat(owner, span_warning("My tongue trips over itself."))
	owner.stuttering = max(owner.stuttering, 8)

/datum/phobia_reaction/nervous_thoughts
	id = "nervous_thoughts"
	name = "Racing thoughts"
	desc = "Anxious thoughts and a pounding heart that only you notice."
	default_triggers = PHOBIA_TRIGGER_ALL
	free_on_examine = TRUE

/datum/phobia_reaction/nervous_thoughts/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	var/static/list/thoughts = list(
		"What if it comes closer?",
		"I have to get away from here.",
		"Breathe. Just breathe.",
		"Not again. Please, not again.",
		"Nobody else seems afraid. Why am I?",
		"My heart won't stop pounding.",
	)
	to_chat(owner, span_warning("<i>[pick(thoughts)]</i>"))
	owner.playsound_local(owner, 'modular_rmh/sound/effects/heartbeat.ogg', 60, FALSE)

/datum/phobia_reaction/dry_mouth
	id = "dry_mouth"
	severity = PHOBIA_SEVERITY_MILD
	name = "Dry mouth"
	desc = "Sudden thirst. At most once every 5 minutes."
	min_cooldown = 5 MINUTES

/datum/phobia_reaction/dry_mouth/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	to_chat(owner, span_warning("My mouth goes dry as sand."))
	owner.adjust_hydration(-150)

/datum/phobia_reaction/hunger
	id = "hunger"
	severity = PHOBIA_SEVERITY_MILD
	name = "Hunger pangs"
	desc = "Sudden hunger and a growling stomach. At most once every 5 minutes."
	min_cooldown = 5 MINUTES

/datum/phobia_reaction/hunger/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	to_chat(owner, span_warning("My stomach twists and growls."))
	playsound(owner, pick('sound/vo/hungry1.ogg', 'sound/vo/hungry2.ogg', 'sound/vo/hungry3.ogg'), 60, TRUE, -1)
	owner.adjust_nutrition(-150)

/datum/phobia_reaction/fatigue
	id = "fatigue"
	severity = PHOBIA_SEVERITY_MILD
	name = "Sudden fatigue"
	desc = "Drains energy, but leaves at least a third. At most once every 5 minutes."
	min_cooldown = 5 MINUTES

/datum/phobia_reaction/fatigue/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	to_chat(owner, span_warning("A heavy weariness settles over me."))
	var/drain = min(150, owner.energy - owner.max_energy / 3)
	if(drain > 0)
		owner.adjust_energy(-drain)

/datum/phobia_reaction/breathless
	id = "breathless"
	severity = PHOBIA_SEVERITY_MILD
	name = "Breathlessness"
	desc = "Gasps for air and loses stamina, but never enough to collapse. At most once every 90 seconds."
	min_cooldown = 90 SECONDS

/datum/phobia_reaction/breathless/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	owner.emote("gasp", forced = TRUE)
	// Stamina counts up toward exhaustion; stopping well short of the cap avoids the collapse at full.
	var/added = min(owner.maximum_stamina * 0.4, owner.maximum_stamina * 0.8 - owner.stamina)
	if(added > 0)
		owner.adjust_stamina(added)

/datum/phobia_reaction/panic
	id = "panic"
	severity = PHOBIA_SEVERITY_STRONG
	name = "Panic"
	desc = "Drops out of combat stance, may drop what is in hand, and loses a spell being readied. At most once a minute."
	min_cooldown = 60 SECONDS

/datum/phobia_reaction/panic/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	phobia_emote(owner, "panics!")
	if(owner.cmode)
		owner.toggle_cmode()
	for(var/datum/action/cooldown/spell/spell in owner.actions)
		if(spell.currently_charging)
			spell.cancel_casting()
			to_chat(owner, span_warning("My focus shatters and the spell slips away!"))
	if(prob(30))
		var/obj/item/dropped = phobia_drop_held(owner)
		if(dropped)
			phobia_emote(owner, "drops \the [dropped]!")

// The id keeps its first name so saved phobias still load.
/datum/phobia_reaction/legs_buckle
	id = "legs_buckle"
	severity = PHOBIA_SEVERITY_STRONG
	name = "Weak knees"
	desc = "Walks unsteadily for 6 seconds and may trip and fall when running. A fall shares the lock of stunning reactions. At most once a minute."
	min_cooldown = 60 SECONDS

/datum/phobia_reaction/legs_buckle/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	phobia_emote(owner, "sways, [owner.p_their()] knees going weak.")
	owner.adjust_confusion_up_to(6 SECONDS, 12 SECONDS)
	owner.apply_status_effect(/datum/status_effect/phobia_weak_knees)

/// Weak knees: the alert, and one chance per scare to trip while running. The confusion does the swaying.
/datum/status_effect/phobia_weak_knees
	id = "phobia_weak_knees"
	duration = 6 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/phobia_weak_knees
	/// Already fell during this scare.
	var/tripped = FALSE

/datum/status_effect/phobia_weak_knees/on_creation(mob/living/new_owner, duration_override, ...)
	. = ..()
	update_legs_icon()

/datum/status_effect/phobia_weak_knees/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))

/datum/status_effect/phobia_weak_knees/on_remove()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	return ..()

/datum/status_effect/phobia_weak_knees/refresh(mob/living/new_owner, duration_override, ...)
	. = ..()
	tripped = FALSE
	update_legs_icon()

/datum/status_effect/phobia_weak_knees/proc/on_moved(datum/source, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	if(tripped || forced || owner.m_intent != MOVE_INTENT_RUN || !isturf(owner.loc) || !prob(PHOBIA_TRIP_CHANCE))
		return
	try_trip()

/// Knocks the owner down unless a stunning reaction did so too recently. TRUE when they fell.
/datum/status_effect/phobia_weak_knees/proc/try_trip()
	var/mob/living/carbon/human/human_owner = owner
	var/datum/component/phobia_holder/holder = human_owner.GetComponent(/datum/component/phobia_holder)
	if(!holder || world.time < holder.next_hard_cc_at)
		return FALSE
	tripped = TRUE
	holder.next_hard_cc_at = world.time + PHOBIA_HARD_CC_LOCK
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(phobia_emote), human_owner, "trips over [human_owner.p_their()] own feet and falls!")
	human_owner.Knockdown(PHOBIA_TRIP_KNOCKDOWN)
	return TRUE

/// Draws the legs the way the owner is dressed right now.
/datum/status_effect/phobia_weak_knees/proc/update_legs_icon()
	if(linked_alert && ishuman(owner))
		linked_alert.icon_state = phobia_legs_icon_state(owner)

/// Weak Knees alert state for [owner]: legs_armor under armour, legs_stockings under
/// clothes or stockings, legs when bare.
/proc/phobia_legs_icon_state(mob/living/carbon/human/owner)
	var/clothed = istype(owner.legwear_socks, /obj/item/clothing/legwears)
	for(var/obj/item/clothing/worn in owner.get_equipped_items())
		if(!(worn.body_parts_covered & LEGS))
			continue
		if(worn.armor_class > ARMOR_CLASS_NONE)
			return "legs_armor"
		clothed = TRUE
	return clothed ? "legs_stockings" : "legs"

/atom/movable/screen/alert/status_effect/phobia_weak_knees
	name = "Weak Knees"
	desc = "Fear has turned my legs to jelly."
	icon = 'modular_rmh/icons/hud/phobia_alerts.dmi'
	icon_state = "legs"

/datum/phobia_reaction/sweaty_palms
	id = "sweaty_palms"
	severity = PHOBIA_SEVERITY_MILD
	name = "Sweaty palms"
	desc = "Everything takes longer for 20 seconds, and may drop what is in hand. At most once every 90 seconds."
	min_cooldown = 90 SECONDS

/datum/phobia_reaction/sweaty_palms/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	to_chat(owner, span_warning("My palms are slick with sweat."))
	holder.start_sweating(20 SECONDS)
	if(prob(25))
		var/obj/item/dropped = phobia_drop_held(owner)
		if(dropped)
			phobia_emote(owner, "fumbles \the [dropped] with sweaty hands.")

/datum/phobia_reaction/hesitation
	id = "hesitation"
	severity = PHOBIA_SEVERITY_MILD
	name = "Hesitation"
	desc = "Stops running and slows down for 6 seconds, and may break off what they are doing. At most once a minute."
	min_cooldown = 60 SECONDS

/datum/phobia_reaction/hesitation/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	if(owner.m_intent == MOVE_INTENT_RUN)
		owner.toggle_rogmove_intent(MOVE_INTENT_WALK)
		phobia_emote(owner, "falters and slows to a walk.")
	else
		to_chat(owner, span_warning("I hesitate, unsure of every step."))
	holder.start_hesitating(6 SECONDS)
	if(LAZYLEN(owner.do_afters) && prob(50))
		// do_after() stops at its next check once its interaction key is gone.
		owner.do_afters = null
		phobia_emote(owner, "falters and stops what [owner.p_theyre()] doing.")

/datum/phobia_reaction/stupor
	id = "stupor"
	severity = PHOBIA_SEVERITY_STRONG
	name = "Stupor"
	desc = "Freezes in place for 3 seconds. At most once a minute."
	min_cooldown = 60 SECONDS
	hard_cc = TRUE

/datum/phobia_reaction/stupor/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	phobia_emote(owner, "freezes in place.")
	owner.Immobilize(3 SECONDS)

/datum/phobia_reaction/faint
	id = "faint"
	severity = PHOBIA_SEVERITY_SEVERE
	name = "Faint"
	desc = "Passes out for 8 seconds. At most once every 5 minutes."
	min_cooldown = 5 MINUTES
	hard_cc = TRUE

/datum/phobia_reaction/faint/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	phobia_emote(owner, "faints!")
	owner.Unconscious(8 SECONDS)

/datum/phobia_reaction/panic_yield
	id = "panic_yield"
	severity = PHOBIA_SEVERITY_SEVERE
	name = "Panic yield"
	desc = "Drops what is in hand, throws up their hands and falls for 4 seconds, and cannot attack for 8 seconds. At most once every 3 minutes."
	min_cooldown = 3 MINUTES
	hard_cc = TRUE

/datum/phobia_reaction/panic_yield/react(mob/living/carbon/human/owner, atom/reason, datum/component/phobia_holder/holder)
	phobia_emote(owner, "throws up [owner.p_their()] hands and cowers in terror!")
	phobia_drop_held(owner)
	if(owner.cmode)
		owner.toggle_cmode()
	owner.show_surrender_flag()
	owner.Knockdown(4 SECONDS)
	holder.start_cowering(8 SECONDS)
