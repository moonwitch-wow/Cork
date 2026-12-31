
local myname, ns = ...


function ns.IsHolidayActive(name)
	local d = C_DateAndTime.GetCurrentCalendarTime()
	local i = 1
	repeat
		local event = C_Calendar.GetDayEvent(0, d.monthDay, i)
		if event and event.title == name then
			local sequenceType = event.sequenceType
			local hour = event.startTime and event.startTime.hour
			if sequenceType == "START" and hour then
				return GetGameTime() >= hour
			elseif sequenceType == "END" and hour then
				return GetGameTime() < hour
			else
				return true
			end
		end
		i = i + 1
	until not event
end
