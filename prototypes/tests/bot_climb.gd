extends RefCounted
const NEAR0 := Vector3(-5.8, 1.25, -5); const NEAR1 := Vector3(-5.8, 1.25, -18.8)
const HIGH := Vector3(12.4, 9.25, 3.4)

func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	match b.part:
		"1": _search(b, s)
		"2": await _opening(b, s)
		"3": await _loop(b, s)
		"4": await _home(b, s)
		"5": await _falls(b, s)
		"8": await _falls_up(b, s)
		"6": await _finale(b, s)
		"7": await _sizes(b, s)
		"bench": await _bench(b, s)

func _opening(b, s) -> void:
	await b.until(func(): return s.pump > 0.5, 9, "it beats in the dark"); await b.shot("01_dark")
	await b.go(-1.4, 4.2); await b.use(Vector3(-1.4, 1.3, 5.6), "lever")
	await b.go(0, -5.5); b.face(s.SIZES[s.size].heart * 0.75); await b.wait(1.2); await b.shot("02_riser")
	await b.wait(5.0); await b.shot("03_filling")
	await b.until(func(): return not s.busy, 16, "the heart is going"); await b.shot("04_going")
	await b.wait(3.5); await b.shot("05_heart")
	b.face(Vector3(0, 0, -40)); await b.wait(0.3); await b.shot("06_front")
	b.face(Vector3(60, 6, 0)); await b.wait(0.3); await b.shot("07_right")
	await b.go(0.6, -0.6); b.face(s.MODEL + Vector3(0, 1.2, 0)); await b.wait(0.4); await b.shot("08_model")
	await b.go(-4.4, -3.6); b.face(Vector3(-8.6, 0.2, -8)); await b.wait(0.3); await b.shot("09_full")
	await b.go(-4.4, -5); await b.use(NEAR0, "near"); await b.wait(0.2); b.face(Vector3(-5, 0.2, -9.6)); await b.wait(0.5); await b.shot("10_siphon")
	await b.until(func(): return not s.busy, 15, "bridge set"); b.check(s.s.near, "poured"); b.face(Vector3(-8.6, 0.2, -8)); await b.wait(0.2); await b.shot("11_half")
	await b.go(0, -6); await b.go(0, -20); b.check(s.player.global_position.y > -0.2, "crossed")

## Frame rate with every rib lit. Run it alone.
func _bench(b, s) -> void:
	await _skip(b, s)
	for i in range(2, Chest.HOOPS): s.hall.light(i, 0.5)
	b.get_window().size = Vector2i(3440, 1440)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for v in [["up at the heart", s.SIZES[s.size].heart], ["across the decks", Vector3(6, 2, -40)], ["at the model", s.MODEL + Vector3(0, 1.2, 0)]]:
		b.face(v[1]); await b.wait(1.0)
		var n := Engine.get_frames_drawn(); var t := Time.get_ticks_usec()
		await b.wait(4.0)
		print("  bench %s: %.0f fps at %s" % [v[0], (Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - t), b.get_viewport().get_texture().get_size()])
	b.check(true, "measured")

func _skip(b, s) -> void:
	s.begin()
	await b.until(func(): return not s.busy, 20, "the heart is going")

func _loop(b, s) -> void:
	await _skip(b, s)
	await s.act("near")
	s.player.global_position = Vector3(0, 0.1, -20); await b.wait(0.3)
	await _cast(b, s); b.face(Vector3(-9.2, 0.2, -22)); await b.wait(0.6); await b.shot("12_dry")
	await _up(b)
	await b.go(13.8, 3.4); await b.use(HIGH, "no channel"); b.check(not s.s.high, "refused: no channel up here")
	await b.go(16, 2.7); await _use(b, s, s.CUP + Vector3(0, 0.95, 0), "cup", "cup"); b.check(s.s.high and s.s.wheel == "none", "the wheel became the high bridge")
	await _down(b)
	await b.go(-4.4, -18.8); await b.use(NEAR1, "melt near"); b.face(Vector3(4, -1.5, -11)); await b.wait(1.5); await b.shot("13_return")
	await b.until(func(): return not s.busy, 15, "melted"); b.check(not s.s.near, "first bridge melted behind")
	await _cast(b, s)
	await _up(b)
	await b.go(15, 3); await b.go(15, 17.5); b.face(Vector3(15, 9.5, 27)); await b.wait(0.2); await b.shot("14_gate")
	await b.go(17.4, 21.2); await _use(b, s, s.AXLE, "fit", "axle"); b.check(s.s.gate, "gate open")
	await b.go(15, 21); await b.go(15, 25.2); await b.use(Vector3(15, 9.2, 27), "pipe"); b.check(s.s.pipe == "held", "pipe taken")

