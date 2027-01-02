extends RefCounted
## 1 the rules, and that no block can fly through the cube. 2 the piece on the ground, then the one an upright turn brings round; 7 the one a level turn brings round,
## 6 solving it at the table until it is in the skull (those at four times the speed, in steps of the usual length),
## 3 the reveal and the walk to the chin, 4 pictures, 5 falling in, turning at random and putting it back, 8 pictures of a slice turning
var b; var s
func run(bot, scene) -> void:
	b = bot; s = scene
	await b.wait(4.5)
	match b.part:
		"1": rules()
		"2": fast(); await find_()
		"7": fast(); await second()
		"8": await turning()
		"6": fast(); s.skip(1); await b.wait(0.5); await solve()
		"3": fast(); await reveal()
		"4": await look()
		"5": fast(); await falls()
		"bench": await bench()

func fast() -> void:
	Engine.time_scale = 4.0; Engine.physics_ticks_per_second = 480; Engine.max_physics_steps_per_frame = 32

func rules() -> void:
	b.check(CubeRules.ways.size() == 24 and CubeRules.homes.size() == 26, "24 turnings, 26 blocks")
	b.check(CubeRules.left(CubeRules.solved()) == 0, "solved is solved")
	var w := CubeRules.solved()
	for l in [-1, 0, 1]: w = CubeRules.turn(w, 1, l, 1)
	b.check(CubeRules.left(w) == 0, "turned over as a whole, it is still solved")
	b.check(CubeRules.left(CubeRules.turn(CubeRules.solved(), 0, 1, 1)) == 1, "one turn away")
	b.check(CubeRules.left(s.state) == 3, "it starts three turns away (%d)" % CubeRules.left(s.state))
	var ways := []
	for m in CubeRules.moves():
		var x := CubeRules.turn(s.state, m[0], m[1], m[2])
		if CubeRules.left(x) == 2: ways.append(m)
	b.check(ways.size() >= 1, "%d of 18 first turns bring it nearer: %s" % [ways.size(), ways])
	print("  %d states within %d turns" % [CubeRules.far.size(), CubeRules.MOST])
	var lowest := 1e9
	for t in s.tiles: if t.hill: lowest = minf(lowest, (s.blocks[t.block].basis * Vector3(t.side)).y)
	b.check(lowest > 0.94, "every fallen block leans, but not far")
	flights()

## Every way each block could go home: never through the cube, and never low over the table
func flights() -> void:
	var was: PackedByteArray = s.state; var seen := {}; var nearest := 1e9; var lowest := 1e9; var worst := ""
	for first in [null] + CubeRules.moves(): for second_ in [null] + CubeRules.moves():
		s.state = was
		for m in [first, second_]: if m != null: s.state = CubeRules.turn(s.state, m[0], m[1], m[2])
		for k in 3:
			var cell: Vector3i = CubeRules.goes[s.state[s.lost[k]]][s.lost[k]]
			if seen.has([k, cell]): continue
			seen[[k, cell]] = true
			var f: Dictionary = s.flight(k); var t: float = s.SHIVER; var stop: float = s.SHIVER + s.LIFT + f.cross
			while t < stop:
				var x: Transform3D = s.path(f, t); var near := 1e9
				for i in 5: for j in 5: for l in 5:
					var p := x * (Vector3(i - 2, j - 2, l - 2) * 17.5)
					for y in [s.UP, s.UP + f.lift]:
						var d := (p - Vector3(0, y, 0)).abs(); near = minf(near, maxf(d.x, maxf(d.y, d.z)) - 106.0)
					if absf(p.x) < 50 and p.z > 150 and p.z < 176: lowest = minf(lowest, p.y)
				if near < nearest: nearest = near; worst = "%s to %s, %.1f s" % [k, cell, t]
				t += 0.1
	s.state = was
	b.check(nearest > 8.0, "on %d ways home, no block comes nearer the cube than %.1f m (%s)" % [seen.size(), nearest, worst])
	b.check(lowest > 16.0, "nor lower over the table than %.1f m" % lowest)

