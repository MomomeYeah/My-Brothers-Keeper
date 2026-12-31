extends RefCounted

func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	match b.part:
		"1": _search(b, s)
		"2": await _first(b, s)
		"3": Engine.time_scale = 1.5 * b.speed; await _level(b, s, 1)                # they wouldn't fit in the time limit otherwise
		"4": Engine.time_scale = 2.5 * b.speed; await _level(b, s, 2)
		"5": await _end(b, s)
		"6": await _line(b, s)
		"7": await _edges(b, s, [0, 1])
		"8": await _edges(b, s, [2]); await _top(b, s)
		"9": await _refuse(b, s)
		"look": await _pictures(b, s)
		"all": await _all(b, s)
		"bench": await _bench(b, s)
		"resume": await _resume(b)
		"switch": await _switch(b, s)

func _search(b, s) -> void:
	var sum := 0
	for i in s.N:
		var r := Rules.search(i)
		b.check(r.stuck == 0 and r.fewest > 0, "level %d: %d positions, %d stuck, fewest moves %d: %s" % [i + 1, r.positions, r.stuck, r.fewest, " ".join(r.path.map(func(c): return c[0]))])
		sum += r.fewest
	print("  fewest for the act: ", sum)

## Walks to a place on the level, in the level's own numbers.
func _to(b, s, i: int, p: Vector3) -> void:
	var w: Vector3 = s.root[i].transform * p
	await b.go(w.x, w.z)

const MIDS := {"H": Vector3.ZERO}
func _gap(s, i: int, k: String, end: int) -> Vector3:       # just inside the platform, in line with a bridge
	var a: Vector3 = s.WAYS[k][end]; var c: Vector3 = s.WAYS[k][1 - end]
	return a + (a - c).normalized() * 2.0

## Walks from one place to another over whatever is standing.
func _walk(b, s, i: int, from: String, to: String) -> void:
	var l: Dictionary = Rules.LEVELS[i]
	var came := {from: []}
	var q := [from]
	while not q.is_empty():
		var at: String = q.pop_front()
		for k in l.bridges:
			if not s.s.up[k]: continue
			for e in 2:
				if l.bridges[k][e] == at and not came.has(l.bridges[k][1 - e]): came[l.bridges[k][1 - e]] = came[at] + [[k, e]]; q.append(l.bridges[k][1 - e])
		for w in l.walks:
			for e in 2:
				if w[e] == at and not came.has(w[1 - e]): came[w[1 - e]] = came[at] + [["%s%s" % [w[e], w[1 - e]], 0]]; q.append(w[1 - e])
	for step in came[to]:
		match step[0]:
			"AC": for p in [Vector3(-2.5, 0, -28), Vector3(11.5, 0, -30.2), Vector3(11.5, 8, -7), Vector3(14, 8, -2)]: await _to(b, s, i, p)
			"CA": for p in [Vector3(14, 8, -2), Vector3(11.5, 8, -7), Vector3(11.5, 0, -30.2), Vector3(-1, 0, -28)]: await _to(b, s, i, p)
			"HM": for p in [Vector3(-5, 0, 0), Vector3(-8.6, 0, 0)]: await _to(b, s, i, p)
			"MH": for p in [Vector3(-8.6, 0, 0), Vector3(-5, 0, 0)]: await _to(b, s, i, p)
			_:
				await _to(b, s, i, _gap(s, i, step[0], step[1]))
				await _to(b, s, i, _gap(s, i, step[0], 1 - step[1]))
	b.check(true, "walked from %s to %s" % [from, to])

