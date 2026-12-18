/client/proc/play_sound(S as sound)
	set category = "GameMaster.Sound"
	set name = "Play Global Sound"
	if(!check_rights(R_SOUND))
		return

	var/freq = 1
	var/vol = input(usr, "What volume would you like the sound to play at?",, 100) as null|num
	if(!vol)
		return
	vol = CLAMP(vol, 1, 100)

	var/sound/admin_sound = new()
	admin_sound.file = S
	admin_sound.priority = 250
	admin_sound.channel = CHANNEL_ADMIN
	admin_sound.frequency = freq
	admin_sound.wait = 1
	admin_sound.repeat = 0
	admin_sound.status = SOUND_STREAM
	admin_sound.volume = vol

	var/res = alert(usr, "Show the title of this song to the players?",, "Yes","No", "Cancel")
	switch(res)
		if("Yes")
			to_chat(world, "<span class='boldannounce'>An admin played: [S]</span>")
		if("Cancel")
			return

	log_admin("[key_name(src)] played sound [S]")
	message_admins("[key_name_admin(src)] played sound [S]")

	for(var/mob/M in GLOB.player_list)
		if(M.client.prefs.read_preference(/datum/preference/bitwise/toggles) & SOUND_MIDI)
			var/user_vol = M.client.prefs.read_preference(/datum/preference/numeric/musicvol)
			if(user_vol)
				admin_sound.volume = vol * (user_vol / 100)
			SEND_SOUND(M, admin_sound)

	SSblackbox.record_feedback("tally", "admin_verb", 1, "Play Global Sound") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/verb/change_music_vol()
	set category = "Preferences.Sound"
	set name = "ChangeMusicPower"

	if(prefs)
/*		if(blacklisted() == 1)
			var/vol = input(usr, "Current music power: [prefs.read_preference(/datum/preference/numeric/musicvol)]",, 100) as null|num
			vol = 100
			prefs.read_preference(/datum/preference/numeric/musicvol) = vol
			prefs.save_preferences()
			mob.update_music_volume(CHANNEL_MUSIC, prefs.read_preference(/datum/preference/numeric/musicvol))
			mob.update_music_volume(CHANNEL_LOBBYMUSIC, prefs.read_preference(/datum/preference/numeric/musicvol))
			mob.update_music_volume(CHANNEL_ADMIN, prefs.read_preference(/datum/preference/numeric/musicvol))
		else*/
		var/vol = input(usr, "Current music power: [prefs.read_preference(/datum/preference/numeric/musicvol)]",, 100) as null|num
		if(!vol)
			if(vol != 0)
				return
		vol = min(vol, 100)
		prefs.write_preference(/datum/preference/numeric/musicvol, vol)
		prefs.save_preferences()

		mob.update_music_volume(CHANNEL_MUSIC, prefs.read_preference(/datum/preference/numeric/musicvol))
		mob.update_music_volume(CHANNEL_LOBBYMUSIC, prefs.read_preference(/datum/preference/numeric/musicvol))
		mob.update_music_volume(CHANNEL_ADMIN, prefs.read_preference(/datum/preference/numeric/musicvol))
		mob.update_music_volume(CHANNEL_BUZZ, prefs.read_preference(/datum/preference/numeric/musicvol))
		mob.update_music_volume(CHANNEL_AMBIENCE, prefs.read_preference(/datum/preference/numeric/musicvol))


/client/verb/change_master_vol()
	set category = "Preferences.Sound"
	set name = "ChangeVolPower"

	if(prefs)
		var/vol = input(usr, "Current volume power: [prefs.read_preference(/datum/preference/numeric/mastervol)]",, 100) as null|num
		if(!vol)
			if(vol != 0)
				return
		vol = min(vol, 100)
		prefs.write_preference(/datum/preference/numeric/mastervol, vol)
		prefs.save_preferences()

		mob.update_channel_volume(CHANNEL_AMBIENCE, prefs.read_preference(/datum/preference/numeric/mastervol))

