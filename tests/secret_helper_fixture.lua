-- Load the real Forever helper with public API fixtures; each suite runs in a fresh Lua 5.1 VM.
return function()
    local secret = newproxy()
    local state = { now = 100, guid = 'A', restricted = false, viewerVisible = false, active = nil }
    local core = { DOTS = { [1079] = 12, [414644] = 15 }, SHORT_BUFFS = {} }
    function core:issecretvalue(value) return rawequal(value, secret) end
    function core:IsForeverWow() return true end
    function GetTime() return state.now end
    function UnitGUID()
        assert(not state.restricted, 'restricted target identity must not be queried')
        return state.guid
    end
    function GetCVar() return state.viewerVisible and '1' or '0' end
    function CreateFrame()
        local frame = { events = {} }
        function frame:RegisterEvent(event) self.events[event] = true end
        function frame:RegisterUnitEvent(event) self.events[event] = true end
        function frame:SetScript(_, callback) self.callback = callback end
        return frame
    end
    C_Secrets = { ShouldUnitIdentityBeSecret = function() return state.restricted end }
    C_Spell = {
        GetSpellName = function(id) return 'Spell' .. id end,
        IsSpellHelpful = function(id) return id == 5215 end,
    }
    C_SpellBook = { GetSpellBookSkillLineInfo = function() return nil end }
    Enum = { CooldownViewerCategory = { TrackedBuff = 2, TrackedBar = 3, HiddenAura = -2 },
        PowerType = { Mana = 0, Rage = 1, Energy = 3, ComboPoints = 4 } }
    C_CooldownViewer = {
        GetCooldownViewerCategorySet = function(category) return category == 2 and { 101 } or {} end,
        GetCooldownViewerCooldownInfo = function() return { spellID = 5215 } end,
    }
    local item = { GetCooldownID = function() return 101 end }
    local pool = { EnumerateActive = function()
        local done = false
        return function()
            if not done then done = true; item.isActive = state.active; return item end
        end
    end }
    BuffIconCooldownViewer = { IsShown = function() return state.viewerVisible end, itemFramePool = pool }
    assert(loadfile('SecretHelper.lua'))('MaxDps', core)
    core.CacheSpells()
    local file = assert(io.open('Core.lua', 'r'))
    local source = file:read('*a'); file:close()
    local first = assert(source:find('function MaxDps:PLAYER_TARGET_CHANGED()', 1, true))
    local last = assert(source:find('function MaxDps:PLAYER_REGEN_DISABLED()', first, true))
    assert(loadstring('local _, MaxDps = ...\n' .. source:sub(first, last - 1)))('MaxDps', core)
    function UnitIsFriend() return false end
    function state.Cast(spell)
        core.IsTrackedAuraActive(spell) -- initialize the actual lazy watcher
        core.CooldownViewerWatcher.callback(nil, 'UNIT_SPELLCAST_SUCCEEDED', 'player', 'cast', spell)
    end
    function state.ChangeTarget(guid)
        state.guid = guid
        core:PLAYER_TARGET_CHANGED()
    end
    return core, state, secret
end
