local file = assert(io.open('Buttons.lua', 'r'))
local source = file:read('*a'); file:close()
local first = assert(source:find('function MaxDps:GlowSpell(spellId)', 1, true))
local last = assert(source:find('function MaxDps:GlowNextSpell(spellId)', first, true))
local messages, glows, mounted = {}, 0, false
local names = { [8921] = 'Moonfire', [9833] = 'Moonfire', [1079] = 'Rip', [1822] = 'Rake' }
local core = { Spells = {}, SpellsGlowing = {}, Colors = { Error = '' }, db = { global = {} } }
function core:IsRetailWow() return false end
function core:IsForeverWow() return true end
function core:Glow() glows = glows + 1 end
function core:Print(message, level) assert(level == 'error'); messages[#messages + 1] = message end
function IsMounted() return mounted end
function FindBaseSpellByID() return nil end
function FindSpellOverrideByID() return nil end
C_Spell = {
    RequestLoadSpellData = function() end,
    GetSpellName = function(id) return names[id] end,
    GetSpellInfo = function(id) return { name = names[id] } end,
}
local prefix = 'local _, MaxDps = ...\nlocal GetSpellInfo = C_Spell.GetSpellInfo\nlocal GetSpellName = C_Spell.GetSpellName\n'
assert(loadstring(prefix .. source:sub(first, last - 1)))('MaxDps', core)
for _ = 1, 100 do core:GlowSpell(8921) end
assert(#messages == 1, 'repeated requests must not flood chat')
core:GlowSpell(9833)
assert(#messages == 1, 'different ranks of the same missing spell must share a warning')
core.Spells, core.SpellsGlowing = {}, {} -- as on a normal button rebuild
core:GlowSpell(8921)
assert(#messages == 1, 'button rebuilds must not reset warning history')
core:GlowSpell(1079)
assert(#messages == 2, 'a different missing spell still needs its first warning')
mounted = true
core:GlowSpell(1822)
assert(#messages == 2, 'mounted state must remain quiet')
mounted = false
core:GlowSpell(1822)
assert(#messages == 3, 'a mounted request must not consume the first visible warning')
core.db.global.debugMode = true
core:GlowSpell(8921)
core:GlowSpell(8921)
assert(#messages == 5, 'debug mode must retain repeat diagnostics')
core.db.global.debugMode = false
core.Spells[8921] = { {} }
core:GlowSpell(8921)
assert(glows > 0 and #messages == 5, 'warning suppression must not suppress actual highlights')
print('Passed missing-spell warning deduplication, ranks, rebuilds, debug, and glow checks')
