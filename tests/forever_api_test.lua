-- Run from the repository root with: lua tests/forever_api_test.lua
local Cork = {}
local auraFilter

assert(GetSpellInfo == nil and GetItemInfo == nil and UnitAura == nil,
	"test must simulate Forever's removed legacy globals")

GetBuildInfo = function() return "1.60.1", "71619", "", 16001 end
WOW_PROJECT_ID = 18
WOW_PROJECT_CAMELOT = 18
issecretvalue = function(value) return value == "secret" end

C_Spell = {
	GetSpellInfo = function(spell)
		return {
			name = "Known spell " .. spell,
			iconID = 1234,
			castTime = 1500,
			minRange = 0,
			maxRange = 40,
			spellID = spell,
			originalIconID = 5678,
		}
	end,
	GetSpellLink = function(spell) return "|Hspell:"..spell.."|h[Spell]|h" end,
	GetSpellCooldown = function()
		return {startTime = 12, duration = 3, isEnabled = true, modRate = 1}
	end,
	IsSpellInRange = function() return true end,
}
C_Item = {
	GetItemInfo = function()
		return "Known item", "item:42", 2, 10, 1, "Miscellaneous", "Other", 1,
			"", 4321
	end,
	GetItemIcon = function(itemLocation)
		assert(type(itemLocation) == "table", "GetItemIcon requires an ItemLocation")
		return 4321
	end,
	GetItemIconByID = function(itemID)
		assert(type(itemID) == "number", "GetItemIconByID requires an item ID")
		return 4321
	end,
	GetItemCount = function(_, includeBank) return includeBank and 7 or 3 end,
	GetItemCooldown = function() return 5, 10, true end,
	IsItemInRange = function() return true end,
	IsEquippedItemType = function(itemType) return itemType == "Fishing Pole" end,
	IsEquippedItem = function(item) return item == 42 end,
	GetWeaponEnchantInfo = function(slot)
		return slot == 0 and {{hasEnchant = true}} or {}
	end,
}
Enum = {WeaponSlot = {MainHand = 0, OffHand = 1}}
C_Container = {
	GetContainerNumSlots = function() return 16 end,
	GetContainerItemID = function() return 42 end,
	GetContainerItemQuestInfo = function()
		return {isQuestItem = true, questID = 99, isActive = false}
	end,
}
C_TooltipInfo = {
	GetBagItem = function(bag, slot)
		return {bag = bag, slot = slot, lines = {{leftText = "Open"}}}
	end,
}
C_UnitAuras = {
	GetAuraDataBySpellName = function(_, spellName, filter)
		auraFilter = filter
		return {
			name = spellName,
			icon = 987,
			applications = 2,
			dispelName = "Magic",
			duration = 30,
			expirationTime = 40,
			sourceUnit = "player",
			isStealable = false,
			nameplateShowPersonal = true,
			spellId = 99,
			canApplyAura = true,
			isBossAura = false,
			isFromPlayerOrPlayerPet = true,
			nameplateShowAll = false,
			timeMod = 1,
		}
	end,
}
C_AuctionHouse = {
	GetAuctionItemSubClasses = function() return "One", "Two" end,
}
C_QuestLog = {IsQuestFlaggedCompleted = function(questID) return questID == 99 end}
C_PvP = {GetZonePVPInfo = function() return "combat", false, nil end}

assert(loadfile("ForeverAPI.lua"))("Cork", Cork)

assert(Cork.IS_FOREVER, "interface 16001 should be detected as Forever")

local name, rank, icon, castTime, minRange, maxRange, spellID, originalIcon = Cork.API.GetSpellInfo(123)
assert(name == "Known spell 123" and rank == nil and icon == 1234)
assert(castTime == 1500 and minRange == 0 and maxRange == 40)
assert(spellID == 123 and originalIcon == 5678)
assert(Cork.API.GetSpellLink(123) == "|Hspell:123|h[Spell]|h")

local start, duration, enabled, modRate = Cork.API.GetSpellCooldown(123)
assert(start == 12 and duration == 3 and enabled and modRate == 1)
assert(Cork.API.IsSpellInRange(123, "target") == 1)

local itemName, itemLink, quality, itemLevel = Cork.API.GetItemInfo(42)
assert(itemName == "Known item" and itemLink == "item:42" and quality == 2 and itemLevel == 10)
assert(Cork.API.GetItemIcon(42) == 4321)
C_Item.GetItemIconByID = nil
assert(Cork.API.GetItemIcon(42) == 4321, "item info should provide an icon fallback")
C_Item.GetItemIconByID = function() return 4321 end
assert(Cork.API.GetItemCount(42) == 3 and Cork.API.GetItemCount(42, true) == 7)
local itemStart, itemDuration, itemEnabled = Cork.API.GetItemCooldown(42)
assert(itemStart == 5 and itemDuration == 10 and itemEnabled)
assert(Cork.API.GetZonePVPInfo() == "combat")
assert(Cork.API.IsItemInRange(42, "target") == 1)
C_Item.IsItemInRange = function() return "secret" end
assert(Cork.API.IsItemInRange(42, "target") == nil, "restricted range values should fail closed")
C_Item.IsItemInRange = function() return true end
assert(Cork.API.IsEquippedItemType("Fishing Pole"))
assert(Cork.API.IsEquippedItem(42) and not Cork.API.IsEquippedItem(43))
assert(Cork.API.HasWeaponEnchant(1) and not Cork.API.HasWeaponEnchant(2))
assert(Cork.API.IsQuestFlaggedCompleted(99))
assert(Cork.API.GetContainerNumSlots(0) == 16)
assert(Cork.API.GetContainerItemID(0, 1) == 42)
local isQuestItem, questID, isActive = Cork.API.GetContainerItemQuestInfo(0, 1)
assert(isQuestItem and questID == 99 and not isActive)
local tooltip = Cork.API.GetContainerItemTooltipInfo(0, 1)
assert(tooltip and tooltip.bag == 0 and tooltip.slot == 1)

local auraName, _, auraIcon, stacks, dispelType, auraDuration, expires, source = Cork.API.UnitAura("player", "Buff")
assert(auraName == "Buff" and auraIcon == 987 and stacks == 2)
assert(dispelType == "Magic" and auraDuration == 30 and expires == 40 and source == "player")
assert(auraFilter == "HELPFUL")
Cork.API.UnitAura("player", "Buff", nil, "PLAYER")
assert(auraFilter == "HELPFUL|PLAYER")

C_UnitAuras.GetAuraDataBySpellName = function() error("restricted aura access") end
assert(Cork.API.UnitAura("player", "Restricted") == nil, "restricted aura reads should fail closed")

C_Item = nil
assert(Cork.API.GetItemCount(42) == 0, "missing item APIs should degrade safely")

print("Forever API adapter checks passed")
