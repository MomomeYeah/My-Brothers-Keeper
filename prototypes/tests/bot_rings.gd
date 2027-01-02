extends RefCounted
## 1 no dead ends, 2, 6 and 7, in that order, the whole thing played for real in three parts (four times as fast, in steps of the usual length), 3 the reveal alone, 4 pictures, 5 running about while it turns
var b; var s
func run(bot, scene) -> void:
	b = bot; s = scene
	await b.wait(4.5)
	match b.part:
		"1": search()
		"2": fast(); await play1()
		"6": fast(); s._free(1); s.turned = [3, 1, 2]; set_up(1, 20.0); await play2()
		"7": fast(); s._free(1); s._free(0); s.turned = [3, 0, 1]; set_up(2, 330.0); await play3()
		"3": s.skip(2); await reveal()
		"4": await look()
		"bench": await bench()
		"5": fast(); await roam()

func fast() -> void:
	Engine.time_scale = 4.0; Engine.physics_ticks_per_second = 480; Engine.max_physics_steps_per_frame = 32

## Stand on ring k's path at this angle, as the last part left things.
func set_up(k: int, a: float) -> void:
	for i in 3: s.rings[i].rotation.y = s.turned[i] * PI / 2
	s._flow(false)
	var q: Vector3 = s.rings[k].to_local(Ground.polar(s.PATH[k], deg_to_rad(a)))
	b.p().global_position = Ground.polar(s.PATH[k], deg_to_rad(a), s.land(k, q.x, q.z) + 0.5)

func search() -> void:
	var st := ["rim"] + RingRules.START + [0, 0]
	var seen := {st: 0}; var q := [st]; var back := {}
	while not q.is_empty():
		var x: Array = q.pop_front()
		for n in RingRules.next(x):
			if not back.has(n): back[n] = []
			back[n].append(x)
			if not seen.has(n): seen[n] = 1; q.append(n)
	var end := ["core", 0, 0, 0, 1, 1]
	b.check(seen.has(end), "it can be finished")
	var ok := {end: 1}; q = [end]
	while not q.is_empty():
		for n in back.get(q.pop_front(), []):
			if not ok.has(n): ok[n] = 1; q.append(n)
	b.check(ok.size() == seen.size(), "no dead ends in %d states (%d can finish)" % [seen.size(), ok.size()])

func ang() -> float: return rad_to_deg(atan2(b.p().global_position.x, b.p().global_position.z))
## Round at a distance to an angle in the world, the short way
func along(r: float, to: float) -> void:
	if b.fails > 0: return                     # no use going on
	var a := ang(); var d := wrapf(to - a, -180, 180); var n := int(absf(d) * deg_to_rad(r) / 7.0) + 1
	for i in range(1, n + 1):
		var p := Ground.polar(r, deg_to_rad(a + d * i / n))
		await b.go(p.x, p.z, true, 12.0)
func radial(r: float, a: float) -> void:
	if b.fails > 0: return                     # no use going on
	var p := Ground.polar(r, deg_to_rad(a))
	await b.go(p.x, p.z, true, 20.0)
func world(i: int, k := -1) -> float: return 80.0 + 90.0 * (i + (s.turned[k] if k >= 0 else 0))
func to_table(k: int) -> int:
	var best := -1; var d := 1e9
	for i in s.tables.size():
		if s.tables[i].get_meta("on") != k: continue
		var x: float = s.tables[i].global_position.distance_to(b.p().global_position)
		if x < d: d = x; best = i
	var at: Vector3 = s.tables[best].to_global(Vector3(0, 0, 2.2))
	if k < 3: await along(s.PATH[k], rad_to_deg(atan2(at.x, at.z)))
	await b.go(at.x, at.z, false, 12.0)
	return best
## Look at the near side of ring k on table i's model
func aim(i: int, k: int) -> Vector3:
	var n: Node3D = s.models[i].node
	var to: Vector3 = n.to_local(b.p().global_position); to.y = 0
	return n.to_global(to.normalized() * (s.EDGE[k] + s.EDGE[k + 1]) * 0.5 + Vector3(0, s.BASE[k + 1] + 3.0, 0))
