/// ap_hex_at(ASCII hex buffer, one-based byte offset, digit count)
// GMS 1.4 string_byte_at also scans the string
var _value = 0;
for (var _i = argument1; _i < argument1 + argument2; _i++)
{
    var _digit = buffer_peek(argument0, _i - 1, buffer_u8);
    if (_digit >= 48 && _digit <= 57) _digit -= 48;
    else if (_digit >= 65 && _digit <= 70) _digit -= 55;
    else return -1;
    _value = _value * 16 + _digit;
}
return _value;
