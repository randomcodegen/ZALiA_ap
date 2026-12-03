/// get_dungeon_num(rm name)


var _room = argument0;
if (variable_global_exists("ap_save_loaded") && global.ap_save_loaded
&& val(f.dm_rando[?"_APRoomActive"]))
    _room = val(f.dm_rando[?"_APRoomSlot" + _room], _room);
return val(g.dm_rm[?_room+STR_Dungeon+STR_Num]);




