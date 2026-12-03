/// ap_console_valid_server(address)
var _address = argument0;
if (!is_string(_address) || string_length(_address) > 240) return false;
if (string_copy(_address, 1, 5) == "ws://") _address = string_delete(_address, 1, 5);
else if (string_copy(_address, 1, 6) == "wss://") _address = string_delete(_address, 1, 6);
if (_address == "") return false;
var _i, _char, _colon;
_colon = 0;
for (_i = 1; _i <= string_length(_address); _i++)
{
    _char = string_char_at(_address, _i);
    if (ord(_char) <= 32 || ord(_char) == 127 || _char == "/" || _char == "\\") return false;
    if (_char == ":") _colon = _i;
}
var _host = _address;
var _port = "";
if (string_char_at(_address, 1) == "[")
{
    var _close = string_pos("]", _address);
    if (_close <= 2) return false;
    _host = string_copy(_address, 1, _close);
    if (_close < string_length(_address))
    {
        if (string_char_at(_address, _close + 1) != ":") return false;
        _port = string_copy(_address, _close + 2, string_length(_address));
        if (_port == "") return false;
    }
    var _inner = string_copy(_host, 2, string_length(_host) - 2);
    if (string_pos(":", _inner) == 0 || string_pos("[", _inner) > 0 || string_pos("]", _inner) > 0) return false;
}
else
{
    if (_colon > 0)
    {
        _host = string_copy(_address, 1, _colon - 1);
        _port = string_copy(_address, _colon + 1, string_length(_address));
        if (_port == "" || string_pos(":", _host) > 0) return false;
    }
    if (_host == "" || string_pos("[", _host) > 0 || string_pos("]", _host) > 0) return false;
}
if (_port != "")
{
    if (string_length(_port) > 5 || string_digits(_port) != _port) return false;
    if (real(_port) < 1 || real(_port) > 65535) return false;
}
return true;
