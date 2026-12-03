/// ap_rebuild_overworld_markers() -- called on the overworld instance
if (!global.AP_connected) return false;
var _json = global.ap_slot_data[?"map_markers"];
if (!is_string(_json)) return false;
var _data = json_decode(_json);
if (_data == -1) return false;
if (!is_real(_data) || !ds_exists(_data,ds_type_map)) return false;
var _rows = _data[?"markers"];
var _valid = (_data[?"version"] == 1 || _data[?"version"] == 2)
    && is_real(_rows) && ds_exists(_rows,ds_type_list);
if (_valid) _valid = ds_list_size(_rows) <= 65536;
var _seen = ds_map_create();
var _marks = ds_map_create();
var _count = 0;
if (_valid)
{
    for (var _i = 0; _i < ds_list_size(_rows); _i++)
    {
        var _row = _rows[|_i];
        if (!is_real(_row) || !ds_exists(_row,ds_type_list)) { _valid = false; break; }
        if (ds_list_size(_row) != 2) { _valid = false; break; }
        var _id = _row[|0];
        var _owrc = _row[|1];
        if (!is_real(_id) || !is_real(_owrc)) { _valid = false; break; }
        if (_id != floor(_id) || _owrc != floor(_owrc) || _owrc < 0 || _owrc >= 65536
        || !ds_map_exists(global.ap_created_location_ids,_id)) { _valid = false; break; }
        var _pair = string(_id)+":"+string(_owrc);
        if (ds_map_exists(_seen,_pair)) { _valid = false; break; }
        _seen[?_pair] = true;
        var _dk = STR_Location+hex_str(++_count);
        var _source = global.ap_created_location_ids[?_id];
        var _acquired = ds_list_find_index(global.ap_checked_ids,_id) != -1;
        _marks[?_dk+"_Source"] = _source;
        _marks[?_dk+"_AP_ID"] = _id;
        _marks[?_dk+STR_OWRC] = _owrc;
        _marks[?_dk+STR_Acquired] = _acquired;
        var _pos = hex_str(_owrc);
        _marks[?_pos+STR_Item+STR_Count] = val(_marks[?_pos+STR_Item+STR_Count])+1;
        _marks[?_pos+STR_Acquired+STR_Count] = val(_marks[?_pos+STR_Acquired+STR_Count])+_acquired;
        var _logic = _acquired || val(global.ap_marker_in_logic[?_pos+":"+string(_id)]);
        _marks[?_pos+"_LogicCount"] = val(_marks[?_pos+"_LogicCount"])+_logic;
    }
}
if (_valid)
{
    _marks[?"_MarkerCount"] = _count;
    ds_map_copy(dm_rando_locations,_marks);
}
else show_debug_message("AP: Invalid route marker data; retaining existing map markers.");
ds_map_destroy(_marks);
ds_map_destroy(_seen);
ds_map_destroy(_data);
return _valid;
