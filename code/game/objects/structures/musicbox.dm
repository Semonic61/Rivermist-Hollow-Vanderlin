// Music Lists
#define MUSIC_TAVCAT_CHILL list(\
	"Lore" = 'sound/music/jukeboxes/chill/ac-ler.ogg',\
	"Landmarks of Lullabies" = 'sound/music/jukeboxes/chill/ac-lol.ogg',\
	"Waters of Sacrifice" = 'sound/music/jukeboxes/chill/acn-wos.ogg',\
	"Solar Wind" = 'sound/music/jukeboxes/chill/av_solar.ogg',\
	"Balthasar" = 'sound/music/jukeboxes/chill/ac-balthasar.ogg',\
	"Dead Windmills" = 'sound/music/jukeboxes/chill/dead_windmills.ogg',\
	"In Heaven Everythin" = 'sound/music/jukeboxes/chill/in_heaven_eif.ogg',\
	"Jazznocn" = 'sound/music/jukeboxes/chill/jazznocn.ogg',\
	"Vivalaluna-Damla" = 'sound/music/jukeboxes/chill/vivalaluna-damla.ogg',\
	"Taste of your Tears" = 'sound/music/jukeboxes/chill/taste_of_your_tears.ogg'\
)
#define MUSIC_TAVCAT_FUCK list(\
	"Cure4Sorrow" = 'sound/music/jukeboxes/fuck/cure4sorrow.ogg',\
	"Dangerous Radiation" = 'sound/music/jukeboxes/fuck/dangeradiation.ogg',\
	"Pandora's Box" = 'sound/music/jukeboxes/fuck/fb-pandora.ogg',\
	"Raspberry jam" = 'sound/music/jukeboxes/fuck/raspberryjam.ogg',\
	"Stardust Memories" = 'sound/music/jukeboxes/fuck/stardstm.ogg'\
)
#define MUSIC_TAVCAT_PARTY list(\
	"A Winter Kiss" = 'sound/music/jukeboxes/party/a_winter_kiss.ogg',\
	"Analogic Tale Bearer" = 'sound/music/jukeboxes/party/ac-atb.ogg',\
	"Allt Jag Vill" = 'sound/music/jukeboxes/party/allt_jag_vill.ogg',\
	"Invisible" = 'sound/music/jukeboxes/party/av_invis.ogg',\
	"Kick the Beat" = 'sound/music/jukeboxes/party/av_ktb.ogg',\
	"dAnCe nAtion" = 'sound/music/jukeboxes/party/dance_nation_remix.ogg',\
	"Imagine" = 'sound/music/jukeboxes/party/imagine.ogg',\
	"My Glamorous Life" = 'sound/music/jukeboxes/party/my_glamorous_life.ogg'\
)
#define MUSIC_TAVCAT_SCUM list(\
	"Shades of Futility" = 'sound/music/jukeboxes/scum/fb-sofutile.ogg',\
	"Headspin" = 'sound/music/jukeboxes/scum/headspin.ogg',\
	"Mr Doubt" = 'sound/music/jukeboxes/scum/mr_doubt.ogg',\
	"Stagebox" = 'sound/music/jukeboxes/scum/stagebox.remix.ogg',\
	"Camel Without Filter" = 'sound/music/jukeboxes/scum/pedro_-_camel_without_filter.ogg',\
	"Roll Up (Dupe Edit)" = 'sound/music/jukeboxes/scum/roll_up_dupe_edit.ogg',\
	"Cyberride" = 'sound/music/jukeboxes/scum/cyberrid.ogg'\
)
#define MUSIC_TAVCAT_DAMN list(\
	"Basshead" = 'sound/music/jukeboxes/damn/pedro_-_basshead.ogg',\
	"Bubbles Up" = 'sound/music/jukeboxes/damn/pedro_-_bubbles_up.ogg',\
	"Life Sucks" = 'sound/music/jukeboxes/damn/pedro_-_life_sucks.ogg',\
	"Silent Avantgarde" = 'sound/music/jukeboxes/damn/pedro_-_silent_avantgarde.ogg',\
	"What is Funk" = 'sound/music/jukeboxes/damn/what_is_funk.ogg',\
	"Enlightenment" = 'sound/music/jukeboxes/damn/enlightenment.ogg',\
	"Blue Curacao" = 'sound/music/jukeboxes/damn/blue_curacao.ogg',\
	"Breath of Life" = 'sound/music/jukeboxes/damn/breath_of_life.ogg'\
)
#define MUSIC_TAVCAT_MISC list(\
	"Generic" = 'sound/music/jukeboxes/_misc/_generic.ogg',\
	"AndreiKabak" = 'sound/music/jukeboxes/_misc/Andrei_Kabak-Pathologic.ogg',\
	"Twyrine" = 'sound/music/jukeboxes/_misc/Twyrine-Pathologic2.ogg',\
	"waitingroom" = 'sound/music/jukeboxes/_misc/waitingroom.ogg'\
)

