/// ap_slot_connected(slot_data)
{
    if (global.ap_manual_disconnect)
    {
        apclient_disconnect();
        exit;
    }
    // reconnecting to a regenerated seed must not replace a loaded AP save's data
    var _savedSeed = undefined;
    if (global.ap_save_loaded) _savedSeed = global.dm_save_file[?"_AP_Seed"];
    var _incoming = json_decode(argument0);
    var _incomingSeed = undefined;
    if (_incoming != -1)
    {
        _incomingSeed = _incoming[?"seed"];
        ds_map_destroy(_incoming);
    }
    if (global.ap_save_loaded && !is_undefined(_savedSeed))
    {
        if (is_undefined(_incomingSeed) || _incomingSeed != _savedSeed)
        {
            global.AP_connected = false;
            global.ap_manual_disconnect = true;
            global.ap_connect_started = 0;
            global.ap_console_failure_shown = true;
            apclient_disconnect();
            global.ap_console_open = true;
            ap_console_add("AP ERROR: SEED DOES NOT MATCH THE LOADED SAVE. RESTART WITH THE CORRECT PROFILE.", "");
            exit;
        }
    }
    else if (!global.ap_save_loaded && !is_undefined(_incomingSeed) && global.ap_seed != _incomingSeed)
    {
        // a regenerated seed at the same address also invalidates queued deliveries
        if (variable_global_exists("ap_pending_items")) ds_list_clear(global.ap_pending_items);
        global.ap_pending_max_index = -1;
        global.ap_items_received_index = -1;
        global.ap_hints_generated = false;
    }
    show_debug_message("AP: Slot connected, slot data chars=" + string(string_length(argument0)));
    global.AP_connected = true;
    global.ap_boss_item_backfill_done = false;
    if (global.ap_map_logic != -1) ds_map_destroy(global.ap_map_logic);
    global.ap_map_logic = -1;
    global.ap_map_logic_dirty = true;
    global.ap_map_logic_ready = false;
    ds_map_clear(global.ap_in_logic_ids);
    ds_map_clear(global.ap_marker_in_logic);
    global.ap_marker_logic_ready = false;
    ds_map_clear(global.ap_logic_received);
    ds_map_clear(global.ap_logic_item_counts);
    // The DLL omits empty ReceivedItems callbacks. Start with empty inventory;
    // replayed batches populate it and still detect any missing indices.
    global.ap_logic_inventory_ready = true;
    global.ap_logic_received_max = -1;
    ap_connection_trace("apply slot data begin");
    ap_apply_slot_data(argument0);
    if (!global.ap_created_manifest_error && global.ap_save_loaded)
        ap_overworld_apply(f.dm_rando);
    ap_connection_trace("apply slot data end");
    if (global.ap_created_manifest_error || !global.ap_created_manifest_ready)
    {
        global.AP_connected = false;
        if (global.AP_last_error == "")
            global.AP_last_error = "Invalid ZALiA slot data.";
        show_debug_message("AP: Disconnecting: " + global.AP_last_error);
        global.ap_connect_started = 0;
        global.ap_console_failure_shown = true;
        apclient_disconnect();
        if (!global.ap_console_open)
        {
            ap_console_edit("set", "", false);
            keyboard_string = "";
        }
        global.ap_console_open = true;
        ap_console_add("AP ERROR: " + global.AP_last_error + " USE /CONNECT TO RETRY.", "");
        show_message(global.AP_last_error);
        exit;
    }
    global.ap_console_failure_shown = false;
    global.ap_ever_connected = true;
    global.AP_connected_slot = global.ap_slot;
    global.AP_last_error = "";
    global.ap_connect_started = 0;
    ap_console_add("CONNECTED TO " + global.ap_server + " AS " + global.ap_slot, "");
    if (global.ap_console_close_on_connect && room == rmB_Title
    &&  global.ap_console_open && global.ap_console_input == "")
    {
        global.ap_console_open = false;
        global.ap_console_capture_input = true;
        keyboard_string = "";
    }
    global.ap_console_close_on_connect = false;

    // Load srv's confirmed checked locations.
    if (!variable_global_exists("ap_checked_ids"))
        global.ap_checked_ids = ds_list_create();
    else
        ds_list_clear(global.ap_checked_ids);

    // apclient_get_checked_locations() returns a GML struct string
    ap_connection_trace("read checked locations begin");
    var _server_checked = apclient_get_checked_locations();
    ap_connection_trace("read checked locations end chars=" + string(string_length(_server_checked)));
    var _chk_key = "global.ap_checked_locations[";
    var _chk_klen = string_length(_chk_key);
    var _chk_raw = _server_checked;
    var _chk_added = 0;
    // Safety cap against malformed input.
    var _chk_cap = ds_map_size(global.ap_created_location_ids) + 16;
    if (_chk_cap < 200) _chk_cap = 200;
    repeat(_chk_cap)
    {
        var _chk_p = string_pos(_chk_key, _chk_raw);
        if (_chk_p == 0) break;
        _chk_raw = string_delete(_chk_raw, 1, _chk_p + _chk_klen - 1);
        // _chk_raw starts at the index digit(s)
        var _chk_eq = string_pos("]=", _chk_raw);
        if (_chk_eq == 0) break;
        // Remove index digits + "]="
        _chk_raw = string_delete(_chk_raw, 1, _chk_eq + 1);
        // _chk_raw now starts at the value
        var _chk_semi = string_pos(";", _chk_raw);
        if (_chk_semi == 0) break;
        var _chk_val = real(string_copy(_chk_raw, 1, _chk_semi - 1));
        _chk_raw = string_delete(_chk_raw, 1, _chk_semi);
        if (_chk_val > 0 && ds_list_find_index(global.ap_checked_ids, _chk_val) == -1)
        {
            ds_list_add(global.ap_checked_ids, _chk_val);
            _chk_added++;
        }
    }
    show_debug_message("AP: Loaded " + string(ds_list_size(global.ap_checked_ids)) + " checked locations (" + string(_chk_added) + " new from server)");

    // Refresh overworld checkmark data with srv-accurate
    ap_connection_trace("refresh map marks begin");
    ap_refresh_overworld_marks();
    ap_connection_trace("refresh map marks end");

    // Scout all ZALiA locations to cache
    ds_map_clear(global.ap_scouted_flags);
    ds_map_clear(global.ap_scouted_players);
    ds_map_clear(global.ap_scouted_item_ids);
    ds_map_clear(global.ap_scouted_sprites);
    ds_map_clear(global.ap_scouted_item_types);
    // Scout every real location for this slot.
    var _scout_ids = "[";
    var _loc_count = 0;

    // Scout precisely the authoritative created-location set.
    var _created_id = ds_map_find_first(global.ap_created_location_ids);
    while (!is_undefined(_created_id))
    {
        if (_loc_count > 0) _scout_ids += ",";
        _scout_ids += string(_created_id);
        _loc_count++;
        _created_id = ds_map_find_next(global.ap_created_location_ids, _created_id);
    }
    _scout_ids += "]";
    ap_connection_trace("scout request begin locations=" + string(_loc_count));
    apclient_location_scouts(_scout_ids, 0);
    ap_connection_trace("scout request returned");
    show_debug_message("AP: Scouting " + string(_loc_count) + " locations");

    // Store local player number for cross-world
    global.ap_local_player = apclient_get_player_number();

    // Read DeathLink setting from slot_data
    var _dl = ds_map_find_value(global.ap_slot_data, "death_link");
    global.ap_deathlink_enabled = (!is_undefined(_dl) && _dl == 1);
    if (global.ap_deathlink_enabled)
    {
        // Set DeathLink tag at srv
        apclient_connect_update('["DeathLink"]');
        show_debug_message("AP: DeathLink enabled");
    }
    else
        show_debug_message("AP: DeathLink disabled");
}
