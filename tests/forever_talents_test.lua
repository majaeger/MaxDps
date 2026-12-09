-- Execute the real CheckTalents function without unrelated Helper.lua initialization.
local file = assert(io.open('Helper.lua', 'r'))
local source = file:read('*a'); file:close()
local first = assert(source:find('function MaxDps:CheckTalents()', 1, true))
local last = assert(source:find('MaxDps.isMelee = false', first, true))
local core = { PlayerTalents = { [999] = 1 } }
function core:IsRetailWow() return false end
function core:IsForeverWow() return true end
local configID = 1
local nodes = {
    [1] = { activeEntry = { entryID = 11, rank = 2 }, entryIDs = { 11 } },
    [2] = { activeEntry = { entryID = 22, rank = 1 }, entryIDs = { 21, 22 } },
    [3] = { activeEntry = { entryID = 31, rank = 0 }, currentRank = 1, entryIDs = { 31 } },
    [4] = { currentRank = 1, entryIDs = { 41 } }, -- granted single-entry node
    [5] = { activeEntry = { entryID = 51, rank = 1 } },
}
C_ClassTalents = { GetActiveConfigID = function() return configID end }
C_Traits = {
    GetConfigInfo = function() return { treeIDs = { 100, 200 } } end,
    GetTreeNodes = function(tree) return tree == 100 and { 1, 2, 3, 4, 5, 6 } or nil end,
    GetNodeInfo = function(_, id) return nodes[id] end,
    GetEntryInfo = function(_, id) return { definitionID = id } end,
    GetDefinitionInfo = function(id) return { spellID = id * 10 } end,
    GetSubTreeInfo = function() error('Forever must not require Retail hero APIs') end,
}
assert(loadstring('local _, MaxDps = ...\n' .. source:sub(first, last - 1)))('MaxDps', core)
core:CheckTalents()
assert(core.PlayerTalents[110] == 2 and core.PlayerTalents[220] == 1, 'learned ranks must reach core talent consumers')
assert(core.PlayerTalents[210] == false, 'unselected choices must not be learned')
assert(core.PlayerTalents[310] == false, 'entry rank zero must not inherit a positive node rank')
assert(core.PlayerTalents[410] == 1 and core.PlayerTalents[510] == 1)
assert(core.PlayerTalents[999] == nil, 'respec must clear previous talents')
nodes[1].activeEntry.rank = 1
core:CheckTalents()
assert(core.PlayerTalents[110] == 1, 'talent updates must replace ranks')
configID = nil
core:CheckTalents()
assert(next(core.PlayerTalents) == nil, 'unavailable configuration must be safe')
print('Passed Forever trait ranks, choices, respec, granted nodes, and missing-data checks')
