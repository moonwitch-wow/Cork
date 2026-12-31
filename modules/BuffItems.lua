
local myname, Cork = ...
local level = UnitLevel("player")
local ae = LibStub("AceEvent-3.0")


-- Items only available at 80
if level < 80 then return end


-- Only available to alchys
local itemname = Cork.API.GetItemInfo(75525) or "Alchemist's Flask"
local dataobj = Cork:GenerateSelfBuffer(itemname, Cork.API.GetItemIcon(75525),
	Cork.API.GetSpellInfo(79469),  -- Flask of Steelskin
	Cork.API.GetSpellInfo(79470),  -- Flask of the Draconic Mind
	Cork.API.GetSpellInfo(79471),  -- Flask of the Winds
	Cork.API.GetSpellInfo(79472),  -- Flask of Titanic Strength
	Cork.API.GetSpellInfo(94160),  -- Flask of Flowing Water
	Cork.API.GetSpellInfo(92679),  -- Flask of Battle (Guild Flask)
	Cork.API.GetSpellInfo(79638),  -- Flask of Enhancement - Strength
	Cork.API.GetSpellInfo(79639),  -- Flask of Enhancement - Agilty
	Cork.API.GetSpellInfo(79640), -- Flask of Enhancement - Intellect
	Cork.API.GetSpellInfo(105689), -- Flask of Spring Blossoms
	Cork.API.GetSpellInfo(105691), -- Flask of the Warm Sun
	Cork.API.GetSpellInfo(105693), -- Flask of Falling Leaves
	Cork.API.GetSpellInfo(105694), -- Flask of the Earth
	(Cork.API.GetSpellInfo(105696)) -- Flask of Winter's Bite
)
dataobj.tiplink = "item:75525"

function dataobj:Init() Cork.defaultspc[itemname.."-enabled"] = Cork.API.GetItemCount(75525) > 0 end

function dataobj:CorkIt(frame)
	if self.player then return frame:SetManyAttributes("type1", "item", "item1", "item:75525") end
end


if level < 91 then return end

-- Excess Potion of Accelerated Learning
local dataobj = Cork:GenerateItemSelfBuffer(120182, 178119)
function dataobj:Init()
	Cork.defaultspc[self.name.."-enabled"] = level < 100 and Cork.API.GetItemCount(120182) > 0
end
