--[[
@title IXY 110 Language List
@chdk_version 1.6
]]
local camera = get_buildinfo()
assert(camera.platform == 'ixus95_sd1200' and camera.platsub == '100c'
       and camera.platformid == 12740, 'Wrong camera or CHDK build')
assert(not get_mode(), 'Start in playback mode')
local version = 'GM1.00C'
for i = 1, #version do
    assert(peek(-0x3a6c17 + i - 1, 1) == version:byte(i), 'Wrong firmware')
end
local setter = -0x2e4098
local signature = string.char(0xfc, 0x41, 0x2d, 0xe9, 0x6c, 0x5c, 0x1f, 0xe5)
for i = 1, #signature do
    assert(peek(setter + i - 1, 1) == signature:byte(i), 'Wrong settings function')
end
local record = get_parameter_data(8)
assert(record and #record == 16, 'Wrong language record size')
if record:byte(5) == 0 then
    print('List already open')
    sleep(8000)
    return
end
assert(record:byte(5) == 1, 'Unexpected list type')
assert(get_config_value(1999) == 1, 'Enable Lua Native Calls')
local backup = 'A/I110LANG.BAK'
assert(not os.stat(backup), 'Backup exists: stop')
local file = assert(io.open(backup, 'wb'))
assert(file:write(record))
assert(file:close())
file = assert(io.open(backup, 'rb'))
assert(file:read('*a') == record, 'Backup mismatch')
assert(file:close())
local changed = record:sub(1, 4) .. string.char(0) .. record:sub(6)
assert(get_parameter_data(8) == record, 'Settings changed: stop')
call_func_ptr(setter, 0x4008, changed, 16)
assert(get_parameter_data(8) == changed, 'Readback failed: stop')
print('List saved. Open Language')
sleep(8000)