func walk(pts: Array) -> void:
	if b.fails > 0: return                     # no use going on
	for q in pts: await b.go(q.x, q.y, true, 40.0)
func take(k: int) -> void:
	if b.fails > 0: return
	var at: Vector3 = s.pieces[k].global_position
	await b.use(at + Vector3(0, 1.1, 0), "piece %d" % k)
	b.check(s.carried.size() == 1 or k > 0, "has it")
## Where to look on the model, in its own metres
func look_at_(p: Vector3) -> Vector3: return s.small.to_global(p)

const BACK := [Vector2(-59, 212), Vector2(-40, 196), Vector2(-8, 170), Vector2(0, 166)]
func fit(k: int) -> void:
	if b.fails > 0: return
	await b.use(look_at_(Vector3(0, 0, 105)), "fit"); b.check(s.sent == k + 1, "piece %d is fitted" % k)
func lands(n: int) -> void: await b.until(func(): return s.fitted == n and not s.busy, 30, "block %d is home" % n)

func find_() -> void:
	await b.shot("2_01_start")
	await walk([Vector2(0, 190), Vector2(0, 166)]); b.face(Vector3(0, 70, 0)); await b.wait(0.3); await b.shot("2_02_close")
	b.face(look_at_(Vector3(0, 0, 105))); await b.wait(0.4); await b.shot("2_02_table")
	b.face(s.SITES[0] + Vector3(0, 8, 0)); await b.wait(0.4); await b.shot("2_03_block")
	await walk([Vector2(-8, 170), Vector2(-40, 196), Vector2(-56, 211)]); b.face(s.SITES[0] + Vector3(0, 12, 0)); await b.wait(0.4); await b.shot("2_04_near")
	var at: Vector3 = s.pieces[0].global_position
	await walk([Vector2(at.x + 2.2, at.z)]); await take(0)
	await walk(BACK); await fit(0)
	b.face(s.SITES[0] + Vector3(0, 30, 0)); await b.wait(4.2); await b.shot("2_05_tears")
	b.face(Vector3(-60, 120, 150)); await b.wait(3.8); await b.shot("2_06_flies")
	await lands(1); await b.shot("2_07_home")
	b.face(s.SITES[0]); await b.wait(0.3); await b.shot("2_08_hole")
	# the second piece: one upright turn of the slice on the right brings its gap round to the bridge
	await gap(1, Vector3(70, 0, 105), false, 1, "alt")

## Turn a slice from the table, walk over the bridge, take the piece, come back and fit it
func gap(k: int, aim: Vector3, level: bool, side: float, way: String) -> void:
	if b.fails > 0: return
	s.level = level; b.face(look_at_(aim)); await b.wait(0.4)
	var n := 0
	while s.spots[k].position.distance_to(Vector3(side, 0, 1) * s.P) > 1.0 and n < 3:
		await b.use(look_at_(aim), "turn", 1, way); await b.until(func(): return not s.moving, 9, "turned"); n += 1
	b.check(n == 1, "one turn brings gap %d to the bridge (%d)" % [k, n])
	await b.wait(3.0); b.face(Vector3(side * s.P, 20, 100)); await b.wait(0.3); await b.shot("%d_bridge" % (k + 1))
	await walk([Vector2(side * 60, 166), Vector2(side * s.P, 157), Vector2(side * s.P, 110)]); b.face(Vector3(side * s.P, 25, 60)); await b.wait(0.3); await b.shot("%d_inside" % (k + 1))
	await walk([Vector2(side * s.P, 73.6)]); b.p().look_dir(0, 0.5); await b.wait(0.3); await b.shot("%d_room" % (k + 1))
	await b.use(s.pieces[k].global_position, "piece %d" % k); b.check(s.carried.size() == 1, "has it")
	b.p().look_dir(PI, 0.0); await b.wait(0.3); await b.shot("%d_back" % (k + 1))
	await walk([Vector2(side * s.P, 157), Vector2(side * 60, 166), Vector2(0, 166)]); await fit(k)
	b.face(Vector3(side * 100, 130, 90)); await b.wait(3.0); await b.shot("%d_lifted" % (k + 1))
	await lands(k + 1)

