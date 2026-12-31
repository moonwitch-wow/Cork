
local _, Cork = ...
if Cork.MYCLASS ~= "PALADIN" then return end

-- Righteous Fury is still a relevant self-buff. The old Greater Blessings
-- and Beacon of Light reminders were added for later expansion spellbooks.
local spellname, _, icon = Cork.API.GetSpellInfo(25780)
if spellname then
	Cork:GenerateSelfBuffer(spellname, icon)
end
