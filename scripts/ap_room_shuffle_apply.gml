/// ap_room_shuffle_apply(save map)
// save the server's layout, never generate a second layout in GML
if (!variable_global_exists("ap_room_shuffle_layout")) return true;
if (!global.AP_connected && !global.ap_room_shuffle_ready) return true;
if (!global.ap_room_shuffle_ready) return false;
var _dm = argument0;
var _saved = _dm[?"_APRoomLayout"];
if ((global.ap_room_shuffle_enabled || val(_dm[?"_APRoomActive"]))
&& ((!is_undefined(_saved) && _saved != global.ap_room_shuffle_json)
|| (ds_map_exists(_dm, "_APRoomConnections") && _dm[?"_APRoomConnections"] != global.ap_room_shuffle_exits_json)
|| (ds_map_exists(_dm, "_APRoomChaos") && val(_dm[?"_APRoomChaos"]) != (global.ap_room_shuffle_connections == 1))
|| (ds_map_exists(_dm, "_APRoomRules") && _dm[?"_APRoomRules"] != global.ap_room_logic_checksum)))
{
    global.AP_last_error = "This save uses a different Archipelago room shuffle layout.";
    global.ap_created_manifest_error = true;
    return false;
}
var _key = ds_map_find_first(_dm);
while (!is_undefined(_key))
{
    var _next = ds_map_find_next(_dm, _key);
    if (string_pos("_APRoomAt", string(_key)) == 1
    ||  string_pos("_APRoomSlot", string(_key)) == 1
    ||  string_pos("_APRoomDisabled", string(_key)) == 1
    ||  string_pos("_APRoomExit", string(_key)) == 1)
        ds_map_delete(_dm, _key);
    _key = _next;
}
_dm[?"_APRoomLayout"] = global.ap_room_shuffle_json;
_dm[?"_APRoomRules"] = global.ap_room_logic_checksum;
_dm[?"_APRoomConnections"] = global.ap_room_shuffle_exits_json;
_dm[?"_APRoomActive"] = global.ap_room_shuffle_enabled;
_dm[?"_APRoomChaos"] = global.ap_room_shuffle_connections == 1;
_dm[?"_APDisableTownTunnels"] = global.ap_disable_town_tunnels;
if (!global.ap_room_shuffle_enabled) return true;
global.SceneRando_enabled = false;
// capture placement anchors before writing any physical-room overrides.
// these original anchors survive reapplying the same layout on save/reconnect.
_key = ds_map_find_first(global.ap_room_shuffle_layout);
while (!is_undefined(_key))
{
    var _anchorKey = "_APRoomOWRC" + _key;
    if (!ds_map_exists(_dm, _anchorKey))
    {
        var _owrc = val(_dm[?_key + STR_OWRC], g.dm_rm[?_key + STR_OWRC]);
        if (!is_undefined(_owrc)) _dm[?_anchorKey] = _owrc;
    }
    _key = ds_map_find_next(global.ap_room_shuffle_layout, _key);
}
_key = ds_map_find_first(global.ap_room_shuffle_layout);
while (!is_undefined(_key))
{
    var _physical = global.ap_room_shuffle_layout[?_key];
    _dm[?"_APRoomAt" + _key] = _physical;
    _dm[?"_APRoomSlot" + _physical] = _key;
    _dm[?_physical + STR_Dungeon + STR_Num] = val(g.dm_rm[?_key + STR_Dungeon + STR_Num]);
    if (isVal(_physical, Area_PalcA + "0D", Area_PalcB + "14", Area_PalcC + "0E",
        Area_PalcD + "0D", Area_PalcE + "06", Area_PalcF + "16"))
    {
        // crystal/check ownership and dungeon map context follow the assigned palace
        _dm[?STR_Boss + STR_Scene + STR_Name + _physical + STR_Normal] = _key;
        _dm[?STR_Boss + STR_Scene + STR_Name + _key + STR_Randomized] = _physical;
        _dm[?_physical + STR_Scene + STR_Name] = _key;
        _dm[?_physical + STR_Dungeon + STR_Area] = string_copy(_key,1,AreaID_LEN);
        _dm[?_physical + MapAreaName_DATAKEY] = g.dm_rm[?_key + MapAreaName_DATAKEY];
    }
    var _placedOwrc = _dm[?"_APRoomOWRC" + _key];
    if (!is_undefined(_placedOwrc)) _dm[?_physical + STR_OWRC] = _placedOwrc;
    _key = ds_map_find_next(global.ap_room_shuffle_layout, _key);
}
_key = ds_map_find_first(global.ap_room_shuffle_exits);
while (!is_undefined(_key))
{
    _dm[?"_APRoomExit" + _key] = global.ap_room_shuffle_exits[?_key];
    _key = ds_map_find_next(global.ap_room_shuffle_exits, _key);
}
_key = ds_map_find_first(global.ap_room_shuffle_disabled);
while (!is_undefined(_key))
{
    _dm[?"_APRoomDisabled" + _key] = true;
    _key = ds_map_find_next(global.ap_room_shuffle_disabled, _key);
}
return true;