func _do(b, s, i: int, what: String, at: String) -> void:
	var l: Dictionary = Rules.LEVELS[i]
	var stand := Vector3.ZERO; var aim := Vector3.ZERO
	var T: Transform3D = s.root[i].transform
	if l.bridges.has(what):
		var e: int = l.bridges[what].find(at)
		stand = s.posts[what][e][2]; aim = T * (s.posts[what][e][1] + Vector3(0, 1.25, 0))
	match what:
		"mend": stand = T.affine_inverse() * (Vector3(2.2, T.origin.y, 2.2)); aim = s.TABLE + Vector3(0, T.origin.y + 1.3, 0)
		"cast", "take", "return": stand = s.MOULDS[i] + Vector3(1.7, 0, 0.6); aim = T * (s.MOULDS[i] + Vector3(0, 0.3, 0))
		"cup": stand = s.CUPS[i] + Vector3(-1.6, 0, 0.6 if i == 2 else -0.4); aim = T * (s.CUPS[i] + Vector3(0, 0.95, 0))
		"fit":
			stand = Vector3(17.4, 8, 21.2) if i == 1 else Vector3(-2.4, 0, -65.8)
			aim = s.wheels[i].global_position
		"piece":
			aim = s.pickups[i].global_position
			if i == 1: await _to(b, s, i, Vector3(15, 8, 20.6)); stand = Vector3(15, 8, 25.2)
			elif i == 2: await _to(b, s, i, Vector3(0, 0, -64.4)); stand = Vector3(0, 0, -70)
			else: stand = Vector3(0, 0, -46)
	await _to(b, s, i, stand)
	var was: Dictionary = s.s
	await b.use(aim, what)
	if what == "mend": return
	await b.until(func(): return not s.busy, 15, what + " done")
	b.check(s.s != was, what + " changed something")
	if what in ["fit"]: await _to(b, s, i, Vector3(15, 8, 20) if i == 1 else Vector3(0, 0, -65))

## Plays a level the shortest way, for real.
func _play(b, s, i: int) -> void:
	var at := "H"
	var n := 0
	for step in Rules.search(i).path:
		var what: String = step[0]; var where: String = step[1]
		if not step in Rules.choices(at, s.s): b.check(false, "%s can be done from %s" % step); return
		if where != at: await _walk(b, s, i, at, where); at = where
		if what in ["mend", "piece"]:
			b.face(s.TABLE + Vector3(0, s.root[i].position.y + 1.4, 0) if what == "mend" else s.pickups[i].global_position); await b.shot("%d_%s" % [i + 1, what])
		await _do(b, s, i, what, at)
		n += 1
		if what in ["cast", "d2", "dc", "fit"]: await b.shot("%d_%02d_%s" % [i + 1, n, what])

func _first(b, s) -> void:
	await b.shot("0_dark")
	await b.go(-3.2, 3.8); await b.use(s.LEVER + Vector3(0, 1.3, 0), "lever")
	await b.until(func(): return not s.busy, 24, "the heart is going")
	await b.go(0, -4.5); await _look(b, s, 0)
	await _play(b, s, 0)
	await _ride(b, s, 1)

func _look(b, s, i: int) -> void:
	b.face(s.CHEST.heart); await b.wait(0.3); await b.shot("%d_heart" % (i + 1))
	b.face(s.root[i].transform * Vector3(0, -1, -40)); await b.wait(0.3); await b.shot("%d_out" % (i + 1))

func _ride(b, s, i: int) -> void:
	b.face(s.CHEST.heart)
	await b.wait(6.0); await b.shot("%d_piece" % i)
	await b.until(func(): return not s.busy, 45, "lifted")
	b.check(absf(s.player.global_position.y - 70.0 * i) < 0.2, "standing on level %d" % (i + 1))
	if i < s.N: b.check(s.full[i].min() > 0.99 and s.amount > 0.99, "and its %d tanks are full" % s.full[i].size())
	else: b.check(s.stage == "ready", "and the last lever is ready"); await b.wait(2.0); b.face(s.last_post.global_position + Vector3(0, 1, 0)); await b.shot("4_lever")

func _level(b, s, i: int) -> void:
	s.start_at(i); await b.wait(1.5)
	await b.go(0, 0.5); await _look(b, s, i)
	await _play(b, s, i)
	await _ride(b, s, i + 1)

