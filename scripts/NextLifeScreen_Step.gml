/// NextLifeScreen_Step()
if (ap_console_blocks_input()) exit;


// Triggers update_change_room() to change the room
with(g)
{
    if (counter1!=other.ROOM_CHANGE_CUE)
    {
        break;//with(g)
    }
    
    
    ChangeRoom_timer = ChangeRoom_ENTER_DURATION1;
    ChangeRoom_timer++; // because this frame will decrement 1
    if (global.AP_connected) ap_connection_trace("next-life enter room");
    update_change_room_1a();
}