## The third piece, with the first two blocks already home
func second() -> void:
	for k in 2:
		s.pieces[k].queue_free(); s._home(k); s.sent += 1
	s.turned.clear(); b.p().global_position = s.DESK + Vector3(0, s.HIGH + 0.2, 2.8); await b.wait(0.5)
	await gap(2, Vector3(0, 0, 105), true, -1, "act")
	b.check(s.fitted == 3, "the cube is whole")

func turning() -> void:
	s.skip(1); await b.wait(0.5)
	s.turn(0, 1, 1); b.face(Vector3(60, 70, 100)); await b.wait(1.2); await b.shot("8_parts"); await b.wait(1.7); await b.shot("8_swings"); await cam(Vector3(150, 90, 190), Vector3(20, 50, 0), "8_side")
	await b.until(func(): return not s.moving, 9, "stops")
	s.turn(1, 0, 1); b.face(Vector3(0, 50, 100)); await b.wait(2.2); await b.shot("8_level"); await cam(Vector3(190, 60, 190), Vector3(0, 40, 0), "8_level_side")
	await b.until(func(): return not s.moving, 9, "stops")
	s.turn(2, 1, 1); b.face(Vector3(0, 60, 100)); await b.wait(3.4); await b.shot("8_front")
	await b.until(func(): return not s.moving, 9, "stops")

func solve() -> void:
	b.p().look_dir(0, 0); await b.wait(0.3)
	var list: Array = s.MIX.duplicate(); list.reverse()
	for m in list:
		s.level = m[0] == 1
		var at := Vector3(0, 0, 105); at[m[0]] = m[1] * 70.0
		b.face(look_at_(at)); await b.wait(0.4)
		var a: Array = s.aim()
		b.check(a.size() > 2 and a[0] == m[0] and a[1] == m[1], "looking at it picks the slice (%s)" % [a.slice(0, 3)])
		await b.shot("6_aim%d" % s.turned.size())
		await b.use(look_at_(at), "slice", 1, "act" if a[2] == -m[2] else "alt")
		b.check(s.moving, "it turns")
		b.face(Vector3(0, 70, 0)); await b.wait(3.0); await b.shot("6_turn%d" % s.turned.size())
		await b.until(func(): return not s.moving, 9, "and stops"); await b.wait(2.0); await b.shot("6_after%d" % s.turned.size())
	b.check(s.best == 0 and s.won, "solved")
	await b.wait(6.0); await b.shot("6_bare")
	await b.until(func(): return s.centre.position.y < 0.0, 20, "down it goes"); await b.shot("6_sinking")
	await b.until(func(): return s.centre.position.y < -105.9, 30, "it sinks into the skull")
	await b.wait(1.0); await b.shot("6_home")
	await b.until(func(): return s.vista.shown, 8, "and the reveal starts")

func reveal() -> void:
	s.skip(2); b.face(Vector3(0, 30, 0))
	await b.wait(3.0); b.check(s.won, "skips to the end"); var high: float = b.p().global_position.y
	await b.until(func(): return s.vista.shown, 30, "the reveal starts")
	b.face(Vector3(0, 0, 0)); await b.wait(5.5); await b.shot("3_01_eyes")
	b.face(Vector3(0, -40, 900)); await b.wait(9.0); await b.shot("3_02_clearing")
	b.check(absf(b.p().global_position.y - high) < 0.5, "the ground has stayed where it was")
	await b.wait(9.0)
	await walk([Vector2(1.5, 172), Vector2(1.5, 300), Vector2(0, 311.5)]); b.check(b.p().global_position.z > 311, "walks to the chin")
	b.face(Vector3(0, -350, 1300)); await b.wait(0.4); await b.shot("3_03_body")
	b.face(Vector3(560, -40, 690)); await b.wait(0.4); await b.shot("3_04_right"); b.face(Vector3(-560, -40, 690)); await b.wait(0.4); await b.shot("3_05_left")
	b.face(Vector3(0, 0, 0)); await b.wait(0.4); await b.shot("3_06_back")

