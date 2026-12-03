/// ap_room_shuffle_decode(slot data map)
global.ap_room_shuffle_ready = false;
global.ap_room_shuffle_enabled = false;
var _dm = argument0;
var _scope = val(_dm[?"room_shuffle_scope"]);
var _percent = val(_dm[?"room_shuffle_percent"], 100);
var _bossActive = val(_dm[?"room_boss_shuffle_active"]);
var _connections = val(_dm[?"room_shuffle_connections"]);
var _checksum = val(_dm[?"room_logic_checksum"], "");
var _version = val(_dm[?"room_shuffle_version"]);
var _json = _dm[?"room_shuffle_layout"];
var _exitsJson = _dm[?"room_shuffle_exits"];
var _disabledJson = _dm[?"room_shuffle_disabled_exits"];
if (_version == 0 && _scope == 0)
{
    _json = "{}";
    _disabledJson = "{}";
    _exitsJson = "{}";
}
else if (!isVal(_version,1,2) || !is_string(_json) || !is_string(_disabledJson) || !is_string(_exitsJson)
|| !is_string(_checksum))
{
    global.AP_last_error = "Room shuffle slot data is missing or uses an unsupported version.";
    global.ap_created_manifest_error = true;
    return false;
}
if (_scope < 0 || _scope > 3 || _scope != floor(_scope)
|| !isVal(_connections,0,1) || (_connections && _version < 2)
|| _percent < 0 || _percent > 100 || _percent != floor(_percent)
|| ((_scope > 0 && _percent > 0 || _bossActive) && string_length(_checksum) != 64))
{
    global.AP_last_error = "Invalid room shuffle settings or missing room-logic checksum.";
    global.ap_created_manifest_error = true;
    return false;
}
var _layout = json_decode(_json);
var _disabled = json_decode(_disabledJson);
var _exits = json_decode(_exitsJson);
if (_layout == -1 || _disabled == -1 || _exits == -1)
{
    if (_layout != -1) ds_map_destroy(_layout);
    if (_disabled != -1) ds_map_destroy(_disabled);
    if (_exits != -1) ds_map_destroy(_exits);
    global.AP_last_error = "Could not decode the Archipelago room shuffle layout.";
    global.ap_created_manifest_error = true;
    return false;
}
var _seen = ds_map_create();
var _valid = ds_map_size(_layout) <= 793 && ds_map_size(_exits) <= 4096 && ds_map_size(_disabled) <= 4096;
var _position = ds_map_find_first(_layout);
while (!is_undefined(_position))
{
    var _physical = _layout[?_position];
    if (!ap_room_shuffle_valid_room(_position) || !ap_room_shuffle_valid_room(_physical)
    || !ds_map_exists(_layout, _physical) || ds_map_exists(_seen, _physical))
    { _valid = false; break; }
    var _positionBoss = isVal(_position, Area_PalcA + "0D", Area_PalcB + "14", Area_PalcC + "0E",
        Area_PalcD + "0D", Area_PalcE + "06", Area_PalcF + "16");
    var _physicalBoss = isVal(_physical, Area_PalcA + "0D", Area_PalcB + "14", Area_PalcC + "0E",
        Area_PalcD + "0D", Area_PalcE + "06", Area_PalcF + "16");
    if (_positionBoss != _physicalBoss) { _valid = false; break; }
    if ((_scope == 0 || _percent == 0) && !_positionBoss) { _valid = false; break; }
    // compare each usable numbered connector and transition type
    var _count = val(g.dm_rm[?_position + STR_Exit + STR_Count]);
    for (var _i = 1; _i <= _count; _i++)
    {
        var _source = g.dm_rm[?_position + STR_Exit + hex_str(_i) + STR_Name];
        // Skip matching exits that the shuffle disables for departure.
        if (ds_map_exists(_disabled, _source)) continue;
        var _target = _physical + string_copy(_source, RmName_LEN + 1, 2);
        if (is_undefined(g.dm_rm[?_target + STR_Type])
        || g.dm_rm[?_source + STR_Type] != g.dm_rm[?_target + STR_Type])
        { _valid = false; break; }
        if ((str_hex(string_copy(_source, RmName_LEN + 1, 2)) & $C0) != 0
        && rm_get_wh(_position, 0) != rm_get_wh(_physical, 0))
        { _valid = false; break; }
    }
    if (!_valid) break;
    _seen[?_physical] = true;
    _position = ds_map_find_next(_layout, _position);
}
ds_map_destroy(_seen);
var _exitKey = ds_map_find_first(_exits);
while (!is_undefined(_exitKey))
{
    var _dest = _exits[?_exitKey];
    if (!is_string(_exitKey) || !is_string(_dest)
    || string_length(_exitKey) != ExitName_LEN || string_length(_dest) != ExitName_LEN
    || is_undefined(g.dm_rm[?_exitKey + STR_Type]) || is_undefined(g.dm_rm[?_dest + STR_Type]))
    { _valid = false; break; }
    if (isVal(get_exit_rm_name(_dest), Area_PalcA + "0D", Area_PalcB + "14", Area_PalcC + "0E",
        Area_PalcD + "0D", Area_PalcE + "06", Area_PalcF + "16", Area_PalcG + "36")
    && string_copy(_dest,RmName_LEN+1,2) != "20")
    { _valid = false; break; }
    _exitKey = ds_map_find_next(_exits, _exitKey);
}
_exitKey = ds_map_find_first(_disabled);
while (!is_undefined(_exitKey))
{
    if (!is_string(_exitKey) || string_length(_exitKey) != ExitName_LEN
    || is_undefined(g.dm_rm[?_exitKey + STR_Type]) || _disabled[?_exitKey] != 1)
    { _valid = false; break; }
    _exitKey = ds_map_find_next(_disabled, _exitKey);
}
if (!_valid || ((_scope == 0 || _percent == 0) && !_bossActive && ds_map_size(_layout) != 0))
{
    ds_map_destroy(_layout); ds_map_destroy(_disabled); ds_map_destroy(_exits);
    global.AP_last_error = "Invalid room shuffle: excluded room or non-bijective layout.";
    global.ap_created_manifest_error = true;
    return false;
}
ds_map_destroy(global.ap_room_shuffle_layout);
ds_map_destroy(global.ap_room_shuffle_disabled);
ds_map_destroy(global.ap_room_shuffle_exits);
global.ap_room_shuffle_layout = _layout;
global.ap_room_shuffle_disabled = _disabled;
global.ap_room_shuffle_exits = _exits;
global.ap_room_shuffle_exits_json = _exitsJson;
global.ap_room_shuffle_json = _json;
global.ap_room_logic_checksum = _checksum;
global.ap_room_shuffle_connections = _connections;
global.ap_disable_town_tunnels = val(_dm[?"disable_town_tunnels"]) != 0;
global.ap_room_shuffle_enabled = (_scope > 0 && _percent > 0) || _bossActive;
global.ap_room_shuffle_ready = true;
if (global.ap_save_loaded && !ap_room_shuffle_apply(f.dm_rando))
{
    global.ap_room_shuffle_ready = false;
    global.ap_room_shuffle_enabled = false;
    return false;
}
return true;
