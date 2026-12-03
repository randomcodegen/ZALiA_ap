/// ap_console_blocks_input()
if (!variable_global_exists("ap_console_open")) return false;
// other Begin Step handlers may run before the console handles F1
return global.ap_console_open || global.ap_console_capture_input || keyboard_check_pressed(vk_f1);
