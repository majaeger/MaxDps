local core, state, secret = dofile('tests/secret_helper_fixture.lua')()
state.Cast(5215)
assert(core.IsTrackedAuraActive(5215), 'an unavailable viewer should use the cast estimate')
state.viewerVisible, state.active = true, false
local active, source = core.IsTrackedAuraActive(5215)
assert(active == false and source == 'viewer', 'an explicitly inactive aura must beat a recent cast')
state.active = true
assert(core.IsTrackedAuraActive(5215) == true)
state.active = secret
active, source = core.IsTrackedAuraActive(5215)
assert(active and source == 'estimate', 'a protected result must remain unknown and use the estimate')
state.now = state.now + 61
assert(not core.IsTrackedAuraActive(5215), 'an unknown viewer must not extend an expired estimate')
state.active = true
assert(core.IsTrackedAuraActive(5215), 'readable viewer activity may outlast the estimate')
print('Passed Forever viewer active/inactive/unknown precedence checks')
