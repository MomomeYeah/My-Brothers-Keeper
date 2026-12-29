extends RefCounted
func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	if b.part == "1":
		_search(b, s)
		return
	if b.part == "3":                            # no bridge, no crossing: walk at an empty mould
		await b.go(0, -9); s.player.bot_dir = Vector3(0, 0, -1)
		await b.until(func(): return s.player.global_position.y < -3, 6, "an empty mould does not hold you")
		s.player.bot_dir = Vector3.ZERO
		await b.until(func(): return s.player.global_position.y > -0.5, 6, "and you are put back")
		return
	if b.part == "4":                            # the second half, set up as the first half leaves it
		for k in [0, 2]: await s._fill(k)
		s.wheel = 1; s.wheel_n.hide(); s.player.global_position = Vector3(0, 0.1, -28)
		await _end(b, s)
		return
	await b.go(0, -2); b.face(Vector3(0, 0, -30)); await b.shot("01_start")
	await _work(b, s, 0, 0); await b.go(0, -9); b.face(Vector3(0, -0.6, -22)); await b.wait(0.3); await b.shot("02_set")
	await b.go(0, -28); await _work(b, s, 1, 1)
	await b.go(2, -28); await b.go(18.6, -28); await b.use(Vector3(20, 1.0, -28), "wheel"); b.check(s.wheel == 1, "wheel carried")
	await b.go(0, -28)
	var other: int = s.STANDS.size()
	await b.go(-0.9, -28); await b.use(_lever(s, 1, 2), "no metal"); b.check(s.state[2] == 0, "refused: no metal left")
	await _work(b, s, 1, 1); await _work(b, s, 1, 2)
	b.check(s.state == [2, 0, 2, 0], "two bridges, never three")
	b.face(Vector3(0, 10, -200)); await b.wait(3.0); await b.shot("03_brighter")
	if b.part == "2": return
	await _end(b, s)

func _end(b, s) -> void:
	await b.go(0, -30); await b.go(0, -50); await _work(b, s, 2, 0); await _work(b, s, 2, 3)
	await b.go(0, -53); await b.go(0, -77)
	await b.use(Vector3(0, 1.4, -78.7), "fit wheel"); await b.shot("04_gate")
	await b.use(Vector3(0, 1.4, -78.7), "turn wheel"); b.check(s.solved, "gate opened")
	await b.go(2.6, -75); b.face(Vector3(0, 4, -40)); await b.wait(1.5); await b.shot("05_behind")
	b.face(Vector3(0, 24, -260)); await b.wait(12.0); await b.shot("06_lit")
	await b.until(func(): return HUD._end.visible, 25, "end card")

func _lever(s, stand: int, k: int) -> Vector3: return s.handles[[stand, k]].global_position + Vector3(0, 0.18, 0)

func _work(b, s, stand: int, k: int) -> void:
	await b.go(-0.9, s.STANDS[stand].z)
	var was: int = s.state[k]
	await b.use(_lever(s, stand, k), s.SPANS[k][0])
	if was == 0: await b.wait(1.0); await b.shot("pouring_%d" % k)
	await b.until(func(): return not s.busy, 15, "%s %s" % [s.SPANS[k][0], "melts" if was == 2 else "sets"])

## Every position that can be reached, and whether the end can still be reached from each one.
func _search(b, s) -> void:
	var link := [[0, 1], [1, 4], [1, 2], [2, 3]]
	var seen := {}; var back := {}; var todo := [[0, 0, false]]; var depth := {[0, 0, false]: 0}
	var ends := []
	while not todo.is_empty():
		var q: Array = todo.pop_front()
		if seen.has(q): continue
		seen[q] = true
		if q[0] == 3 and q[2]: ends.append(q)
		var next := []
		for k in 4:
			var on: bool = q[1] & (1 << k)
			if q[0] < 4 and q[0] in s.SPANS[k][4]:
				var n := 0
				for j in 4: n += 1 if q[1] & (1 << j) else 0
				if on or n < s.UNITS: next.append([[q[0], q[1] ^ (1 << k), q[2]], 1])
			if on and q[0] in link[k]:
				var to: int = link[k][1] if q[0] == link[k][0] else link[k][0]
				next.append([[to, q[1], q[2] or to == 4], 0])
		for e in next:
			if not back.has(e[0]): back[e[0]] = []
			back[e[0]].append(q)
			var d: int = depth[q] + e[1]
			if not depth.has(e[0]) or d < depth[e[0]]:
				depth[e[0]] = d; seen.erase(e[0]); todo.append(e[0])
	var ok := {}; var stack := ends.duplicate()
	while not stack.is_empty():
		var q = stack.pop_back()
		if ok.has(q): continue
		ok[q] = true
		stack += back.get(q, [])
	var least := 99
	for e in ends: least = mini(least, depth[e])
	print("  positions %d, solvable from %d, fewest moves %d" % [seen.size(), ok.size(), least])
	b.check(ok.size() == seen.size(), "you can never get stuck")
	b.check(least == 6, "the end card has the fewest moves right")
