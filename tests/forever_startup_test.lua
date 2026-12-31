-- Simulate the addon load/login path on Forever, where removed legacy globals
-- are intentionally unavailable. Run with Fengari or a compatible Lua runtime.
local Cork = {}
local callbacks = {}
local registeredEvents = {}
local objects = {}

GetSpellInfo, GetItemInfo, UnitAura = nil, nil, nil
GetBuildInfo = function() return "1.60.1", "71619", "", 16001 end
WOW_PROJECT_ID, WOW_PROJECT_CAMELOT = 18, 18
MAX_BOSS_FRAMES = 8
UnitClass = function() return "Warrior", "WARRIOR" end
UnitHasVehicleUI = function() return false end
IsInInstance = function() return false, "none" end
GetBuildInfo = function() return "1.60.1", "71619", "", 16001 end
C_PvP = {GetZonePVPInfo = function() return "friendly" end}
RAID_CLASS_COLORS = {WARRIOR = {r = 1, g = 1, b = 1}}
table.wipe = function(t) for key in pairs(t) do t[key] = nil end end

local function makeFrame()
	local frame = {scripts = {}}
	local methods = {
		"SetHeight", "SetWidth", "SetPoint", "Hide", "Show", "SetScript",
		"SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor", "SetMovable",
		"RegisterForDrag", "StartMoving", "StopMovingOrSizing", "ClearAllPoints",
		"SetFrameStrata", "SetFontObject", "ClearLines", "SetOwner", "AddLine",
		"AddDoubleLine", "AddFontStrings",
	}
	for _, name in ipairs(methods) do
		frame[name] = function() end
	end
	frame.SetScript = function(self, script, handler) self.scripts[script] = handler end
	frame.CreateFontString = function()
		return {
			SetPoint = function() end,
			SetText = function() end,
			SetFontObject = function() end,
			GetText = function() return nil end,
			GetStringWidth = function() return 24 end,
		}
	end
	frame.GetCenter = function() return 100, 100 end
	frame.GetWidth = function() return 800 end
	frame.GetHeight = function() return 600 end
	frame.NumLines = function() return 0 end
	frame.IsVisible = function() return false end
	frame.IsOwned = function() return true end
	return frame
end

CreateFrame = function() return makeFrame() end
UIParent = makeFrame()
WorldFrame = makeFrame()
GameTooltip = makeFrame()
GameFontNormal = {}
ITEM_OPENABLE = "Right Click to Open"
RETRIEVING_ITEM_INFO = "Retrieving item information"
CorkboardTextLeft1, CorkboardTextRight1 = makeFrame(), makeFrame()
GameTooltipText = {}

UnitFactionGroup = function() return "Alliance" end
C_Container = {
	GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end,
	GetContainerItemID = function() return 1001 end,
}
C_Item = {
	GetItemInfo = function() return "Test container", "item:1001", 1, 1, 1, 0, 0, 1, "", 1234 end,
	GetItemCount = function() return 1 end,
	GetItemIcon = function() return 1234 end,
}
C_TooltipInfo = {
	GetBagItem = function()
		return {lines = {{leftText = ITEM_OPENABLE}}}
	end,
}

local ldb = {
	RegisterCallback = function() end,
	pairs = pairs,
	NewDataObject = function(self, name, data)
		objects[name] = data
		data.name = data.name or name
		return data
	end,
	GetDataObjectByName = function(_, name) return objects[name] end,
}

local ace = {
	RegisterEvent = function(target, event, method)
		registeredEvents[event] = registeredEvents[event] or {}
		table.insert(registeredEvents[event], {target = target, method = method})
	end,
	UnregisterEvent = function() end,
}

local tekCheckbox = {}
LibStub = setmetatable({
	GetLibrary = function(_, name)
		if name == "LibDataBroker-1.1" then return ldb end
		error("unexpected library lookup: "..tostring(name))
	end,
}, {
	__call = function(_, name)
		if name == "AceEvent-3.0" then return ace end
		if name == "tekKonfig-Checkbox" then return tekCheckbox end
		error("unexpected library lookup: "..tostring(name))
	end,
})

local openedCategoryIDs = {}
Settings = {
	RegisterCanvasLayoutCategory = function(frame)
		return {ID = 42, frame = frame}
	end,
	RegisterAddOnCategory = function() end,
	OpenToCategory = function(categoryID)
		assert(type(categoryID) == "number", "OpenToCategory requires a numeric category ID")
		table.insert(openedCategoryIDs, categoryID)
	end,
}

local function loadAddonFile(path)
	local chunk, err = loadfile(path)
	assert(chunk, err)
	chunk("Cork", Cork)
end

loadAddonFile("ForeverAPI.lua")
loadAddonFile("Locale.lua")
loadAddonFile("KeyBlacklist.lua")
loadAddonFile("Cork.lua")
loadAddonFile("Config.lua")
loadAddonFile("modules/BattleStandard.lua")
loadAddonFile("externals/tooltip_scanner.lua")
loadAddonFile("modules/OpenableItems.lua")
assert(Cork.scantip.SetBagItem == nil,
	"tooltip scanner must not create wrappers for removed tooltip methods")

local function fire(event, ...)
	for _, registration in ipairs(registeredEvents[event] or {}) do
		local target, method = registration.target, registration.method
		if type(method) == "function" then
			method(event, ...)
		elseif type(target) == "table" and type(method) == "string" then
			target[method](target, event, ...)
		elseif type(target) == "table" and type(target[event]) == "function" then
			target[event](target, event, ...)
		end
	end
end

assert(Cork.IS_FOREVER, "adapter did not detect the simulated Forever client")
assert(Cork.settingsCategory and Cork.settingsCategory.ID == 42,
	"Settings category numeric ID must be preserved")
objects.CorkLauncher.OnClick()
Cork.anchor.scripts.OnClick(Cork.anchor)
assert(#openedCategoryIDs == 2 and openedCategoryIDs[1] == 42 and openedCategoryIDs[2] == 42,
	"anchor and launcher should both open the registered category ID")
fire("ADDON_LOADED", "Cork")
fire("PLAYER_LOGIN")
assert(Cork.db and Cork.dbpc, "saved settings were not initialized at startup")
assert(Cork.dbpc == CorkDBPC[1], "Forever should use one class-level settings table")
Cork.Update("test", "Cork test", "player", false, {name = "test"})
local openable = objects["Cork Openable items"]
Cork.dbpc["Openable items-enabled"] = true
openable:Scan()
assert(openable.player and openable.player:find("Test container", 1, true),
	"openable bag items should be discovered through modern tooltip data")

print("Forever startup smoke test passed")
