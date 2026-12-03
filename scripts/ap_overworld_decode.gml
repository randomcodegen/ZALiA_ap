/// ap_overworld_decode(layout JSON, enabled)
global.ap_overworld_ready = false;
var _json = argument0;
var _enabled = argument1;
if (!is_string(_json) || string_length(_json) > 2097152) return false;
var _data = json_decode(_json);
if (_data == -1 || !ds_exists(_data, ds_type_map)) return false;
var _valid = !_enabled && ds_map_size(_data) == 0;
if (_enabled)
{
    var _tiles = _data[?"tiles"];
    var _entries = _data[?"entrances"];
    var _hash = _data[?"catalog"];
    if (_data[?"version"] == 3) _valid = ap_overworld_decode3(_data);
    else if (_data[?"version"] == 2) _valid = ap_overworld_decode2(_data);
    else
    {
    var _nativeBase = json_decode(global.OVERWORLD.ap_overworld_base_json);
    var _nativeArea = ds_grid_create(256,256);
    ds_grid_read(_nativeArea,global.OVERWORLD.ap_overworld_base_area);
    _valid = _data[?"version"] == 1 && is_string(_hash) && string_length(_hash) == 64
        && is_real(_tiles) && ds_exists(_tiles, ds_type_map)
        && is_real(_entries) && ds_exists(_entries, ds_type_map);
    if (_valid) _valid = ds_map_size(_tiles) <= 65536 && ds_map_size(_entries) <= 1024;
    for (var _kind = 0; _valid && _kind < 2; _kind++)
    {
        var _map = _tiles;
        if (_kind) _map = _entries;
        var _key = ds_map_find_first(_map);
        while (!is_undefined(_key))
        {
            var _value = _map[?_key];
            var _length = 5;
            if (_kind) _length = 4;
            if (!is_string(_key) || string_length(_key) != 4
            || !is_string(_value) || string_length(_value) != _length)
            { _valid = false; break; }
            for (var _j = 1; _j <= 4; _j++)
            {
                if (string_pos(string_char_at(_key,_j), "0123456789ABCDEF") == 0
                || string_pos(string_char_at(_value,_j), "0123456789ABCDEF") == 0)
                { _valid = false; break; }
            }
            if (!_kind && string_pos(string_char_at(_value,5), "01") == 0) _valid = false;
            if (!_kind && string_copy(_value,1,2) != "04") _valid = false;
            if (_kind && (!ds_map_exists(_entries,_value)
            || is_undefined(_nativeBase[?_key+STR_RmName])
            || is_undefined(_nativeBase[?_value+STR_RmName])
            || _nativeBase[?_key+STR_AccessRm] != _nativeBase[?_value+STR_AccessRm]
            || _nativeArea[#str_hex(_key)&$FF,(str_hex(_key)>>8)&$FF]
                != _nativeArea[#str_hex(_value)&$FF,(str_hex(_value)>>8)&$FF]))
                _valid = false;
            _key = ds_map_find_next(_map,_key);
        }
    }
    if (_valid)
    {
        var _seen = ds_map_create();
        var _key = ds_map_find_first(_entries);
        while (!is_undefined(_key))
        {
            var _value = _entries[?_key];
            if (ds_map_exists(_seen,_value)) { _valid = false; break; }
            _seen[?_value] = true;
            _key = ds_map_find_next(_entries,_key);
        }
        ds_map_destroy(_seen);
    }
    ds_map_destroy(_nativeBase);
    ds_grid_destroy(_nativeArea);
    }
}
if (!_valid) { ds_map_destroy(_data); return false; }
if (ds_exists(global.ap_overworld_data, ds_type_map)) ds_map_destroy(global.ap_overworld_data);
global.ap_overworld_data = _data;
global.ap_overworld_json = _json;
global.ap_overworld_enabled = _enabled;
global.ap_overworld_ready = true;
return true;
