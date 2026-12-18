// Bags that dungeon caches rarely hand out, already filled from the cache's own loot table.

/// Fills bag with items rolled from table (or a new table_type); returns how many went in.
/proc/fill_dungeon_spoils_bag(obj/item/storage/bag, datum/loot_table/table, table_type, mob/living/looter, delve_level = 1, item_rarity = 1, fill_min = 3, fill_max = 6)
	var/datum/component/storage/bag_storage = bag.GetComponent(/datum/component/storage)
	if(!bag_storage)
		return 0
	var/datum/loot_table/own_table
	if(!istype(table))
		if(!ispath(table_type, /datum/loot_table))
			return 0
		own_table = new table_type
		table = own_table
	// Only items the bag can hold, and never another bag.
	var/list/candidates = list()
	var/list/pool = table.return_list(looter, delve_level, item_rarity)
	for(var/path in pool)
		if(!ispath(path, /obj/item) || ispath(path, /obj/item/storage))
			continue
		var/obj/item/item_path = path
		if(initial(item_path.w_class) > bag_storage.max_w_class)
			continue
		candidates[path] = pool[path]
	if(own_table)
		qdel(own_table)
	if(!length(candidates))
		return 0
	var/wanted = rand(fill_min, fill_max)
	var/placed = 0
	var/attempts = wanted * 4
	while(placed < wanted && attempts-- > 0)
		var/item_type = pickweight(candidates)
		var/obj/item/new_item = new item_type(bag.loc)
		if(QDELETED(new_item))
			continue
		if(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, new_item, null, TRUE, FALSE))
			placed++
			continue
		new_item.inventory_flip(null, TRUE)
		if(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, new_item, null, TRUE, FALSE))
			placed++
			continue
		qdel(new_item)
	return placed

/obj/item/storage/belt/pouch/dungeon_spoils
	/// Loot table rolled when the pouch spawns without one
	var/default_fill_table = /datum/loot_table/dungeon/tier1

/obj/item/storage/belt/pouch/dungeon_spoils/Initialize(mapload, datum/loot_table/fill_table, mob/living/looter, delve_level = 1, item_rarity = 1)
	. = ..(mapload)
	if(. == INITIALIZE_HINT_QDEL)
		return
	fill_dungeon_spoils_bag(src, fill_table, default_fill_table, looter, delve_level, item_rarity)

/obj/item/storage/backpack/satchel/dungeon_spoils
	/// Loot table rolled when the satchel spawns without one
	var/default_fill_table = /datum/loot_table/dungeon/tier1

/obj/item/storage/backpack/satchel/dungeon_spoils/Initialize(mapload, datum/loot_table/fill_table, mob/living/looter, delve_level = 1, item_rarity = 1)
	. = ..(mapload)
	if(. == INITIALIZE_HINT_QDEL)
		return
	fill_dungeon_spoils_bag(src, fill_table, default_fill_table, looter, delve_level, item_rarity)

/obj/item/storage/backpack/backpack/dungeon_spoils
	/// Loot table rolled when the backpack spawns without one
	var/default_fill_table = /datum/loot_table/dungeon/tier2

/obj/item/storage/backpack/backpack/dungeon_spoils/Initialize(mapload, datum/loot_table/fill_table, mob/living/looter, delve_level = 1, item_rarity = 1)
	. = ..(mapload)
	if(. == INITIALIZE_HINT_QDEL)
		return
	fill_dungeon_spoils_bag(src, fill_table, default_fill_table, looter, delve_level, item_rarity)
