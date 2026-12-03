/// ap_overworld_refresh()
// called after native grids reset and before Boots/quest changes
var _base = json_decode(ap_overworld_base_json);
ds_grid_read(Warp_dg_DESTINATIONS,ap_overworld_base_warps);
ds_grid_read(dg_area,ap_overworld_base_area);
ds_grid_read(dg_BTI,ap_overworld_base_bti);
ds_grid_read(HiddenExitIndicator_dg,ap_overworld_base_hidden);
ds_list_clear(dl_BTI_OWRC);
for (var _i = 0; _i < ds_grid_width(dg_BTI); _i++) ds_list_add(dl_BTI_OWRC,dg_BTI[#_i,0]);
var _entries;
if (global.ap_overworld_ready && global.ap_overworld_enabled)
{
    _entries = global.ap_overworld_data[?"entrances"];
    // all randomized layouts move hidden-screen hints with their destinations
    for (var _i = 0; _i < ds_grid_width(HiddenExitIndicator_dg); _i++)
    {
        var _old = (HiddenExitIndicator_dg[#_i,1]<<8)|HiddenExitIndicator_dg[#_i,0];
        var _new = _entries[?hex_str(_old,4)];
        if (!is_undefined(_new))
        {
            HiddenExitIndicator_dg[#_i,0] = str_hex(_new)&$FF;
            HiddenExitIndicator_dg[#_i,1] = str_hex(_new)>>8;
        }
    }
}
if (global.ap_overworld_ready && global.ap_overworld_enabled && global.ap_overworld_data[?"version"] == 2)
{
    ap_overworld_refresh2(_base);
}
else
{
    ds_map_copy(dm,_base);
    // restore native entrance data when switching save files, then apply the new layout
    var _baseKey = ds_map_find_first(_base);
    while (!is_undefined(_baseKey))
    {
        if (!is_undefined(_base[?string_copy(_baseKey,1,4)+STR_RmName])) dm[?_baseKey] = _base[?_baseKey];
        _baseKey = ds_map_find_next(_base,_baseKey);
    }
    if (!global.ap_overworld_ready || !global.ap_overworld_enabled)
    {
        if (!val(f.dm_rando[?"_APRoomActive"]))
        { ds_map_destroy(_base); exit; }
    }
    else
    {
        g.anarkhyaOverworld_enabled = false;
        var _tiles = global.ap_overworld_data[?"tiles"];
        var _key = ds_map_find_first(_tiles);
        while (!is_undefined(_key))
        {
            var _pos = str_hex(_key);
            var _value = _tiles[?_key];
            dg_tsrc[#_pos&$FF,(_pos>>8)&$FF] = str_hex(string_copy(_value,1,4));
            dg_solid[#_pos&$FF,(_pos>>8)&$FF] = real(string_char_at(_value,5));
            _key = ds_map_find_next(_tiles,_key);
        }
        _key = ds_map_find_first(_base);
        while (!is_undefined(_key))
        {
            var _destination = _entries[?string_copy(_key,1,4)];
            if (!is_undefined(_destination))
                dm[?_destination + string_delete(_key,1,4)] = _base[?_key];
            _key = ds_map_find_next(_base,_key);
        }
    }
}

ds_map_destroy(_base);

// passage arrows apply to all entrance terrain. native hidden secrets keep sparkles.
ds_grid_resize(HiddenExitIndicator_dg,ds_grid_width(HiddenExitIndicator_dg),6);
var _hinted = ds_map_create();
for (var _i = 0; _i < ds_grid_width(HiddenExitIndicator_dg); _i++)
    _hinted[?(HiddenExitIndicator_dg[#_i,1]<<8)|HiddenExitIndicator_dg[#_i,0]] = _i;
var _forestSecret = dm[?STR_OWRC+STR_Forest+STR_Hammer+"_0101"];
var _inactive = global.ap_overworld_data[?"inactive"];
var _inactivePositions = ds_map_create();
if (is_real(_inactive) && ds_exists(_inactive,ds_type_list))
    for (var _i = 0; _i < ds_list_size(_inactive); _i++)
        _inactivePositions[?_entries[?_inactive[|_i]]] = true;
var _key = ds_map_find_first(dm);
while (!is_undefined(_key))
{
    if (string_length(_key) == 4+string_length(STR_RmName)
    && string_copy(_key,5,string_length(STR_RmName)) == STR_RmName)
    {
        var _pos = string_copy(_key,1,4);
        var _p = str_hex(_pos);
        var _tile = dg_tsrc[#_p&$FF,_p>>8];
        var _hasEntry = false;
        for (var _dir = 1; _dir <= 8; _dir = _dir<<1)
            if (is_string(dm[?_pos+hex_str(_dir)+STR_Exit])) _hasEntry = true;
        var _canEnter = val(dm[?_pos+STR_Open])
            || is_string(dm[?_pos+STR_Special+STR_Encounter])
            || isVal(dm[?_pos+STR_RmName],Area_PalcF+"00",Area_TownA+"12",Area_EastA+"70");
        if (_hasEntry && _canEnter && !ds_map_exists(_inactivePositions,_pos))
        {
            var _secret = _p == _forestSecret
                || isVal(dm[?_pos+STR_RmName],Area_PalcF+"00",Area_TownA+"12",Area_EastA+"70");
            var _passage = false;
            if (!_secret) _passage = ap_overworld_is_passage(_pos);
            var _hint = _hinted[?_p];
            if (ds_map_exists(_hinted,_p))
                HiddenExitIndicator_dg[#_hint,5] = _passage;
            else if (_passage || (_secret && !is_undefined(Biome_dm[?STR_TSRC+hex_str(_tile,4)+STR_Biome])))
            {
                _hint = ds_grid_width(HiddenExitIndicator_dg);
                ds_grid_resize(HiddenExitIndicator_dg,_hint+1,6);
                HiddenExitIndicator_dg[#_hint,0] = _p&$FF;
                HiddenExitIndicator_dg[#_hint,1] = _p>>8;
                HiddenExitIndicator_dg[#_hint,2] = false;
                HiddenExitIndicator_dg[#_hint,3] = 0;
                HiddenExitIndicator_dg[#_hint,4] = 0;
                HiddenExitIndicator_dg[#_hint,5] = _passage;
                _hinted[?_p] = _hint;
            }
        }
    }
    _key = ds_map_find_next(dm,_key);
}
ds_map_destroy(_inactivePositions);
ds_map_destroy(_hinted);
