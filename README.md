# elevator

<img src="media/clip.webp" width="100%">

3 floor elevator with call buttons, a panel inside and doors that dont close on u. it moves for real, no teleport, and u can walk and jump inside while it goes.

[full video](https://youtu.be/2Xc6YmbehOM)

### no shaking with other players

everyone sends where they are inside the cabin, not in the world, so the others get placed on top of the cabin u see and they dont lag behind.

```lua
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
```

### server check

the server doesnt trust that position. if its outside the cabin, comes too fast or is far from where the character really is, its ignored.

```lua
RedElevator.packets.ReportPose.listen(function(pose, player)
	if not player or not inside(pose.x, pose.y, pose.z) then
		return
	end
	local now = os.clock()
	local previous = poses[player]
	if previous and now - previous.time < STEP / 2 then
		return
	end
	local character = player.Character
	local root = character and character.PrimaryPart
	if not root then
		return
	end
	local real = ElevatorService.Cabin():PointToObjectSpace(root.Position)
	local reported = Vector3.new(pose.x, pose.y, pose.z) / Config.Scale
	if (reported - real).Magnitude > TOLERANCE then
		return
	end
	poses[player] = {
		pose = { user = player.UserId, x = pose.x, y = pose.y, z = pose.z, turn = pose.turn },
		time = now,
	}
end)
```

the full source is private, here are only some parts so u can see how i write it. all rights reserved.
