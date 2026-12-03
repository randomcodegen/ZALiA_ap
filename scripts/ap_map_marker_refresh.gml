/// ap_map_marker_refresh(map_logic, reachable_regions, rule_values)
// global event progress is shared. traversal must stay inside this entrance's indoor graph.
var _graph = argument0;
var _regions = argument1;
var _values = argument2;
global.ap_marker_logic_ready = false;
ds_map_clear(global.ap_marker_in_logic);
var _json = global.ap_slot_data[?"map_markers"];
if (!is_string(_json)) return false;
var _data = json_decode(_json);
if (_data == -1) return false;
if (!is_real(_data) || !ds_exists(_data,ds_type_map)) return false;
var _rc = _graph[?"region_count"];
var _entries = _data[?"entries"];
var _blocked = _data[?"blocked"];
var _valid = _data[?"version"] == 2 && _data[?"region_count"] == _rc;
if (_valid) _valid = is_real(_entries) && ds_exists(_entries,ds_type_list)
    && is_real(_blocked) && ds_exists(_blocked,ds_type_list);
if (_valid) _valid = ds_list_size(_entries) <= 65536 && ds_list_size(_blocked) <= _rc;
var _outside = ds_map_create();
var _entryEdges = ds_map_create();
var _adjacent = ds_map_create();
var _checks = ds_map_create();
var _roots = ds_map_create();
var _lists = ds_list_create();
if (_valid)
{
    for (var _i = 0; _i < ds_list_size(_blocked); _i++)
    {
        var _n = _blocked[|_i];
        if (!is_real(_n) || _n != floor(_n) || _n < 0 || _n >= _rc) { _valid = false; break; }
        _outside[?_n] = true;
    }
}
if (_valid)
{
    var _edges = _graph[?"entrances"];
    for (var _i = 0; _i < ds_list_size(_edges); _i++)
    {
        var _edge = _edges[|_i];
        var _from = _edge[|0];
        var _to = _edge[|1];
        if (!_values[|_edge[|2]] || ds_map_exists(_outside,_to)) continue;
        if (ds_map_exists(_outside,_from))
        {
            if (_regions[|_from]) _entryEdges[?string(_from)+":"+string(_to)] = true;
            continue;
        }
        if (!ds_map_exists(_adjacent,_from))
        {
            var _list = ds_list_create();
            _adjacent[?_from] = _list;
            ds_list_add(_lists,_list);
        }
        ds_list_add(_adjacent[?_from],_to);
    }
    var _locations = _graph[?"locations"];
    for (var _i = 0; _i < ds_list_size(_locations); _i++)
    {
        var _loc = _locations[|_i];
        var _from = _loc[|1];
        if (!_values[|_loc[|2]]) continue;
        if (!ds_map_exists(_checks,_from))
        {
            var _list = ds_list_create();
            _checks[?_from] = _list;
            ds_list_add(_lists,_list);
        }
        ds_list_add(_checks[?_from],_loc[|0]);
    }
    for (var _i = 0; _i < ds_list_size(_entries); _i++)
    {
        var _entry = _entries[|_i];
        if (!is_real(_entry) || !ds_exists(_entry,ds_type_list)) { _valid = false; break; }
        if (ds_list_size(_entry) != 3) { _valid = false; break; }
        for (var _j = 0; _j < 3; _j++)
        {
            var _n = _entry[|_j];
            var _limit = _rc;
            if (_j == 0) _limit = 65536;
            if (!is_real(_n) || _n != floor(_n) || _n < 0 || _n >= _limit) { _valid = false; break; }
        }
        if (!_valid) break;
        var _from = _entry[|1];
        var _to = _entry[|2];
        if (!ds_map_exists(_outside,_from) || ds_map_exists(_outside,_to)) { _valid = false; break; }
        if (!ds_map_exists(_entryEdges,string(_from)+":"+string(_to))) continue;
        var _pos = hex_str(_entry[|0]);
        if (!ds_map_exists(_roots,_pos))
        {
            var _list = ds_list_create();
            _roots[?_pos] = _list;
            ds_list_add(_lists,_list);
        }
        ds_list_add(_roots[?_pos],_to);
    }
}
if (_valid)
{
    var _seen = ds_map_create();
    var _queue = ds_list_create();
    var _pos = ds_map_find_first(_roots);
    while (!is_undefined(_pos))
    {
        ds_map_clear(_seen);
        ds_list_copy(_queue,_roots[?_pos]);
        for (var _head = 0; _head < ds_list_size(_queue); _head++)
        {
            var _from = _queue[|_head];
            if (ds_map_exists(_seen,_from)) continue;
            _seen[?_from] = true;
            if (ds_map_exists(_checks,_from))
            {
                var _list = _checks[?_from];
                for (var _i = 0; _i < ds_list_size(_list); _i++)
                    global.ap_marker_in_logic[?_pos+":"+string(_list[|_i])] = true;
            }
            if (ds_map_exists(_adjacent,_from))
            {
                var _list = _adjacent[?_from];
                for (var _i = 0; _i < ds_list_size(_list); _i++)
                    if (!ds_map_exists(_seen,_list[|_i])) ds_list_add(_queue,_list[|_i]);
            }
        }
        _pos = ds_map_find_next(_roots,_pos);
    }
    ds_list_destroy(_queue);
    ds_map_destroy(_seen);
    global.ap_marker_logic_ready = true;
}
for (var _i = 0; _i < ds_list_size(_lists); _i++) ds_list_destroy(_lists[|_i]);
ds_list_destroy(_lists);
ds_map_destroy(_outside);
ds_map_destroy(_entryEdges);
ds_map_destroy(_adjacent);
ds_map_destroy(_checks);
ds_map_destroy(_roots);
ds_map_destroy(_data);
return _valid;