## Stand on `at` and turn ring k
func pull(at: int, k: int, way := "act") -> void:
	if b.fails > 0: return                     # no use going on
	var i: int = await to_table(at)
	var was: int = s.turned[k]; var from: Vector3 = b.p().global_position
	await b.use(aim(i, k), "ring %d" % k, 1, way)
	b.check(s.moving == k, "ring %d turns, as aimed at" % k)
	if b.part == "2": await b.wait(5.0); await b.shot("2_turning_%d" % at)
	await b.until(func(): return s.moving < 0, 14, "ring %d stops" % k)
	b.check(s.turned[k] == posmod(was + (1 if way == "act" else -1), 4), "turned")
	b.check(b.p().global_position.distance_to(s.tables[i].global_position) < 5.0, "still by the table")
	if at != k: b.check(b.p().global_position.distance_to(from) < 0.5, "and not carried round")
func on(k: int) -> void:
	var r: float = Vector2(b.p().global_position.x, b.p().global_position.z).length()
	b.check(r > s.EDGE[k] and r < s.EDGE[k + 1] and absf(b.p().global_position.y - s.BASE[k + 1]) < 7.0, "on ring %d (r %.0f, y %.1f)" % [k, r, b.p().global_position.y])
func up(k: int, i: int, from := -1) -> void:            # up the way in from ring k's ramp i to the ring inside
	if b.fails > 0: return                     # no use going on
	var a := world(i, from)
	await along(s.PATH[k], a)
	await radial(s.EDGE[k] - 11.0, a)

func play1() -> void:
	b.face(Vector3(0, 30, 0)); await b.shot("2_01_start")
	b.face(aim(s.tables.size() - 1, 1)); await b.wait(0.4); await b.shot("2_02_stuck")
	b.check(b.p().target != null and "stuck" in b.p().target.get_meta("prompt").call(), "the middle ring is stuck")
	b.p().do_use("act"); b.check(s.moving < 0, "and does not turn")
	await pull(3, 2, "alt")
	b.face(Vector3(0, 40, 0)); await b.wait(1.5); await b.shot("2_03_beam")
	await along(s.PATH[3], world(0)); await up(3, 0); on(2)
	await along(s.PATH[2], world(3, 2)); await b.shot("2_04_bridge")
	await radial(206, world(3, 2))
	await b.use(s.pieces[0].global_position + Vector3(0, 1.1, 0), "piece"); b.check(s.free[1], "the middle ring comes free")
	await radial(s.PATH[2], world(3, 2)); on(2)
	await up(2, RingRules.RAMPS[2], 2); on(1)

func play2() -> void:
	await pull(1, 2, "alt")
	await along(s.PATH[1], world(RingRules.BRIDGE_MID, 1)); await radial(145.5, world(RingRules.BRIDGE_MID, 1))
	await b.use(s.pieces[1].global_position + Vector3(0, 1.1, 0), "piece"); b.check(s.free[0], "the inner ring comes free"); await b.shot("2_06_knoll")
	var side := world(RingRules.KNOLL, 2) + 1.6                       # round the pedestal
	await radial(145.5, side); await radial(165, side); on(2)
	await pull(2, 1, "alt")

func play3() -> void:
	await up(2, RingRules.RAMPS[2], 2); on(1)
	await pull(1, 0)
	await up(1, RingRules.RAMPS[1], 1); on(0)
	await pull(0, 2, "alt"); b.check(s.lit[3], "light reaches the middle")
	await b.wait(1.5); b.face(Vector3(0, 60, 31)); await b.shot("2_07_last")
	await up(0, RingRules.RAMPS[0], 0)
	await b.go(4, -22, false, 6.0); await b.go(0, 31, false, 12.0)
	await b.use(s.crown.global_position + Vector3(0, 0.3, 0), "last lever"); b.check(s.won, "done")
	await b.wait(1.0)

