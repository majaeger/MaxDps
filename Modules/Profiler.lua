--- @type MaxDps MaxDps
local _, MaxDps = ...

local StdUi = LibStub('StdUi')

local Profiler = MaxDps:NewModule('Profiler', 'AceEvent-3.0')

function Profiler:StartProfiler()
	self.Spells = {}
	self.PlayerAuras = {}
	self.TargetAuras = {}
	self:RegisterEvent('UNIT_AURA')
	self:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED', 'SpellEvent')
	self:RegisterEvent('UNIT_SPELLCAST_INTERRUPTED', 'SpellEvent')
	self:RegisterEvent('UNIT_SPELLCAST_FAILED', 'SpellEvent')
	self:RegisterEvent('UNIT_SPELLCAST_START', 'SpellEvent')

	MaxDps:Print(MaxDps.Colors.Info .. 'Profiler started')
end

function Profiler:StopProfiler()
	self:UnregisterEvent('UNIT_AURA')
	self:UnregisterEvent('UNIT_SPELLCAST_SUCCEEDED')
	self:UnregisterEvent('UNIT_SPELLCAST_INTERRUPTED')
	self:UnregisterEvent('UNIT_SPELLCAST_FAILED')
	self:UnregisterEvent('UNIT_SPELLCAST_START')

	self:ShowWindow()
	MaxDps:Print(MaxDps.Colors.Success .. 'Profiler finished')
end

function Profiler:UNIT_AURA(e, unit)
    -- On Forever a restricted aura query throws before returning any fields.
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local restricted = C_Secrets.ShouldAurasBeSecret()
        if MaxDps:issecretvalue(restricted) or restricted then return end
    end
    local output, filter
    if UnitIsUnit(unit, 'player') then
        output, filter = self.PlayerAuras, 'HELPFUL'
    elseif UnitIsUnit(unit, 'target') then
        output, filter = self.TargetAuras, 'PLAYER|HARMFUL'
    else
        return
    end
    for index = 1, 255 do
        local restricted = C_Secrets and C_Secrets.ShouldUnitAuraIndexBeSecret
            and C_Secrets.ShouldUnitAuraIndexBeSecret(unit, index, filter)
        if not MaxDps:issecretvalue(restricted) and not restricted then
            local aura = C_UnitAuras.GetAuraDataByIndex(unit, index, filter)
            if not MaxDps:issecretvalue(aura) then
                if not aura then break end
                local id, name = aura.spellId, aura.name
                if not MaxDps:issecretvalue(id) and type(id) == 'number'
                    and not MaxDps:issecretvalue(name) and type(name) == 'string' then
                    output[id] = name
                end
            end
        end
    end
end

function Profiler:SpellEvent(e, unit, _, spellId)
	if not UnitIsUnit(unit, 'player') then
		return
	end

	if MaxDps:issecretvalue(spellId) or type(spellId) ~= 'number' then return end
	if self.Spells[spellId] then
		return
	end

	local spellName = C_Spell.GetSpellName(spellId)
	if not MaxDps:issecretvalue(spellName) and type(spellName) == 'string' then
		self.Spells[spellId] = spellName
	end
end

function Profiler:SanitizeSpellName(spellName)
	return spellName:gsub('%s+', ''):gsub('%W','')
end

function Profiler:GenerateLua()
	local output = '-- Spells\nlocal S = {\n'
	for spellId, spellName in pairs(self.Spells) do
		output = output .. '    ' .. self:SanitizeSpellName(spellName) .. ' = ' .. spellId .. ',\n'
	end
	output = output .. '}\n'

	output = output .. '\n-- Player Auras\nlocal A = {\n'
	for auraId, auraName in pairs(self.PlayerAuras) do
		output = output .. '    ' .. self:SanitizeSpellName(auraName) .. ' = ' .. auraId .. ',\n'
	end
	output = output .. '}\n'

	output = output .. '\n-- Target Auras\nlocal TA = {\n'
	for auraId, auraName in pairs(self.TargetAuras) do
		output = output .. '    ' .. self:SanitizeSpellName(auraName) .. ' = ' .. auraId .. ',\n'
	end
	output = output .. '}\n'

	return output
end

function Profiler:ShowWindow()
	if self.frame then
		self.editBox:SetText(self:GenerateLua())
		self.frame:Show()
		return
	end

	local f = StdUi:Window(UIParent, 500, 600, 'MaxDps Profiler')
	f:SetPoint('CENTER')

	local editBox = StdUi:MultiLineBox(f, 480, 550)
	editBox:SetText(self:GenerateLua())
	StdUi:GlueTop(editBox.panel, f, 0, -30, 'CENTER')

	f:Show()

	self.frame = f
	self.editBox = editBox
end