func cam(from: Vector3, to: Vector3, n: String) -> void:
	var c := Camera3D.new(); c.far = 90000; c.fov = 65
	s.add_child(c); c.global_position = from; c.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.98 else Vector3.FORWARD); c.make_current()
	await b.wait(0.4); await b.shot(n); c.queue_free(); b.p().cam.make_current()

func look() -> void:
	await cam(Vector3(0, 760, 1), Vector3(0, 0, 0), "4_above")
	await cam(Vector3(330, 260, 480), Vector3(0, 40, 0), "4_side")
	await cam(Vector3(150, 60, 290), s.SITES[1], "4_fallen")
	await cam(Vector3(148, 20, 148), Vector3(0, -150, -60), "4_shaft")
	s.launch(0); await b.wait(4.6); await cam(Vector3(-30, 60, 270), Vector3(-97, 30, 212), "4_launch")
	await b.until(func(): return s.fitted == 1, 20, "lands")
	await cam(Vector3(-50, 45, 262), Vector3(-97, -15, 212), "4_hole")

func falls() -> void:
	b.p().global_position = Vector3(95, 5, 158); b.p().velocity = Vector3.ZERO
	await b.wait(0.5)
	b.p().bot_dir = Vector3(0, 0, -1); await b.wait(3.5); b.p().bot_dir = Vector3.ZERO
	await b.wait(4.0)
	b.check(b.p().global_position.y > -3 and s._pit(b.p().global_position.x, b.p().global_position.z) > 0, "put back after falling into the skull (%s)" % b.p().global_position)
	b.p().global_position = Vector3(-46, 4, 204); await b.wait(0.7)
	s.launch(0); await b.wait(4.0)
	b.p().bot_dir = Vector3(-1, 0, 0.1).normalized(); await b.wait(7.0); b.p().bot_dir = Vector3.ZERO; await b.wait(3.5)
	b.check(b.p().global_position.y > -3 and s._site(b.p().global_position.x, b.p().global_position.z) > 0, "and after falling where a block was (%s)" % b.p().global_position)
	await b.until(func(): return not s.busy, 15, "lands")
	s.skip(1); await b.wait(0.5)
	for x in [-71.4, 0.0, 71.4]:
		b.p().global_position = Vector3(x, s.HIGH + 0.2, 157); b.p().bot_dir = Vector3(0, 0, -1); await b.wait(2.0); b.p().bot_dir = Vector3.ZERO
		b.check(b.p().global_position.z > 152.5, "can't walk off the edge where there is no bridge (%.0f)" % x)
	b.p().global_position = s.DESK + Vector3(0, s.HIGH + 0.2, 2.8)
	var was: PackedByteArray = s.state
	seed(5)
	for i in 4:
		s.turn(randi() % 3, randi() % 3 - 1, 1 if randf() < 0.5 else -1); await b.until(func(): return not s.moving, 9, "turn %d" % i)
	b.check(s.state != was and not s.won, "mixed up")
	b.face(s.undo_.global_position); await b.wait(0.2)
	await b.use(s.undo_.global_position, "put it back"); await b.until(func(): return s.state == was and not s.moving, 20, "back as it was")
	var off := 0.0
	for i in s.blocks.size(): off = maxf(off, s.blocks[i].position.distance_to(s.place(i).origin))
	b.check(off < 0.001, "nothing has drifted")

## How long the graphics card takes over a frame, at a wide screen's size. It can be read without letting the game run flat out.
func bench() -> void:
	DisplayServer.window_set_size(Vector2i(3440, 1440))
	var vp: RID = s.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v in [["start", Vector3(0, 70, 0)], ["hands", Vector3(0, 40, 900)], ["after", Vector3(0, -350, 1300)]]:
		if v[0] == "after": s.skip(2); await b.until(func(): return s.vista.shown, 30, "reveal"); await b.wait(24.0)
		b.face(v[1]); await b.wait(1.0)
		var t := 0.0
		for i in 30: await b.get_tree().process_frame; t += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 30.0
		print("  %s: %.1f ms a frame on the graphics card, %d x %d" % [v[0], t, s.get_viewport().get_texture().get_width(), s.get_viewport().get_texture().get_height()])
