local core, _, secret = dofile('tests/secret_helper_fixture.lua')()
local current, queried = secret
function UnitPower(_, power) queried = power; return current end
function UnitPowerMax() return 100 end
assert(core.Power('rage', false) == math.huge and queried == Enum.PowerType.Rage,
    'restricted rage must use the same availability fallback as energy and mana')
assert(core.Power('Rage', false) == math.huge, 'normalized input must behave identically')
assert(core.Power('energy', false) == math.huge)
assert(core.Power('mana', false) == math.huge)
current = 20
assert(core.Power('rage', false) == 20, 'readable rage must stay numeric')
assert(core.Power('rage', true) == 20)
print('Passed Forever restricted and readable rage normalization checks')
