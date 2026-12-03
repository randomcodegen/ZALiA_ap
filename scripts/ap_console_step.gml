/// ap_console_step()
{
    // keep the closing frame captured too, regardless of Begin Step ordering
    global.ap_console_capture_input = global.ap_console_open || keyboard_check_pressed(vk_f1);
    if (!window_has_focus())
    {
        if (global.ap_console_open) keyboard_string = "";
        global.ap_console_repeat_key = -1;
        exit;
    }
    if (!global.ap_console_capture_input && keyboard_check_pressed(vk_f7))
    {
        ap_console_command("/MARKERS TOGGLE");
        keyboard_clear(vk_f7);
    }
    if (keyboard_check_pressed(vk_f1))
    {
        global.ap_console_open = !global.ap_console_open;
        global.ap_console_close_on_connect = false;
        global.ap_console_scroll = 0;
        global.ap_console_history_index = -1;
        global.ap_console_history_draft = "";
        global.ap_console_suggestion = "";
        ds_list_clear(global.ap_console_matches);
        global.ap_console_completion_input = "";
        global.ap_console_match_index = -1;
        ap_console_edit("set", "", false);
        keyboard_string = "";
        keyboard_clear(vk_f1);
        exit;
    }
    if (!global.ap_console_open) exit;
    ds_list_clear(global.ap_message_buffer);
    ds_list_clear(global.ap_message_colors);
    ds_list_clear(global.ap_message_timers);
    if (keyboard_check_pressed(vk_escape))
    {
        global.ap_console_open = false;
        global.ap_console_close_on_connect = false;
        global.ap_console_scroll = 0;
        global.ap_console_history_index = -1;
        global.ap_console_history_draft = "";
        global.ap_console_suggestion = "";
        ds_list_clear(global.ap_console_matches);
        global.ap_console_completion_input = "";
        global.ap_console_match_index = -1;
        ap_console_edit("set", "", false);
        keyboard_string = "";
        keyboard_clear(vk_escape);
        exit;
    }

    // keyboard_string is only the OS text-event buffer, the editor owns the caret
    var _typed = keyboard_string;
    keyboard_string = "";
    var _ctrl = keyboard_check(vk_control);
    var _shift = keyboard_check(vk_shift);
    if (_ctrl && keyboard_check_pressed(ord("A"))) ap_console_edit("all", "", false);
    else if (_ctrl && (keyboard_check_pressed(ord("C")) || keyboard_check_pressed(ord("X"))))
    {
        var _first = min(global.ap_console_cursor, global.ap_console_anchor);
        var _length = abs(global.ap_console_cursor - global.ap_console_anchor);
        if (_length > 0)
        {
            clipboard_set_text(string_copy(global.ap_console_input, _first + 1, _length));
            if (keyboard_check_pressed(ord("X"))) ap_console_edit("delete", "", false);
        }
    }
    else if (_ctrl && keyboard_check_pressed(ord("V")))
    {
        if (clipboard_has_text()) ap_console_edit("insert", clipboard_get_text(), false);
    }
    else if (_typed != "" && (!_ctrl || keyboard_check(vk_alt))) ap_console_edit("insert", _typed, false);

    var _key = keyboard_lastkey;
    var _action = "";
    switch (_key)
    {
        case vk_left: _action = "left"; break;
        case vk_right: _action = "right"; break;
        case vk_home: _action = "home"; break;
        case vk_end: _action = "end"; break;
        case vk_backspace: _action = "backspace"; break;
        case vk_delete: _action = "delete"; break;
    }
    if (_action != "" && keyboard_check(_key))
    {
        if (keyboard_check_pressed(_key) || global.ap_console_repeat_key != _key)
        {
            ap_console_edit(_action, "", _shift);
            global.ap_console_repeat_key = _key;
            global.ap_console_repeat_at = current_time + 350;
        }
        else if (current_time >= global.ap_console_repeat_at)
        {
            ap_console_edit(_action, "", _shift);
            global.ap_console_repeat_at = current_time + 45;
        }
    }
    else global.ap_console_repeat_key = -1;

    var _history_count = ds_list_size(global.ap_console_history);
    var _history_changed = false;
    if (keyboard_check_pressed(vk_up) && _history_count > 0)
    {
        if (global.ap_console_history_index < 0)
        {
            global.ap_console_history_draft = global.ap_console_input;
            global.ap_console_history_index = _history_count - 1;
        }
        else if (global.ap_console_history_index > 0)
            global.ap_console_history_index -= 1;
        ap_console_edit("set", global.ap_console_history[|global.ap_console_history_index], false);
        _history_changed = true;
    }
    if (keyboard_check_pressed(vk_down) && global.ap_console_history_index >= 0)
    {
        if (global.ap_console_history_index < _history_count - 1)
        {
            global.ap_console_history_index += 1;
            ap_console_edit("set", global.ap_console_history[|global.ap_console_history_index], false);
        }
        else
        {
            global.ap_console_history_index = -1;
            ap_console_edit("set", global.ap_console_history_draft, false);
        }
        _history_changed = true;
    }
    if (_history_changed)
    {
        ds_list_clear(global.ap_console_matches);
        global.ap_console_completion_input = "";
        global.ap_console_match_index = -1;
        global.ap_console_suggestion = "";
    }

    var _scroll = 0;
    if (keyboard_check_pressed(vk_pageup) || keyboard_check_pressed(vk_pagedown))
    {
        var _lineH = sprite_get_height(global.dl_game_font[|global.game_font_idx]) + 2;
        var _page = max(1, floor((viewH() - 11 - 4 * _lineH) / _lineH));
        if (keyboard_check_pressed(vk_pageup)) _scroll = _page;
        else _scroll = -_page;
    }
    if (mouse_wheel_up()) _scroll += 3;
    if (mouse_wheel_down()) _scroll -= 3;
    global.ap_console_scroll = max(0, global.ap_console_scroll + _scroll);

    if (global.ap_console_input != global.ap_console_completion_input)
    {
        ds_list_clear(global.ap_console_matches);
        global.ap_console_match_index = -1;
        global.ap_console_completion_input = global.ap_console_input;

        var _input = string_upper(global.ap_console_input);
        var _space = string_pos(" ", _input);
        var _i, _name, _query, _source, _head, _pass;
        if (_space == 0 && string_length(_input) > 0
        && (string_char_at(_input, 1) == "!"
        ||  string_char_at(_input, 1) == "/"))
        {
            if (_input == "!HINT" || _input == "!HINT_LOCATION"
            ||  _input == "/HOST" || _input == "/SERVER" || _input == "/PORT"
            || _input == "/MARKERS" || _input == "/SLOT"
            ||  _input == "/PASSWORD")
                ds_list_add(global.ap_console_matches, _input + " ");
            else
            {
                for (_i = 0; _i < ds_list_size(global.ap_console_commands); _i++)
                {
                    _name = global.ap_console_commands[|_i];
                    if (string_copy(_name, 1, string_length(_input)) == _input
                    &&  _name != _input)
                        ds_list_add(global.ap_console_matches, _name);
                }
            }
        }
        else if (_space > 0)
        {
            _head = string_copy(global.ap_console_input, 1, _space - 1);
            _query = string_copy(_input, _space + 1, string_length(_input));
            _source = -1;
            if (string_upper(_head) == "!HINT") _source = global.ap_console_items;
            if (string_upper(_head) == "!HINT_LOCATION") _source = global.ap_console_locations;
            var _options = "";
            if (string_upper(_head) == "/MARKERS") _options = "ON OFF TOGGLE";
            while (_options != "")
            {
                var _optionSpace = string_pos(" ", _options);
                if (_optionSpace == 0) _optionSpace = string_length(_options) + 1;
                _name = string_copy(_options, 1, _optionSpace - 1);
                _options = string_delete(_options, 1, _optionSpace);
                if (string_copy(_name, 1, string_length(_query)) == _query)
                    ds_list_add(global.ap_console_matches, _head + " " + _name);
            }
            if (_source != -1)
            {
                for (_pass = 0; _pass < 2; _pass++)
                {
                    for (_i = 0; _i < ds_list_size(_source); _i++)
                    {
                        _name = _source[|_i];
                        var _upper_name = string_upper(_name);
                        var _starts = string_copy(_upper_name, 1, string_length(_query)) == _query;
                        if ((_pass == 0 && _starts)
                        ||  (_pass == 1 && !_starts && _query != ""
                        &&   string_pos(_query, _upper_name) > 0))
                            ds_list_add(global.ap_console_matches, _head + " " + _name);
                    }
                }
            }
        }
    }

    global.ap_console_suggestion = "";
    if (ds_list_size(global.ap_console_matches) > 0)
    {
        var _next = (global.ap_console_match_index + 1) mod ds_list_size(global.ap_console_matches);
        global.ap_console_suggestion = global.ap_console_matches[|_next];
    }

    if (keyboard_check_pressed(vk_tab))
    {
        if (global.ap_console_suggestion != "")
        {
            ap_console_edit("set", global.ap_console_suggestion, false);
            global.ap_console_match_index = _next;
            global.ap_console_completion_input = global.ap_console_input;
            if (global.ap_console_input == "!HINT " || global.ap_console_input == "!HINT_LOCATION "
            ||  global.ap_console_input == "/HOST " || global.ap_console_input == "/SERVER " || global.ap_console_input == "/PORT "
            || global.ap_console_input == "/MARKERS " || global.ap_console_input == "/SLOT "
            ||  global.ap_console_input == "/PASSWORD ")
                global.ap_console_completion_input = "";
            _next = (_next + 1) mod ds_list_size(global.ap_console_matches);
            global.ap_console_suggestion = global.ap_console_matches[|_next];
        }
        exit;
    }

    if (keyboard_check_pressed(vk_enter))
    {
        global.ap_console_scroll = 0;
        var _line = global.ap_console_input;
        while (string_length(_line) > 0 && string_char_at(_line, 1) == " ")
            _line = string_delete(_line, 1, 1);
        global.ap_console_history_index = -1;
        global.ap_console_history_draft = "";
        ap_console_edit("set", "", false);
        keyboard_string = "";
        global.ap_console_suggestion = "";
        ds_list_clear(global.ap_console_matches);
        global.ap_console_completion_input = "";
        global.ap_console_match_index = -1;
        if (_line == "") exit;

        var _history_head = _line;
        var _history_space = string_pos(" ", _line);
        if (_history_space > 0)
            _history_head = string_copy(_line, 1, _history_space - 1);
        if (string_upper(_history_head) != "/PASSWORD" && string_upper(_history_head) != "/CLEAR")
        {
            ds_list_add(global.ap_console_history, _line);
            if (ds_list_size(global.ap_console_history) > 100)
                ds_list_delete(global.ap_console_history, 0);
        }

        ap_console_command(_line);
    }
}
