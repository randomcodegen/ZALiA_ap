/// ap_draw_console()
{
    if (!global.ap_console_open) exit;

    var _font = global.dl_game_font[|global.game_font_idx];
    var _charW = sprite_get_width(_font);
    var _lineH = sprite_get_height(_font) + 2;
    var _xl = viewXL() + 4;
    var _yt = viewYT() + 4;
    var _w = viewW() - 8;
    var _h = viewH() - 8;
    var _cols = floor((_w - 8) / _charW);
    if (_cols < 4) exit;

    draw_sprite_(spr_1x1_WHT, 0, _xl, _yt, -1, _w, _h, c_black, 0.92);
    var _status = "OFFLINE";
    if (global.AP_connected) _status = "ONLINE";
    draw_text_(_xl + 4, _yt + 4, "AP CONSOLE - " + _status, _font, -1, c_white);

    draw_text_(_xl + 4, _yt + 4 + _lineH, "F1/ESC: CLOSE  /HELP: COMMANDS", _font, -1, c_gray);
    var _input = string_replace_all(global.ap_console_input, "#", " ");
    var _leading = 0;
    while (_leading < string_length(_input) && string_char_at(_input, _leading + 1) == " ") _leading++;
    var _head = string_delete(_input, 1, _leading);
    var _space = string_pos(" ", _head);
    var _password = false;
    if (_space > 0 && string_upper(string_copy(_head, 1, _space - 1)) == "/PASSWORD")
    {
        _password = true;
        _space += _leading;
        _input = string_copy(_input, 1, _space) + string_repeat("*", string_length(_input) - _space);
    }
    var _typedLength = string_length(global.ap_console_input);
    var _capacity = _cols - 3;
    var _offset = max(0, global.ap_console_cursor - _capacity);
    _input = string_copy(_input, _offset + 1, _capacity);
    var _inputY = _yt + _h - _lineH - 3;
    var _textX = _xl + 4 + 2 * _charW;
    var _selectionL = clamp(min(global.ap_console_cursor, global.ap_console_anchor) - _offset, 0, _capacity);
    var _selectionR = clamp(max(global.ap_console_cursor, global.ap_console_anchor) - _offset, 0, _capacity);
    if (_selectionR > _selectionL)
        draw_sprite_(spr_1x1_WHT, 0, _textX + _selectionL * _charW, _inputY,
            -1, (_selectionR - _selectionL) * _charW, _lineH - 2, c_blue, 0.7);
    draw_text_(_xl + 4, _inputY, ": " + _input, _font, -1, c_white);
    var _caretX = _textX + (global.ap_console_cursor - _offset) * _charW;
    var _completion = global.ap_console_suggestion;
    if (string_length(_input) > 0 && !_password && global.ap_console_match_index < 0
    && global.ap_console_cursor == _typedLength && global.ap_console_anchor == global.ap_console_cursor
    && string_upper(string_copy(_completion, 1, _typedLength)) == string_upper(global.ap_console_input))
    {
        var _suffix = string_copy(_completion, _typedLength + 1, _cols - 2 - string_length(_input));
        draw_text_(_caretX, _inputY, string_replace_all(_suffix, "#", " "), _font, -1, c_white, 0.44);
    }
    if (current_time mod 1000 < 500)
        draw_sprite_(spr_1x1_WHT, 0, _caretX, _inputY, -1, 1, _lineH - 2, c_white);

    var _y = _inputY - _lineH;
    var _i, _part, _parts, _msg, _colors, _line, _lineColors;
    var _start, _end, _code;
    var _visible = max(1, floor((_y - (_yt + _lineH * 2)) / _lineH) + 1);
    var _total = 0;
    for (_i = 0; _i < ds_list_size(global.ap_console_log); _i++)
        _total += max(1, ceil(string_length(global.ap_console_log[|_i]) / _cols));
    global.ap_console_scroll = clamp(global.ap_console_scroll, 0, max(0, _total - _visible));
    var _skip = global.ap_console_scroll;
    for (_i = ds_list_size(global.ap_console_log) - 1; _i >= 0 && _y >= _yt + _lineH * 2; _i--)
    {
        _msg = global.ap_console_log[|_i];
        _colors = global.ap_console_colors[|_i];
        _parts = max(1, ceil(string_length(_msg) / _cols));
        if (_skip >= _parts)
        {
            _skip -= _parts;
            continue;
        }
        for (_part = _parts - 1 - _skip; _part >= 0 && _y >= _yt + _lineH * 2; _part--)
        {
            _line = string_copy(_msg, _part * _cols + 1, _cols);
            _lineColors = "";
            if (string_length(_colors) >= (_part * _cols + string_length(_line)) * 8)
                _lineColors = string_copy(_colors, _part * _cols * 8 + 1, string_length(_line) * 8);
            if (_lineColors == "") draw_text_(_xl + 4, _y, _line, _font, -1, c_white);
            else
            {
                _start = 1;
                while (_start <= string_length(_line))
                {
                    _code = string_copy(_lineColors, (_start - 1) * 8 + 1, 8);
                    _end = _start + 1;
                    while (_end <= string_length(_line)
                    && string_copy(_lineColors, (_end - 1) * 8 + 1, 8) == _code)
                        _end++;
                    draw_text_(_xl + 4 + (_start - 1) * _charW, _y,
                        string_copy(_line, _start, _end - _start), _font, -1, real(_code));
                    _start = _end;
                }
            }
            _y -= _lineH;
        }
        _skip = 0;
    }
}
