/// ap_overworld_refresh2(native overworld metadata)
var _base = argument0;
var _data = global.ap_overworld_data;
var _entries = _data[?"entrances"];
var _cells = _data[?"cells"];
// rebuild from native data so switching saves does not break ow gen
ds_map_clear(dm);
var _key = ds_map_find_first(_base);
while (!is_undefined(_key))
{
    var _newKey = _key;
    var _value = _base[?_key];
    var _prefix = string_copy(_key,1,4);
    var _isCoordinate = string_length(_key) > 4;
    for (var _j = 1; _j <= 4; _j++)
        if (!string_pos(string_char_at(_key,_j),"0123456789ABCDEF")) _isCoordinate = false;
    var _mapped = _entries[?_prefix];
    if (_isCoordinate && is_undefined(_mapped))
    { _key = ds_map_find_next(_base,_key); continue; }
    if (!is_undefined(_mapped)) _newKey = _mapped+string_delete(_key,1,4);
    if (is_real(_value) && string_pos(STR_OWRC,_key))
    {
        var _mappedValue = _entries[?hex_str(_value,4)];
        if (!is_undefined(_mappedValue)) _value = str_hex(_mappedValue);
    }
    // the Cucco Forest secret indexes its coordinate at the end of its key
    if (string_pos(STR_Forest+STR_Hammer,_key) == 1)
    {
        var _tail = string_copy(_key,string_length(_key)-3,4);
        var _newTail = _entries[?_tail];
        if (!is_undefined(_newTail)) _newKey = string_copy(_key,1,string_length(_key)-4)+_newTail;
    }
    dm[?_newKey] = _value;
    _key = ds_map_find_next(_base,_key);
}
for (var _i = 0; _i < ds_grid_width(Warp_dg_DESTINATIONS); _i++)
{
    var _old = Warp_dg_DESTINATIONS[#_i,1];
    var _new = _entries[?hex_str(_old,4)];
    if (!is_undefined(_new)) Warp_dg_DESTINATIONS[#_i,1] = str_hex(_new);
}
// remove native raft pairs
_key = ds_map_find_first(dm);
while (!is_undefined(_key))
{
    var _next = ds_map_find_next(dm,_key);
    if (string_pos(STR_Raft,_key)) ds_map_delete(dm,_key);
    _key = _next;
}
ds_list_clear(dl_BTI_OWRC);
var _buffer = buffer_create(655361,buffer_fixed,1);
buffer_write(_buffer,buffer_string,_cells);
for (var _p = 0; _p < 65536; _p++)
{
    var _offset = _p*10+1;
    var _tile = ap_hex_at(_buffer,_offset,4);
    var _solid = ap_hex_at(_buffer,_offset+4,2);
    dg_tsrc[#_p&$FF,_p>>8] = _tile;
    dg_solid[#_p&$FF,_p>>8] = _solid;
    dg_area[#_p&$FF,_p>>8] = ap_hex_at(_buffer,_offset+6,4);
    if (_solid == $11 || _solid == $12) ds_list_add(dl_BTI_OWRC,_p);
}
buffer_delete(_buffer);
var _pattern1 = dg_BTI[#0,3];
var _pattern2 = dg_BTI[#0,5];
var _pattern3 = dg_BTI[#0,7];
ds_grid_resize(dg_BTI,ds_list_size(dl_BTI_OWRC),8);
ds_grid_clear(dg_BTI,0);
for (var _i = 0; _i < ds_list_size(dl_BTI_OWRC); _i++)
{
    dg_BTI[#_i,0] = dl_BTI_OWRC[|_i];
    dg_BTI[#_i,3] = _pattern1;
    dg_BTI[#_i,5] = _pattern2;
    dg_BTI[#_i,7] = _pattern3;
}
var _gates = _data[?"gates"];
for (var _i = 0; _i < ds_list_size(_gates); _i++)
{
    var _gate = _gates[|_i];
    var _pos = hex_str(_gate[?"pos"],4);
    var _kind = _gate[?"kind"];
    if (_kind == "Hammer") dm[?_pos+STR_TSRC+STR_Under+STR_Boulder] = _gate[?"under_tile"];
    if (_kind == "Flute")
    {
        dm[?_pos+STR_River_Devil+STR_State] = 1;
        dm[?_pos+STR_TSRC+STR_Under+STR_River_Devil] = _gate[?"under_tile"];
    }
}
var _piers = _data[?"piers"];
for (var _i = 0; _i < ds_list_size(_piers); _i++)
{
    var _pier = _piers[|_i];
    var _a = _pier[?"a"];
    var _b = _pier[?"b"];
    var _pair = (_i+1)<<8;
    dm[?hex_str(_a,4)+STR_Raft] = _pair|1;
    dm[?hex_str(_b,4)+STR_Raft] = _pair|2;
    dm[?STR_Raft+hex_str(_pair|1)+STR_OWRC] = _a;
    dm[?STR_Raft+hex_str(_pair|2)+STR_OWRC] = _b;
}
// open-state overrides created by native randomizer setup still follow their tile
if (instance_exists(f))
{
    _key = ds_map_find_first(_entries);
    while (!is_undefined(_key))
    {
        var _pos = _entries[?_key];
        var _open = f.dm_rando[?_pos+STR_Open];
        if (!is_undefined(_open))
        {
            dm[?_pos+STR_Open] = _open;
            dm[?_pos+STR_Open+STR_Default] = _open;
        }
        _key = ds_map_find_next(_entries,_key);
    }
}
g.anarkhyaOverworld_enabled = false;
var _inactive = _data[?"inactive"];
for (var _i = 0; _i < ds_list_size(_inactive); _i++)
{
    var _pos = _entries[?_inactive[|_i]];
    dm[?_pos+STR_Open] = 0;
    dm[?_pos+STR_Open+STR_Default] = 0;
    ds_map_delete(dm,_pos+STR_Special+STR_Encounter);
}
RandoTSRC_active = false;
