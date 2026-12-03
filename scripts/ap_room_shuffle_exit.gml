/// ap_room_shuffle_exit(physical source exit, vanilla destination)
var _source = argument0;
var _destination = argument1;
if (!val(f.dm_rando[?"_APRoomActive"])) return _destination;
var _serverExit = f.dm_rando[?"_APRoomExit" + _source];
if (!is_undefined(_serverExit)) return _serverExit;
var _position = f.dm_rando[?"_APRoomSlot" + get_exit_rm_name(_source)];
if (!is_undefined(_position))
{
    var _stockExit = _position + string_copy(_source, RmName_LEN + 1, 2);
    _destination = val(g.dm_rm[?_stockExit + STR_goto_reen], REEN_DEFAULT);
    _destination = val(f.dm_rando[?_stockExit + STR_goto_reen], _destination);
}
return ap_room_shuffle_entry(_destination);
