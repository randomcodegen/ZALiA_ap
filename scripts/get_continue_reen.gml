/// get_continue_reen()

// reen: Room-Entry Exit-Name


with(g)
{
    if (ap_return_to_zelda && coming_from == coming_from_CONT) return REEN_DEFAULT;

    if (val(f.dm_rando[?"_APRoomActive"]))
    {
        // a shuffled room's original dungeon/town is not a checkpoint in its new route
        var _checkpoint = REEN_DEFAULT;
        if (coming_from == coming_from_FILE)
        {
            if (mod_ContinueFrom & mod_ContinueFrom_TWN2) _checkpoint = f.reen_new_run;
        }
        else
        {
            var _checkpointKey = val(dm_room_history[?STR_Last+STR_Rm+"A"+STR_Datakey], STR_undefined);
            _checkpoint = dm_room_history[?_checkpointKey+STR_reen];
            if (is_string(_checkpoint)
            && get_exit_rm_name(_checkpoint) != dm_room_history[?_checkpointKey+STR_RmName])
                _checkpoint = REEN_DEFAULT;
        }
        if (is_string(_checkpoint) && string_length(_checkpoint) == ExitName_LEN)
        {
            if (!is_undefined(dm_rm[?_checkpoint+STR_Spawn_x])
            && !is_undefined(dm_rm[?_checkpoint+STR_Spawn_y]))
                return _checkpoint;
        }
        return REEN_DEFAULT;
    }

    if (mod_ContinueFrom) // if can start at dungeon entrance or town last saved
    {
        if (mod_ContinueFrom & mod_ContinueFrom_DNGN 
        &&  coming_from != coming_from_FILE )
        {
            var _DATAKEY = val(dm_room_history[?STR_Last+STR_Rm+"A"+STR_Datakey], STR_undefined);
            var _RM_NAME = val(dm_room_history[?_DATAKEY+STR_RmName], RM_NAME_NPALACE);
            var _dungeon_num = get_dungeon_num(_RM_NAME); // Last rm player was in
            if (_dungeon_num)
            {
                //var _dungeon_name = g.dm_dungeon[?STR_Dungeon+hex_str(_dungeon_num)+STR_Name];
                //if(!is_undefined(_dungeon_name)) _dungeon_num = val(g.dm_dungeon[?STR_Dungeon+STR_Num+_dungeon_name], _dungeon_num);
                
                var    _exit_name = val(dm_rm[?get_dk_dungeon_entrance(_dungeon_num)], REEN_DEFAULT);
                _exit_name = val(f.dm_rando[?_RM_NAME+STR_Dungeon+STR_Entrance], _exit_name);
                return ap_room_shuffle_entry(_exit_name);
            }
        }
        
        if (mod_ContinueFrom & (mod_ContinueFrom_TWN1|mod_ContinueFrom_TWN2))
        {
            return ap_room_shuffle_entry(val(dm_town[?STR_Continue+STR_Exit+STR_Town+STR_Num+hex_str(f.cont_run_town_num)], REEN_DEFAULT));
        }
    }
}


return REEN_DEFAULT;




