-- WoW Forever uses the modern Mainline API surface. Keep old Cork modules
-- isolated from those API shape changes behind this namespaced adapter.
local _, Cork = ...

Cork.API = Cork.API or {}
local API = Cork.API

local function issecret(value)
	return issecretvalue and issecretvalue(value)
end

function API.GetSpellInfo(spell)
	if spell == nil or not C_Spell or not C_Spell.GetSpellInfo then return end
	local info = C_Spell.GetSpellInfo(spell)
	if not info or issecret(info) then return end
	return info.name, nil, info.iconID, info.castTime, info.minRange, info.maxRange, info.spellID, info.originalIconID
end

function API.GetSpellLink(spell)
	if spell == nil or not C_Spell or not C_Spell.GetSpellLink then return end
	return C_Spell.GetSpellLink(spell)
end

function API.GetSpellCooldown(spell)
	if not C_Spell or not C_Spell.GetSpellCooldown then return end
	local info = C_Spell.GetSpellCooldown(spell)
	if not info or issecret(info) then return end
	if issecret(info.startTime) or issecret(info.duration) or issecret(info.isEnabled) or issecret(info.modRate) then return end
	return info.startTime, info.duration, info.isEnabled, info.modRate
end

function API.IsSpellInRange(spell, unit)
	if not C_Spell or not C_Spell.IsSpellInRange then return end
	local inRange = C_Spell.IsSpellInRange(spell, unit)
	if inRange == nil or issecret(inRange) then return end
	return inRange and 1 or 0
end

function API.GetItemInfo(item)
	if not C_Item or not C_Item.GetItemInfo then return end
	return C_Item.GetItemInfo(item)
end

function API.GetItemIcon(item)
	if not C_Item then return end
	if C_Item.GetItemIconByID then
		return C_Item.GetItemIconByID(item)
	end
	if type(item) == "table" and C_Item.GetItemIcon then
		return C_Item.GetItemIcon(item)
	end
	local _, _, _, _, _, _, _, _, _, icon = API.GetItemInfo(item)
	return icon
end

function API.GetItemCount(item, includeBank, includeUses, includeReagentBank)
	if not C_Item or not C_Item.GetItemCount then return 0 end
	return C_Item.GetItemCount(item, includeBank, includeUses, includeReagentBank) or 0
end

function API.GetItemCooldown(item)
	if not C_Item or not C_Item.GetItemCooldown then return end
	return C_Item.GetItemCooldown(item)
end

function API.GetContainerNumSlots(bag)
	if not C_Container or not C_Container.GetContainerNumSlots then return 0 end
	return C_Container.GetContainerNumSlots(bag) or 0
end

function API.GetContainerItemID(bag, slot)
	if not C_Container or not C_Container.GetContainerItemID then return end
	return C_Container.GetContainerItemID(bag, slot)
end

function API.GetContainerItemQuestInfo(bag, slot)
	if not C_Container or not C_Container.GetContainerItemQuestInfo then return end
	local info = C_Container.GetContainerItemQuestInfo(bag, slot)
	if not info or issecret(info) then return end
	return info.isQuestItem, info.questID, info.isActive
end

function API.GetContainerItemTooltipInfo(bag, slot)
	if not C_TooltipInfo or not C_TooltipInfo.GetBagItem then return end
	local ok, info = pcall(C_TooltipInfo.GetBagItem, bag, slot)
	if not ok or not info or issecret(info) then return end
	return info
end

function API.GetAuctionItemSubClasses(classID)
	if not C_AuctionHouse or not C_AuctionHouse.GetAuctionItemSubClasses then return end
	return C_AuctionHouse.GetAuctionItemSubClasses(classID)
end

function API.IsItemInRange(item, unit)
	if not C_Item or not C_Item.IsItemInRange then return end
	local inRange = C_Item.IsItemInRange(item, unit)
	if inRange == nil or issecret(inRange) then return end
	return inRange and 1 or 0
end