/// Music devices play at full volume within this many tiles.
#define MUSIC_DEVICE_FULL_VOLUME_RANGE 2
/// Hearing range of a music device before its extra_range.
#define MUSIC_DEVICE_BASE_RANGE 7
/// How often a playing music device recomputes what each listener hears.
#define MUSIC_DEVICE_REFRESH (1 SECONDS)
/// How often listeners get the music mood again while they keep listening.
#define MUSIC_DEVICE_MOOD_INTERVAL (4 MINUTES)

/// Track of a music device. Each listener hears it by distance, walls and their own volume settings.
/datum/looping_sound/musloop
	mid_sounds = list()
	mid_length = MUSIC_DEVICE_REFRESH
	volume = 70
	extra_range = 8
	ignore_walls = FALSE
	var/stress2give = /datum/stress_event/music
	/// Clients the track was sent to: client -> volume last sent, 0 while out of earshot.
	var/list/hearing_clients = list()
	/// world.time when listeners next get the music mood.
	var/next_mood_time = 0

/datum/looping_sound/musloop/on_hear_sound(mob/M)
	. = ..()
	if(stress2give)
		if(isliving(M))
			var/mob/living/carbon/L = M
			L.add_stress(stress2give)

/// Runs every refresh instead of replaying the file; the client loops the track itself.
/datum/looping_sound/musloop/sound_loop()
	if(stopped)
		stop()
		return TRUE
	if(!cursound)
		cursound = get_sound(starttime)
	starttime = world.time
	update_listeners()

/datum/looping_sound/musloop/on_stop()
	. = ..()
	for(var/client/listener_client as anything in hearing_clients)
		if(listener_client)
			SEND_SOUND(listener_client, sound(null, repeat = FALSE, wait = FALSE, channel = channel))
	hearing_clients.Cut()

/datum/looping_sound/musloop/proc/get_range()
	return MUSIC_DEVICE_BASE_RANGE + extra_range

/// Player mobs that can hear the device: in sight of it unless it ignores walls, plus ghosts in range.
/datum/looping_sound/musloop/proc/get_listeners(turf/source_turf)
	var/range = get_range()
	if(ignore_walls)
		. = get_hearers_in_range(range, source_turf, RECURSIVE_CONTENTS_CLIENT_MOBS)
	else
		. = get_hearers_in_view(range, source_turf, RECURSIVE_CONTENTS_CLIENT_MOBS)
	for(var/mob/listening_ghost as anything in SSmobs.dead_players_by_zlevel[source_turf.z])
		if(get_dist(listening_ghost, source_turf) <= range)
			. |= listening_ghost

/// Volume one listener hears: fades to silence at the edge of range, scaled by their master and music device volume.
/datum/looping_sound/musloop/proc/get_listener_volume(mob/listener, turf/source_turf)
	if(listener.IsSleeping())
		return 0
	var/turf/listener_turf = get_turf(listener)
	if(!listener_turf || listener_turf.z != source_turf.z)
		return 0
	var/fade = 1 - max(get_dist(listener_turf, source_turf) - MUSIC_DEVICE_FULL_VOLUME_RANGE, 0) / max(get_range() - MUSIC_DEVICE_FULL_VOLUME_RANGE, 1)
	if(fade <= 0)
		return 0
	return volume * fade * fade * listener.music_device_volume_scale()

/// Starts, adjusts or silences the track for every listener; out of earshot keeps the track running at volume 0.
/datum/looping_sound/musloop/proc/update_listeners()
	var/turf/source_turf = get_turf(parent)
	var/list/volumes = list()
	if(source_turf && cursound)
		for(var/mob/listener as anything in get_listeners(source_turf))
			var/client/listener_client = listener.client
			if(!listener_client || volumes[listener_client])
				continue
			var/listener_volume = round(get_listener_volume(listener, source_turf), 1)
			if(listener_volume >= SOUND_AUDIBLE_VOLUME_MIN)
				volumes[listener_client] = listener_volume
	// Clients that disconnected leave null keys behind.
	list_clear_nulls(hearing_clients)
	var/give_mood = world.time >= next_mood_time
	if(give_mood)
		next_mood_time = world.time + MUSIC_DEVICE_MOOD_INTERVAL
	for(var/client/listener_client as anything in volumes)
		var/new_volume = volumes[listener_client]
		var/old_volume = hearing_clients[listener_client]
		if(isnull(old_volume))
			SEND_SOUND(listener_client, sound(cursound, repeat = TRUE, wait = FALSE, channel = channel, volume = new_volume))
		else if(old_volume != new_volume)
			set_client_volume(listener_client, new_volume)
		hearing_clients[listener_client] = new_volume
		if(give_mood || !old_volume)
			on_hear_sound(listener_client.mob)
	for(var/client/listener_client as anything in hearing_clients)
		if(!volumes[listener_client] && hearing_clients[listener_client])
			set_client_volume(listener_client, 0)
			hearing_clients[listener_client] = 0

