local core, state = dofile('tests/secret_helper_fixture.lua')()
local getName = C_Spell.GetSpellName
C_Spell.GetSpellName = function(id)
    if id ~= 90001 and id ~= 90002 then return getName(id) end
end
C_Spell.RequestLoadSpellData = function() end

core.SHORT_BUFFS = { [90001] = 8, [5215] = 10 }
core.DOTS = { [90002] = 9, [90003] = 14 }
core.CacheSpells()

assert(core.DOTSName.Spell90003 == 14, 'a missing DoT name must not block valid durations')
state.Cast(5215)
assert(core.watcherExpires.player.Spell5215 == state.now + 10,
    'a missing buff name must not block valid durations')
print('Passed Forever spell cache checks with missing buff and DoT names')
