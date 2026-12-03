/// ap_init()
{
    global.AP_RENDER_FORMAT_TEXT = 0;
    global.AP_RENDER_FORMAT_HTML = 1;
    global.AP_RENDER_FORMAT_ANSI = 2;
    global.AP_STATE_DISCONNECTED = 0;
    global.AP_STATE_SOCKET_CONNECTING = 1;
    global.AP_STATE_SOCKET_CONNECTED = 2;
    global.AP_STATE_ROOM_INFO = 3;
    global.AP_STATE_SLOT_CONNECTED = 4;
    global.AP_CLIENT_STATUS_UNKNOWN = 0;
    global.AP_CLIENT_STATUS_READY = 10;
    global.AP_CLIENT_STATUS_PLAYING = 20;
    global.AP_CLIENT_STATUS_GOAL = 30;
    global.AP_JSON_MISSING = -1;
    global.AP_JSON_OBJECT = 0;
    global.AP_JSON_ARRAY = 1;
    global.AP_JSON_STRING = 2;
    global.AP_JSON_NUMBER = 3;
    global.AP_JSON_NULL = 4;

    // Slot data and seed (initialized as empty)
    global.ap_slot_data = ds_map_create();
    global.ap_seed = 0;
    global.ap_location_name_to_id = undefined;
    // Individual Kakusu checks are matched by their index
    global.ap_kakusu_id_by_index = undefined;
    global.ap_slot_kakusu_location_ids = undefined;
    global.ap_created_location_ids = ds_map_create();
    global.ap_created_location_indices = ds_map_create();
    global.ap_created_manifest_ready = false;
    global.ap_created_manifest_error = false;
    global.ap_location_manifest_version = 0;
    // Which Kakusu indices were randomly chosen this seed
    global.ap_kakusu_selected = undefined;
    // Reverse map (AP location id -> location name)
    global.ap_id_to_location_name = ds_map_create();
    // Highest local location number in use
    global.ap_max_loc_num = 168;

    // Location data drift detection (see ap_compute_location_checksum.gml)
    global.ap_slotdata_location_checksum = "";
    global.ap_location_data_stale = false;

    // Message buffer for in-game AP message display
    global.ap_message_buffer = ds_list_create();
    global.ap_message_colors = ds_list_create();
    global.ap_message_timers = ds_list_create(); // per-message countdown (milliseconds)

    // F1 Archipelago console
    global.ap_console_open = false;
    global.ap_console_capture_input = false;
    global.ap_console_close_on_connect = false;
    global.ap_console_input = "";
    global.ap_console_cursor = 0;
    global.ap_console_anchor = 0;
    global.ap_console_repeat_key = -1;
    global.ap_console_repeat_at = 0;
    global.ap_console_server = global.ap_server;
    global.ap_console_slot = global.ap_slot;
    global.ap_manual_disconnect = false;
    ini_open(global.ap_config_path);
    global.ap_show_markers = ini_read_real("Display", "markers", 1) != 0;
    ini_key_delete("Display", "out_of_logic");
    ini_key_delete("Display", "item_markers");
    ini_close();
    global.ap_console_suggestion = "";
    global.ap_console_log = ds_list_create();
    global.ap_console_colors = ds_list_create();
    global.ap_console_scroll = 0;
    global.ap_console_history = ds_list_create();
    global.ap_console_history_index = -1;
    global.ap_console_history_draft = "";
    global.ap_console_commands = ds_list_create();
    global.ap_console_items = ds_list_create();
    global.ap_console_locations = ds_list_create();
    global.ap_console_matches = ds_list_create();
    global.ap_console_completion_input = "";
    global.ap_console_match_index = -1;
    ds_list_add(global.ap_console_commands,
        "!HELP", "!STATUS", "!PLAYERS", "!MISSING", "!CHECKED",
        "!REMAINING", "!HINT", "!HINT_LOCATION", "!LICENSE", "!OPTIONS",
        "!ADMIN", "!GETITEM", "!RELEASE", "!COLLECT", "!COUNTDOWN", "!ALIAS",
        "/HELP", "/HOST", "/SERVER", "/PORT", "/SLOT", "/PASSWORD",
        "/CONNECT", "/DISCONNECT", "/STATUS", "/QUIT", "/CLEAR",
        "/MARKERS");

    // Items received high-water mark (prevents double-grant)
    global.ap_items_received_index = -1;

    // Track checked locations for re-send on reconnect
    global.ap_checked_ids = ds_list_create();
    global.ap_checked_reconcile_timer = 0;
    global.ap_overworld_marks_dirty = false;

    global.ap_map_logic = -1;
    global.ap_map_logic_dirty = true;
    global.ap_map_logic_ready = false;
    global.ap_in_logic_ids = ds_map_create();
    global.ap_marker_in_logic = ds_map_create();
    global.ap_marker_logic_ready = false;
    global.ap_logic_received = ds_map_create();
    global.ap_logic_item_counts = ds_map_create();
    global.ap_logic_inventory_ready = false;
    global.ap_logic_received_max = -1;

    // Local player slot (set on slot connect)
    global.ap_local_player = -1;

    // Scouted item data: populated by ap_location_info
    global.ap_scouted_flags = ds_map_create();
    global.ap_scouted_players = ds_map_create();
    global.ap_scouted_item_ids = ds_map_create();
    global.ap_scouted_item_names = ds_map_create();
    global.ap_scouted_sprites = ds_map_create();
    global.ap_scouted_item_types = ds_map_create();

    global.ap_room_shuffle_layout = ds_map_create();
    global.ap_room_shuffle_disabled = ds_map_create();
    global.ap_room_shuffle_exits = ds_map_create();
    global.ap_room_shuffle_exits_json = "{}";
    global.ap_room_shuffle_ready = false;
    global.ap_room_shuffle_enabled = false;
    global.ap_disable_town_tunnels = false;
    global.ap_room_shuffle_connections = 0;
    global.ap_room_shuffle_json = "{}";
    global.ap_room_logic_checksum = "";
    global.ap_overworld_data = ds_map_create();
    global.ap_overworld_ready = false;
    global.ap_overworld_enabled = false;
    global.ap_overworld_json = "{}";

    // DeathLink support
    global.ap_deathlink_enabled = false;
    global.ap_deathlink_remote_pending = false;
    global.ap_deathlink_last_time = -1;

    // Tracks whether we've ever conn successfully
    global.ap_ever_connected = false;

    // Tracks whether dynamic hints have been generated
    global.ap_hints_generated = false;

    // Pending items processing: set to true after
    global.ap_pending_ready = false;

    // Set to true by file_load.gml once a save is loaded
    global.ap_save_loaded = false;

    // Highest item index seen
    global.ap_pending_max_index = -1;

    // P-Bag XP banked from grants that happened
    global.ap_deferred_xp = 0;
    global.ap_pbag_popup_xp = 0;
    global.ap_pbag_popup_timer = 0;

    // Count of 1-Up dolls received from the AP
    global.ap_received_dolls = 0;
}
