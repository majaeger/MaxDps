local core, state = dofile('tests/secret_helper_fixture.lua')()
state.restricted = true
state.Cast(1079)
state.Cast(414644)
state.Cast(5215)
assert(core.IsTrackedAuraActive(1079), 'current anonymous target should retain its Rip')
assert(core.Stacks('target', 414644) == 1)
core.rotationEnabled = true
function core:InvokeNextSpell()
    assert(not core.IsTrackedAuraActive(1079), 'the immediate target-change poll must run after invalidation')
end
state.ChangeTarget('B')
core.rotationEnabled = false
assert(not core.IsTrackedAuraActive(1079), 'Rip must not transfer to a new restricted target')
assert(core.watcherStacks.target == nil, 'anonymous stacks must be invalidated as well')
assert(core.IsTrackedAuraActive(5215), 'target changes must preserve player buffs')
state.restricted = false
state.guid = 'A'
state.Cast(1079)
state.ChangeTarget('B')
assert(not core.IsTrackedAuraActive(1079), 'readable targets must remain independent')
state.ChangeTarget('A')
assert(core.IsTrackedAuraActive(1079), 'returning to a known target must preserve its timer')
print('Passed Forever target identity isolation and shared-key invalidation checks')
