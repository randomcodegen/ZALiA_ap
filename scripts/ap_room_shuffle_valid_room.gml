/// ap_room_shuffle_valid_room(native room name)
var _rm = argument0;
if (!is_string(_rm)) return false;
if (string_length(_rm) != RmName_LEN) return false;
if (is_undefined(g.dm_rm[?_rm + STR_Rm + STR_Num + STR_Game])) return false;
var _area = string_copy(_rm, 1, AreaID_LEN);
if (!isVal(_area, Area_WestA, Area_EastA, Area_DthMt, Area_MazIs, Area_TownA, Area_TownB,
                 Area_PalcA, Area_PalcB, Area_PalcC, Area_PalcD, Area_PalcE, Area_PalcF, Area_PalcG, Area_PalcH)) return false;
if (_area == Area_MazIs && str_hex(string_copy(_rm, AreaID_LEN + 1, 2)) > $0A) return false;
if (isVal(_rm, Area_PalcA + "0D", Area_PalcB + "14", Area_PalcC + "0E",
               Area_PalcD + "0D", Area_PalcE + "06", Area_PalcF + "16")
&& !val(global.ap_slot_data[?"randomize_dungeon_boss"])) return false;
if (isVal(_rm, RM_NAME_NPALACE, Area_WestA + "3B", Area_PalcG + "35", Area_PalcG + "36",
               Area_PalcH + "1C", Area_PalcH + "20", Area_PalcH + "21", Area_PalcH + "22")) return false;
if (val(global.ap_slot_data[?"starting_quest"], 1) == 1)
{
    if (_area == Area_PalcH || _area == Area_TownB
    || val(g.dm_rm[?_rm + MapAreaName_DATAKEY], "") == "DRAGMIRE"
    || isVal(_rm, Area_TownA + "78", Area_EastA + "74", Area_EastA + "75", Area_EastA + "76", Area_EastA + "77",
                  Area_EastA + "C0", Area_EastA + "C1", Area_EastA + "C2", Area_EastA + "C3", Area_EastA + "C6")) return false;
}
return true;
