local file = assert(io.open('Core.lua', 'r'))
local source = file:read('*a'); file:close()
local first = assert(source:find('function MaxDps:ButtonFetch(event)', 1, true))
local last = assert(source:find('function MaxDps:PrepareFrameData()', first, true))
local fetched, timers, cancelled = {}, {}, {}
local core = { rotationEnabled = true }
function core:Fetch(event) fetched[#fetched + 1] = event end
function core:ScheduleTimer(method, delay, event)
    assert(delay == 0.5)
    local timer = { method = method, event = event }
    timers[#timers + 1] = timer
    return timer
end
function core:CancelTimer(timer) cancelled[timer] = true end
assert(loadstring('local _, MaxDps = ...\n' .. source:sub(first, last - 1)))('MaxDps', core)
for _, event in ipairs({ 'SPELLS_CHANGED', 'UPDATE_SHAPESHIFT_FORM', 'UPDATE_BONUS_ACTIONBAR', 'UPDATE_STEALTH' }) do
    core:ButtonFetch(event)
    assert(fetched[#fetched] == event and #timers == 0, 'urgent events must fetch once without a delayed duplicate')
end
core:ButtonFetch('ACTIONBAR_PAGE_CHANGED')
local pending = core.fetchTimer
core:ButtonFetch('UPDATE_MACROS')
assert(cancelled[pending] and #fetched == 4, 'ordinary events must coalesce delayed fetches')
pending = core.fetchTimer
core:ButtonFetch('UPDATE_SHAPESHIFT_FORM')
assert(cancelled[pending] and core.fetchTimer == nil and #fetched == 5,
    'an urgent rebuild must cancel any older delayed rebuild')
core.rotationEnabled = false
core:ButtonFetch('UPDATE_SHAPESHIFT_FORM')
assert(#fetched == 5 and #timers == 2, 'inactive rotations must not schedule work')
print('Passed immediate/delayed event selection, debounce cancellation, and disabled checks')
