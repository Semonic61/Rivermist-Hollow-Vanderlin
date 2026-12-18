/// An outdated copy of a map json is traced back to its source; a current copy, a custom map and an ambiguous copy are left alone.
/datum/unit_test/saved_map_choice
	var/saved_path = "data/unit_test_saved_map.json"

/datum/unit_test/saved_map_choice/Destroy()
	fdel(saved_path)
	return ..()

/datum/unit_test/saved_map_choice/proc/save(list/json)
	fdel(saved_path)
	text2file(json_encode(json), saved_path)

/datum/unit_test/saved_map_choice/Run()
	fdel(saved_path)
	TEST_ASSERT_NULL(find_newer_map_json(saved_path), "A missing saved map choice was traced to a map json")

	// Every map json, saved as it is, counts as current.
	var/list/by_name_and_path = list()
	for(var/entry in flist("[MAP_DIRECTORY_MAPS]/"))
		if(copytext(entry, -5) != ".json")
			continue
		var/path = "[MAP_DIRECTORY_MAPS]/[entry]"
		var/list/json = safe_json_decode(file2text(path))
		if(!islist(json) || !json["map_name"])
			continue
		save(json)
		TEST_ASSERT_NULL(find_newer_map_json(saved_path), "A fresh copy of [path] counts as outdated")
		LAZYADD(by_name_and_path["[json["map_name"]]|[json["map_path"]]"], path)

	for(var/key in by_name_and_path)
		var/list/paths = by_name_and_path[key]
		var/list/json = safe_json_decode(file2text(paths[1]))
		// What an old copy looks like: a json that has changed since.
		json["unit_test_old_setting"] = TRUE
		save(json)
		if(length(paths) == 1)
			TEST_ASSERT_EQUAL(find_newer_map_json(saved_path), paths[1], "An outdated copy of [paths[1]] was not traced back to it")
		else
			TEST_ASSERT_NULL(find_newer_map_json(saved_path), "An outdated copy that could come from any of [english_list(paths)] was traced to one of them")

	save(list("map_name" = "Unit Test Custom Map", "map_path" = "custom", "map_file" = "nothing.dmm"))
	TEST_ASSERT_NULL(find_newer_map_json(saved_path), "A custom map was traced to a map json")
