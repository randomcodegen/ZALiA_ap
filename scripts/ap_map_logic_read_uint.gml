/// ap_map_logic_read_uint(buffer, size)
// map graph integers are at most 19 bits, encoded seven bits per byte
var _buffer = argument0;
var _end = argument1;
var _value = 0;
for (var _shift = 0; _shift <= 14; _shift += 7)
{
    if (buffer_tell(_buffer) >= _end) return -1;
    var _byte = buffer_read(_buffer, buffer_u8);
    _value += (_byte & 127) << _shift;
    if (_byte < 128) return _value;
}
return -1;
