/// Overworld_udp()


var _val, _idx, _count,_count1,_count2;
var _x,_y, _yoff;
var _clm,_row;
var _spr, _pi;
var _item_id, _datakey1, _owrc_;
var _C1 = g.room_type=="C" && !exit_owrc;
if (_C1 && global.AP_connected) ap_map_logic_refresh();
if (global.AP_connected && global.ap_overworld_marks_dirty)
{
    var _marksVisible = _C1;
    if (g.room_type == "A")
        _marksVisible = global.PAUSE_MENU.canDrawSections > global.PAUSE_MENU.ANIM_FRAMES_DEF;
    if (_marksVisible) ap_refresh_overworld_marks();
}


if (false)
{
    // adjusts an unintended 1 pixel offset while pc is moving
    draw_move_offset_x = -sign(move_x);
    draw_move_offset_y = -sign(move_y);
}
else
{
    draw_move_offset_x = 0;
    draw_move_offset_y = 0;
}




Pause_xl = viewXC() - (Pause_TEXT_W>>1);
Pause_yt = viewYC() - 4;




PC_can_draw       = _C1 && (Warp_owrc!=pcrc || !isVal(Warp_state, Warp_state_VANISH,Warp_state_OWRC_CHANGE,Warp_state_APPEAR));
PC_draw_image_idx = $60 | (pc_sprite_idx&$F);
PC_draw_xoff      = PC_draw_XOFF;
PC_draw_yoff      = PC_draw_YOFF;
PC_draw_x_base    = ow_pc_xy(0); // pc view x
PC_draw_y_base    = ow_pc_xy(1); // pc view y
PC_draw_x         = PC_draw_x_base + PC_draw_xoff;
PC_draw_y         = PC_draw_y_base + PC_draw_yoff;

_idx              = val(global.pc.dm_skins[?STR_Current+STR_Idx]);
PC_draw_is_sheet  = val(global.pc.dm_skins[?hex_str(_idx)+"_source_is_file"]);
PC_draw_sheet_xl  = global.pc.Spritesheet_W * pc_sprite_idx;
PC_draw_sheet_yt  = global.pc.Spritesheet_H * $E;

if (PC_draw_is_sheet)
{
    PC_draw_x -= global.pc.Spritesheet_W>>1;
    PC_draw_y -= global.pc.Spritesheet_H>>1;
}








Encounters_can_draw = _C1;




BAIT_can_draw = _C1 && BAIT_timer;

BAIT_draw_x  = PC_draw_x_base + (BAIT_ow_x-pc_ow_x);
BAIT_draw_x += draw_move_offset_x;

BAIT_draw_y  = PC_draw_y_base + (BAIT_ow_y-pc_ow_y);
BAIT_draw_y += draw_move_offset_y;








Warp_can_draw = false;
Warp_sprite   = 0;
Warp_xscale   = 1;
Warp_yscale   = 1;
WarpText_can_draw = false;

