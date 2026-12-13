# fps-weapons

<img src="media/clip.webp" width="100%">

the guns are hitscan, the server does the raycast and decides the damage. the client shows the shot right away so it feels instant, but it dont decide nothing.

the hard part was the fire rate. if the server checks the time between shots too strict, with lag the packets arrive together and real shots get rejected. so client and server use the same module, the client fires with trigger and the server accepts with a small slack. if a shot comes a bit early the server waits it, if it comes way too early its dropped. nobody can shoot faster than the gun but players with lag dont lose bullets.

### fire rate, shared by client and server

```lua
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
```

the full source is private, here are only some parts so u can see how i write it. all rights reserved.