/datum/looping_sound/musloop/proc/set_client_volume(client/listener_client, new_volume)
	var/sound/update = sound(null, repeat = FALSE, wait = FALSE, channel = channel, volume = new_volume)
	update.status = SOUND_UPDATE
	SEND_SOUND(listener_client, update)

/obj/structure/fake_machine/musicbox
	name = "wax music device"
	desc = "A marvelous device created by dwarven artificers, it plays a variety of songs from across Faience, as if their performers were within the same room."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "music0"
	density = TRUE
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE
	rattle_sound = 'sound/misc/machineno.ogg'
	unlock_sound = 'sound/misc/beep.ogg'
	lock_sound = 'sound/misc/beep.ogg'
	var/datum/looping_sound/musloop/soundloop
	var/list/init_curfile = list('sound/music/jukeboxes/_misc/_generic.ogg') // A list of songs that curfile is set to on init. MUST BE IN ONE OF THE MUSIC_TAVCAT_'s. MAPPERS MAY TOUCH THIS.
	var/curfile // The current track that is playing right now
	var/playing = FALSE // If music is playing or not. playmusic() deals with this don't mess with it.
	var/curvol = 50 // The current volume at which audio is played. MAPPERS MAY TOUCH THIS.
	var/playuponspawn = FALSE // Does the music box start playing music when it first spawns in? MAPPERS MAY TOUCH THIS.

/obj/structure/fake_machine/musicbox/Initialize()
	. = ..()
	curfile = pick(init_curfile)
	soundloop = new(src, FALSE)
	if(playuponspawn)
		start_playing()

/obj/structure/fake_machine/musicbox/Destroy()
	. = ..()
	qdel(soundloop)

/obj/structure/fake_machine/musicbox/update_icon_state()
	. = ..()
	icon_state = "music[playing]"

/obj/structure/fake_machine/musicbox/examine(mob/user)
	. = ..()
	. += "Volume: [curvol]/100"
	if(lock_check(TRUE))
		. += span_info("It's [locked() ? "locked" : "unlocked"].")
		. += span_info("Its keyhole has [access2string()] etched next to it.")

/obj/structure/fake_machine/musicbox/proc/toggle_music()
	if(!playing)
		start_playing()
	else
		stop_playing()

/obj/structure/fake_machine/musicbox/proc/start_playing()
	playing = TRUE
	soundloop.mid_sounds = list(curfile)
	soundloop.cursound = null
	soundloop.volume = curvol
	soundloop.start()
	update_appearance(UPDATE_ICON_STATE)

/obj/structure/fake_machine/musicbox/proc/stop_playing()
	playing = FALSE
	soundloop.stop()
	update_appearance(UPDATE_ICON_STATE)

