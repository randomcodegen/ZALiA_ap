/// ap_console_command(line)
var _line = argument0;
var _space = string_pos(" ", _line);
var _command = string_upper(_line);
var _value = "";
if (_space > 0)
{
    _command = string_upper(string_copy(_line, 1, _space - 1));
    _value = string_copy(_line, _space + 1, string_length(_line));
}
if (string_char_at(_line, 1) != "/")
{
    ap_console_add("YOU: " + _line, "");
    if (!global.AP_connected) ap_console_add("CHAT REQUIRES AN AP CONNECTION. USE /CONNECT.", "");
    else if (!apclient_say(_line)) ap_console_add("AP MESSAGE FAILED TO SEND", "");
    exit;
}

if (_command == "/HELP")
{
    ap_console_add("/SERVER (OR /HOST) ADDRESS | /PORT NUMBER | /SLOT NAME | /PASSWORD VALUE", "");
    ap_console_add("/CONNECT | /DISCONNECT | /STATUS | /CLEAR | /QUIT (STOP AP CLIENT)", "");
    ap_console_add("/MARKERS ON/OFF/TOGGLE (F7): OVERWORLD CHECK MARKERS AND XP POPUP", "");
    ap_console_add("F1/ESC: CLOSE | TAB: COMPLETE | UP/DOWN: HISTORY | PGUP/PGDN/WHEEL: SCROLL", "");
    ap_console_add("LEFT/RIGHT/HOME/END: CARET | SHIFT: SELECT | CTRL+A/C/X/V: SELECT/COPY/CUT/PASTE", "");
    ap_console_add("CHAT AND !COMMANDS GO TO AP. !HINT AND !HINT_LOCATION COMPLETE SEED NAMES.", "");
}
else if (_command == "/HOST" || _command == "/SERVER")
{
    if (_value == "") ap_console_add("SERVER: " + global.ap_console_server, "");
    else if (!ap_console_valid_server(_value))
        ap_console_add("INVALID SERVER. USE HOST:PORT, ws://HOST:PORT OR wss://HOST:PORT.", "");
    else
    {
        global.ap_console_server = _value;
        ap_console_add("SERVER SET: " + _value + ". /CONNECT APPLIES IT.", "");
    }
}
else if (_command == "/PORT")
{
    var _address = global.ap_console_server;
    var _start = string_pos("://", _address);
    if (_start > 0) _start += 3;
    else _start = 1;
    var _last = 0;
    var _i;
    // Aa bracketed IPv6 literal may contain colons that belong to the host
    var _close = string_pos("]", _address);
    for (_i = max(_start, _close + 1); _i <= string_length(_address); _i++)
        if (string_char_at(_address, _i) == ":") _last = _i;
    if (_last > 0) _address = string_copy(_address, 1, _last - 1);
    _address += ":" + _value;
    if (_value == "" || !ap_console_valid_server(_address))
        ap_console_add("PORT MUST BE 1..65535.", "");
    else
    {
        global.ap_console_server = _address;
        ap_console_add("SERVER SET: " + _address + ". /CONNECT APPLIES IT.", "");
    }
}
else if (_command == "/SLOT")
{
    var _valid = string_length(_value) <= 255;
    var _i, _code;
    for (_i = 1; _i <= string_length(_value); _i++)
    {
        _code = ord(string_char_at(_value, _i));
        if (_code < 32 || _code == 127) _valid = false;
    }
    if (_value == "") ap_console_add("SLOT: " + global.ap_console_slot, "");
    else if (!_valid) ap_console_add("INVALID SLOT NAME (MAX 255 CHARACTERS).", "");
    else
    {
        global.ap_console_slot = _value;
        ap_console_add("SLOT SET: " + _value + ". /CONNECT APPLIES IT.", "");
    }
}
else if (_command == "/PASSWORD")
{
    global.ap_password = _value;
    if (_value == "") ap_console_add("PASSWORD CLEARED.", "");
    else ap_console_add("PASSWORD SET IN MEMORY. /CONNECT APPLIES IT.", "");
}
else if (_command == "/CONNECT")
{
    if (!ap_console_valid_server(global.ap_console_server) || global.ap_console_slot == "")
    {
        ap_console_add("SET A VALID /SERVER AND /SLOT FIRST.", "");
        exit;
    }
    if (global.ap_save_loaded && global.ap_ever_connected
    && (global.ap_console_server != global.ap_server || global.ap_console_slot != global.ap_slot))
    {
        ap_console_add("RESTART THE GAME BEFORE CHANGING SERVER OR SLOT WITH A LOADED SAVE. SETTINGS ARE STAGED.", "");
        exit;
    }
    global.ap_manual_disconnect = true;
    apclient_disconnect();
    if (global.ap_console_server != global.ap_server || global.ap_console_slot != global.ap_slot)
    {
        // before a save is loaded, switching profiles discards the old delivery queue
        if (variable_global_exists("ap_pending_items")) ds_list_clear(global.ap_pending_items);
        global.ap_pending_max_index = -1;
        global.ap_items_received_index = -1;
        global.ap_hints_generated = false;
        ds_list_clear(global.ap_console_items);
        ds_list_clear(global.ap_console_locations);
        global.ap_console_completion_input = "";
    }
    global.ap_server = global.ap_console_server;
    global.ap_slot = global.ap_console_slot;
    ini_open(global.ap_config_path);
    ini_write_string("Connection", "server", global.ap_server);
    ini_write_string("Connection", "slot", global.ap_slot);
    ini_key_delete("Connection", "password");
    ini_close();
    global.AP_connected = false;
    global.AP_connect_attempted = false;
    global.AP_slot_connect_attempted = false;
    global.ap_connect_started = 0;
    global.AP_last_error = "";
    global.ap_console_failure_shown = false;
    global.ap_manual_disconnect = false;
    global.ap_console_close_on_connect = room == rmB_Title && global.ap_console_open;
    ap_console_add("CONNECTING TO " + global.ap_server + " AS " + global.ap_slot, "");
}
else if (_command == "/DISCONNECT" || _command == "/QUIT")
{
    global.ap_manual_disconnect = true;
    apclient_disconnect();
    global.AP_connected = false;
    global.AP_connect_attempted = true;
    global.AP_slot_connect_attempted = false;
    global.ap_connect_started = 0;
    global.ap_console_failure_shown = true;
    global.ap_console_close_on_connect = false;
    ap_console_add("AP STOPPED. /CONNECT RESTARTS IT.", "");
}
else if (_command == "/STATUS")
{
    var _status = "OFFLINE";
    if (global.AP_connected) _status = "ONLINE";
    ap_console_add("AP: " + _status + " (STATE " + string(apclient_get_state()) + ")", "");
    ap_console_add("ACTIVE: " + global.ap_server + " | " + global.ap_slot, "");
    ap_console_add("STAGED: " + global.ap_console_server + " | " + global.ap_console_slot, "");
    ap_console_add("CHECKED: " + string(ds_list_size(global.ap_checked_ids))
        + " | SEED CHECKS: " + string(ds_map_size(global.ap_created_location_ids)), "");
}
else if (_command == "/CLEAR")
{
    ds_list_clear(global.ap_console_log);
    ds_list_clear(global.ap_console_colors);
    ds_list_clear(global.ap_message_buffer);
    ds_list_clear(global.ap_message_colors);
    ds_list_clear(global.ap_message_timers);
    global.ap_console_scroll = 0;
}
else if (_command == "/MARKERS")
{
    _value = string_upper(_value);
    var _enabled = global.ap_show_markers;
    if (_value == "" || _value == "TOGGLE") _enabled = !_enabled;
    else if (_value == "ON") _enabled = true;
    else if (_value == "OFF") _enabled = false;
    else if (_value != "")
    {
        ap_console_add("USE ON/OFF (OR /MARKERS TOGGLE).", "");
        exit;
    }
    global.ap_show_markers = _enabled;
    var _state = "OFF";
    if (_enabled) _state = "ON";
    ap_console_add(_command + ": " + _state, "");
    ini_open(global.ap_config_path);
    ini_write_real("Display", "markers", global.ap_show_markers);
    ini_close();
}
else ap_console_add("UNKNOWN LOCAL COMMAND. USE /HELP.", "");