func _end(b, s) -> void:
	s.start_at(3); await b.wait(1.5)
	b.check(not s.foundry.visible and not s.way_out.visible, "nothing can be seen of the production line")
	b.check(not is_instance_valid(s.first_post) or s.first_post.is_queued_for_deletion(), "the first lever has gone")
	await b.shot("5_waiting")
	s._last_pour(); b.check(s.stage == "ready", "the lever is no use from the platform")
	await b.go(0, -5.5); await b.go(0, -10.5); b.check(s._aboard(), "you can walk onto the carriage")
	await b.go(0.9, -12.0); await b.use(s.last_post.global_position + Vector3(0, 1.3, 0), "last lever")
	await b.wait(0.3)
	b.check(s.gates.filter(func(g): return g.span.begins_with("car:") or g.span == "hub:N").all(func(g): return not g.open and not g.wall.disabled), "every gate shuts as you pull it")
	await b.go(0, -10.5); b.face(Vector3(0, 208, -30)); await b.wait(2.6); await b.shot("5_dark")
	await b.go(2.2, -8.2); b.face(Vector3(9, 208, 0)); await b.wait(0.9); await b.shot("5_pipes")
	b.face(Vector3(0, 206, -30)); await b.until(func(): return s.stage == "ride", 12, "it sets off")
	await b.shot("5_rails")
	var n := 0; var t0: float = s.gone
	var least := 99.0; var out := -99.0; var half := false; var low := 999.0
	var ways := [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, 1)]
	var shots := [[4.0, "5_ride", Vector3(0, -4, -20)], [8.0, "5_bend", Vector3(0, -5, -16)], [11.0, "5_behind", Vector3(0, -4, 20)], [14.0, "5_side", Vector3(-20, -3, -14)], [17.5, "5_near", Vector3(0, 0, -30)]]
	b.p().bot_fast = true
	while s.stage == "ride" and n < 9000:                   # running and jumping at every side of it, the whole way
		b.p().bot_dir = s.car.global_basis * ways[int(s.gone * 0.8) % 6].normalized()
		if n % 90 == 0 and b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
		if not shots.is_empty() and s.gone > shots[0][0]:
			var q: Array = shots.pop_front(); b.face(s.car.global_transform * q[2]); await b.shot(q[1])
		await b.get_tree().physics_frame
		n += 1
		var at: Vector3 = s.car.global_transform.affine_inverse() * s.player.global_position
		out = maxf(out, maxf(absf(at.x) - s.HALF.x, absf(at.z) - s.HALF.y)); low = minf(low, at.y)
		least = minf(least, s.fore - s.went - s.HALF.y if s.fore < s.way_len else 99.0)
		if s.gone > 12.0 and not half: half = true; b.check(not s.line_lit and s.aft > s.DOCK, "halfway, the line is still dark and the rails behind have gone")
	b.p().bot_dir = Vector3.ZERO; b.p().bot_fast = false
	b.check(s.stage == "there" and absf(s.gone - s.TRIP) < 0.1, "it arrives after %.1f s" % s.gone)
	b.check(out < 0.0 and low > -0.1, "running and jumping at the fences never gets you off it (closest %.2f, lowest %.2f)" % [out, low])
	b.check(least > 10.0, "the rails are always there well ahead (least %.1f m)" % least)
	b.check(s.line_lit and s.foundry.lamps[0][0].visible, "the line lit up on the way in")
	await b.wait(1.2); b.face(Vector3(0, 209, -260)); await b.wait(0.2); await b.shot("5_there")
	b.check(s.gates.filter(func(g): return g.span == "car:front")[0].open and not s.gates.filter(func(g): return g.span == "car:back")[0].open, "only the front gate opens")
	await b.go(0, LAST_Z + 2.0); await b.go(0, LAST_Z - 7.0); await b.until(func(): return s.stage == "line", 6, "you walk off onto the line")
	for x in [-1.5, 1.5]:
		var at: Vector3 = await _push(b, s, Vector3(x, 210.1, LAST_Z - 1.5), Vector3(x, 0, 1.5).normalized())
		b.check(at.y > 209.5, "and can't fall off beside the gate")

