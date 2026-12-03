/// ap_overworld_apply(save map)
var _save = argument0;
var _saved = _save[?"_APOverworldLayout"];
if (global.AP_connected)
{
    if (!global.ap_overworld_ready)
    { global.AP_last_error = "Archipelago overworld data is not ready."; return false; }
    if ((!is_undefined(_saved) && _saved != global.ap_overworld_json)
    || (is_undefined(_saved) && global.ap_overworld_enabled && ds_map_exists(_save,"_APRoomLayout")))
    {
        var _restore = val(_saved,"{}");
        ap_overworld_decode(_restore,_restore != "{}");
        global.AP_last_error = "This save uses a different Archipelago overworld layout. Start a new save for this seed.";
        global.ap_created_manifest_error = true;
        return false;
    }
}
else
{
    var _json = val(_saved, "{}");
    if (!ap_overworld_decode(_json, _json != "{}"))
    { global.AP_last_error = "This save contains invalid Archipelago overworld data."; return false; }
}
if (global.ap_overworld_enabled && global.ap_overworld_data[?"version"] == 2) global.SceneRando_enabled = false;
if (!is_undefined(_saved)) return true;
_save[?"_APOverworldLayout"] = global.ap_overworld_json;
if (!global.ap_overworld_enabled) return true;
if (global.ap_overworld_data[?"version"] == 2) return ap_overworld_apply2(_save);
var _entries = global.ap_overworld_data[?"entrances"];
// snapshot before applying a permutation, so A->B->A is never applied twice
var _overrides = ds_map_create();
var _key = ds_map_find_first(_save);
while (!is_undefined(_key))
{
    var _oldKey = string_copy(_key,1,4);
    var _newKey = _entries[?_oldKey];
    if (!is_undefined(_newKey)) _overrides[?_newKey+string_delete(_key,1,4)] = _save[?_key];
    if (string_copy(_key,string_length(_key)-string_length(STR_OWRC)+1,string_length(STR_OWRC)) == STR_OWRC
    && is_real(_save[?_key]))
    {
        var _mapped = _entries[?hex_str(_save[?_key],4)];
        if (!is_undefined(_mapped)) _overrides[?_key] = str_hex(_mapped);
    }
    _key = ds_map_find_next(_save,_key);
}
_key = ds_map_find_first(g.dm_rm);
while (!is_undefined(_key))
{
    if (string_copy(_key,string_length(_key)-string_length(STR_OWRC)+1,string_length(STR_OWRC)) == STR_OWRC)
    {
        var _old = val(_save[?_key], g.dm_rm[?_key]);
        if (is_real(_old))
        {
            var _new = _entries[?hex_str(_old,4)];
            if (!is_undefined(_new)) _overrides[?_key] = str_hex(_new);
        }
    }
    _key = ds_map_find_next(g.dm_rm,_key);
}
_key = ds_map_find_first(_overrides);
while (!is_undefined(_key))
{
    _save[?_key] = _overrides[?_key];
    _key = ds_map_find_next(_overrides,_key);
}
ds_map_destroy(_overrides);
return true;
