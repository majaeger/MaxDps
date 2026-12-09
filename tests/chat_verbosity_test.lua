local function Source(path, startMarker, endMarker)
    local file = assert(io.open(path, 'r'))
    local source = file:read('*a'); file:close()
    local first = assert(source:find(startMarker, 1, true))
    local last = assert(source:find(endMarker, first, true))
    return source:sub(first, last - 1)
end
local core, messages, forever = {}, {}, true
function core:IsForeverWow() return forever end
function core:DefaultPrint(message) messages[#messages + 1] = message end
local options = Source('Options.lua', 'MaxDps.defaultOptions = {', 'function MaxDps:ResetSettings()')
local loadOptions = assert(loadstring('local _, MaxDps = ...\n' .. options))
loadOptions('MaxDps', core)
core.db = { global = { disabledInfo = core.defaultOptions.global.disabledInfo } }
local printFunction = Source('Core.lua', 'function MaxDps:Print(message,level)', 'MaxDps.profilerStatus = 0')
assert(loadstring('local _, MaxDps = ...\n' .. printFunction))('MaxDps', core)
for _ = 1, 30 do
    core:Print('Auto enable on combat!', 'info')
    core:Print('Disabling', 'info')
    core:Print('MaxDps Druid (Dev) active', 'info')
end
assert(#messages == 0, 'default Forever verbosity must silence routine status chatter')
core:Print('A real addon error', 'error')
assert(#messages == 1 and messages[1] == 'A real addon error', 'errors must remain visible')
core.db.global.disabledInfo = 'errorinfo'
core:Print('Requested informational output', 'info')
assert(#messages == 2, 'explicit verbosity preferences must remain supported')
forever = false
loadOptions('MaxDps', core)
assert(core.defaultOptions.global.disabledInfo == 'errorinfo', 'other client defaults must remain unchanged')
print('Passed quiet Forever defaults, visible errors, explicit preferences, and other-client defaults')
