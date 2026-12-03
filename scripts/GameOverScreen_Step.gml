/// GameOverScreen_Step()
if (ap_console_blocks_input()) exit;


    timer--;
if(!timer)
{
    set_background_color(p.C_BLK1); // MOD. Avoid 1 frame of solid red screen w/ no spr drawn.
    room_goto_(rmB_ContinueSave);
}