const LAST_Z := -170.0
## The production line, and what is all around it.
func _line(b, s) -> void:
	s.start_at(4); await b.wait(0.8)
	await b.go(0, -176); await b.until(func(): return s.stage == "line", 5, "the metal reaches the line")
	b.face(Vector3(0, 208, -230)); await b.wait(2.0); await b.shot("6_1_arrives"); await b.wait(4.0); await b.shot("6_2_lit")
	for q in [[-184, "moulds", Vector3(9, 209.5, -192)], [-207, "castings", Vector3(9, 209.5, -216)], [-240, "frames", Vector3(9, 210, -250)], [-262, "hoods", Vector3(9, 211, -273)], [-283, "done", Vector3(7, 211, -294)]]:
		await b.go(0, q[0], false); b.face(q[2]); await b.wait(0.3); await b.shot("6_3_" + q[1])
	await b.go(0, -300); b.check(s.stage == "reveal", "the light starts"); b.check(s.hall.plate_m.get_shader_parameter("speed") < 0.0, "and the metal in front runs downwards")
	b.face(Vector3(0, 260, -355)); await b.wait(5.0); await b.shot("7_1_plate")
	await b.until(func(): return s.stage == "end", 20, "all lit"); await b.wait(1.0)
	print("  figures on the walls: ", s.crowd.count)
	for q in [["plate", Vector3(0, 235, -355)], ["right", Vector3(200, 220, -330)], ["left", Vector3(-300, 200, -150)], ["down", Vector3(200, 60, -200)], ["up", Vector3(60, 560, 100)], ["back", Vector3(0, 250, 160)]]:
		b.face(q[1]); await b.wait(0.3); await b.shot("7_2_" + q[0])
	await b.go(0, -331); await _home(b)

## The act is over: black, then the start menu, clean and ready to use.
func _home(b) -> void:
	await b.until(func(): return HUD._fade.color.a > 0.95, 12, "it goes black at the end")
	await b.wait(0.4); b.check(AudioServer.get_bus_volume_db(Sfx._bus) < -59.0 and HUD._fade.color.a == 1.0, "and silent")
	await b.until(func(): var m = b.get_tree().current_scene; return m != null and m.name == "Menu", 5, "and the start menu opens by itself")
	b.check(HUD._fade.color.a > 0.5, "coming up out of the black"); b.check(Sfx._loops.is_empty(), "with the sounds stopped")
	await b.wait(2.0)
	b.check(AudioServer.get_bus_volume_db(Sfx._bus) == 0.0, "and the volume back for the next game")
	b.check(HUD._fade.color.a == 0.0 and not HUD.ending and HUD.player == null and not HUD.blocking(), "with nothing left over it")
	b.check(b.button(b.get_tree().current_scene, "New game") != null, "and its buttons there"); await b.shot("8_menu")

func _push(b, s, from: Vector3, way: Vector3) -> Vector3:
	s.player.global_position = from; s.player.velocity = Vector3.ZERO; await b.wait(0.1)
	s.player.bot_dir = way; s.player.bot_fast = true
	await b.wait(0.35); s.player.velocity.y = Player.JUMP
	await b.wait(0.55); s.player.bot_dir = Vector3.ZERO; await b.wait(0.6)
	return s.player.global_position

## Runs and jumps at every opening on every level, with no bridges there.
func _edges(b, s, which: Array) -> void:
	for i in which:
		s.start_at(i); await b.wait(1.2)
		var T: Transform3D = s.root[i].transform
		for k in Rules.LEVELS[i].bridges:
			for e in 2:
				var from: Vector3 = T * _gap(s, i, k, e) + Vector3(0, 0.1, 0)
				var way: Vector3 = T.basis * (s.WAYS[k][1 - e] - s.WAYS[k][e]).normalized()
				for turn in [-0.4, 0.4]:
					var at: Vector3 = await _push(b, s, from, way.rotated(Vector3.UP, turn))
					b.check(absf(at.y - from.y) < 0.4 and (at - from).dot(way) < 2.6, "level %d, %s end %d holds" % [i + 1, k, e])
		for q in s.SIDES:                                   # and all four sides of the platform with the table
			if i == 2 and q == "S": continue
			var at: Vector3 = await _push(b, s, s.SIDES[q] * 4.5 + Vector3(0, T.origin.y + 0.1, 0), s.SIDES[q])
			b.check(absf(at.y - T.origin.y) < 0.4, "level %d, side %s holds" % [i + 1, q])

