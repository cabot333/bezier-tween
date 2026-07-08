local BezierTween = {}
local RunService = game:GetService("RunService")
BezierTween.BezierEasingDirection = require(script.BezierEasingDirection)

export type BezierInfo = {
	Duration: number,
	EasingDirection: string, 
}

export type BezierTween = {
	Play: (self: BezierTween) -> (),
	Completed: RBXScriptSignal,
}

function BezierTween.CreateInfo(duration: number, easingDirection: string): BezierInfo
	return {
		Duration = duration,
		EasingDirection = easingDirection
	}
end

local function quadratic(p0: Vector3, p1: Vector3, p2: Vector3, t: number): Vector3
	local mt = 1 - t
	return (mt ^ 2) * p0 + 2 * mt * t * p1 + (t ^ 2) * p2
end

local function cubic(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local mt = 1 - t
	return (mt ^ 3) * p0 + 3 * (mt ^ 2) * t * p1 + 3 * mt * (t ^ 2) * p2 + (t ^ 3) * p3
end

function BezierTween.NewQuadratic(instance: BasePart, bezierInfo: BezierInfo, p0: Vector3, p1: Vector3, p2: Vector3)
	local self = {}
	local connection: RBXScriptConnection? = nil
	local elapsed = 0

	function self:Play()
		if connection then connection:Disconnect() end
		local direction = bezierInfo.EasingDirection
		elapsed = 0

		connection = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			local linearProgress = math.clamp(elapsed / bezierInfo.Duration, 0, 1)
			local t = linearProgress

			if direction == BezierTween.BezierEasingDirection.In then
				t = linearProgress ^ 2
			elseif direction == BezierTween.BezierEasingDirection.Out then
				t = linearProgress * (2 - linearProgress)
			elseif direction == BezierTween.BezierEasingDirection.InOut then
				if linearProgress < 0.5 then
					t = 2 * linearProgress * linearProgress
				else
					t = 1 - ((-2 * linearProgress + 2) ^ 2) / 2
				end
			end

			local pos = quadratic(p0, p1, p2, t)
			instance.Position = pos

			if linearProgress >= 1 then
				connection:Disconnect()
				connection = nil
			end
		end)
	end

	return self
end

function BezierTween.NewCubic(instance: BasePart, bezierInfo: BezierInfo, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3)
	local self = {}
	local connection: RBXScriptConnection? = nil
	local elapsed = 0

	function self:Play()
		if connection then connection:Disconnect() end
		local direction = bezierInfo.EasingDirection
		elapsed = 0

		connection = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			local linearProgress = math.clamp(elapsed / bezierInfo.Duration, 0, 1)
			local t = linearProgress

			if direction == BezierTween.BezierEasingDirection.In then
				t = linearProgress ^ 2
			elseif direction == BezierTween.BezierEasingDirection.Out then
				t = linearProgress * (2 - linearProgress)
			elseif direction == BezierTween.BezierEasingDirection.InOut then
				if linearProgress < 0.5 then
					t = 2 * linearProgress * linearProgress
				else
					t = 1 - ((-2 * linearProgress + 2) ^ 2) / 2
				end
			end

			local pos = cubic(p0, p1, p2, p3, t)
			instance.Position = pos

			if linearProgress >= 1 then
				connection:Disconnect()
				connection = nil
			end
		end)
	end

	return self
end

return BezierTween
