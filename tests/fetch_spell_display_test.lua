local function FunctionSource(path, firstMarker, lastMarker)
    local file = assert(io.open(path, 'r'))
    local source = file:read('*a'); file:close()
    local first = assert(source:find(firstMarker, 1, true))
    local last = assert(source:find(lastMarker, first, true))
    return source:sub(first, last - 1)
end
local updates, publications, glows = {}, {}, 0
local core = { Spell = 1079, rotationEnabled = true,
    db = { global = { cdOnlyMode = false, spellFrame = { enabled = true } } } }
function core:DisableRotationTimer() end
function core:EnableRotationTimer() end
function core:GlowClear() end
function core:GlowNextSpell() glows = glows + 1 end
function core:FetchLibActionButton() end
function core:FetchBlizzard() end
function core:PrepareFrameData() end
function core:UpdateAuraData() end
function core:GlowConsumables() end
function core:IsRetailWow() return false end
function core:UpdateSpellFrame(spell) updates[#updates + 1] = spell end
core.NextSpell = function() return nil end
MaxDpsSpellFrame = { shown = true }
function MaxDpsSpellFrame:Show() self.shown = true end
function MaxDpsSpellFrame:Hide() self.shown = false end
WeakAuras = { ScanEvents = function(event, spell)
    assert(event == 'MAXDPS_SPELL_UPDATE')
    publications[#publications + 1] = spell or 'clear'
end }
local invoke = FunctionSource('Core.lua', 'function MaxDps:InvokeNextSpell()', 'local idtoindex =')
assert(loadstring('local _, MaxDps = ...\nlocal err = error\n' .. invoke))('MaxDps', core)
local fetch = FunctionSource('Buttons.lua', 'function MaxDps:Fetch(event)', 'function MaxDps:Bartender4()')
assert(loadstring('local _, MaxDps = ...\nlocal IsAddOnLoaded = function() return false end\n' .. fetch))('MaxDps', core)
core:Fetch('UPDATE_SHAPESHIFT_FORM')
assert(not MaxDpsSpellFrame.shown and updates[1] == 0, 'numeric-to-nil refresh must clear the central icon')
assert(publications[1] == 'clear' and #publications == 1, 'numeric-to-nil refresh must clear WA once')
core:InvokeNextSpell()
assert(#publications == 1, 'unchanged nil polls must not repeatedly publish clear events')
core.NextSpell = function() return 1079 end
core:InvokeNextSpell()
assert(glows == 1 and MaxDpsSpellFrame.shown)
core:Fetch('UPDATE_SHAPESHIFT_FORM')
assert(glows == 2 and MaxDpsSpellFrame.shown and core.Spell == 1079,
    'rebuilding unchanged numeric spell mappings must recreate the main glow')
assert(publications[#publications - 1] == 'clear' and publications[#publications] == 1079)
print('Passed numeric/nil display cleanup, WeakAuras events, and same-spell refresh checks')
