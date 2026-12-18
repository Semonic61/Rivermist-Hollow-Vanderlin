/obj/structure/flora
	/// SEASON_LEAVES_* look of the leaves on this flora.
	var/season_leaves
	/// Icon of the leaf overlay that replaces the default one of a tree part.
	var/season_leaf_icon
	/// Icon state of that overlay.
	var/season_leaf_state

/// Shows the leaves of a SEASON_LEAVES_* look. Returns TRUE if the look changed.
/obj/structure/flora/proc/apply_season_leaves(leaves)
	return FALSE

/// Picks the leaf overlay of a look for a tree part that carries the common leaves.
/obj/structure/flora/proc/pick_season_leaf_overlay(leaves)
	var/list/look = get_season_leaf_appearance(SEASON_LEAF_CENTER, leaves)
	if(!look)
		return FALSE
	season_leaves = leaves
	season_leaf_icon = look[1]
	season_leaf_state = look[rand(2, length(look))]
	return TRUE

/// list(icon, icon state, ...) for a SEASON_LEAF_* kind in a SEASON_LEAVES_* look, or null.
/proc/get_season_leaf_appearance(kind, leaves)
	if(!kind)
		return null
	var/list/looks = SSseason.leaf_appearances[kind]
	return looks?[leaves]

/// Whether a tree part with this underlay carries the common leaves.
/proc/is_season_leaf_underlay(underlay)
	return underlay == "center-leaf" || underlay == "center-leaf-cold"

/obj/structure/flora/newtree
	season_leaves = SEASON_LEAVES_GREEN

/obj/structure/flora/newtree/snow
	season_leaves = SEASON_LEAVES_COLD

/obj/structure/flora/newtree/Initialize(mapload, ...)
	. = ..()
	SSseason.catch_up_flora(src)

/obj/structure/flora/newtree/update_overlays()
	. = ..()
	if(!season_leaf_state)
		return
	var/mutable_appearance/leaf_overlay = mutable_appearance(season_leaf_icon, season_leaf_state, layer - 0.01)
	leaf_overlay.dir = dir
	. += leaf_overlay

/obj/structure/flora/newtree/apply_season_leaves(leaves)
	if(season_leaves == leaves || burnt || !is_season_leaf_underlay(initial(underlay_base)))
		return FALSE
	if(!pick_season_leaf_overlay(leaves))
		return FALSE
	underlay_base = null
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/structure/flora/newbranch
	season_leaves = SEASON_LEAVES_GREEN

/obj/structure/flora/newbranch/snow
	season_leaves = SEASON_LEAVES_COLD

/obj/structure/flora/newbranch/connector/snow
	season_leaves = SEASON_LEAVES_COLD

/obj/structure/flora/newbranch/Initialize(mapload, ...)
	. = ..()
	SSseason.catch_up_flora(src)

/obj/structure/flora/newbranch/update_overlays()
	. = ..()
	if(!season_leaf_state)
		return
	var/mutable_appearance/leaf_overlay = mutable_appearance(season_leaf_icon, season_leaf_state, layer - 0.01)
	leaf_overlay.dir = dir
	. += leaf_overlay

/obj/structure/flora/newbranch/apply_season_leaves(leaves)
	if(season_leaves == leaves || !is_season_leaf_underlay(initial(underlay_base)))
		return FALSE
	if(!pick_season_leaf_overlay(leaves))
		return FALSE
	underlay_base = null
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/structure/flora/newleaf
	season_leaves = SEASON_LEAVES_GREEN

/obj/structure/flora/newleaf/snow
	season_leaves = SEASON_LEAVES_COLD

/obj/structure/flora/newleaf/corner/snow
	season_leaves = SEASON_LEAVES_COLD

/obj/structure/flora/newleaf/Initialize(mapload, ...)
	. = ..()
	SSseason.catch_up_flora(src)

/obj/structure/flora/newleaf/apply_season_leaves(leaves)
	if(season_leaves == leaves)
		return FALSE
	var/kind
	switch(initial(icon_state))
		if("center-leaf1", "center-leaf-cold1")
			kind = SEASON_LEAF_CENTER
		if("corner-leaf1", "corner-leaf-cold1")
			kind = SEASON_LEAF_CORNER
	var/list/look = get_season_leaf_appearance(kind, leaves)
	if(!look)
		return FALSE
	season_leaves = leaves
	icon = look[1]
	icon_state = look[rand(2, length(look))]
	return TRUE
