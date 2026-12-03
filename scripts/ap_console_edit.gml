/// ap_console_edit(action, text, extend_selection)
// positions count characters before the caret. GML string indices start at 1.
var _action = argument0;
var _text = argument1;
var _extend = argument2;
var _input = global.ap_console_input;
var _cursor = clamp(global.ap_console_cursor, 0, string_length(_input));
var _anchor = clamp(global.ap_console_anchor, 0, string_length(_input));
var _first = min(_cursor, _anchor);
var _last = max(_cursor, _anchor);

if (_action == "set")
{
    _input = "";
    _first = 0;
    _last = 0;
    _action = "insert";
}
if (_action == "insert")
{
    var _clean = "";
    var _i, _char, _code;
    for (_i = 1; _i <= min(string_length(_text), 4096); _i++)
    {
        _char = string_char_at(_text, _i);
        _code = ord(_char);
        if (_code == 9 || _code == 10 || _code == 13) _clean += " ";
        else if (_code >= 32 && _code != 127) _clean += _char;
    }
    _clean = string_copy(_clean, 1, max(0, 1000 - string_length(_input) + _last - _first));
    _input = string_copy(_input, 1, _first) + _clean
        + string_copy(_input, _last + 1, string_length(_input) - _last);
    _cursor = _first + string_length(_clean);
    _anchor = _cursor;
}
else if (_action == "backspace" || _action == "delete")
{
    if (_first == _last)
    {
        if (_action == "backspace") _first = max(0, _first - 1);
        else _last = min(string_length(_input), _last + 1);
    }
    _input = string_delete(_input, _first + 1, _last - _first);
    _cursor = _first;
    _anchor = _cursor;
}
else if (_action == "all")
{
    _anchor = 0;
    _cursor = string_length(_input);
}
else
{
    if (_action == "left")
    {
        if (!_extend && _first != _last) _cursor = _first;
        else _cursor = max(0, _cursor - 1);
    }
    else if (_action == "right")
    {
        if (!_extend && _first != _last) _cursor = _last;
        else _cursor = min(string_length(_input), _cursor + 1);
    }
    else if (_action == "home") _cursor = 0;
    else if (_action == "end") _cursor = string_length(_input);
    if (!_extend) _anchor = _cursor;
}
global.ap_console_input = _input;
global.ap_console_cursor = _cursor;
global.ap_console_anchor = _anchor;
