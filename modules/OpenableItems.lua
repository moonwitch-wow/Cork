
local myname, ns = ...


local ldb, ae = LibStub:GetLibrary("LibDataBroker-1.1"), LibStub("AceEvent-3.0")


local dataobj    = ns:New("Openable items")
dataobj.tiptext  = "Notify you when there are openable containers in your bags"
dataobj.corktype = "item"
dataobj.priority = 8


function dataobj:Init()
	ns.defaultspc[self.name.."-enabled"] = true
end


local OPEN_CLAM = "Use: Open the clam!"
local openable_ids = {
	[120301] = true, -- Armor Enhancement Token
	[120302] = true, -- Weapon Enhancement Token
}
local function IsOpenable(bag, slot, id)
	if openable_ids[id] ~= nil then return openable_ids[id] end

	local tooltip = ns.API.GetContainerItemTooltipInfo(bag, slot)
	if tooltip and type(tooltip.lines) == "table" then
		for _, line in ipairs(tooltip.lines) do
			local text = line.leftText
			if text == RETRIEVING_ITEM_INFO then return false end
			if text == ITEM_OPENABLE or text == OPEN_CLAM then
				openable_ids[id] = true
				return true
			end
		end
		openable_ids[id] = false
		return false
	end

	if not ns.scantip or type(ns.scantip.SetBagItem) ~= "function" then return false end
	ns.scantip:SetBagItem(bag, slot)
	for i=1,5 do
		if ns.scantip.L[i] == RETRIEVING_ITEM_INFO then return false end
		if ns.scantip.L[i] == ITEM_OPENABLE or ns.scantip.L[i] == OPEN_CLAM then
			openable_ids[id] = true
			return true
		end
	end
	openable_ids[id] = false
	return false
end


local function Test()
	for bag=0,4 do
		for slot=1,ns.API.GetContainerNumSlots(bag) do
			local itemid = ns.API.GetContainerItemID(bag, slot)
			if itemid and IsOpenable(bag, slot, itemid) then return itemid end
		end
	end
end


local lastid
function dataobj:Scan()
	if not ns.dbpc[self.name.."-enabled"] then
		self.player = nil
		return
	end

	lastid = Test()
	if lastid then
		local num = ns.API.GetItemCount(lastid)
		local itemname, _, _, _, _, _, _, _, _, texture = ns.API.GetItemInfo(lastid)
		if itemname ~= nil then
			self.player = ns.IconLine(texture, itemname.. " (".. num.. ")")
		else
			-- we probably haven't seen the item yet so it's not cached
			self.player = nil
		end
	else
		self.player = nil
	end
end

ae.RegisterEvent(dataobj, "BAG_UPDATE_DELAYED", "Scan")


function dataobj:CorkIt(frame)
	if lastid then
		return frame:SetManyAttributes("type1", "item", "item1", "item:"..lastid)
	end
end