if (_C1 
&&  Warp_state )
{
    switch(Warp_state)
    {   // -----------------------------------------
        case Warp_state_FLUTE:{
        if (flute_timer&$1)
        {
            Warp_sprite = spr_Tornado01;
            Warp_xscale = sign_(flute_timer&$10);
        }
        break;}
        
        // -----------------------------------------
        case Warp_state_SPIN_UP:{
        Warp_sprite = spr_Tornado01;
        // Duration: $40
             if (Warp_timer<$08) Warp_xscale = sign_(Warp_timer&$1);
        else if (Warp_timer<$14) Warp_xscale = sign_(Warp_timer&$2);
        else if (Warp_timer<$28) Warp_xscale = sign_(Warp_timer&$4);
        else                     Warp_xscale = sign_(Warp_timer&$8);
        /* // Duration: $A0
             if (Warp_timer<$18) Warp_xscale = sign_(Warp_timer&$1);
        else if (Warp_timer<$38) Warp_xscale = sign_(Warp_timer&$2);
        else if (Warp_timer<$68) Warp_xscale = sign_(Warp_timer&$4);
        else                     Warp_xscale = sign_(Warp_timer&$8);
        */
        break;}
        
        // -----------------------------------------
        //case Warp_state_VANISH:{break;}
        //case Warp_state_APPEAR:{break;}
        
        // -----------------------------------------
        case Warp_state_SPIN_DOWN:{
        if (Warp_timer>$18 
        ||  Warp_timer&$1 )
        {
            Warp_sprite = spr_Tornado01;
        }
        // Duration: $60
             if (Warp_timer>Warp_DURATION1-$0C) Warp_xscale = sign_(Warp_timer&$1);
        else if (Warp_timer>Warp_DURATION1-$24) Warp_xscale = sign_(Warp_timer&$2);
        else if (Warp_timer>Warp_DURATION1-$40) Warp_xscale = sign_(Warp_timer&$4);
        else                                    Warp_xscale = sign_(Warp_timer&$8);
        /* // Duration: $70
             if (Warp_timer>Warp_DURATION1-$10) Warp_xscale = sign_(Warp_timer&$1);
        else if (Warp_timer>Warp_DURATION1-$26) Warp_xscale = sign_(Warp_timer&$2);
        else if (Warp_timer>Warp_DURATION1-$48) Warp_xscale = sign_(Warp_timer&$4);
        else                                    Warp_xscale = sign_(Warp_timer&$8);
        */
        /* // Duration: $A0
             if (Warp_timer>Warp_DURATION1-$18) Warp_xscale = sign_(Warp_timer&$1);
        else if (Warp_timer>Warp_DURATION1-$38) Warp_xscale = sign_(Warp_timer&$2);
        else if (Warp_timer>Warp_DURATION1-$68) Warp_xscale = sign_(Warp_timer&$4);
        else                                    Warp_xscale = sign_(Warp_timer&$8);
        */
        break;}
    }
    
    
    if ( Warp_sprite 
    ||  (Warp_state==Warp_state_VANISH && Warp_timer>Warp_DURATION3-$10) 
    ||  (Warp_state==Warp_state_APPEAR && Warp_timer<$10) )
    {
        Warp_can_draw = true;
        
        Warp_draw_x  = ((Warp_owrc>>0)&$FF) <<SHIFT;
        Warp_draw_x += T_SIZE>>1;
        Warp_draw_x  = PC_draw_x_base + (Warp_draw_x-pc_ow_x);
        Warp_draw_x += draw_move_offset_x;
        
        Warp_draw_y  = ((Warp_owrc>>8)&$FF) <<SHIFT;
        Warp_draw_y += T_SIZE>>1;
        Warp_draw_y  = PC_draw_y_base + (Warp_draw_y-pc_ow_y);
        Warp_draw_y += draw_move_offset_y;
        
        if (Warp_sprite)
        {
            Warp_pi = p.dg_PI_SEQ[#0,(Warp_timer>>2)&$3] + p.PI_LIT1;
            
            if (Warp_state==Warp_state_FLUTE 
            ||  Warp_state==Warp_state_SPIN_UP )
            {
                WarpText_can_draw = true;
                WarpText_text     = Warp_dg_DESTINATIONS[#Warp_destination_num-1,2];
                WarpText_draw_xl  = Warp_draw_x;
                WarpText_draw_xl -= (WarpText_FONT_W*string_length(WarpText_text))>>1;
                WarpText_draw_yt  = Warp_draw_y;
                WarpText_draw_yt -= $A + WarpText_FONT_W;
            }
        }
        else
        {
            _val  = Warp_timer - Warp_state==Warp_state_VANISH;
            _val &= $F;
                 if (_val>$A) Warp_sprite = spr_pop01_1; // $B-$F
            else if (_val>$6) Warp_sprite = spr_pop01_2; // $7-$A
            else              Warp_sprite = spr_pop01_3; // $0-$6
            
            Warp_pi = global.PI_GUI1;
        }
    }
}








TreasureMaps_can_draw = false;

if (_C1 
&&  f.items&(ITM_MAP1|ITM_MAP2) )
{
    if (g.counter1&$10) TreasureMaps_Kakusu_sprite = spr_Slime_Small_1a_1;
    else                TreasureMaps_Kakusu_sprite = spr_Slime_Small_1b_1;
    
                   _val = $28; // timing for beating heart anim
    if (g.counter0&_val==_val) TreasureMaps_Heart_sprite = spr_Heart_1a;
    else                       TreasureMaps_Heart_sprite = spr_Heart_1b;
    
    TreasureMaps_Magic_sprite0 = spr_Bottle_6a; // empty bottle
    switch(get_bottle_bubbling_frame()){
    case 0:{TreasureMaps_Magic_sprite1=spr_Bottle_6a_Liquid_1a; break;}
    case 1:{TreasureMaps_Magic_sprite1=spr_Bottle_6a_Liquid_1b; break;}
    case 2:{TreasureMaps_Magic_sprite1=spr_Bottle_6a_Liquid_1c; break;}
    }
    
    if (g.counter1&$10) TreasureMaps_1up_sprite = spr_Item_LifeDoll_1a;
    else                TreasureMaps_1up_sprite = spr_Item_LifeDoll_1b;
    
    TreasureMaps_Key_sprite = val(g.dm_ITEM[?STR_KEY+STR_Sprite], spr_0);
    
    for(_i=ds_grid_width(TreasureMaps_dg)-1; _i>=0; _i--)
    {
        _x  = PC_draw_x_base; // 2: ow x
        _x += TreasureMaps_dg[#_i,$2] - pc_ow_x;
        _x += draw_move_offset_x;
        
        _y  = PC_draw_y_base; // 3: ow y
        _y += TreasureMaps_dg[#_i,$3] - pc_ow_y;
        _y += draw_move_offset_y;
        
        // $9: can draw
        TreasureMaps_dg[#_i,$9] = rectInView((_x>>SHIFT)<<SHIFT,(_y>>SHIFT)<<SHIFT, T_SIZE,T_SIZE);
        if (TreasureMaps_dg[#_i,$9])
        {
            TreasureMaps_can_draw = true;
            
            switch(TreasureMaps_dg[#_i,$8]) // $8: item type
            {   //-------------------------------------------
                default:{
                _spr  = spr_0;
                _pi   = global.PI_MOB_ORG;
                _yoff = 0;
                break;}
                
                //-------------------------------------------
                case STR_Kakusu:{
                _spr  = TreasureMaps_Kakusu_sprite;
                _pi   = TreasureMaps_Kakusu_PI;
                _yoff = TreasureMaps_Kakusu_YOFF; // because graphic is aligned to bottom of image
                break;}
                
                //-------------------------------------------
                case STR_HEART:{
                _spr  = TreasureMaps_Heart_sprite;
                _pi   = TreasureMaps_Heart_PI;
                _yoff = TreasureMaps_Heart_YOFF;
                break;}
                
                //-------------------------------------------
                case STR_MAGIC:{
                _spr  = TreasureMaps_Magic_sprite0;
                _pi   = TreasureMaps_Magic_PI;
                _yoff = TreasureMaps_Magic_YOFF;
                break;}
                
                //-------------------------------------------
                case STR_1UP:{
                _spr  = TreasureMaps_1up_sprite;
                _pi   = TreasureMaps_1up_PI;
                _yoff = TreasureMaps_1up_YOFF;
                break;}
                
                //-------------------------------------------
                case STR_KEY:{
                _spr  = TreasureMaps_Key_sprite;
                _pi   = TreasureMaps_Key_PI;
                _yoff = TreasureMaps_Key_YOFF;
                break;}
            }
            
            TreasureMaps_dg[#_i,$A] = _x;         // $A: draw x
            TreasureMaps_dg[#_i,$B] = _y + _yoff; // $B: draw y
            
            TreasureMaps_dg[#_i,$C] = _spr; // $C: sprite
            TreasureMaps_dg[#_i,$D] = _pi;  // $D: palette index
        }
    }
}








BootsTileIndicator_can_draw = g.room_type=="C" && f.items&ITM_BOOT;








HiddenExitIndicator_can_draw = false;
HiddenExitIndicator_sprite   = 0;
HiddenExitIndicator_xscale   = 1;
HiddenExitIndicator_yscale   = 1;

if (_C1  // _C1:  g.room_type=="C" && !exit_grid_xy
&&  g.HiddenExitIndicator_enabled )
{
    // passage arrows stay steady while secret sparkles keep their vanilla animation
    if (ds_grid_height(HiddenExitIndicator_dg) > 5)
    {
        for (_i = ds_grid_width(HiddenExitIndicator_dg)-1; _i >= 0; _i--)
        {
            if (!HiddenExitIndicator_dg[#_i,5]) continue;
            _clm = HiddenExitIndicator_dg[#_i,0];
            _row = HiddenExitIndicator_dg[#_i,1];
            _x = ow_pc_xy(0) + ((_clm<<4)-pc_ow_x) + draw_move_offset_x;
            _y = ow_pc_xy(1) + ((_row<<4)-pc_ow_y) + draw_move_offset_y;
            if (rectInView(_x,_y,T_SIZE,T_SIZE))
            {
                HiddenExitIndicator_can_draw = true;
                HiddenExitIndicator_dg[#_i,2] = true;
                HiddenExitIndicator_dg[#_i,3] = _x + 12;
                HiddenExitIndicator_dg[#_i,4] = _y + 12;
            }
        }
    }
        HiddenExitIndicator_counter = (HiddenExitIndicator_counter+1)&$FF;
    if (HiddenExitIndicator_counter&$20)
    {
        if!(HiddenExitIndicator_counter&$1F)
        {
            HiddenExitIndicator_xoff = choose(0,1,-1);
            HiddenExitIndicator_yoff = choose(0,1,-1);
        }
        
        _val = HiddenExitIndicator_counter&$1F;
        if ( _val<$18 
        || !(_val&$1) ) // fade effect
        {
            for(_i=ds_grid_width(HiddenExitIndicator_dg)-1; _i>=0; _i--)
            {
                if (ds_grid_height(HiddenExitIndicator_dg) > 5)
                    if (HiddenExitIndicator_dg[#_i,5]) continue;
                _clm = HiddenExitIndicator_dg[#_i,$0]; // $0: ow clm
                _row = HiddenExitIndicator_dg[#_i,$1]; // $1: ow row
                
                _x  = ow_pc_xy(0) + ((_clm<<4)-pc_ow_x);
                _x += draw_move_offset_x;
                _x += 8;
                
                _y  = ow_pc_xy(1) + ((_row<<4)-pc_ow_y);
                _y += draw_move_offset_y;
                _y += 8;
                //if(!_val) sdm("_x $"+hex_str(_x)+", _y $"+hex_str(_y));
                if (rectInView((_x>>4)<<4,(_y>>4)<<4, T_SIZE,T_SIZE))
                {
                    HiddenExitIndicator_can_draw   = true;
                    HiddenExitIndicator_dg[#_i,$2] = true; // $2: can draw
                    HiddenExitIndicator_dg[#_i,$3] = _x + HiddenExitIndicator_xoff; // $3: draw x
                    HiddenExitIndicator_dg[#_i,$4] = _y + HiddenExitIndicator_yoff; // $4: draw y
                }
            }
            
            if (HiddenExitIndicator_can_draw)
            {
                     if (_val<$08) HiddenExitIndicator_sprite = spr_pop01_1;
                else if (_val<$10) HiddenExitIndicator_sprite = spr_pop01_2;
                else               HiddenExitIndicator_sprite = spr_pop01_3;
                
                if (_val>=$10)
                {
                    if (_val&$04) HiddenExitIndicator_xscale = -1;
                    if (_val&$08) HiddenExitIndicator_yscale = -1;
                }
            }
        }
    }
    else
    {
        if(!(HiddenExitIndicator_counter&$1F) 
        && !irandom($1) )
        {
            HiddenExitIndicator_counter = (HiddenExitIndicator_counter+$10)&$FF;
        }
    }
}








// "N" in the bottom right of the North Palace tile
NPalaceMark_can_draw = false;
if (_C1
&&  NPalaceMark_owrc!=-1 )
{
    NPalaceMark_x = ow_pc_xy(0) + (byte(NPalaceMark_owrc>>0)<<SHIFT) - pc_ow_x + draw_move_offset_x;
    NPalaceMark_y = ow_pc_xy(1) + (byte(NPalaceMark_owrc>>8)<<SHIFT) - pc_ow_y + draw_move_offset_y;
    NPalaceMark_can_draw = rectInView(NPalaceMark_x,NPalaceMark_y, T_SIZE,T_SIZE);
    NPalaceMark_x += T_SIZE - ItemAcquiredIndicator_FONT_W;
    NPalaceMark_y += T_SIZE - ItemAcquiredIndicator_FONT_H;
}

ItemAcquiredIndicator_can_draw = false;

if (_C1  // _C1:  g.room_type=="C" && !exit_grid_xy
&&  global.MarkItemLocations_state 
&&  g.counter1&$40 )
{
    if ((global.AP_connected && !is_undefined(dm_rando_locations[?"_MarkerCount"]))
    ||  val(global.dm_save_file_settings[?STR_Randomize+STR_Item+STR_Locations])
    ||  val(global.dm_save_file_settings[?STR_Randomize+STR_PBAG+STR_Locations])
    ||  val(global.dm_save_file_settings[?STR_Randomize+STR_Key +STR_Locations]) )
    {
        _count = val(dm_rando_locations[?"_MarkerCount"], val(f.dm_rando[?STR_Total+STR_Location+STR_Count]));

        // Per-OWRC icon selection: when several locations
        var _owrc_best       = ds_map_create(); // owrc_hex -> chosen location index _i
        var _owrc_best_score = ds_map_create(); // owrc_hex -> that location's priority score

        // Group markers by tile once, so off-screen tiles cost one check per frame
        if (MarkerCache_dirty || MarkerCache_count != _count)
        {
            ds_list_clear(MarkerCache_dl);
            for(_i=1; _i<=_count; _i++)
            {
                _owrc = val(dm_rando_locations[?STR_Location+hex_str(_i)+STR_OWRC], -1);
                if (_owrc!=-1) ds_list_add(MarkerCache_dl, _owrc*$20000 + _i);
            }
            ds_list_sort(MarkerCache_dl, true);
            MarkerCache_count = _count;
            MarkerCache_dirty = false;
        }
        ds_list_clear(MarkerDraw_dl);
        var _cache_len  = ds_list_size(MarkerCache_dl);
        var _cache_tile = -1;
        var _cache_vis  = false;
        // same for every marker this frame
        var _pc_x0      = ow_pc_xy(0);
        var _pc_y0      = ow_pc_xy(1);
        var _ap_checked = global.AP_connected && variable_global_exists("ap_checked_ids");
        var _live_boss_on = false;
        if (_ap_checked && variable_global_exists("ap_slot_data")
        && !is_undefined(global.ap_slot_data))
        {
            var _live_boss_opt = ds_map_find_value(global.ap_slot_data,
                "boss_item_locations");
            _live_boss_on = !is_undefined(_live_boss_opt)
                && real(_live_boss_opt);
        }

        for(var _cache_k=0; _cache_k<_cache_len; _cache_k++)
        {
            _i    = MarkerCache_dl[|_cache_k];
            _owrc = _i div $20000;
            _i   -= _owrc*$20000;
            if (_owrc != _cache_tile)
            {
                _cache_tile = _owrc;
                _x = _pc_x0 + (byte(_owrc>>0)<<SHIFT) - pc_ow_x + draw_move_offset_x + 8;
                _y = _pc_y0 + (byte(_owrc>>8)<<SHIFT) - pc_ow_y + draw_move_offset_y + 8;
                _cache_vis = rectInView((_x>>SHIFT)<<SHIFT,(_y>>SHIFT)<<SHIFT, T_SIZE,T_SIZE);
            }
            if (!_cache_vis) continue;

            _datakey1 = STR_Location+hex_str(_i);
            ds_list_add(MarkerDraw_dl, _datakey1);
            _owrc = val(dm_rando_locations[?_datakey1+STR_OWRC], -1);
            if (_owrc!=-1)
            {
                // AP mode: use live checked list from srv
                var _live_acquired = val(dm_rando_locations[?_datakey1+STR_Acquired]);
                if (_ap_checked)
                {
                    var _ap_id4 = val(dm_rando_locations[?_datakey1+"_AP_ID"], 387642575169 + (_i - 1));
                    _live_acquired = sign(ds_list_find_index(global.ap_checked_ids, _ap_id4) != -1);
                }
                if (global.MarkItemLocations_state==2 
                ||  _live_acquired)
                {
                    var _sourceLoc = val(dm_rando_locations[?_datakey1+"_Source"], _i);
                    _item_id = f.dm_rando[?STR_Location+hex_str(_sourceLoc)+STR_Item+STR_ID+STR_Randomized];
                    if (!is_undefined(dm_rando_locations[?"_MarkerCount"]) && is_undefined(_item_id)) _item_id = "";

                    // Room start only admits missing native placements
                    if (is_undefined(_item_id) && global.AP_connected
                    &&  variable_global_exists("ap_scouted_flags"))
                    {
                        var _ap_missing_draw_id = val(dm_rando_locations[?_datakey1+"_AP_ID"], 387642575169 + (_i - 1));
                        if (!is_undefined(dm_rando_locations[?_datakey1+"_AP_ID"])
                        && !is_undefined(global.ap_scouted_flags[?_ap_missing_draw_id]))
                            _item_id = "";
                    }
                    if(!is_undefined(_item_id))
                    {
                        _x  = _pc_x0;
                        _x += (byte(_owrc>>0)<<SHIFT) - pc_ow_x;
                        _x += draw_move_offset_x;
                        _x += 8;
                        dm_rando_locations[?_datakey1+"_X"] = _x;
                        
                        _y  = _pc_y0;
                        _y += (byte(_owrc>>8)<<SHIFT) - pc_ow_y;
                        _y += draw_move_offset_y;
                        _y += 8;
                        dm_rando_locations[?_datakey1+"_Y"] = _y;
                        
                        if (rectInView((_x>>SHIFT)<<SHIFT,(_y>>SHIFT)<<SHIFT, T_SIZE,T_SIZE))
                        {
                            ItemAcquiredIndicator_can_draw = true;

                            _owrc_ = hex_str(_owrc);
                            var _ap_scout_id = val(dm_rando_locations[?_datakey1+"_AP_ID"], 387642575169 + (_i - 1));

                            // Rank this location for the shared-OWRC
                            var _prio = 1; // collected / fallback
                            if (!_live_acquired)
                            {
                                var _pflags = 0;
                                if (global.AP_connected && variable_global_exists("ap_scouted_flags"))
                                    _pflags = val(global.ap_scouted_flags[?_ap_scout_id], 0);
                                     if (_pflags & 1) _prio = 4; // progression
                                else if (_pflags & 2) _prio = 3; // useful
                                else                  _prio = 2; // filler / unknown
                            }

                            // Highest priority owns the tile; ties keep
                            var _prev_best  = val(_owrc_best[?_owrc_], -1);
                            var _prev_score = val(_owrc_best_score[?_owrc_], -1);
                            if (_prev_best == -1 || _prio > _prev_score)
                            {
                                if (_prev_best != -1)
                                    dm_rando_locations[?STR_Location+hex_str(_prev_best)+dk_can_draw] = false;
                                _owrc_best[?_owrc_]       = _i;
                                _owrc_best_score[?_owrc_] = _prio;
                                dm_rando_locations[?_datakey1+dk_can_draw] = true;
                            }
                            else
                            {
                                dm_rando_locations[?_datakey1+dk_can_draw] = false;
                                continue; // never drawn, skip its sprite and text
                            }
                            _count1 = val(dm_rando_locations[?_owrc_+STR_Item+STR_Count]);
                            var _logic_count = 0;
                            // AP mode: compute live acquired count from
                            if (_ap_checked)
                            {
                                _count2 = 0;
                                if (!is_undefined(dm_rando_locations[?"_MarkerCount"]))
                                {
                                    _count2 = val(dm_rando_locations[?_owrc_+STR_Acquired+STR_Count]);
                                    _logic_count = val(dm_rando_locations[?_owrc_+"_LogicCount"]);
                                }
                                else for (var _jj = 1; _jj <= _count; _jj++)
                                {
                                    if (val(dm_rando_locations[?STR_Location+hex_str(_jj)+STR_OWRC], -1) == _owrc)
                                    {
                                        var _ap_jj_dk = STR_Location+hex_str(_jj);
                                        var _ap_id5 = val(dm_rando_locations[?_ap_jj_dk+"_AP_ID"], 387642575169 + (_jj - 1));
                                        var _checked5 = ds_list_find_index(global.ap_checked_ids, _ap_id5) != -1;
                                        if (_checked5) _count2++;
                                        if (_checked5 || val(global.ap_in_logic_ids[?_ap_id5]))
                                            _logic_count++;
                                    }
                                }

                                // Boss-item checks are virtual and therefore
                                // outside the native f.dm_rando location loop.
                                // Include checked boss entries attached to this
                                // same shuffled palace OWRC.
                                if (is_undefined(dm_rando_locations[?"_MarkerCount"]) && _live_boss_on
                                && variable_global_exists("ap_boss_item_location_ids")
                                && !is_undefined(global.ap_boss_item_location_ids))
                                {
                                    var _live_boss_dungeon;
                                    for (_live_boss_dungeon = 1; _live_boss_dungeon <= 7;
                                        _live_boss_dungeon++)
                                    {
                                        var _live_boss_id = ds_map_find_value(
                                            global.ap_boss_item_location_ids,
                                            string(_live_boss_dungeon));
                                        if (is_undefined(_live_boss_id)) continue;
                                        if (is_undefined(ds_map_find_value(
                                            global.ap_created_location_ids,
                                            real(_live_boss_id)))) continue;

                                        var _live_boss_home = "";
                                        switch (_live_boss_dungeon)
                                        {
                                            case 1: _live_boss_home = Area_PalcA+'00'; break;
                                            case 2: _live_boss_home = Area_PalcB+'00'; break;
                                            case 3: _live_boss_home = Area_PalcC+'00'; break;
                                            case 4: _live_boss_home = Area_PalcD+'00'; break;
                                            case 5: _live_boss_home = Area_PalcE+'00'; break;
                                            case 6: _live_boss_home = Area_PalcF+'00'; break;
                                            case 7: _live_boss_home = Area_PalcG+'00'; break;
                                        }
                                        var _live_boss_owrc = val(
                                            f.dm_rando[?_live_boss_home+STR_OWRC],
                                            g.dm_rm[?_live_boss_home+STR_OWRC]);
                                        if (_live_boss_owrc == _owrc)
                                        {
                                            var _boss_checked = ds_list_find_index(global.ap_checked_ids,
                                                real(_live_boss_id)) != -1;
                                            if (_boss_checked) _count2++;
                                            if (_boss_checked || val(global.ap_in_logic_ids[?real(_live_boss_id)]))
                                                _logic_count++;
                                        }
                                    }
                                }
                            }
                            else
                            {
                                _count2 = val(dm_rando_locations[?_owrc_+STR_Acquired+STR_Count]);
                            }
                            
                            // Does the player have this continent's treasure
                            var _has_continent_map;
                            if (g.area_name==Area_EastA || g.area_name==Area_MazIs)
                                 _has_continent_map = (f.items&ITM_MAP2)!=0;
                            else _has_continent_map = (f.items&ITM_MAP1)!=0;

                            // With the map, reveal item art or AP classification
                            var _spi = 0;
                            // Sub-image for the icon. spr_AP_Logo (cross-world
                            var _sub = 0;
                            if (_has_continent_map && !_live_acquired)
                            {
                                // Map found, item still here: reveal its
                                var _eff_item_id = _item_id;
                                _spr = -1;
                                if (global.AP_connected)
                                {
                                    // Use classification for all items when requested, or remote items.
                                    var _owner = undefined;
                                    if (variable_global_exists("ap_scouted_players"))
                                        _owner = global.ap_scouted_players[?_ap_scout_id];
                                    if (global.AP_map_icons || (!is_undefined(_owner) && _owner != global.ap_local_player))
                                    {
                                        _spr = spr_AP_Logo;
                                        // Frame by AP classification (prog wins over
                                        var _xflags = 0;
                                        if (variable_global_exists("ap_scouted_flags"))
                                            _xflags = val(global.ap_scouted_flags[?_ap_scout_id], 0);
                                             if (_xflags & 1) _sub = 2; // progression
                                        else if (_xflags & 2) _sub = 1; // useful
                                        else                  _sub = 0; // neither
                                    }
                                    else
                                    {
                                        // Local item: prefer scouted type/sprite over
                                        if (variable_global_exists("ap_scouted_item_types"))
                                        {
                                            var _sc_type = global.ap_scouted_item_types[?_ap_scout_id];
                                            if (!is_undefined(_sc_type) && _sc_type != "")
                                                _eff_item_id = _sc_type;
                                        }
                                        if (variable_global_exists("ap_scouted_sprites"))
                                        {
                                            var _sc_spr = global.ap_scouted_sprites[?_ap_scout_id];
                                            if (!is_undefined(_sc_spr) && _sc_spr > 0)
                                            {
                                                _spr = _sc_spr;
                                                _spi = global.PI_MOB_ORG; // real item art: pal-swap
                                            }
                                        }
                                    }
                                }

                                // Not resolved via scout sprite (or non-AP)
                                if (_spr==-1)
                                {
                                    _spr = val(g.dm_ITEM[?string(_eff_item_id)+STR_Sprite], -1);
                                    if (_spr==-1 && string_pos(STR_KEY,_eff_item_id))
                                    { // Palace-specific key (e.g. "_KEY04"): use generic
                                        _spr = val(g.dm_ITEM[?STR_KEY+STR_Sprite], -1);
                                    }
                                    if (_spr!=-1) _spi = global.PI_MOB_ORG; // real item art: pal-swap
                                }

                                // Type-specific map icons. A few items missing
                                if (_spr != spr_AP_Logo)
                                {
                                         if (_eff_item_id == STR_MAGIC)
                                    {   _spr = spr_Item_Magic_container_1b; _spi = global.PI_MOB_ORG; } // magic container icon
                                    else if (_eff_item_id == STR_STABDOWN
                                         ||  _eff_item_id == STR_STABUP
                                         ||  _eff_item_id == STR_SWORD)
                                    {   _spr = spr_Item_Sword_1a_3; _spi = global.PI_MOB_ORG; } // sword / stab skill icon (matches
                                }

                                // No sprite for this item type: fall back
                                if (_spr==-1)
                                {
                                         if (val(dm_rando_locations[?_owrc_+STR_Varied])) _spr = spr_CheckMark2_4; // magenta
                                    else if (string_pos(STR_PBAG,_eff_item_id))          _spr = spr_CheckMark2_3; // blue
                                    else if (string_pos(STR_KEY, _eff_item_id))          _spr = spr_CheckMark2_2; // yellow
                                    else                                                 _spr = spr_CheckMark2_1; // green
                                }
                            }
                            else
                            {
                                // Collected, or no map yet: non-spoiler
                                     if (_count2<=0)      _spr = spr_CheckMark2_0; // white  (none acquired)
                                else if (_count2<_count1) _spr = spr_CheckMark2_3; // blue   (partially cleared)
                                else                      _spr = spr_CheckMark2_2; // yellow (fully cleared)
                            }
                            dm_rando_locations[?_datakey1+STR_Sprite]  = _spr;
                            dm_rando_locations[?_datakey1+STR_Palette] = _spi;
                            dm_rando_locations[?_datakey1+STR_Image]   = _sub;

                            if (global.MarkItemLocations_state==2
                            ||  (_count1>1 && _count2) )
                            {
                                _text = string(_count2)+"/"+string(_count1);
                                if (global.AP_connected)
                                {
                                    var _logic_text = "?";
                                    if (global.ap_map_logic_ready && (is_undefined(dm_rando_locations[?"_MarkerCount"])
                                    || global.ap_marker_logic_ready)) _logic_text = string(_logic_count);
                                    _text = string(_count2)+"/"+_logic_text+"("+string(_count1)+")";
                                }
                                _x -= (string_length(_text)*ItemAcquiredIndicator_FONT_W)>>1;
                                _y += 5;
                                dm_rando_locations[?_datakey1+STR_Text]       = _text;
                                dm_rando_locations[?_datakey1+STR_Text+"_XL"] = _x;
                                dm_rando_locations[?_datakey1+STR_Text+"_YT"] = _y;
                            }
                        }
                    }
                }
            }
            //sdm("ITEM: "+string(val(_item_id))+".  "+"location_num: $"+hex_str(_i)+", _spawn_datakey '"+string(val(_spawn_datakey))+"'");
        }

        ds_map_destroy(_owrc_best);
        ds_map_destroy(_owrc_best_score);
    }
}




