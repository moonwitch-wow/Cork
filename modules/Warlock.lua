if select(4, GetBuildInfo()) ~= 16001 and WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE then return end

local myname, Cork = ...
if Cork.MYCLASS ~= "WARLOCK" then return end


-- Grimoire of Sacrifice
if not Cork.IS_FOREVER then
	local spellname, _, icon = Cork.API.GetSpellInfo(108503)
	if spellname then Cork:GenerateSelfBuffer(spellname, icon) end
end


-- Soulstone
local spellname, _, icon = Cork.API.GetSpellInfo(20707)
if not spellname then return end
local dataobj = Cork:GenerateLastBuffedBuffer(spellname, icon)

local wasgrouped
local oldGRU = dataobj.GROUP_ROSTER_UPDATE
function dataobj:GROUP_ROSTER_UPDATE(...)
	local nowgrouped = IsInGroup()
	if wasgrouped and not nowgrouped then
		dataobj.onlyrebuffs = false
		dataobj.lasttarget = nil
	elseif not wasgrouped and nowgrouped then
		dataobj.onlyrebuffs = true
		dataobj.lasttarget = nil
	end

	wasgrouped = nowgrouped

	return oldGRU(self, ...)
end
