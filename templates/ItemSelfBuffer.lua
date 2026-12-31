
local myname, ns = ...
local level = UnitLevel("player")
local ae = LibStub("AceEvent-3.0")


local function Init(self)
	local itemname = ns.API.GetItemInfo(self.itemid)
	if itemname ~= nil then
		self.name = ns.API.GetItemInfo(self.itemid)
		self.spellname = self.name
		self.spells = {self.name}
		self.iconline  = ns.IconLine(ns.API.GetItemIcon(self.itemid), self.name)
	else
		self.name = self.name or ("Unknown item #"..self.itemid)
	end
	local toyID, name
	if C_ToyBox and C_ToyBox.GetToyInfo then
		toyID, name = C_ToyBox.GetToyInfo(self.itemid)
	end
	self.toyname = name
	ns.defaultspc[self.name.."-enabled"] = (toyID ~= nil) or (ns.API.GetItemCount(self.itemid) > 0)
end


local function CorkIt(self, frame)
	if self.player then
		local item = self.toyname or ("item:".. self.itemid)
		return frame:SetManyAttributes("type1", "item", "item1", item)
	end
end


function ns:GenerateItemSelfBuffer(itemid, buffid)
	local itemname = ns.API.GetItemInfo(itemid) or ("Unknown item #".. itemid)
	local icon = ns.API.GetItemIcon(itemid)
	local buff = buffid and ns.API.GetSpellInfo(buffid) or itemname

	local dataobj = ns:GenerateSelfBuffer(itemname, icon, buff)
	dataobj.tiplink = "item:".. itemid
	dataobj.corktype = "item"
	dataobj.itemid = itemid
	dataobj.Init = Init
	dataobj.CorkIt = CorkIt

	return dataobj
end
