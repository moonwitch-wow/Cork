
local myname, ns = ...


ns.classnames = {
	["WARLOCK"] = "Warlock",
	["WARRIOR"] = "Warrior",
	["HUNTER"] = "Hunter",
	["MAGE"] = "Mage",
	["PRIEST"] = "Priest",
	["DRUID"] = "Druid",
	["PALADIN"] = "Paladin",
	["SHAMAN"] = "Shaman",
	["ROGUE"] = "Rogue",
	["DEATHKNIGHT"] = "Death Knight",
	["MONK"] = "Monk",
	["DEMONHUNTER"] = "Demon Hunter",
}

ns.colors = {}
for token in pairs(ns.classnames) do
	local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
	if not c and C_ClassColor and C_ClassColor.GetClassColor then
		c = C_ClassColor.GetClassColor(token)
	end
	local r, g, b = 1, 1, 1
	if c then r, g, b = c.r or r, c.g or g, c.b or b end
	ns.colors[token] = string.format("%02x%02x%02x", r*255, g*255, b*255)
end