func _home(b, s) -> void:
	await _skip(b, s)
	await s._harden("high")
	s.s.merge({"high": true, "gate": true, "axle": true, "pipe": "held"}, true); s.amount = 0.0
	s.fitted.show(); s.pipe.hide(); s.bars.position.y = 4.4; s.player.global_position = Vector3(15, 8.1, 20)
	await b.wait(0.3)
	await b.go(15, 3); await b.go(13.8, 3.4); await _use(b, s, HIGH, "high", "melt the high bridge")
	await _down(b)
	await b.go(-4.4, -18.8); await _use(b, s, NEAR1, "near", "bridge")
	await b.go(0, -19); await b.go(0, -4); await b.go(0.6, 0.6); b.face(s.MODEL + Vector3(0, 1.2, 0)); await b.wait(0.2); await b.shot("15_ghost")
	await b.use(s.MODEL + Vector3(0, 1.2, 0), "model")
	b.face(s.SIZES[s.size].heart); await b.wait(2.4); await b.shot("16_pipe")
	await b.until(func(): return s.player.global_position.y > s.top * 0.5, 25, "you ride up with it"); await b.shot("17_rising")
	await b.until(func(): return not s.busy, 25, "mended"); b.check(absf(s.player.global_position.y - s.top) < 0.2, "standing at the top")
	await b.go(-3.5, 2); b.face(Vector3(-20, s.top, 6)); await b.wait(0.4); await b.shot("18_up_here")

## Already at the top, as the ride leaves you.
func _finale(b, s) -> void:
	await _skip(b, s)
	_at_top(s); await b.wait(0.5)
	await b.go(-4.4, 4.8); await _use(b, s, Vector3(-5.8, s.top + 1.25, 4.8), "far", "far bridge")
	await b.go(-5.5, 0); await b.go(-28, 0); b.check(s.solved, "the end begins")
	b.face(s.SIZES[s.size].heart); await b.wait(3.0); await b.shot("19_beats"); await b.wait(9.0); await b.shot("20_lit")
	b.face(Vector3(200, s.top - 40, 10)); await b.wait(0.5); await b.shot("21_down")
	await b.until(func(): return HUD._end.visible, 25, "end card")

func _at_top(s) -> void:
	s.s.merge({"near": true, "gate": true, "axle": true, "pipe": "fitted"}, true); s.amount = 1.0 / 3.0
	s.lift = s.top; s.hub.position.y = s.top; s._fill(s.high, 1.0); s.pipe_real.show(); s.pipe_model.show(); s.pipe_m.set_shader_parameter("hi", 900.0)
	s.player.global_position = Vector3(0, s.top + 0.1, 0)

## Switching size: from each place, and what each one looks like.
func _sizes(b, s) -> void:
	for i in 3:
		s.set_size(i); await b.wait(1.6)
		await b.until(func(): return s.pump > 0.5, 10, "size %d beats in the dark" % i); await b.shot("size%d_a_dark" % i)
	s.begin(); await b.key(KEY_1); b.check(s.size == 2, "no switching while things are moving")
	await b.until(func(): return not s.busy, 20, "the heart is going")
	for i in 3:
		var at: Vector3 = s.player.global_position
		await b.key(KEY_1 + i); b.check(s.size == i, "key %d switches" % (i + 1))
		await b.wait(2.0)
		b.check(s.player.global_position.distance_to(at) < 0.2, "and leaves you where you were")
		b.face(s.SIZES[i].heart); await b.wait(0.2); await b.shot("size%d_b_below" % i)
		b.face(s.MODEL + Vector3(0, 1.1, 0)); await b.wait(0.2); await b.shot("size%d_c_model" % i)
	await s.act("near"); await b.wait(0.5)
	s.player.global_position = Vector3(0, 0.1, -12); await b.wait(0.2)
	s.set_size(0); await b.wait(0.4); b.check(s.player.global_position.y > -0.2, "a bridge still holds after switching")
	_at_top(s); await b.wait(0.3)
	for i in 5: s.hall.light(i, 0.3)
	for i in [1, 2, 0, 2]:
		s.set_size(i); await b.wait(1.3)
		b.check(absf(s.player.global_position.y - s.top) < 0.2 and s.player.is_on_floor(), "size %d: still standing on the platform, %d m up" % [i, s.top])
		b.face(s.SIZES[i].heart); await b.wait(0.2); await b.shot("size%d_d_top" % i)
	await s.act("far"); await b.wait(1.0)
	b.check((await _push(b, s, Vector3(-4, s.top + 0.1, 0), Vector3(-1, 0, 0), 2.8)).x < -20.0, "and the far bridge can be crossed")

## Walks, runs and jumps at the end of every bridge. With no bridge there you must stay on the deck; with one you must get across.
const ENDS := [["near", Vector3(0, 0.1, -4), Vector3(0, 0, -1)], ["near", Vector3(0, 0.1, -20), Vector3(0, 0, 1)], ["high", Vector3(15, 8.1, 2), Vector3(0, 0, 1)],
	["high", Vector3(15, 8.1, 18), Vector3(0, 0, -1)], ["far", Vector3(-4, 0.1, 0), Vector3(-1, 0, 0)], ["far", Vector3(-24, 18.1, 0), Vector3(1, 0, 0)]]

