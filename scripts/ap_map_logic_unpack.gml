/// ap_map_logic_unpack(decoded_map)
var _data = argument0;
var _text = _data[?"entrances"];
var _count = _data[?"edge_count"];
var _regions = _data[?"region_count"];
var _nodes = _data[?"nodes"];
if (!is_string(_text) || !is_real(_count) || _count != floor(_count) || _count < 0 || _count > 262144) return false;
if (!is_real(_regions) || _regions != floor(_regions) || _regions < 1 || _regions > 131072) return false;
if (!is_real(_nodes) || !ds_exists(_nodes, ds_type_list)) return false;
var _rules = ds_list_size(_nodes);
if (_rules < 1 || _rules > 32768) return false;

var _length = string_byte_length(_text);
// each group has a source delta and a degree, followed by its packed edges
if (_length mod 4 != 0 || _length > 4 * ceil(11 * _count / 3)) return false;
if (_count == 0)
{
    if (_length != 0) return false;
    ds_map_delete(_data, "entrances");
    ds_map_add_list(_data, "entrances", ds_list_create());
    _data[?"version"] = 1;
    return true;
}
if (_length == 0) return false;
var _buffer = buffer_base64_decode(_text);
if (_buffer < 0 || !buffer_exists(_buffer)) return false;
var _size = buffer_get_size(_buffer);
var _expected = _length * 3 / 4;
if (string_char_at(_text, _length) == "=") _expected -= 1;
if (string_char_at(_text, _length - 1) == "=") _expected -= 1;
var _valid = _size >= _expected && _expected >= _count + 2;
if (_valid) _valid = buffer_base64_encode(_buffer, 0, _expected) == _text;
buffer_seek(_buffer, buffer_seek_start, 0);
var _edges = ds_list_create();
var _from = 0;
var _written = 0;
while (_valid && _written < _count)
{
    var _step = ap_map_logic_read_uint(_buffer, _expected);
    var _degree = ap_map_logic_read_uint(_buffer, _expected);
    if (_step < 0 || (_written > 0 && _step == 0) || _from + _step >= _regions
    ||  _degree < 1 || _degree > _count - _written)
    {
        _valid = false;
        break;
    }
    _from += _step;
    repeat (_degree)
    {
        var _packed = ap_map_logic_read_uint(_buffer, _expected);
        if (_packed < 0) { _valid = false; break; }
        var _delta = _packed >> 2;
        if (_packed & 2) _delta = -_delta - 1;
        var _to = _from + _delta;
        var _rule = 0;
        if (_packed & 1) _rule = ap_map_logic_read_uint(_buffer, _expected);
        if (_to < 0 || _to >= _regions || _rule < 0 || _rule >= _rules)
        {
            _valid = false;
            break;
        }
        var _row = ds_list_create();
        ds_list_add(_row, _from, _to, _rule);
        ds_list_add(_edges, _row);
        ds_list_mark_as_list(_edges, _written);
        _written += 1;
    }
}
_valid = _valid && buffer_tell(_buffer) == _expected;
buffer_delete(_buffer);
if (!_valid)
{
    ds_list_destroy(_edges);
    return false;
}
ds_map_delete(_data, "entrances");
ds_map_add_list(_data, "entrances", _edges);
_data[?"version"] = 1;
return true;