/client/proc/play_local_sound(S as sound)
	set category = "GameMaster.Sound"
	set name = "Play Local Sound"
	if(!check_rights(R_SOUND))
		return

	log_admin("[key_name(src)] played a local sound [S]")
	message_admins("[key_name_admin(src)] played a local sound [S]")
	playsound(src.mob, S, 50, FALSE, FALSE)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Play Local Sound") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/play_web_sound()
	set category = "GameMaster.Sound"
	set name = "Play Internet Sound"
	if(!check_rights(R_SOUND))
		return

	var/ytdl = CONFIG_GET(string/invoke_youtubedl)
	if(!ytdl)
		to_chat(src, "<span class='boldwarning'>Youtube-dl was not configured, action unavailable</span>") //Check config.txt for the INVOKE_YOUTUBEDL value
		return

	var/web_sound_input = input("Enter content URL (supported sites only, leave blank to stop playing)", "Play Internet Sound via youtube-dl") as text|null
	if(istext(web_sound_input))
		var/web_sound_url = ""
		var/stop_web_sounds = FALSE
		var/list/music_extra_data = list()
		if(length(web_sound_input))

			web_sound_input = trim(web_sound_input)
			if(findtext(web_sound_input, ":") && !findtext(web_sound_input, GLOB.is_http_protocol))
				to_chat(src, "<span class='boldwarning'>Non-http(s) URIs are not allowed.</span>")
				to_chat(src, "<span class='warning'>For youtube-dl shortcuts like ytsearch: please use the appropriate full url from the website.</span>")
				return
			var/list/output = get_web_sound_metadata(web_sound_input)
			var/errorlevel = output[SHELLEO_ERRORLEVEL]
			var/stdout = output[SHELLEO_STDOUT]
			var/stderr = output[SHELLEO_STDERR]
			if(!errorlevel)
				var/list/data
				try
					data = json_decode(stdout)
				catch(var/exception/e)
					to_chat(src, "<span class='boldwarning'>Youtube-dl JSON parsing FAILED:</span>")
					to_chat(src, "<span class='warning'>[html_encode("[e]: [stdout]")]</span>")
					return

				if (data["url"])
					web_sound_url = data["url"]
					// Title and page link come from the remote site and go to everyone's chat.
					var/title = "[data["title"]]"
					var/webpage_url = html_encode(title)
					var/page_link = "[data["webpage_url"]]"
					if(findtext(page_link, GLOB.is_http_protocol) == 1)
						webpage_url = "<a href=\"[html_encode(page_link)]\">[html_encode(title)]</a>"
					music_extra_data["start"] = data["start_time"]
					music_extra_data["end"] = data["end_time"]

					var/res = alert(usr, "Show the title of and link to this song to the players?\n[title]",, "No", "Yes", "Cancel")
					switch(res)
						if("Yes")
							to_chat(world, "<span class='boldannounce'>An admin played: [webpage_url]</span>")
						if("Cancel")
							return

					SSblackbox.record_feedback("nested tally", "played_url", 1, list("[ckey]", "[web_sound_input]"))
					log_admin("[key_name(src)] played web sound: [web_sound_input]")
					message_admins("[key_name(src)] played web sound: [html_encode(web_sound_input)]")
			else
				to_chat(src, "<span class='boldwarning'>Youtube-dl URL retrieval FAILED:</span>")
				to_chat(src, "<span class='warning'>[html_encode(stderr)]</span>")

		else //pressed ok with blank
			log_admin("[key_name(src)] stopped web sound")
			message_admins("[key_name(src)] stopped web sound")
			web_sound_url = null
			stop_web_sounds = TRUE

		if(web_sound_url && !findtext(web_sound_url, GLOB.is_http_protocol))
			to_chat(src, "<span class='boldwarning'>BLOCKED: Content URL not using http(s) protocol</span>")
			to_chat(src, "<span class='warning'>The media provider returned a content URL that isn't using the HTTP or HTTPS protocol</span>")
			return
		if(web_sound_url || stop_web_sounds)
			for(var/mob/M as anything in GLOB.player_list)
				var/client/C = M.client
				if((C.prefs.read_preference(/datum/preference/bitwise/toggles) & SOUND_MIDI))
					SEND_SOUND(C, sound(null, channel = CHANNEL_LOBBYMUSIC))
					SEND_SOUND(C, sound(null, channel = CHANNEL_ADMIN))
					if(!stop_web_sounds)
						C.tgui_panel?.play_music(web_sound_url, music_extra_data)
					else
						C.tgui_panel?.stop_music()

	SSblackbox.record_feedback("tally", "admin_verb", 1, "Play Internet Sound")

/// Asks yt-dlp for the media data of one http(s) URL. Returns the shelleo result list.
/// yt-dlp reads the URL from a file, so the shell never parses it.
/proc/get_web_sound_metadata(url)
	if(!istext(url))
		return list(1, "", "No URL given.")
	url = trim(url)
	if(!length(url) || findtext(url, "\n") || findtext(url, ascii2text(13)))
		return list(1, "", "Give a single URL.")
	if(findtext(url, ":") && !findtext(url, GLOB.is_http_protocol))
		return list(1, "", "Only http(s) URLs are allowed.")
	var/ytdl = CONFIG_GET(string/invoke_youtubedl)
	if(!ytdl)
		return list(1, "", "Youtube-dl is not configured.")

	var/static/request_number = 0
	var/url_file = "data/web_sound_url_[num2text(world.realtime, 12)]_[++request_number].txt"
	if(!text2file(url, url_file))
		fdel(url_file)
		return list(1, "", "Couldn't save the URL for youtube-dl.")
	try
		. = world.shelleo("[ytdl] --geo-bypass --format \"bestaudio\[ext=mp3]/best\[ext=mp4]\[height<=360]/bestaudio\[ext=m4a]/bestaudio\[ext=aac]\" --dump-single-json --no-playlist --batch-file [url_file]")
	catch(var/exception/error)
		fdel(url_file)
		throw error
	fdel(url_file)

/client/proc/set_round_end_sound(S as sound)
	set category = "GameMaster.Sound"
	set name = "Set Round End Sound"
	if(!check_rights(R_SOUND))
		return

	SSticker.SetRoundEndSound(S)

	log_admin("[key_name(src)] set the round end sound to [S]")
	message_admins("[key_name_admin(src)] set the round end sound to [S]")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set Round End Sound") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/stop_sounds()
	set category = "GameMaster.Sound"
	set name = "Stop All Playing Sounds"
	if(!src.holder)
		return

	log_admin("[key_name(src)] stopped all currently playing sounds.")
	message_admins("[key_name_admin(src)] stopped all currently playing sounds.")
	for(var/mob/M in GLOB.player_list)
		SEND_SOUND(M, sound(null))
		var/client/C = M.client
		C.tgui_panel?.stop_music()
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Stop All Playing Sounds") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
