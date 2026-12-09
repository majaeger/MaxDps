local secret = newproxy()
local core, profiler = {}, {}
function core:NewModule() return profiler end
function core:issecretvalue(value) return rawequal(value, secret) end
function core:Print() end
core.Colors = { Info = '' }
LibStub = function() return {} end
function UnitIsUnit(a, b) return a == b end
function profiler:RegisterEvent() end
local restricted, restrictedIndex, reads = false, nil, 0
C_Secrets = {
    ShouldAurasBeSecret = function() return restricted end,
    ShouldUnitAuraIndexBeSecret = function(_, index) return index == restrictedIndex end,
}
local auras = { { spellId = 1079, name = 'Rip' }, { spellId = secret, name = secret },
    { spellId = 1822, name = 'Rake' } }
C_UnitAuras = { GetAuraDataByIndex = function(unit, index, filter)
    assert(not restricted and index ~= restrictedIndex, 'profiler called a forbidden aura API')
    assert(filter == (unit == 'player' and 'HELPFUL' or 'PLAYER|HARMFUL'))
    reads = reads + 1
    return auras[index]
end }
C_Spell = { GetSpellName = function(id) return id == 1079 and 'Rip' or secret end }
UnitAura, GetSpellInfo = nil, nil -- absent legacy globals must not be used
assert(loadfile('Modules/Profiler.lua'))('MaxDps', core)
profiler:StartProfiler()
restricted = true
for _ = 1, 589 do profiler:UNIT_AURA('UNIT_AURA', 'target') end
assert(reads == 0, 'restricted polls must skip enumeration')
restricted, restrictedIndex = false, 1
profiler:UNIT_AURA('UNIT_AURA', 'target')
assert(profiler.TargetAuras[1079] == nil and profiler.TargetAuras[1822] == 'Rake')
restrictedIndex = nil
profiler:UNIT_AURA('UNIT_AURA', 'player')
assert(profiler.PlayerAuras[1079] == 'Rip' and profiler.PlayerAuras[1822] == 'Rake')
profiler:SpellEvent('UNIT_SPELLCAST_SUCCEEDED', 'player', 'cast', 1079)
profiler:SpellEvent('UNIT_SPELLCAST_SUCCEEDED', 'player', 'cast', secret)
profiler:SpellEvent('UNIT_SPELLCAST_SUCCEEDED', 'player', 'cast', 1822)
assert(profiler.Spells[1079] == 'Rip' and profiler.Spells[1822] == nil)
assert(profiler:GenerateLua():find('Rip = 1079', 1, true))
print('Passed modern profiler API, pre-call aura guards, protected fields, and export checks')
