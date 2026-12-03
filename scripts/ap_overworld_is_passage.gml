/// ap_overworld_is_passage(overworld position) -- called on the overworld instance
// follow the saved room connections. returning to the same surface tile is not a passage.
var _position = argument0;
var _entries = global.ap_overworld_data[?"entrances"];
var _queue = ds_list_create();
var _seen = ds_map_create();
for (var _dir = 1; _dir <= 8; _dir = _dir<<1)
{
    var _key = _position+hex_str(_dir)+STR_Exit;
    var _entry = val(f.dm_rando[?_key],dm[?_key]);
    if (!is_string(_entry)) continue;
    _entry = ap_room_shuffle_entry(_entry);
    var _room = get_exit_rm_name(_entry);
    if (!ds_map_exists(_seen,_room))
    {
        _seen[?_room] = true;
        ds_list_add(_queue,_room);
    }
}
var _found = false;
for (var _head = 0; _head < ds_list_size(_queue) && !_found; _head++)
{
    var _room = _queue[|_head];
    var _count = val(g.dm_rm[?_room+STR_Exit+STR_Count]);
    for (var _i = 1; _i <= _count && !_found; _i++)
    {
        var _exit = g.dm_rm[?_room+STR_Exit+hex_str(_i)+STR_Name];
        if (val(f.dm_rando[?"_APRoomDisabled"+_exit])) continue;
        var _destination = val(f.dm_rando[?_exit+STR_goto_reen],g.dm_rm[?_exit+STR_goto_reen]);
        if (!is_string(_destination)) continue;
        _destination = ap_room_shuffle_exit(_exit,_destination);
        if (area_is_ow(_destination))
        {
            var _old = string_copy(_destination,string_length(_destination)-3,4);
            var _surface = _old;
            if (global.ap_overworld_ready && global.ap_overworld_enabled)
                _surface = val(_entries[?_old],_old);
            if (_surface != _position) _found = true;
        }
        else
        {
            var _next = get_exit_rm_name(_destination);
            if (!ds_map_exists(_seen,_next))
            {
                _seen[?_next] = true;
                ds_list_add(_queue,_next);
            }
        }
    }
}
ds_list_destroy(_queue);
ds_map_destroy(_seen);
return _found;