func _push(b, s, from: Vector3, way: Vector3, time := 1.4) -> Vector3:
	s.player.global_position = from; s.player.velocity = Vector3.ZERO; await b.wait(0.1)
	s.player.bot_dir = way; s.player.bot_fast = true
	await b.wait(time * 0.4); s.player.velocity.y = Player.JUMP
	await b.wait(time * 0.6); s.player.bot_dir = Vector3.ZERO; await b.wait(0.7)
	return s.player.global_position

func _falls(b, s) -> void:
	var back: Vector3 = await _push(b, s, Vector3(0, 0.1, -4.5), Vector3(0, 0, -1))
	b.check(back.y > -0.2 and back.z > -7.0, "walking straight back in the dark, you stay on the deck")
	await _skip(b, s)
	for e in ENDS:
		if e[0] == "far" and e[1].x < -20.0: continue                       # only reached over its own bridge
		for turn in [-0.5, 0.0, 0.5]:
			var at: Vector3 = await _push(b, s, e[1], e[2].rotated(Vector3.UP, turn), 1.0)
			b.check(absf(at.y - e[1].y) < 0.4, "no bridge: held at %s, angle %.1f" % [e[1], turn])
	s.player.global_position = Vector3(-3, 0.1, -3); await b.wait(0.2)
	await s.act("near"); await b.wait(0.9)
	b.face(Vector3(0, 0.5, -12)); await b.shot("22_gate_open")
	b.check((await _push(b, s, ENDS[0][1], ENDS[0][2], 2.6)).z < -17.0, "with a bridge, you get across")
	b.check((await _push(b, s, ENDS[1][1], ENDS[1][2], 2.6)).z > -7.0, "and back")
	s.player.global_position = Vector3(0, 0.1, -5.5); await b.wait(0.2)
	s.act("near"); await b.wait(0.1)                                     # run at it the moment it starts to melt
	b.check((await _push(b, s, Vector3(0, 0.1, -5.5), Vector3(0, 0, -1), 1.0)).y > -0.2, "shut again as it melts")
	b.face(Vector3(0, 0.5, -12)); await b.shot("23_gate_shut")
	await b.until(func(): return not s.busy, 12, "melted")
	s.player.global_position = Vector3(15, 8.1, 2); await b.wait(0.3)
	s.player.global_position = Vector3(15, 6, 10)                        # if you ever do fall
	await b.until(func(): return s.player.global_position.y > 7.5 and s.player.global_position.z < 5.0, 9, "a fall puts you back where you were")

## The same, after the ride. On its own, because the ride is long.
func _falls_up(b, s) -> void:
	await _skip(b, s)
	await s.act("near")
	s.s.merge({"pipe": "held"}, true); s.player.global_position = Vector3(0, 0.1, 0); await b.wait(0.2)
	await s.act("mend"); await b.wait(0.5)
	for e in [[Vector3(0, s.top + 0.1, -4), Vector3(0, 0, -1)], [Vector3(-4, s.top + 0.1, 0), Vector3(-1, 0, 0)]]:
		b.check((await _push(b, s, e[0], e[1], 1.0)).y > s.top - 0.3, "held on the raised platform at %s" % e[0])
	await s.act("far"); await b.wait(0.9)
	var over: Vector3 = await _push(b, s, Vector3(-4, s.top + 0.1, 0), Vector3(-1, 0, 0), 2.8)
	b.check(over.x < -20.0, "over the far bridge: %s, bridge %s, metal left %.2f, busy %s" % [over, s.s.far, s.amount, s.busy])

func _use(b, s, at: Vector3, what: String, name: String) -> void:
	var was: Dictionary = s.s
	await b.use(at, name)
	await b.until(func(): return not s.busy, 15, what + " done")
	b.check(s.s != was, what + " changed something")

func _cast(b, s) -> void:
	await b.go(-3.9, -25)
	await _use(b, s, s.MOULD + Vector3(0, 0.3, 0), "cast", "mould")
	await _use(b, s, s.MOULD + Vector3(0, 0.3, 0), "take", "mould")

func _up(b) -> void:
	for q in [[8.5, -30.0], [11.5, -30.0], [11.5, -7], [14, -2]]: await b.go(q[0], q[1])
	b.check(b.p().global_position.y > 7.8, "up the ramp")
func _down(b) -> void:
	for q in [[14, -2], [11.5, -7], [11.5, -30.0], [8.5, -30.0]]: await b.go(q[0], q[1])

func _search(b, s) -> void:
	var at := {"hub": ["near", "far", "mend"], "mid": ["near", "cast", "take", "return"], "up": ["high", "cup"], "side": ["fit", "unfit", "pipe"]}
	var ways := [["hub", "mid", "near"], ["mid", "up", ""], ["up", "side", "high"], ["hub", "end", "far"]]
	var first := ["hub", s.start()]
	var depth := {first: 0}; var path := {first: ""}; var back := {}; var todo := [first]
	while not todo.is_empty():
		var q: Array = todo.pop_front()
		var next := []
		for a in at.get(q[0], []):
			if s.can(a, q[1]): next.append([[q[0], s.after(a, q[1])], 0 if a in ["take", "pipe", "unfit"] else 1, a])
		for w in ways:
			if w[2] == "near" and q[1].pipe == "fitted": continue            # the hub has gone up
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