func reveal() -> void:
	await b.wait(1.0)
	b.face(Vector3(0, 0, 300)); await b.shot("3_00_before")
	b.face(Vector3(0, 40, -200)); await b.shot("3_00_north")
	s.finish(); b.check(s.won, "the reveal starts")
	b.face(Vector3(0, -60, 600)); await b.wait(6.0); await b.shot("3_01_eyes")
	b.face(Vector3(0, -200, 800)); await b.wait(2.5); await b.shot("3_02_clearing")
	await b.wait(3.0); await b.shot("3_03_clearing")
	await b.wait(5.0); await b.shot("3_04_clearing")
	b.face(Vector3(0, -350, 1300)); await b.wait(9.0); await b.shot("3_05_body")
	for v in [["east", Vector3(900, -60, 200)], ["north", Vector3(0, 0, -900)], ["west", Vector3(-900, -60, 100)], ["far", Vector3(700, -160, 900)]]:
		b.face(v[1]); await b.wait(0.4); await b.shot("3_06_" + v[0])
	b.check(b.p().global_position.y > 205, "carried up (%.0f)" % b.p().global_position.y)
	b.face(Vector3(0, -350, 1300)); await b.wait(2.5); print("  settled: %d fps" % Engine.get_frames_per_second())
	b.p().global_position = Vector3(3, s.height(3, 290) + 0.4, 290); await b.wait(0.5)
	b.face(Vector3(0, -300, 900)); await b.wait(0.4); await b.shot("3_07_chin")
	b.check(b.p().global_position.y > -5, "still standing")

func cam(from: Vector3, to: Vector3, n: String) -> void:
	var c := Camera3D.new(); c.far = 90000; c.fov = 65
	s.add_child(c); c.global_position = from; c.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.98 else Vector3.FORWARD); c.make_current()
	await b.wait(0.5); await b.shot(n); c.queue_free(); b.p().cam.make_current()

func look() -> void:
	await cam(Vector3(0, 560, 1), Vector3(0, 0, 0), "4_above")
	var t: Node3D = s.tables[-1]; await cam(t.to_global(Vector3(0, 3.0, 1.6)), t.to_global(Vector3(0, 0.5, 0)), "4_map")
	await cam(Vector3(-380, 260, 560), Vector3(0, 0, 0), "4_side")
	s.skip(2); await b.wait(2.0)
	await cam(Vector3(0, 560, 1), Vector3(0, 0, 0), "4_whole")
	s.finish(); await b.wait(24.0)
	await cam(Vector3(-2600, 1500, 3600), Vector3(0, -500, 1300), "4_robot")
	await cam(Vector3(0, 900, -1500), Vector3(0, -300, 1500), "4_behind")
	b.check(true, "pictures")

func roam() -> void:
	for k in 2: s._free(k)
	for k in [2, 1, 0]:
		for n in 3:
			var p := Ground.polar([s.PATH[k], s.EDGE[k + 1] - 9.0, s.EDGE[k] + 4.0][n], 0.4 + n)
			b.p().global_position = s.rings[k].to_global(Vector3(p.x, s.land(k, p.x, p.z) + 0.4, p.z)); b.p().velocity = Vector3.ZERO
			await b.wait(0.3)
			s.turn(1, k)
			while s.moving >= 0:
				var d: Vector3 = b.p().global_position * Vector3(1, 0, 1)
				b.p().bot_dir = (d.normalized() * [1, 1, -1][n] + d.normalized().rotated(Vector3.UP, 1.5) * 0.5).normalized(); b.p().bot_fast = true
				await b.get_tree().physics_frame
			b.p().bot_dir = Vector3.ZERO
			await b.wait(0.5)
			var l: Vector3 = s.rings[k].to_local(b.p().global_position); var r := Vector2(l.x, l.z).length()
			b.check(r > s.EDGE[k] and r < s.EDGE[k + 1] and absf(l.y - s.land(k, l.x, l.z)) < 1.2, "running on ring %d while it turns (%.0f m out, %.1f above the ground)" % [k, r, l.y - s.land(k, l.x, l.z)])

## How long the graphics card takes over a frame, at a wide screen's size. It can be read without letting the game run flat out.
func bench() -> void:
	DisplayServer.window_set_size(Vector2i(3440, 1440))
	var vp: RID = s.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v in [["start", Vector3(0, 30, 0)], ["hands", Vector3(0, 40, 900)]] + [["after", Vector3(0, -350, 1300)]]:
		if v[0] == "after": s.skip(2); s.finish(); await b.wait(28.0)
		b.face(v[1]); await b.wait(1.0)
		var t := 0.0
		for i in 30: await b.get_tree().process_frame; t += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 30.0
		print("  %s: %.1f ms a frame on the graphics card, %d x %d" % [v[0], t, s.get_viewport().get_texture().get_width(), s.get_viewport().get_texture().get_height()])
	b.check(true, "measured")
