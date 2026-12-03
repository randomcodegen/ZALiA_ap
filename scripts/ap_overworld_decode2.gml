/// ap_overworld_decode2(decoded map)
var _data = argument0;
if (!isVal(_data[?"quest"],1,2)) return false;
if (!is_undefined(_data[?"return_sides"]) && !isVal(_data[?"return_sides"],0,1)) return false;
var _cells = _data[?"cells"];
if (!is_string(_cells) || string_byte_length(_cells) != 655360) return false;
var _hash = _data[?"catalog"];
var _expected = "7a462a7c3cb51fbfa91263e76546e496ccc9d21f691f81f47978f2e868b068a9";
var _checksum = _data[?"checksum"];
if (!is_string(_hash) || string_length(_hash) != 64
|| !is_string(_checksum) || string_length(_checksum) != 64) return false;
if (_hash != _expected) return false;
var _buffer = buffer_create(655361,buffer_fixed,1);
buffer_write(_buffer,buffer_string,_cells);
var _cellsValid = true;
for (var _p = 0; _p < 65536; _p++)
{
    var _offset = _p*10+1;
    var _tile = ap_hex_at(_buffer,_offset,4);
    var _solid = ap_hex_at(_buffer,_offset+4,2);
    var _area = ap_hex_at(_buffer,_offset+6,4);
    if (_tile < 0 || _solid < 0 || _area < 0
    || (_tile>>8 != 4 && _tile>>8 != 5) || !isVal(_solid,0,1,2,$11,$12) || (_area&$FF) > 3)
    { _cellsValid = false; break; }
}
buffer_delete(_buffer);
if (!_cellsValid) return false;
var _entries = _data[?"entrances"];
var _sites = _data[?"sites"];
var _destinations = _data[?"destinations"];
var _returns = _data[?"returns"];
var _anchors = _data[?"anchors"];
for (var _kind = 0; _kind < 5; _kind++)
{
    var _map = _entries;
    if (_kind == 1) _map = _sites;
    if (_kind == 2) _map = _destinations;
    if (_kind == 3) _map = _returns;
    if (_kind == 4) _map = _anchors;
    if (!is_real(_map) || !ds_exists(_map,ds_type_map)) return false;
    if (ds_map_size(_map) < 1 || ds_map_size(_map) > 1024) return false;
    var _native = json_decode(global.OVERWORLD.ap_overworld_base_json);
    var _seen = ds_map_create();
    var _key = ds_map_find_first(_map);
    var _valid = true;
    while (!is_undefined(_key))
    {
        var _value = _map[?_key];
        if (!is_string(_key) || !is_string(_value) || string_length(_value) != 4)
        { _valid = false; break; }
        for (var _j = 1; _j <= 4; _j++)
            if (!string_pos(string_char_at(_value,_j),"0123456789ABCDEF")) _valid = false;
        if (_kind < 3)
        {
            if (string_length(_key) != 4 || ds_map_exists(_seen,_value)) _valid = false;
            if (is_undefined(_native[?_key+STR_RmName])) _valid = false;
            if (_kind == 2 && (!ds_map_exists(_entries,_value) || _entries[?_value] != _sites[?_key])) _valid = false;
        }
        else if (is_undefined(g.dm_rm[?_key+STR_OWRC])) _valid = false;
        _seen[?_value] = 1;
        if (!_valid) break;
        _key = ds_map_find_next(_map,_key);
    }
    ds_map_destroy(_seen);
    ds_map_destroy(_native);
    if (!_valid) return false;
}
if (ds_map_size(_entries) != 249 || ds_map_size(_entries) != ds_map_size(_sites) || ds_map_size(_sites) != ds_map_size(_destinations)) return false;
var _inactive = _data[?"inactive"];
if (!is_real(_inactive) || !ds_exists(_inactive,ds_type_list) || ds_list_size(_inactive) > 249) return false;
for (var _i = 0; _i < ds_list_size(_inactive); _i++)
{
    var _identity = _inactive[|_i];
    if (!is_string(_identity) || !ds_map_exists(_entries,_identity) || _destinations[?_identity] != _identity) return false;
}
var _start = _data[?"start"];
if (!is_real(_start) || _start != floor(_start) || _start < 0 || _start >= 65536) return false;
if (string_copy(_cells,_start*10+5,2) != "00") return false;
var _gates = _data[?"gates"];
var _piers = _data[?"piers"];
if (!is_real(_gates) || !ds_exists(_gates,ds_type_list) || ds_list_size(_gates) > 256) return false;
if (!is_real(_piers) || !ds_exists(_piers,ds_type_list) || ds_list_size(_piers) > 64) return false;
for (var _i = 0; _i < ds_list_size(_gates); _i++)
{
    var _gate = _gates[|_i];
    if (!is_real(_gate) || !ds_exists(_gate,ds_type_map)) return false;
    if (!isVal(_gate[?"kind"],"Hammer","Flute","Boots")) return false;
    var _pos = _gate[?"pos"];
    if (!is_real(_pos) || _pos != floor(_pos) || _pos < 0 || _pos >= 65536) return false;
    var _under = _gate[?"under_tile"];
    if (!is_real(_under) || _under != floor(_under) || _under < $400 || _under >= $600) return false;
}
for (var _i = 0; _i < ds_list_size(_piers); _i++)
{
    var _pier = _piers[|_i];
    if (!is_real(_pier) || !ds_exists(_pier,ds_type_map)) return false;
    var _a = _pier[?"a"];
    var _b = _pier[?"b"];
    if (!is_real(_a) || !is_real(_b) || _a != floor(_a) || _b != floor(_b)
    || _a < 0 || _b >= 65536 || _a >= _b || (_a>>8) != (_b>>8)) return false;
    if (string_copy(_cells,_a*10+5,2) != "00" || string_copy(_cells,_b*10+5,2) != "00") return false;
}
return true;