/obj/structure/fake_machine/musicbox/attack_hand(mob/user)
	. = ..()

	if(.)
		return

	user.changeNext_move(CLICK_CD_MELEE)

	if(locked())
		to_chat(user, span_info("\The [src] is locked..."))
		return

	var/button_selection = input(user, "What button do I press?", "\The [src]") as null | anything in list("Stop/Start","Change Song","Change Volume")
	if(!Adjacent(user))
		return
	if(!button_selection)
		to_chat(user, span_info("I change my mind..."))
		return
	user.visible_message(span_info("[user] presses a button on \the [src]."),span_info("I press a button on \the [src]."))
	playsound(src, pick('sound/misc/keyboard_select (1).ogg','sound/misc/keyboard_select (2).ogg','sound/misc/keyboard_select (3).ogg','sound/misc/keyboard_select (4).ogg'), 100, FALSE, -1)

	if(button_selection=="Stop/Start")
		toggle_music()

	if(button_selection=="Change Song")
		var/songlists_selection = input(user, "Which song list?", "\The [src]") as null | anything in list("CHILL"=MUSIC_TAVCAT_CHILL, "FUCK"=MUSIC_TAVCAT_FUCK, "PARTY"=MUSIC_TAVCAT_PARTY, "SCUM"=MUSIC_TAVCAT_SCUM, "DAMN"=MUSIC_TAVCAT_DAMN, "MISC"=MUSIC_TAVCAT_MISC)
		playsound(src, pick('sound/misc/keyboard_select (1).ogg','sound/misc/keyboard_select (2).ogg','sound/misc/keyboard_select (3).ogg','sound/misc/keyboard_select (4).ogg'), 100, FALSE, -1)
		user.visible_message(span_info("[user] presses a button on \the [src]."),span_info("I press a button on \the [src]."))
		var/chosen_songlists_selection = null
		if(songlists_selection=="CHILL")
			chosen_songlists_selection = MUSIC_TAVCAT_CHILL
		if(songlists_selection=="FUCK")
			chosen_songlists_selection = MUSIC_TAVCAT_FUCK
		if(songlists_selection=="PARTY")
			chosen_songlists_selection = MUSIC_TAVCAT_PARTY
		if(songlists_selection=="SCUM")
			chosen_songlists_selection = MUSIC_TAVCAT_SCUM
		if(songlists_selection=="DAMN")
			chosen_songlists_selection = MUSIC_TAVCAT_DAMN
		if(songlists_selection=="MISC")
			chosen_songlists_selection = MUSIC_TAVCAT_MISC
		var/song_selection = input(user, "Which song do I play?", "\The [src]") as null | anything in chosen_songlists_selection
		if(!Adjacent(user))
			return
		if(!song_selection)
			to_chat(user, span_info("I change my mind..."))
			return
		playsound(src, pick('sound/misc/keyboard_select (1).ogg','sound/misc/keyboard_select (2).ogg','sound/misc/keyboard_select (3).ogg','sound/misc/keyboard_select (4).ogg'), 100, FALSE, -1)
		user.visible_message(span_info("[user] presses a button on \the [src]."),span_info("I press a button on \the [src]."))
		curfile = chosen_songlists_selection[song_selection]
		stop_playing()
		start_playing()

	if(button_selection=="Change Volume")
		var/volume_selection = input(user, "How loud do you wish me to be?", "\The [src] (Volume Currently : [curvol]/[100])") as num|null
		if(!Adjacent(user))
			return
		if(!volume_selection)
			to_chat(user, span_info("I change my mind..."))
			return
		playsound(src, pick('sound/misc/keyboard_select (1).ogg','sound/misc/keyboard_select (2).ogg','sound/misc/keyboard_select (3).ogg','sound/misc/keyboard_select (4).ogg'), 100, FALSE, -1)
		user.visible_message(span_info("[user] presses a button on \the [src]."),span_info("I press a button on \the [src]."))
		volume_selection = clamp(volume_selection, 1, 100)
		if(curvol<volume_selection)
			to_chat(user, span_info("I make \the [src] louder."))
		else
			to_chat(user, span_info("I make \the [src] quieter."))
		curvol = volume_selection
		playsound(src, 'sound/misc/beep.ogg', 100, FALSE, -1)
		stop_playing()
		start_playing()

/obj/structure/fake_machine/musicbox/mannor
	lock = /datum/lock/key/manor

/obj/structure/fake_machine/musicbox/tavern
	lock = /datum/lock/key/inn
	curvol = 30
	playuponspawn = TRUE
	init_curfile = list(\
		'sound/music/jukeboxes/_misc/Andrei_Kabak-Pathologic.ogg',\
		'sound/music/jukeboxes/_misc/Twyrine-Pathologic2.ogg',\
		'sound/music/jukeboxes/chill/ac-lol.ogg',
		'sound/music/jukeboxes/chill/ac-balthasar.ogg',\
		'sound/music/jukeboxes/chill/vivalaluna-damla.ogg',\
	)

/obj/structure/fake_machine/musicbox/tavern/Initialize()
	. = ..()
	soundloop.extra_range = 12

#undef MUSIC_DEVICE_FULL_VOLUME_RANGE
#undef MUSIC_DEVICE_BASE_RANGE
#undef MUSIC_DEVICE_REFRESH
#undef MUSIC_DEVICE_MOOD_INTERVAL
#undef MUSIC_TAVCAT_CHILL
#undef MUSIC_TAVCAT_FUCK
#undef MUSIC_TAVCAT_PARTY
#undef MUSIC_TAVCAT_SCUM
#undef MUSIC_TAVCAT_DAMN
#undef MUSIC_TAVCAT_MISC