## The last stop, before and after the lever.
func _top(b, s) -> void:
	s.start_at(3); await b.wait(1.2)
	for q in [[Vector3(4, 210.1, 0), Vector3(1, 0, 0)], [Vector3(-4, 210.1, 0), Vector3(-1, 0, 0)], [Vector3(0, 210.1, 5), Vector3(0, 0, 1)], [Vector3(3, 210.1, -5), Vector3(0, 0, -1)], [Vector3(0, 210.1, -5.5), Vector3(0.5, 0, -1)], [Vector3(0, 210.1, -5.5), Vector3(-0.5, 0, -1)],
			[Vector3(0, 210.1, -11), Vector3(0, 0, -1)], [Vector3(0, 210.1, -10.5), Vector3(1, 0, 0)], [Vector3(0, 210.1, -10.5), Vector3(-1, 0, 0)], [Vector3(2, 210.1, -9), Vector3(0, 0, 1)], [Vector3(-2, 210.1, -9), Vector3(0, 0, 1)]]:
		var at: Vector3 = await _push(b, s, q[0], q[1].normalized()); b.check(absf(at.y - 210.0) < 0.4, "the last stop holds, from %s going %s" % q)

## What must not work, and what the levers say about it.
func _refuse(b, s) -> void:
	var tri: Array = s.get_meta("mesh").surface_get_arrays(0)
	var inside := 0
	for q in range(0, tri[Mesh.ARRAY_INDEX].size(), 3):     # the front of a face is the side it runs clockwise on
		var p: Array = [0, 1, 2].map(func(o): return tri[Mesh.ARRAY_VERTEX][tri[Mesh.ARRAY_INDEX][q + o]])
		if (p[1] - p[0]).cross(p[2] - p[0]).dot(p[0] + p[1] + p[2]) > 0.0001: inside += 1
	b.check(inside == 0, "the heart is the right way out (%d faces wrong)" % inside)
	b.check(s.risers.all(func(r): return not r[0].visible), "no levers on the rising platform before the heart is going")
	for i in [3, 2]:
		s.start_at(i); await b.wait(0.6)
		b.check(s.s.level == i and absf(s.player.global_position.y - 70.0 * i) < 0.3, "stop %d is where it should be" % (i + 1))
	b.check(s.risers.filter(func(r): return r[0].visible).map(func(r): return r[1]) == [2], "and has only its own lever")
	s.start_at(0); await b.wait(1.2)
	b.check(s.posts.a2.keys() == [0] and s.posts.d2.keys() == [0], "no levers that would be no use")
	await s.act("a1"); b.check(s.s.up.a1 and s._say("a2") == "~The tanks are empty" and s.full[0][0] < 0.01, "one bridge empties the only tank")
	await s.act("a2"); b.check(not s.s.up.a2, "and a second can't be poured")
	await _to(b, s, 0, Vector3(-0.8, 0, -8.0)); await b.shot("9_on_bridge")
	b.check(s._say("a1").begins_with("~Step off"), "standing on a bridge, the lever says to step off")
	await b.use(s.posts.a1[0][1] + Vector3(0, 1.25, 0), "the lever, from the bridge"); await b.wait(0.5)
	b.check(s.s.up.a1 and s.player.global_position.y > -0.3, "and it doesn't melt")
	await _to(b, s, 0, Vector3(0, 0, -19)); await s.act("a1"); b.check(not s.s.up.a1 and s.full[0][0] > 0.99, "off it, it does, and the tank fills")
	s.start_at(1); await b.wait(1.2)
	await s.act("piece"); b.check(s.s.piece == "there", "the gate keeps the piece in")
	await s.act("bc"); b.check(not s.s.up.bc, "the high bridge can't be poured")
	await s.act("b1"); b.check(s.full[1][0] > 0.99 and s.full[1][1] < 0.01, "one of two tanks empties"); b.face(Vector3(-11, 73, 18)); await b.wait(0.2); await b.shot("9_tanks")
	s.player.global_position = Vector3(15, 76, 10); await b.wait(0.2)
	await b.until(func(): return s.player.is_on_floor() and s.player.global_position.y > 69.5, 9, "a fall puts you back")

