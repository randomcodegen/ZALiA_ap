/// ap_prepare_location_spawns()
// keep physical identities. the server sets check membership and rewards
if (!variable_global_exists("AP_location_map"))
    global.AP_location_map = ds_map_create();
ds_map_clear(global.AP_location_map);
var _count = val(dm_LOCATIONS[?STR_Total+STR_Location+STR_Count]);
for (var _loc = 1; _loc <= _count; _loc++)
{
    if (is_undefined(global.ap_created_location_indices[?_loc])) continue;
    var _key = hex_str(_loc);
    var _saveKey = STR_Location+_key;
    var _room = dm_LOCATIONS[?_key+STR_Rm+STR_Name];
    var _spawn = dm_LOCATIONS[?_key+STR_Spawn+STR_Datakey];
    var _type = dm_LOCATIONS[?_key+STR_Item+STR_Base+STR_Key];
    var _item = dm_LOCATIONS[?_key+STR_Item+STR_ID];
    if (_type == STR_Spell)
        _spawn = g.dm_spawn[?"_Wise_Man"+STR_Spawn+STR_Datakey+_room];
    else if (_type == STR_STABDOWN || _type == STR_STABUP)
    {
        var _spawns = val(g.dm_spawn[?get_spawn_datakey(_room,STR_PRIO,-1)]);
        for (var _i = 0; _i < _spawns; _i++)
        {
            var _candidate = get_spawn_datakey(_room,STR_PRIO,_i);
            var _quests = g.dm_spawn[?_candidate+STR_Qualified+STR_Quest+STR_Nums];
            if (is_string(_quests) && !string_pos(hex_str(QUEST_NUM),_quests)) continue;
            if (g.dm_spawn[?_candidate+STR_obj_idx] == NPC_6)
            { _spawn = _candidate; break; }
        }
    }
    dm_save_data[?_saveKey+STR_Rm+STR_Name] = _room;
    dm_save_data[?_saveKey+STR_Description] = dm_LOCATIONS[?_key+STR_Description];
    if (is_string(_spawn) && _spawn != "" && _spawn != "undefined")
    {
        dm_LOCATIONS[?_key+STR_Spawn+STR_Datakey] = _spawn;
        dm_save_data[?_saveKey+STR_Spawn+STR_Datakey] = _spawn;
        // NPCs remain NPCs, file_load only replaces ordinary item spawns
        if (is_string(_item) && _item != "" && _type != STR_Spell
        && _type != STR_STABDOWN && _type != STR_STABUP)
        {
            dm_save_data[?_saveKey+STR_Item+STR_ID+STR_Randomized] = _item;
            dm_save_data[?_spawn+STR_Item+STR_ID+STR_Randomized] = _item;
            dm_save_data[?_item+STR_Location+STR_Num+STR_Randomized] = _loc;
        }
    }
}
