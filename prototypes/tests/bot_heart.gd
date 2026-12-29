extends RefCounted
const V := {"near0": Vector3(-2.4, 1.25, -8.2), "near1": Vector3(-2.4, 1.25, -21.8), "high": Vector3(15.6, 5.25, -25.4), "far": Vector3(10.6, 5.25, -34.4)}

func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	match b.part:
		"1": _search(b, s)
		"2": await _opening(b, s)
		"3": await _loop(b, s)
		"4": await _home(b, s)
		"5": await _falls(b, s)

func _opening(b, s) -> void:
	await b.shot("01_dark")
	await b.until(func(): return s.pump > 0.5, 8, "it beats in the dark"); await b.shot("02_beat")
	await b.go(1.8, 8.2); await b.use(Vector3(1.8, 1.3, 9.6), "lever")
	b.face(s.HEART); await b.wait(3.6); await b.shot("03_stream")
	await b.wait(3.4); await b.shot("04_filling")
	await b.until(func(): return not s.busy, 12, "the heart is going"); await b.wait(0.1); await b.shot("05_first_beat")
	await b.go(0, -5); b.face(s.HEART); await b.wait(4.0); await b.shot("06_heart")
	b.face(Vector3(8, 2, -40)); await b.wait(0.4); await b.shot("07_ahead")
	await b.go(-3.0, 0.4); b.face(s.TABLE); await b.wait(0.4); await b.shot("08_model")
	await b.go(-1, -8.2); await _use(b, s, V.near0, "near", "bridge"); b.check(s.s.near, "poured")
	await b.go(0, -8.2); await b.go(0, -22)
	b.check(s.player.global_position.y > -0.2, "crossed")

func _skip_opening(b, s) -> void:
	s.begin()
	await b.until(func(): return not s.busy, 14, "the heart is going")

func _loop(b, s) -> void:
	await _skip_opening(b, s)
	await s.act("near")
	s.player.global_position = Vector3(0, 0.1, -23)
	await b.wait(0.3)
	await _cast(b, s)
	await _up(b)
	await b.use(V.high, "too high"); b.check(not s.s.high, "refused: too high"); await b.shot("09_upper")
	await b.go(14.2, -30.6); b.face(s.CUP + Vector3(0, 1, 0)); await b.wait(0.2); await b.shot("cup"); await _use(b, s, s.CUP + Vector3(0, 0.95, 0), "cup", "cup")
	b.check(s.s.high and s.s.wheel == "none", "the wheel became the high bridge"); await b.shot("10_high_set")
	await _down(b)
	await b.go(-0.9, -21.8); await _use(b, s, V.near1, "near", "bridge"); b.check(not s.s.near, "first bridge melted behind")
	await _cast(b, s)
	await _up(b)
	await b.go(15, -28); await b.go(30, -28); b.face(Vector3(39, 5.5, -28)); await b.wait(0.2); await b.shot("11_gate"); await b.go(33, -30.4)
	await _use(b, s, s.AXLE, "fit", "axle"); b.check(s.s.gate, "gate open")
	await b.go(33, -28); await b.go(37.4, -28); await b.use(Vector3(39, 5.2, -28), "pipe"); b.check(s.s.pipe == "held", "pipe taken")

func _home(b, s) -> void:
	await _skip_opening(b, s)
	await s._harden("high")
	s.s.merge({"high": true, "gate": true, "axle": true, "pipe": "held"}, true)
	s.fitted.show(); s.pipe.hide(); s.bars.position.y = 8.4; s.player.global_position = Vector3(37, 4.1, -28)
	await b.wait(0.3)
	await b.go(33, -28); await b.go(33, -30.4); await _use(b, s, s.AXLE, "unfit", "axle"); b.check(s.s.wheel == "held", "wheel taken back")
	await b.go(30, -28); await b.go(15, -28); await _down(b)
	await b.go(-4.9, -27); await _use(b, s, s.MOULD + Vector3(0, 1.0, 0), "return", "mould")
	await b.go(-0.9, -21.8); await _use(b, s, V.near1, "near", "bridge")
	await b.go(0, -22); await b.go(0, -6); await b.go(-3.3, 1)
	b.face(s.TABLE + Vector3(0, 0.25, 0)); await b.wait(0.2); await b.shot("12_ghost")
	await b.use(s.TABLE + Vector3(0, 0.25, 0), "model")
	b.face(Vector3(3, 14, 20)); await b.wait(2.0); await b.shot("13_pipe")
	await b.until(func(): return not s.busy, 14, "mended"); await b.shot("14_mended")
	await b.go(0, -6); b.face(Vector3(8, 4, -40)); await b.wait(0.4); await b.shot("15_route")
	await b.go(0, -22); await _up(b)
	await b.go(12, -34.4); await _use(b, s, V.far, "far", "far bridge"); await b.shot("16_far")
	await b.go(13, -34.4); await b.go(13, -58)
	b.check(s.solved, "the end begins")
	b.face(Vector3(0, 30, -260)); await b.wait(5.0); await b.shot("17_beats"); await b.wait(5.5); await b.shot("18_lit")
	b.face(s.HEART); await b.wait(0.5); await b.shot("19_back")
	await b.until(func(): return HUD._end.visible, 25, "end card")