## Things to look at, some of them from where nobody can stand.
func _pictures(b, s) -> void:
	for i in 3:
		s.start_at(i); await b.wait(1.4)
		var T: Transform3D = s.root[i].transform
		await b.go(0, 0.5)
		for q in [["back", Vector3(0, 100, 440)], ["front", Vector3(0, T.origin.y + 60, -355)], ["up", Vector3(60, 380, 200)], ["ahead", T * Vector3(0, 2, -40)]]:
			b.face(q[1]); await b.wait(0.2); await b.shot("look_%d_%s" % [i + 1, q[0]])
		if i > 0:
			s.player.global_position = T * (s.MOULDS[i] + Vector3(1.6, 0.1, 0.9)); await b.wait(0.3)
			b.face(T * (s.MOULDS[i] + Vector3(0, 0.2, 0))); await b.wait(0.2); await b.shot("look_%d_mould" % (i + 1))
			s.act("cast"); await b.wait(2.2); await b.shot("look_%d_cast" % (i + 1)); await b.until(func(): return not s.busy, 9, "cast")
	s.player.global_position = s.root[2].transform * Vector3(0, 0.1, -63)
	for q in [["gate", 0.0], ["gate_open", 1.0]]:            # a swinging gate, close to, from the side you use it from
		var near_: Dictionary = s.gates.filter(func(v): return v.span == "hub:N")[0]
		s.player.global_position = Vector3(1.3, near_.leaf.global_position.y + 0.1, -5.0)
		s.set_process(false); near_.leaf.rotation.y = near_.swing * q[1]
		b.face(near_.leaf.global_position + Vector3(0.9, 0.6, 0)); await b.wait(0.4); await b.shot("look_" + q[0])
	s.set_process(true)
	for q in [["cup", Vector3(0, 0.1, -47), Vector3(0, 2, -68)], ["door", Vector3(-1, 0.1, -63), Vector3(-1.6, 1.5, -68.5)]]:
		s.player.global_position = s.root[2].transform * q[1]; b.face(s.root[2].transform * q[2]); await b.wait(0.4); await b.shot("look_3_" + q[0])
	s._raise_door(4.4, 2); b.face(s.root[2].transform * Vector3(-1.6, 4.5, -68.5)); await b.wait(0.3); await b.shot("look_3_door_up")
	var c := Camera3D.new()
	c.far = 4000; c.fov = 60
	s.add_child(c); c.current = true
	s.start_at(3); await b.wait(1.0)
	c.look_at_from_position(Vector3(13, 214, -20), Vector3(0, 209.5, -9)); await b.wait(0.3); await b.shot("look_carriage")
	s.set_physics_process(false); s._put_carriage(70.0); s.fore = 89.0; s.aft = 58.0; s._show_rails()
	var mid: Vector3 = s.car.global_position
	for q in [["ride_side", Vector3(9, 1.5, -9)], ["ride_under", Vector3(6.5, -2.2, -5)], ["ride_above", Vector3(-14, 14, 12)]]:
		c.look_at_from_position(mid + q[1], mid + Vector3(0, -0.6, -2)); await b.wait(0.3); await b.shot("look_" + q[0])
	s.set_physics_process(true); s.start_at(2); await b.wait(1.0)
	for q in [["shaft_low", Vector3(70, 40, 60), Vector3(0, 20, -15)], ["shaft_high", Vector3(-80, 170, -90), Vector3(0, 120, 0)], ["shaft_all", Vector3(150, 130, -60), Vector3(0, 95, 0)], ["heart", Vector3(0, 190, -60), Vector3(0, 200, 160)], ["breast", Vector3(0, 230, 0), Vector3(0, 230, -355)], ["spine", Vector3(-190, 250, 120), Vector3(0, 250, 440)]]:
		c.look_at_from_position(q[1], q[2]); await b.wait(0.3); await b.shot("look_" + q[0])

## The whole act in one go, by the levers alone.
func _all(b, s) -> void:
	Engine.time_scale = 4.0 * b.speed
	s.begin(); await b.until(func(): return not s.busy, 30, "the heart is going")
	for i in s.N:
		b.check(s.s.level == i, "level %d" % (i + 1))
		for step in Rules.search(i).path:
			var was: Dictionary = s.s
			s.act(step[0]); await b.until(func(): return not s.busy, 45, step[0])
			if s.s == was: b.check(false, "%s did nothing" % step[0]); return
		b.check(absf(s.player.global_position.y - 70.0 * (i + 1)) < 0.3, "standing where the table is")
	b.check(s.moves == s._fewest(), "%d moves, the fewest there are" % s.moves)
	s.player.global_position = Vector3(0, 210.1, -10.5)
	s._last_pour(); await b.until(func(): return s.stage == "there", 60, "the carriage gets there")
	b.check(s._aboard(), "with you on it")