function API.IsQuestFlaggedCompleted(questID)
	if not C_QuestLog or not C_QuestLog.IsQuestFlaggedCompleted then return false end
	return C_QuestLog.IsQuestFlaggedCompleted(questID)
end

function API.GetZonePVPInfo()
	if not C_PvP or not C_PvP.GetZonePVPInfo then return end
	return C_PvP.GetZonePVPInfo()
end

function API.IsEquippedItemType(itemType)
	return C_Item and C_Item.IsEquippedItemType and C_Item.IsEquippedItemType(itemType) or false
end

function API.IsEquippedItem(item)
	return C_Item and C_Item.IsEquippedItem and C_Item.IsEquippedItem(item) or false
end

function API.HasWeaponEnchant(weaponIndex)
	if not C_Item or not C_Item.GetWeaponEnchantInfo or not Enum or not Enum.WeaponSlot then return false end
	local weaponSlot = weaponIndex == 1 and Enum.WeaponSlot.MainHand or Enum.WeaponSlot.OffHand
	local enchants = C_Item.GetWeaponEnchantInfo(weaponSlot)
	if not enchants or issecret(enchants) then return false end
	for _, enchant in ipairs(enchants) do
		if not issecret(enchant) and enchant.hasEnchant and not issecret(enchant.hasEnchant) then
			return true
		end
	end
	return false
end

-- Cork's old callers pass a localized aura name and expect UnitAura's tuple.
-- Forever returns AuraData and may deny access to restricted auras; fail closed.
function API.UnitAura(unit, spellName, indexOrFilter, filter)
	if not C_UnitAuras or not C_UnitAuras.GetAuraDataBySpellName then return end
	filter = type(indexOrFilter) == "string" and indexOrFilter or filter
	if filter and not filter:find("HELPFUL", 1, true) and not filter:find("HARMFUL", 1, true) then
		filter = "HELPFUL|"..filter
	end
	local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, spellName, filter or "HELPFUL")
	if not ok or not aura or issecret(aura) then return end

	local name = aura.name
	if issecret(name) or name ~= spellName then return end
	local icon = aura.icon
	local count = aura.applications
	local dispelType = aura.dispelName
	local duration = aura.duration
	local expirationTime = aura.expirationTime
	local sourceUnit = aura.sourceUnit
	local isStealable = aura.isStealable
	local nameplateShowPersonal = aura.nameplateShowPersonal
	local spellID = aura.spellId
	if issecret(icon) or issecret(count) or issecret(dispelType) or issecret(duration)
		or issecret(expirationTime) or issecret(sourceUnit) or issecret(isStealable)
		or issecret(nameplateShowPersonal) or issecret(spellID) then
		return
	end

	-- Preserve the return positions consumed by legacy Cork modules.
	local canApplyAura, isBossAura = aura.canApplyAura, aura.isBossAura
	local isFromPlayerOrPlayerPet, nameplateShowAll, timeMod = aura.isFromPlayerOrPlayerPet, aura.nameplateShowAll, aura.timeMod
	if issecret(canApplyAura) or issecret(isBossAura) or issecret(isFromPlayerOrPlayerPet)
		or issecret(nameplateShowAll) or issecret(timeMod) then
		return
	end
	return name, nil, icon, count, dispelType, duration, expirationTime, sourceUnit,
		isStealable, nameplateShowPersonal, spellID, canApplyAura, isBossAura,
		isFromPlayerOrPlayerPet, nameplateShowAll, timeMod
end

function API.GetSpecialization()
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecialization then
		return C_SpecializationInfo.GetSpecialization()
	end
	return 1
end

function API.GetSpecializationRole(index)
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo then
		local _, _, _, _, role = C_SpecializationInfo.GetSpecializationInfo(index or API.GetSpecialization())
		return role
	end
	return UnitGroupRolesAssigned and UnitGroupRolesAssigned("player") or "DAMAGER"
end

function API.IsForever()
	local _, _, _, interface = GetBuildInfo()
	return interface == 16001 or (WOW_PROJECT_CAMELOT and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT)
end

Cork.IS_FOREVER = API.IsForever()
