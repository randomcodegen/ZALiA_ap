/// ap_overworld_decode3(compact map)
var _data = argument0;
var _palette = _data[?"cell_palette"];
var _runs = _data[?"cell_runs"];
if (!is_real(_palette) || !ds_exists(_palette,ds_type_list)) return false;
var _size = ds_list_size(_palette);
if (_size < 1 || _size > 256 || !is_string(_runs)) return false;
var _length = string_byte_length(_runs);
if (_length < 6 || _length > 393216 || _length mod 6 != 0) return false;
if (!is_undefined(_data[?"cells"]) || !is_undefined(_data[?"zones"]) || !is_undefined(_data[?"quality"])) return false;
for (var _i = 0; _i < _size; _i++)
{
    var _value = _palette[|_i];
    if (!is_string(_value) || string_byte_length(_value) != 10) return false;
    for (var _j = 1; _j <= 10; _j++)
        if (!string_pos(string_char_at(_value,_j),"0123456789ABCDEF")) return false;
}
var _total = 0;
var _buffer = buffer_create(_length+1,buffer_fixed,1);
buffer_write(_buffer,buffer_string,_runs);
var _expanded = buffer_create(655361,buffer_fixed,1);
for (var _i = 1; _i <= _length; _i += 6)
{
    var _count = ap_hex_at(_buffer,_i,4);
    var _index = ap_hex_at(_buffer,_i+4,2);
    if (_count < 1 || _total+_count > 65536 || _index < 0 || _index >= _size)
    { buffer_delete(_buffer); buffer_delete(_expanded); return false; }
    // exactly 65,536 small writes. GMS 1.4 forbids copying within one buffer.
    var _cell = _palette[|_index];
    for (var _j = 0; _j < _count; _j++)
        buffer_write(_expanded,buffer_text,_cell);
    _total += _count;
}
buffer_delete(_buffer);
if (_total != 65536) { buffer_delete(_expanded); return false; }
buffer_write(_expanded,buffer_u8,0);
buffer_seek(_expanded,buffer_seek_start,0);
var _cells = buffer_read(_expanded,buffer_string);
buffer_delete(_expanded);
_data[?"cells"] = _cells;
_data[?"version"] = 2;
return ap_overworld_decode2(_data);
