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
