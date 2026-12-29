extends RefCounted
## Two hunts: places a player can squeeze out of, and surfaces that flicker.

## Walks a player-sized capsule through every reachable step from `from`, inside `area`, and returns the places with no floor.
static func holes(b, from: Vector3, area: AABB, drop := 3.0) -> Dictionary:
	var p: Player = b.p()
	var space := p.get_world_3d().direct_space_state
	const S := 0.4
	var seen := {}
	var todo := [Vector2i.ZERO]
	seen[Vector2i.ZERO] = from.y
	var out := []
	var n := 0
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		var y: float = seen[c]
		var at := Vector3(from.x + c.x * S, y, from.z + c.y * S)
		n += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = c + d
			if seen.has(k): continue
			var to := Vector3(from.x + k.x * S, y, from.z + k.y * S)
			if not area.has_point(to): continue
			# on the level, or with a hop of the height a jump allows
			if p.test_move(Transform3D(Basis(), at + Vector3(0, 0.12, 0)), to - at) and p.test_move(Transform3D(Basis(), at + Vector3(0, 0.75, 0)), to - at): continue
			var q := PhysicsRayQueryParameters3D.create(to + Vector3(0, 0.9, 0), to - Vector3(0, drop, 0), 1)
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				seen[k] = y
				out.append(to)
				continue
			seen[k] = hit.position.y + 0.02
			todo.append(k)
	return {"steps": n, "holes": out, "seen": seen}

## Moves the camera by a hair and counts pixels that change far more than that could explain.
static func flicker(b, s, spots: Array, tag: String) -> int:
	var total := 0
	for n in Valley.swards: if is_instance_valid(n): n.visible = false
	b.p().set_physics_process(false); b.p().frozen = true
	for k in spots.size():
		b.p().global_position = spots[k][0] - Vector3(0, 1.65, 0); b.face(spots[k][1])
		await b.wait(1.2)
		b.get_tree().paused = true
		var ims := []
		for j in 5:
			b.p().global_position = spots[k][0] - Vector3(0, 1.65, 0) + Vector3(0.0007, 0.0004, 0.0005) * j
			for w in 2: await b.get_tree().process_frame
			await RenderingServer.frame_post_draw
			ims.append(b.get_viewport().get_texture().get_image())
		b.get_tree().paused = false
		var bad := 0
		var w: int = ims[0].get_width()
		var h: int = ims[0].get_height()
		var mark: Image = ims[0].duplicate()
		for y in range(0, h, 2):
			for x in range(0, w, 2):
				var lo := 9.0
				var hi := -9.0
				for im in ims:
					var l: float = im.get_pixel(x, y).get_luminance()
					lo = minf(lo, l); hi = maxf(hi, l)
				if hi - lo > 0.07:
					bad += 1
					mark.fill_rect(Rect2i(x - 1, y - 1, 3, 3), Color(1, 0, 1))
		total += bad
		mark.save_png("%s/act_one_%s%d.png" % [b.shots, tag, k])
		print("  flicker %s%d  %d of %d points" % [tag, k, bad, w * h / 4])
	return total
