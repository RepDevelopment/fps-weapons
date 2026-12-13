local SLACK_MAX = 0.08
local EARLY_MAX = 0.25
local CREDIT_MAX = 0.05

function FireRate.trigger(nextAt: number, now: number, every: number): number?
	local late = now - nextAt
	if late < 0 then
		return nil
	end
	return (if late > math.min(every, CREDIT_MAX) then now else nextAt) + every
end

function FireRate.accept(nextAt: number, now: number, every: number): (number?, number)
	local slack = math.min(every * 0.5, SLACK_MAX)
	local wait = math.max(nextAt - slack - now, 0)
	if wait > EARLY_MAX then
		return nil, nextAt
	end
	return wait, math.max(nextAt, now - slack) + every
end
