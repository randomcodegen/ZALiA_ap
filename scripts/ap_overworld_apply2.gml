/// ap_overworld_apply2(save map)
var _save = argument0;
var _entries = global.ap_overworld_data[?"entrances"];
var _returns = global.ap_overworld_data[?"returns"];
var _overrides = ds_map_create();
var _key = ds_map_find_first(_save);
while (!is_undefined(_key))
{
    var _next = ds_map_find_next(_save,_key);
    var _mapped = _entries[?string_copy(_key,1,4)];
    if (!is_undefined(_mapped))
    {
        _overrides[?_mapped+string_delete(_key,1,4)] = _save[?_key];
        ds_map_delete(_save,_key);
    }
    _key = _next;
}
// use the room/exit indexes instead of scanning every native scene-data property
for (var _areaIdx = 0; _areaIdx < ds_list_size(g.dl_AREA_NAME); _areaIdx++)
{
    var _area = g.dl_AREA_NAME[|_areaIdx];
    var _roomCount = val(g.dm_rm[?_area+STR_Rm+STR_Count]);
    for (var _roomIdx = 1; _roomIdx <= _roomCount; _roomIdx++)
    {
        var _room = _area+hex_str(g.dm_rm[?_area+STR_Rm+hex_str(_roomIdx)+STR_ID]);
        var _exitCount = val(g.dm_rm[?_room+STR_Exit+STR_Count]);
        for (var _exitIdx = 0; _exitIdx <= _exitCount; _exitIdx++)
        {
            var _anchor = _room;
            if (_exitIdx > 0) _anchor = g.dm_rm[?_room+STR_Exit+hex_str(_exitIdx)+STR_Name];
            _key = _anchor+STR_OWRC;
            if (!ds_map_exists(g.dm_rm,_key)) continue;
            var _old = val(_save[?_key],g.dm_rm[?_key]);
            if (is_real(_old))
            {
                var _mapped = _entries[?hex_str(_old,4)];
                if (!is_undefined(_mapped)) _overrides[?_key] = str_hex(_mapped);
            }
        }
    }
}
var _anchors = global.ap_overworld_data[?"anchors"];
_key = ds_map_find_first(_anchors);
while (!is_undefined(_key))
{
    _overrides[?_key+STR_OWRC] = str_hex(_anchors[?_key]);
    _key = ds_map_find_next(_anchors,_key);
}
_key = ds_map_find_first(_returns);
while (!is_undefined(_key))
{
    _overrides[?_key+STR_OWRC] = str_hex(_returns[?_key]);
    _key = ds_map_find_next(_returns,_key);
}
_key = ds_map_find_first(_overrides);
while (!is_undefined(_key))
{
    _save[?_key] = _overrides[?_key];
    _key = ds_map_find_next(_overrides,_key);
}
ds_map_destroy(_overrides);
return true;
