/**
 * The saved map choice (data/next_map.json) is a copy of a map json, made when the map was picked. When that json
 * changes later, the copy keeps the old map files and z-level traits until someone picks a map again.
 *
 * Returns the path of the json under _maps/ that the saved copy came from, when the two no longer match.
 * Returns null when the copy is current, when it was not made from a json under _maps/ (a custom map),
 * or when more than one json shares its name and path and none matches it.
 */
/proc/find_newer_map_json(saved_path = PATH_TO_NEXT_MAP_JSON)
	if(!fexists(saved_path))
		return null
	var/list/saved = safe_json_decode(file2text(saved_path))
	if(!islist(saved) || !saved["map_name"])
		return null
	// Compared as decoded data, so line endings and spacing do not count as a change.
	var/saved_text = json_encode(saved)
	var/list/sources = list()
	for(var/entry in flist("[MAP_DIRECTORY_MAPS]/"))
		if(copytext(entry, -5) != ".json")
			continue
		var/path = "[MAP_DIRECTORY_MAPS]/[entry]"
		var/list/current = safe_json_decode(file2text(path))
		if(!islist(current) || current["map_name"] != saved["map_name"] || current["map_path"] != saved["map_path"])
			continue
		if(json_encode(current) == saved_text)
			return null
		sources += path
	return length(sources) == 1 ? sources[1] : null