## F2 partway up, with metal set and running, then back again.
func _switch(b, s) -> void:
	s.start_at(1); await b.wait(2.0)
	s._next = 1e9; await b.until(func(): return s.pump < 0.001, 9, "the heart is held between beats"); await b.wait(3.0)      # or a picture taken mid-beat looks different
	var first: bool = s.look.on
	var shots := []
	for k in 5:
		b.face(s.CHEST.heart + Vector3(0, -120, 0)); await b.wait(1.5)
		await RenderingServer.frame_post_draw
		var im: Image = b.get_viewport().get_texture().get_image(); im.resize(64, 36, Image.INTERPOLATE_LANCZOS)
		shots.append(im)
		await b.shot("switch_%d" % k)
		b.check(s.look.on == (first if k % 2 == 0 else not first), "look %d" % k)
		var real: bool = s.heart_m.shader.resource_path.ends_with("heart_real.gdshader")
		b.check(real == s.look.on and s.look.melts.all(func(m): return m.shader.resource_path.ends_with("_real.gdshader") == real), "every surface changed with it")
		if k < 4: await b.key(KEY_F2)
	var apart := func(x: Image, y: Image) -> float:
		var d := 0.0
		for i in 64: for j in 36: var p := x.get_pixel(i, j) - y.get_pixel(i, j); d += (absf(p.r) + absf(p.g) + absf(p.b)) / 3.0
		return d / 2304.0
	print("  apart ", apart.call(shots[0], shots[1]), " back ", apart.call(shots[2], shots[4]), " ", apart.call(shots[1], shots[3]))
	b.check(apart.call(shots[2], shots[4]) < apart.call(shots[2], shots[3]) * 0.6, "and coming back looks the same")

##  Continue from every place that is saved.
func _resume(b) -> void:
	Save.climb(-1)
	HUD.onward(); await b.wait(3.0)
	var s = b.get_tree().current_scene
	b.check(s.scene_file_path == "res://act_two/act_two.tscn" and not s.begun and not HUD.ending, "it opens act two, from the start")
	b.check(s.objective() != "", "with a hint in the pause menu")
	for stop in 5:
		s.moves = 7 + stop; s._keep(stop)
		b.active = false; Save.store(); b.active = true
		Save.s = Save.fresh()
		b.check(Save.restore() and Save.s.stop == stop and Save.s.act == 2, "stop %d is saved" % stop)
		b.get_tree().change_scene_to_file(Save.scene()); await b.wait(3.0)
		s = b.get_tree().current_scene
		var h: float = 70.0 * mini(stop, 3)
		b.check(s.begun and not s.busy and absf(s.player.global_position.y - h) < 0.5 and s.player.is_on_floor(), "Continue puts you there, on your feet")
		b.check(s.moves == 7 + stop and s.stage == ["climb", "climb", "climb", "ready", s.stage][stop], "and remembers the count")
	s._close(); await _home(b)
	b.check(Save.fresh().act == 1, "a new game starts in act one")

func _bench(b, s) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	s.start_at(4); await b.wait(0.5)
	s.player.global_position = Vector3(0, 210.2, -178); await b.until(func(): return s.stage == "line", 5, "line")
	s.player.global_position = Vector3(0, 210.2, -290); await b.until(func(): return s.stage == "end", 25, "all lit")
	b.get_window().size = Vector2i(3440, 1440)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for v in [["at the front", Vector3(0, 215, -380)], ["round the wall", Vector3(300, 160, -200)], ["back along the line", s.CHEST.heart]]:
		b.face(v[1]); await b.wait(1.0)
		var n := Engine.get_frames_drawn(); var t := Time.get_ticks_usec()
		await b.wait(4.0)
		print("  bench %s: %.0f fps at %s" % [v[0], (Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - t), b.get_viewport().get_texture().get_size()])
