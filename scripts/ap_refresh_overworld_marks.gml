/// ap_refresh_overworld_marks()
// collection updates need no HUD rebuild until the overworld or its map is visible
if (g.room_type == "A")
{
    var _mapVisible = false;
    if (variable_global_exists("PAUSE_MENU"))
        if (instance_exists(global.PAUSE_MENU))
            _mapVisible = global.PAUSE_MENU.canDrawSections > global.PAUSE_MENU.ANIM_FRAMES_DEF;
    if (!_mapVisible)
    {
        global.ap_overworld_marks_dirty = true;
        exit;
    }
}
if (!variable_global_exists("OVERWORLD") || !instance_exists(global.OVERWORLD)) exit;
with (global.OVERWORLD)
{
    if (!variable_global_exists("ap_save_loaded") || !global.ap_save_loaded)
        exit;
    if (!variable_instance_exists(id,"dm_rando_locations") || is_undefined(dm_rando_locations))
        exit;
    if (!variable_global_exists("ap_checked_ids") || is_undefined(global.ap_checked_ids))
        exit;

    var _count = val(dm_rando_locations[?"_MarkerCount"], val(f.dm_rando[?STR_Total+STR_Location+STR_Count]));
    if (is_undefined(_count) || _count <= 0)
        exit;

    // Clear per-OWRC acquired counts, then rebuild
    var _owrc_acquired = ds_map_create();
    var _owrc_logic = ds_map_create();

    var _i, _dk, _owrc, _owrc_, _ap_id, _acq;
    for (_i = 1; _i <= _count; _i++)
    {
        _dk = STR_Location + hex_str(_i);
        _owrc = val(dm_rando_locations[?_dk + STR_OWRC], -1);
        if (_owrc == -1)
        {
            // Location not yet in dm_rando_locations
            var _rm_name = "";
            var _item_id = f.dm_rando[?_dk + STR_Item + STR_ID + STR_Randomized];
            if (!is_undefined(_item_id))
            {
                var _spawn_dk = g.dm_spawn[?_item_id + STR_Spawn + STR_Datakey + STR_Randomized];
                if (is_undefined(_spawn_dk)) _spawn_dk = g.dm_spawn[?_item_id + STR_Spawn + STR_Datakey];
                if (!is_undefined(_spawn_dk))
                    _rm_name = g.dm_spawn[?_spawn_dk + STR_Rm + STR_Name];
            }
            if (is_undefined(_rm_name) || _rm_name == "")
                continue;

            _owrc = g.dm_rm[?_rm_name + STR_OWRC];
            _owrc = val(f.dm_rando[?_rm_name + STR_OWRC], _owrc);
            if (is_undefined(_owrc) || _owrc == -1)
                continue;

            dm_rando_locations[?_dk + STR_OWRC] = _owrc;
        }

        _owrc_ = hex_str(_owrc);
        _ap_id = val(dm_rando_locations[?_dk + "_AP_ID"], 387642575169 + (_i - 1));
        if (is_undefined(dm_rando_locations[?"_MarkerCount"]) && variable_global_exists("ap_location_name_to_id")
        && !is_undefined(global.ap_location_name_to_id))
        {
            var _ap_desc = f.dm_rando[?_dk + STR_Description];
            if (!is_undefined(_ap_desc) && _ap_desc != "")
            {
                var _ap_mapped = ds_map_find_value(global.ap_location_name_to_id, _ap_desc);
                if (!is_undefined(_ap_mapped)) _ap_id = real(_ap_mapped);
            }
        }
        dm_rando_locations[?_dk + "_AP_ID"] = _ap_id;
        _acq = sign(ds_list_find_index(global.ap_checked_ids, _ap_id) != -1);
        dm_rando_locations[?_dk + STR_Acquired] = _acq;

        _owrc_acquired[?_owrc_] = val(_owrc_acquired[?_owrc_]) + _acq;
        var _logic = val(global.ap_in_logic_ids[?_ap_id]);
        if (!is_undefined(dm_rando_locations[?"_MarkerCount"]))
            _logic = val(global.ap_marker_in_logic[?_owrc_+":"+string(_ap_id)]);
        _owrc_logic[?_owrc_] = val(_owrc_logic[?_owrc_]) + (_acq || _logic);

        // Ensure _count1 for this OWRC exists
        if (is_undefined(dm_rando_locations[?_owrc_ + STR_Item + STR_Count]))
            dm_rando_locations[?_owrc_ + STR_Item + STR_Count] = 0;
    }

    // Include the AP-only boss checks when rebuilding acquired totals.
    var _boss_on = false;
    if (variable_global_exists("ap_slot_data") && !is_undefined(global.ap_slot_data))
    {
        var _boss_opt = ds_map_find_value(global.ap_slot_data, "boss_item_locations");
        _boss_on = !is_undefined(_boss_opt) && real(_boss_opt);
    }
    if (is_undefined(dm_rando_locations[?"_MarkerCount"]) && _boss_on)
    {
        var _boss_dungeon, _boss_id, _boss_home;
        for (_boss_dungeon = 1; _boss_dungeon <= 7; _boss_dungeon++)
        {
            _boss_id = undefined;
            if (variable_global_exists("ap_boss_item_location_ids")
            && !is_undefined(global.ap_boss_item_location_ids))
                _boss_id = ds_map_find_value(global.ap_boss_item_location_ids,
                    string(_boss_dungeon));
            if (is_undefined(_boss_id)) continue;
            if (variable_global_exists("ap_created_manifest_ready")
            && global.ap_created_manifest_ready
            && is_undefined(ds_map_find_value(global.ap_created_location_ids, real(_boss_id))))
                continue;
            switch (_boss_dungeon)
            {
                case 1: _boss_home = Area_PalcA+'00'; break;
                case 2: _boss_home = Area_PalcB+'00'; break;
                case 3: _boss_home = Area_PalcC+'00'; break;
                case 4: _boss_home = Area_PalcD+'00'; break;
                case 5: _boss_home = Area_PalcE+'00'; break;
                case 6: _boss_home = Area_PalcF+'00'; break;
                case 7: _boss_home = Area_PalcG+'00'; break;
            }
            _owrc = val(f.dm_rando[?_boss_home+STR_OWRC], g.dm_rm[?_boss_home+STR_OWRC]);
            if (is_undefined(_owrc)) continue;
            _owrc_ = hex_str(_owrc);
            _acq = sign(ds_list_find_index(global.ap_checked_ids, real(_boss_id)) != -1);
            _owrc_acquired[?_owrc_] = val(_owrc_acquired[?_owrc_]) + _acq;
        }
    }

    // Write back per-OWRC acquired counts
    var _ok = ds_map_find_first(_owrc_acquired);
    while (!is_undefined(_ok))
    {
        dm_rando_locations[?_ok + STR_Acquired + STR_Count] = _owrc_acquired[?_ok];
        dm_rando_locations[?_ok + "_LogicCount"] = _owrc_logic[?_ok];
        _ok = ds_map_find_next(_owrc_acquired, _ok);
    }
    ds_map_destroy(_owrc_acquired);
    ds_map_destroy(_owrc_logic);
    global.ap_overworld_marks_dirty = false;
    MarkerCache_dirty = true;

    show_debug_message("AP: Refreshed overworld marks for " + string(_count) + " locations");
}
