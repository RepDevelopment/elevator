local function place(delta: number)
	local frame = CabinController.Frame()
	if not frame then
		return
	end
	local now = os.clock()
	local blend = 1 - math.exp(-STIFFNESS * delta)
	for userId, rider in riders do
		local player = Players:GetPlayerByUserId(userId)
		local character = player and player.Character
		local root = character and character.PrimaryPart
		if not root or now - rider.time > EXPIRES then
			riders[userId] = nil
			continue
		end
		rider.current = rider.current:Lerp(rider.goal, blend)
		local difference = (rider.turn - rider.angle + math.pi) % (math.pi * 2) - math.pi
		rider.angle += difference * blend
		root.CFrame = CFrame.new(frame:PointToWorldSpace(rider.current)) * CFrame.Angles(0, rider.angle, 0)
	end
end