func _falls(b, s) -> void:
	await _skip_opening(b, s)
	await b.go(0, -9); s.player.bot_dir = Vector3(0, 0, -1)
	await b.until(func(): return s.player.global_position.y < -3, 6, "an empty mould does not hold you")
	s.player.bot_dir = Vector3.ZERO
	await b.until(func(): return s.player.global_position.y > -0.5, 6, "and you are put back")
	s.player.global_position = Vector3(13, 4.1, -33); await b.wait(0.4)
	s.player.bot_dir = Vector3(0, 0, -1)
	await b.until(func(): return s.player.global_position.y < 0, 6, "falls from the upper deck")
	s.player.bot_dir = Vector3.ZERO
	await b.until(func(): return s.player.global_position.y > 3.5 and s.player.global_position.z > -36.0, 6, "back on the upper deck, not at the start")

func _use(b, s, at: Vector3, what: String, name: String) -> void:
	var was: Dictionary = s.s
	await b.use(at, name)
	await b.until(func(): return not s.busy, 15, what + " done")
	b.check(s.s != was, what + " changed something")

func _cast(b, s) -> void:
	await b.go(-4.9, -27)
	await _use(b, s, s.MOULD + Vector3(0, 1.0, 0), "cast", "mould"); await b.shot("cast")
	await _use(b, s, s.MOULD + Vector3(0, 1.0, 0), "take", "mould")

func _up(b) -> void:
	for q in [[4.5, -20.9], [7.5, -20.9], [7.5, -33], [13, -33], [14.2, -26.6]]: await b.go(q[0], q[1])
	b.check(b.p().global_position.y > 3.8, "up the ramp")
func _down(b) -> void:
	for q in [[13, -33], [7.5, -33], [7.5, -20.9], [4.5, -20.9]]: await b.go(q[0], q[1])

## Every position that can be reached, using the game's own rules, and whether the end can still be reached from each.
func _search(b, s) -> void:
	var at := {"hub": ["near", "mend"], "mid": ["near", "cast", "take", "return"], "up": ["high", "far", "cup"], "side": ["fit", "unfit", "pipe"]}
	var ways := [["hub", "mid", "near"], ["mid", "up", ""], ["up", "side", "high"], ["up", "end", "far"]]
	var first := ["hub", s.start()]
	var depth := {first: 0}; var path := {first: ""}; var back := {}; var todo := [first]
	while not todo.is_empty():
		var q: Array = todo.pop_front()
		var next := []
		for a in at.get(q[0], []):
			if s.can(a, q[1]): next.append([[q[0], s.after(a, q[1])], 0 if a in ["take", "pipe", "unfit"] else 1, a])
		for w in ways:
			if q[0] in [w[0], w[1]] and (w[2] == "" or q[1][w[2]]): next.append([[w[1] if q[0] == w[0] else w[0], q[1]], 0, ""])
		for e in next:
			if not back.has(e[0]): back[e[0]] = []
			back[e[0]].append(q)
			var d: int = depth[q] + e[1]
			if not depth.has(e[0]) or d < depth[e[0]]:
				depth[e[0]] = d; path[e[0]] = path[q] + (" " + e[2] if e[2] != "" else ""); todo.append(e[0])
	var ok := {}; var stack := []; var least := 99; var how := ""
	for q in depth:
		if q[0] == "end":
			stack.append(q)
			if depth[q] < least: least = depth[q]; how = path[q]
	while not stack.is_empty():
		var q = stack.pop_back()
		if ok.has(q): continue
		ok[q] = true
		stack += back.get(q, [])
	print("  positions %d, solvable from %d, fewest moves %d:%s" % [depth.size(), ok.size(), least, how])
	for q in depth: if not ok.has(q): print("  stuck: ", q, path[q])
	b.check(ok.size() == depth.size(), "you can never get stuck")
	b.check(least == s.BEST, "the end card has the fewest moves right")
