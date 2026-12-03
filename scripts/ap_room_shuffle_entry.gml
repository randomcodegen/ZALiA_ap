/// ap_room_shuffle_entry(vanilla room-entry exit name)
var _entry = argument0;
if (!val(f.dm_rando[?"_APRoomActive"])) return _entry;
if (!is_string(_entry) || string_length(_entry) != RmName_LEN + 2) return _entry;
var _room = get_exit_rm_name(_entry);
var _physical = f.dm_rando[?"_APRoomAt" + _room];
if (is_undefined(_physical)) return _entry;
return _physical + string_copy(_entry, RmName_LEN + 1, 2);
