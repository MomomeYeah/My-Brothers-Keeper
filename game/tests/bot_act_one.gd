extends RefCounted
const T := Vector3(0, 20.98, 77.4)
func tb(x: float, z: float, y := 0.0) -> Vector3: return T + Vector3(x, y, z) * Valley.TINY
func run(b, s) -> void:
	await b.wait(2.0)
	match b.part:
		"1": await opening(b, s, false)
		"2": await east(b, s)
		"3":
			for i in 4: Save.s.ridge[i] = 1
			s._dress(); s._show_held(); b.p().global_position = Vector3(3.4, 20.1, 81)
			await ridges(b, s)
		"4": await deep(b, s)
		"5": await reveal(b, s)
		"6":
			b.p().global_position = Vector3(-2.2, 20.1, 76.4); await west_trip(b, s)
		"7":
			for i in 4: Save.s.ridge[i] = 2
			s._dress(); b.p().global_position = Vector3(-0.4, 20.1, 79.2)
			await stair(b, s)
		"8":
			b.p().global_position = Vector3(-98, -43.9, -101); await hall(b, s)
		"10": await rough(b, s)
		"bench": await bench(b, s)
		"switch": await switch(b, s)
		"holes": await holes(b, s)
		"flick": await flick(b, s)
		"noise": await noise(b, s)
		"noise6": await noise(b, s, true)
		"escape": await escape(b, s)
		"riding": await riding(b, s)
		"smear": await smear(b, s)
		"pop": await pop(b, s)
		"clues": await clues(b, s)
		"craft": await craft(b, s)
		"topple": await topple(b, s)
		"cost": await cost(b, s)
		"who": await who(b, s)
		"spools": await spools(b, s)
		"climb0", "climb1", "climb2", "climb3": await climb(b, s, int(b.part.right(1)))
		"flanks": await flanks(b, s)
		"litter": await litter(b, s)
		"peaks": await peaks(b, s)
		"home": await home(b, s)
		"carry": await carry(b, s)
		"ropes": await ropes(b, s)
		"hop0", "hop1", "hop2", "hop3": await hop(b, s, int(b.part.right(1)))
		"beam": await beam(b, s)
		"thumb": await thumb(b, s)
		"meadow": await meadow(b, s)
		"fist": await fist(b, s)
		"lock": await lock(b, s)
		"slip0", "slip1": await slip(b, s, b.part == "slip0")
		"joins": await joins(b, s)
		"notes": await notes(b, s)
		"cog": await cog(b, s)
		"marks": await marks(b, s)
		"brink": await brink(b, s)
		"seam": await seam(b, s)
		"tumble": await tumble(b, s)
		"pile0", "pile1": await pile(b, s, int(b.part.right(1)))
		"under0", "under1": await under(b, s, int(b.part.right(1)))
		"ghost": await ghost(b, s)
		"flooded": await flooded(b, s)
		"early", "crossing": await early(b, s)
		"stranded0", "stranded1": await stranded(b, s, int(b.part.right(1)))
		"sill0", "sill1": await sill(b, s, int(b.part.right(1)))
		"eaves", "eaves0", "eaves1", "eaves2": await eaves(b, s)
		"steady_home", "steady_north", "steady_nw", "steady_between", "steady_ridge", "steady_west": await steady(b, s, b.part.substr(7))
		"9":
			for i in 4: Save.s.hooks[i] = true
			Save.s.core = 1; s._from_save(); b.p().global_position = Vector3(1.6, -43.9, 2); await leave(b, s)
		"walk": await walk(b, s)
		"fall": await fall(b, s)
		"ride": b.p().global_position = Valley.at(-0.5, -2.0, 0.2); await b.wait(0.5); await ride(b, s)
		"smooth": b.p().global_position = Valley.at(-0.5, -2.0, 0.2); await b.wait(0.5); await smooth(b, s)
		"hidden": await hidden(b, s)
		"body": await body(b, s)
		"views", "views_menu": await views(b, s, ["lake_high"] if b.part == "views_menu" else VIEWS.keys())
		"look1", "look2", "look4", "look5": await look(b, s)
		"full":
			await opening(b, s); await east(b, s); await ridges(b, s); await deep(b, s); await reveal(b, s); await walk(b, s); await ride(b, s)

func opening(b, s, on := true) -> void:
	b.face(Vector3(4, 15.5, 86)); await b.shot("01_wake")
	await b.go(0, 84); await b.go(-3.5, 87.2); await b.go(-6.7, 87.5); await b.go(-6.7, 76.0); b.face(Vector3(0, 12, 0)); await b.shot("02_window")
	b.check(b.p().global_position.y > 19.8, "climbed out of the cellar")
	await b.go(-3.6, 75.4); await b.go(-2.2, 76.4)
	await b.use(tb(-124, -56, 18), "loose hill"); await b.wait(0.6); b.face(Vector3(-124, 20, -56)); await b.shot("03_bell"); await b.wait(2.5)
	if on: await west_trip(b, s)

func west_trip(b, s) -> void:
	await b.go(-6.5, 74.9); await b.go(-13, 74.9); await b.go(-24, 74.9); b.check(b.p().global_position.y < 15, "down the outside stairs")
	b.face(Vector3(0, 5, 0)); await b.shot("04_shore")
	await b.go(-60, 52); await b.go(-73.5, 39.2); await b.go(-78.6, 35.0)
	await b.use(s.out.west_piece.global_position, "west piece"); await b.shot("05_winding")
	b.check(Save.s.west == 1, "carrying the west ridge")
	await b.go(-73.5, 39.2); await b.go(-60, 52); await b.go(-25, 74.9); await b.go(-12, 74.9); await b.go(-6.5, 74.9); await b.go(-2.2, 77.2)
	await b.use(tb(-104, -2, 6), "set west ridge"); b.check(Save.s.west == 2, "west ridge fitted")
	await b.wait(3.5)
	await b.use(tb(-104, -2, 4), "lower west ridge"); b.check(Save.s.wlevel == 0, "one pull is enough")
	b.face(Vector3(-124, 12, -56))
	for k in 7: await b.wait(1.2); await b.shot("06_fall%d" % k)
	b.check(s.real.fall > 0.9, "the bell tower comes down")
	b.face(Vector3(-100, 4, -12)); await b.shot("06_pour")
	await b.wait(2); b.face(Vector3(-124, 6, -56)); await b.shot("06_birds"); await b.until(func(): return not s.moving(), 45, "the west ridge comes to rest")
	b.face(Vector3(-40, 0, 0)); await b.wait(3); await b.shot("06_drain")
	await b.until(func(): return s.real.water_y < -1.9, 20, "the Hollow drains")
	b.face(tb(-104, -2, 4)); await b.wait(0.4)
	b.check(s.west_prompt() == "" and b.p().target == null or b.p().target.get_meta("prompt").call() == "", "the west ridge has nothing more to offer")
	b.p().do_use("act"); await b.wait(0.5); b.check(Save.s.wlevel == 0, "and cannot be raised again")

func east(b, s) -> void:
	b.p().look_dir(0, 0)
	await b.go(-3.6, 79.6); await b.go(-3.6, 75); await b.go(-6.5, 74.9); await b.go(-13, 74.9); await b.go(-26, 74.9); await b.go(-26, 71); await b.go(-14, 71); await b.go(-14, 44)
	b.face(Vector3(10, 3, -10)); await b.shot("07_hollow")
	await b.go(-3, 18); b.face(Valley.at(0, -5, 2)); await b.shot("08_stones"); await b.go(18, 8); await b.go(56, -24); await b.go(73, -29.7); await b.go(77.5, -31.2)
	await pieces(b, s)
	await b.go(73, -29.7); await b.go(56, -24); await b.go(18, 8); await b.go(-3, 18); await b.go(-14, 44); await b.go(-14, 71); await b.go(-26, 71); await b.go(-26, 74.9); await b.go(-12, 74.9); await b.go(-6.5, 74.9)

func pieces(b, s) -> void:
	b.face(s.out.ridge_pieces[0].global_position); await b.shot("09_easthouse")
	var hut: Node3D = s.out.ridge_pieces[0].get_parent()
	for q in [Vector3(-1.6, 0, 1.0), Vector3(-1.6, 0, -1.0)]:
		var w: Vector3 = hut.to_global(q)
		await b.go(w.x, w.z)
		for i in 4:
			if Save.s.ridge[i] == 0 and s.out.ridge_pieces[i].global_position.distance_to(b.p().cam.global_position) < 2.9: await b.use(s.out.ridge_pieces[i].global_position + Vector3(0, 0.15, 0), "piece %d" % i)
	b.check(s.carried().size() == 4, "carrying four")
	var e: Node3D = s.out.ridge_pieces[0].get_parent()
	b.face(e.to_global(Vector3(0.6, 2.6, -3.6))); await b.shot("10_painting")

func ridges(b, s) -> void:
	if b.p().global_position.z > 80: await b.go(-3.4, 80)
	else: await b.go(-3.6, 75.5); await b.go(-3.4, 80)
	await b.go(-0.4, 79.2); b.face(tb(0, -120)); await b.shot("11_sockets"); b.face(Vector3(0, 16, -170)); await b.shot("11_skyline")
	# a wrong piece first
	while s.current() != "r3": s._next()
	await b.use(tb(-66, -130, 3), "wrong piece"); await b.shot("12_loose")
	b.check(s.loose[0] == 3 and Save.s.ridge[0] != 2, "a wrong piece lies loose")
	await b.use(tb(-66, -130, 3), "take it back"); b.check(s.loose[0] == -1, "taken back")
	for i in 4:
		while s.current() != "r%d" % i: s._next()
		await b.use(tb(Valley.X[i], -130, 3), "set ridge %d" % i); await b.wait(2.8)
		b.check(Save.s.ridge[i] == 2, "ridge %d fitted" % i)
	if b.part in ["full", "early"]: await stair(b, s)

func stair(b, s) -> void:
	for i in 4:
		var want := 3 - i
		while Save.s.level[i] != want:
			var up: bool = Save.s.level[i] < want
			await b.use(tb(Valley.X[i], -130, 3), "move ridge %d" % i, 1, "act" if up else "alt")
	await b.wait(1.5); b.check(s.lead.count(-1.0) == 1, "all four move together")
	for k in 3: await b.wait(3); b.face(Vector3(0, 18, -170)); await b.shot("12_moving%d" % k)
	await b.until(func(): return not s.moving(), 40, "the ridges come to rest"); b.check(s.real.lift == [3.0, 2.0, 1.0, 0.0], "a stair")
	b.face(Vector3(0, 22, -170)); await b.shot("13_stair"); b.face(tb(0, -60)); await b.shot("14_table")
	if b.part == "early":
		await cross(b); await b.go(70, -52); await b.go(70, -72); return
	await b.go(-3.4, 80); await b.go(-3.6, 75); await b.go(-6.5, 74.9); await b.go(-13, 74.9); await b.go(-26, 74.9); await b.go(-26, 71); await b.go(-14, 71); await b.go(-14, 44); await b.go(-3, 18); await b.go(18, 8); await b.go(56, -24); await b.go(70, -52); await b.go(70, -72)

func deep(b, s) -> void:
	await b.go(66, -78); await b.go(66, -110)
	for i in [3, 2, 1]:
		var x: float = Valley.X[i]
		await b.go(x - 4, -110); await b.go(x - 21, -110)
		if i == 3: b.face(Vector3(-60, 34, -110)); await b.shot("15_gangway")
		await b.go(x - 24, -113.5); await b.go(x - 29, -126); await b.go(x - 39, -138); await b.go(x - 44, -136); await b.go(x - 44, -112)
	b.check(b.p().global_position.y > 32, "at the top of the stair")
	b.face(Vector3(10, 8, 40)); await b.shot("16_high_view")
	await b.go(-70, -110); await b.go(-85, -110); b.face(Vector3(-98, 36, -110)); await b.shot("17_door")
	await b.go(-97.4, -110)
	await b.use(Vector3(-95.6, 34.5, -110), "lift"); await b.wait(4); await b.shot("18_shaft")
	await b.until(func(): return not s.works.shaft.moving(), 20, "lift arrives")
	b.check(b.p().global_position.y < -43, "at the bottom"); b.check(Save.s.below, "the ridges are done with"); await b.shot("18b_foot")
	if b.part in ["full", "early"]: await hall(b, s)

func hall(b, s) -> void:
	await b.go(-98, -101); await b.go(-94, -97); b.face(Vector3(-20, -42, -23)); await b.shot("19_passage")
	await b.go(-17, -20); await b.go(-11, -12); b.face(Vector3(0, -30, 33)); await b.shot("20_hall")
	b.face(Vector3(33, -41, 9)); await b.shot("21_lines")
	# a wrong one first
	await line(b, s, 0, 2); b.check(not Save.s.hooks[0] and s.works.held == -1, "wrong line is spat out")
	for i in 4: await line(b, s, i, i)
	b.check(Save.s.hooks == [true, true, true, true], "all four lines on")
	b.face(Vector3(0, -30, 33)); await b.wait(2); await b.shot("22_drum")
	await b.until(func(): return Save.s.core == 1 and not s.busy, 20, "centre piece released")
	if b.part in ["full", "early"]: await leave(b, s)

func leave(b, s) -> void:
	await b.go(1.6, 2); await b.go(0, 4.4); b.face(Vector3(0, -42.7, 6)); await b.shot("23_core")
	await b.use(Vector3(0, -42.6, 6), "centre piece"); b.check(Save.s.core == 2, "carrying the centre piece")
	await b.go(-3, 1); await b.go(-15, 4); await b.go(-22, 9); await b.go(-23.5, 28); await b.go(-20.5, 45); await b.go(5, 48); await b.go(5, 81)
	await b.use(Vector3(3.5, -43, 82.9), "call the lift"); await b.until(func(): return not s.shop.lift.moving(), 20, "lift comes down"); await b.go(5, 86)
	await b.use(Vector3(6.4, -43, 86), "lift up"); await b.until(func(): return not s.shop.lift.moving(), 20, "lift arrives")
	b.check(b.p().global_position.y > 14.4, "back in the cellar"); await b.shot("24_cellar")
	await b.go(5, 81.5); await b.go(-3.5, 84); await b.go(-3.5, 87.2); await b.go(-6.7, 87.5); await b.go(-6.7, 76.0); await b.go(-3.6, 75.2); await b.go(-3.4, 80)

func line(b, s, id: int, sock: int) -> void:
	var z: float = 3.9 + s.works.ORDER.find(id) * 3.4
	await b.go(20, 8.8); await b.go(30.2, z); await b.use(Vector3(33.2, -42.4, z), "line %d" % id)
	var p: Vector3 = s.works._socket(sock)
	await b.go(20, 8.8); await b.go(p.x, 10.6); await b.use(p, "socket %d" % sock); await b.wait(3.4)

func reveal(b, s) -> void:
	await b.go(-2.4, 81); await b.go(-0.3, 79.3)
	b.face(tb(0, -30)); await b.shot("30_before")
	await b.use(tb(0, -5), "set the centre piece"); b.check(s.revealed, "the reveal starts")
	b.face(Vector3(0, 30, -60))
	for k in 5: await b.wait(1.6); await b.shot("31_shed%d" % k)
	await b.shot("31_level")
	for k in 6:
		await b.wait(1.5); await b.shot("32_mid%d" % k); await b.wait(1.5); b.face(Vector3(0, 30 + k * 6, -60)); await b.shot("32_close%d" % k)
	b.face(tb(0, -40, 30)); await b.shot("33_fist_table")
	b.face(Vector3(0, 60, -60))
	await b.until(func(): return s.real.curl[0] > 0.999, 20, "closed"); await b.wait(3); await b.shot("34_closed")
	await b.until(func(): return s.haze < 0.001, 25, "opening"); await b.wait(9); b.face(Vector3(20, 40, -100)); await b.shot("35_open1")
	await b.wait(7); b.face(Vector3(590, 60, -800)); await b.shot("36_still"); b.face(Vector3(0, 45, -100)); await b.shot("37_open2")
	await b.until(func(): return s.walking, 40, "the door opens"); await b.until(func(): return s.ride.ready_, 20, "something comes up among the stones")
	b.check(not HUD.ending and Save.s.act == 1, "and there is no card"); b.face(Vector3(0, 12, -5)); await b.shot("38_beam")

## From the table to the ring of stones, on foot.
func walk(b, s) -> void:
	b.check(s.objective() != "", "a hint in the pause menu")
	b.p().look_dir(0, 0); await b.go(-0.4, 79.3); b.face(Vector3(0, 12, -5)); await b.shot("40_window"); b.face(tb(0, -5)); await b.shot("40_table")
	await b.go(-3.6, 79.6); await b.go(-3.6, 75); await b.go(-6.5, 74.9); await b.go(-13, 74.9); await b.go(-26, 74.9); b.face(Vector3(-10, 40, -80)); await b.shot("41_steps")
	await b.go(-26, 71); await b.go(-14, 71); await b.go(-14, 44); b.face(Vector3(0, 20, -40)); await b.shot("42_shore"); b.face(Vector3(0, 30, 200)); await b.shot("42_south")
	await b.go(-3, 18); b.face(Vector3(0, 3, -5)); await b.shot("43_stones"); await b.go(-0.5, -2.0); b.face(Vector3(0, 60, -100)); await b.shot("44_ring")

## Off the edge and back, and up against what the ridges turned out to be.
func fall(b, s) -> void:
	b.p().global_position = Vector3(108, 8, 0); await b.wait(5.0)
	b.check(b.p().global_position.y > 5.0 and b.p().is_on_floor(), "stepping off the edge brings you back")
	for i in 4:
		for off in [-12.0, 0.0, 12.0]:
			b.p().global_position = Valley.at(Valley.X[i] + off, -68, 0.3); b.p().velocity = Vector3.ZERO; b.p().look_dir(0, 0.1)
			b.p().bot_dir = Vector3(0, 0, -1); b.p().bot_fast = true
			var way := ""
			var low := 99.0
			for k in 20:
				await b.wait(0.25); low = minf(low, b.p().global_position.y)
				if k % 3 == 0: way += "(%.0f, %.1f, %.1f) " % [b.p().global_position.x, b.p().global_position.y, b.p().global_position.z]
				if k == 10 and off == 0.0: b.p().look_dir(0, 0.35); await b.shot("45_ridge%d" % i)
			b.p().bot_dir = Vector3.ZERO
			print("  ridge %d %+.0f: %s" % [i, off, way])
			b.check(low > 0.0 and b.p().global_position.z < 0.0, "ridge %d is solid %+.0f m from its middle" % [i, off])
	for z in [20.0, 30.0, 40.0]:
		b.p().global_position = Valley.at(-74, z, 0.3); b.p().velocity = Vector3.ZERO; b.p().look_dir(PI / 2, 0.2); b.p().bot_dir = Vector3(-1, 0, 0)
		var low := 99.0
		var way := ""
		for k in 16:
			await b.wait(0.25); low = minf(low, b.p().global_position.y)
			if k % 3 == 0: way += "(%.0f, %.1f, %.1f) " % [b.p().global_position.x, b.p().global_position.y, b.p().global_position.z]
		await b.shot("45_west%.0f" % z); b.p().bot_dir = Vector3.ZERO
		print("  west ridge z %.0f, lowest %.1f: %s" % [z, low, way])
	await b.wait(4.0); b.check(b.p().is_on_floor(), "and never left falling")

func ride(b, s) -> void:
	await b.use(Vector3(0, s.ride._handle.global_position.y, -5), "the lever")
	b.check(s.ride.t >= 0.0 and not s.walking, "it starts")
	if s.ride.t < 0.0: return
	var out := 0.0
	var k := 0
	var n := 0; var off := 0.0
	var spin := 0.0
	var slack := 0.0
	var clear := Ride.clearance(s.real.bones)
	var last := 0.0; var worst := 0.0; var end := 0.0
	for i in range(1, 196):
		var at := Ride.BOARD + i * 0.25
		end = (Ride.path(at, false) * Ride.RING).distance_to(Ride.path(at - 0.25, false) * Ride.RING) / 0.25
		worst = maxf(worst, last - end); last = end
	b.check(worst < 0.3 and end > 15.0, "it never slows down, and is still doing %.0f m/s at the end" % end)
	b.check(clear > 5.0, "the hand fits through the opening, with %.0f m to spare" % clear)
	for i in range(1, 160):                                  # neither arm may come away from its hand or its shoulder, or grow
		var hand := Ride.path(i / 3.0) * Ride.WRIST
		var e := Ride._elbow(0, hand)
		slack = maxf(slack, maxf(absf(hand.distance_to(e[0]) - Ride.LONG[0]), absf(Ride.JOINT[0].distance_to(e[0]) - Ride.LONG[1])))
	b.check(slack < 1.0, "the arm reaches from shoulder to hand all the way without stretching")
	for i in 7:                                              # the console going down, as one
		while s.ride.t < 1.4 + i * 0.85: await b.wait(0.05)
		b.p().velocity = Vector3.ZERO; b.face(Vector3(0, 0.2, -5)); await b.shot("49_sink%d" % i)
	var on: Node = s
	while is_instance_valid(on) and b.get_tree().current_scene == on and s.ride.t < Ride.BOARD + Ride.SWING + Ride.ENTER:
		if s.ride.t >= Ride.entry() - 1.0 + n:                 # the fade, second by second
			var want_dark := clampf((s.ride.t - Ride.entry()) / (Ride.BOARD + Ride.SWING + Ride.ENTER - Ride.entry()), 0.0, 1.0)
			off = maxf(off, absf(HUD._fade.color.a - want_dark))
			b.p().bot_dir = Vector3.ZERO; b.p().look_dir(-PI / 2, 0.25); await b.shot("53_fade%d" % n); n += 1
			if not is_instance_valid(on): break
		var want: float = k * 3.0
		if s.ride.t >= want:
			b.p().bot_dir = Vector3.ZERO; b.p().look_dir(0, 0.12); await b.shot("50_ride%02d" % k)
			if k % 2 == 0: b.p().look_dir(-PI / 2, 0.25); await b.shot("51_east%02d" % k)
			if k in [7, 8, 9, 10, 11, 13, 15]: b.p().look_dir(-PI / 2 - 0.15, 0.75); await b.shot("51_up%02d" % k)
			if k in [5, 7, 9, 11, 13, 15, 17]: b.p().look_dir(PI / 2, 0.25); await b.shot("51_west%02d" % k); b.p().look_dir(PI, 0.2); await b.shot("51_south%02d" % k)
			k += 1
		spin += 0.9
		b.p().bot_dir = Vector3(cos(spin * 0.13), 0, sin(spin * 0.13)); b.p().bot_fast = true      # running at the railings all the way round, and jumping
		if b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
		await b.wait(0.12)
		if is_instance_valid(on) and is_instance_valid(b.p()): out = maxf(out, Vector2(b.p().global_position.x, b.p().global_position.z + 5.0).length())
	b.check(out > 5.0 and out < 7.0, "the railings hold (%.1f m)" % out)
	b.check(k >= 17, "the whole way was seen")
	b.check(n >= 7 and off < 0.02, "it goes dark evenly from %.1f s, as the hand goes in" % Ride.entry())
	await b.until(func(): return b.get_tree().current_scene and b.get_tree().current_scene.scene_file_path == "res://act_two/act_two.tscn", 15, "it ends in act two")
	await b.wait(5.0); await b.shot("52_act_two")
	b.check(Save.s.act == 2 and Save.s.stop == -1, "and that is what is saved")

## How smoothly the ride runs, at its own speed and with no pictures taken: run it with SPEED=1.
func smooth(b, s) -> void:
	await b.use(Vector3(0, s.ride._handle.global_position.y, -5), "the lever")
	var all := {}
	var last := Time.get_ticks_usec()
	while is_instance_valid(s) and s.ride.t < Ride.BOARD + Ride.SWING + Ride.ENTER - 0.5:
		b.p().look_dir(-PI / 2 * smoothstep(5.0, 20.0, s.ride.t), 0.3)
		await b.get_tree().process_frame
		var now := Time.get_ticks_usec()
		var k := int(s.ride.t / 5.0)
		if not all.has(k): all[k] = []
		all[k].append((now - last) / 1000.0); last = now
	for k in all:
		var q: Array = all[k]; var sum := 0.0
		for d in q: sum += d
		print("  PACE %2d-%2d s: %.0f fps, slowest frame %.0f ms" % [k * 5, k * 5 + 5, 1000.0 * q.size() / sum, q.max()])
	b.check(true, "measured")

## Looking south from every high place there is: neither the end of the arm nor the body may show.
func hidden(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true; b.check(not s.ride.giant.visible, "the body is not there yet")
	var k := 0
	for q in [Vector3(-14, 2, 44), Vector3(0, 3, -5), Vector3(-73, 13, 39), Vector3(70, 12, -72), Vector3(0, 60, -130), Vector3(60, 50, -130), Vector3(-90, 45, -10), Vector3(-26, 16, 73)]:
		b.p().global_position = q; b.face(Vector3(0, 10, 300)); await b.wait(1.0); await b.shot("hd%d" % k); k += 1

## Places the start menu could look out from. Six square pictures each, one for every side of a box round the camera.
## views_menu takes only the chosen one, for tests/bake_menu.gd. Run with EXTRA="--look=new --size=2048x2048". The height is above the ground, or above the lake where that is higher.
const VIEWS := {"lake": [0, 10, 2.0], "lake_high": [0, 25, 15.0], "shore": [-34, 64, 2.2], "workshop": [0, 79.3, 0.0], "east": [62, -18, 3.0], "bell": [-108, -40, 3.0], "ridge": [-66, -110, 2.5]}
func views(b, s, which: Array) -> void:
	var p: Player = b.p()
	p.set_physics_process(false); p.frozen = true; HUD.hide()
	for n in p.find_children("*", "MeshInstance3D", true, false): n.hide()      # no shadow of a player
	p.cam.fov = 90; p.rotation = Vector3.ZERO
	await b.wait(4.0)
	for k in which:
		var v: Array = VIEWS[k]
		var y := 21.65
		if k != "workshop":
			var q := PhysicsRayQueryParameters3D.create(Vector3(v[0], 150, v[1]), Vector3(v[0], -60, v[1]), 1)
			var hit: Dictionary = p.get_world_3d().direct_space_state.intersect_ray(q)
			b.check(not hit.is_empty(), "%s: there is ground below" % k)
			y = maxf(hit.position.y if hit else 0.0, Valley.WATER) + v[2]
		p.global_position = Vector3(v[0], y - p.cam.position.y, v[1]); print("  view  ", k, "  ", p.cam.global_position)
		await b.wait(3.0)
		for f in [["n", 0.0, 0.0], ["w", PI / 2, 0.0], ["s", PI, 0.0], ["e", -PI / 2, 0.0], ["u", 0.0, PI / 2], ["d", 0.0, -PI / 2]]:
			p.rotation.y = f[1]; p.cam.rotation.x = f[2]
			await b.wait(0.7); await b.shot("view_%s_%s" % [k, f[0]])

## The body by itself, from in front, with the haze gone. For judging its shape.
func body(b, s) -> void:
	b.check(true, "pictures"); b.p().set_physics_process(false); b.p().frozen = true
	s.ride.giant.show(); s.ride._veil.set_shader_parameter("power", 0.0); s.ride._wisps.set_shader_parameter("power", 0.0)
	s.ride._inside.set_shader_parameter("inside", 1.0); s.ride.light(1.0, 1.0, 1.0)
	for m in s.ride._hazy: m.set_shader_parameter("thick", 0.0001)
	for m in s.ride._limbs: m.set_shader_parameter("gone", 0.0)
	var k := 0
	for q in [[Vector3(150, 300, -500), Vector3(150, 380, 1000)], [Vector3(150, 160, 450), Vector3(150, 230, 1000)], [Vector3(-700, 500, 0), Vector3(150, 350, 1000)], [Vector3(1000, 300, -500), Vector3(300, 200, 800)]]:
		b.p().global_position = q[0]; b.face(q[1]); await b.wait(1.0); await b.shot("body%d" % k); k += 1
	b.p().global_position = Vector3(150, 330, 100); b.face(Vector3(150, 430, 1000)); await b.wait(1.0)
	for i in 4: s.ride.light(1.0, 1.0, i * 0.8); await b.wait(0.2); await b.shot("beat%d" % i)      # one pulse, on its way in

func look(b, s) -> void:
	b.check(true, "looking")
	var q: Array = {"look1": [[Vector3(0, 21.65, 80), Vector3(0, 14, -60)], [Vector3(-24, 16, 72), Vector3(-60, 6, -20)], [Vector3(60, 90, 130), Vector3(-20, 0, -80)], [Vector3(-2.6, 21.9, 79.8), Vector3(0, 20.9, 76.6)], [Vector3(-60, 13, 60), Vector3(20, 14, 70)], [Vector3(0, 230, 40), Vector3(0, 0, -60)], [Vector3(0.1, 21.65, 75.0), Vector3(0, 20.85, 76.7)]],
		"look2": [[Vector3(-14, 3, 40), Vector3(10, 3, -30)], [Vector3(-3, 3, 14), Vector3(40, 6, -30)], [Vector3(77.5, 13.2, -31.2), Vector3(82.5, 12.6, -35.5)], [Vector3(1.6, 21.5, 88.9), Vector3(1.6, 21.5, 90.3)], [Vector3(40, 16, -72), Vector3(10, 16, -130)]],
		"look4": [[Vector3(66, 12, -92), Vector3(-90, 30, -110)], [Vector3(-66, 36, -110), Vector3(0, 10, 60)], [Vector3(-11, -41, -10), Vector3(6, -30, 40)], [Vector3(0, 21.65, 73), Vector3(-20, 22, -140)]],
		"look5": []}[b.part]
	b.p().set_physics_process(false); b.p().frozen = true
	for k in q.size():
		b.p().global_position = q[k][0] - Vector3(0, 1.65, 0); b.face(q[k][1]); await b.wait(1.2); await b.shot("%s_%d" % [b.part, k])
	if b.part == "look5":
		for c in [0.0, 0.3, 0.6, 1.0]:
			for i in 4: s.real.curl[i] = c
			s.real.fold = c; s.real.shed = c
			b.p().global_position = Vector3(0, 20, 79.3); b.face(Vector3(0, 45, -60)); await b.wait(0.6); await b.shot("curl%d" % int(c * 10))
		b.p().global_position = Vector3(170, 100, 190); b.face(Vector3(0, 30, -40)); await b.wait(0.6); await b.shot("curl_side")

## Edges: stepping off, and water that must never trap anyone.
func rough(b, s) -> void:
	Save.s.west = 2; Save.s.wlevel = 0; s._from_save()
	b.check(s.real.fall == 1.0, "a saved game remembers the fallen tower")
	b.p().global_position = Vector3(108, 8, 0); await b.wait(3)
	b.check(b.p().global_position.y > 5 and b.p().is_on_floor(), "stepping off the edge brings you back")

## Frame times with no screenshots in the way. Use with --disable-vsync.
func bench(b, s) -> void:
	if "--big" in OS.get_cmdline_user_args(): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN); await b.wait(1.5)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; print("  screen size ", DisplayServer.screen_get_size(), " ", DisplayServer.screen_get_refresh_rate(), " Hz, window ", DisplayServer.window_get_size())
	b.check(true, "measuring")
	b.p().set_physics_process(false); b.p().frozen = true
	for q in [["window", Vector3(0, 20, 79.3), Vector3(0, 14, -60), 0.0], ["shore", Vector3(-24, 14.3, 72), Vector3(0, 5, -20), 0.0], ["high view", Vector3(-66, 35, -110), Vector3(0, 10, 60), 0.0],
			["deep works", Vector3(-11, -43.9, -10), Vector3(6, -30, 40), 0.0], ["cellar", Vector3(1.0, 14.65, 80.5), Vector3(-4.9, 16.9, 73), 0.0], ["closed", Vector3(0, 20, 79.3), Vector3(0, 60, -60), 1.0]]:
		for i in 4: s.real.curl[i] = q[3]
		s.real.fold = q[3]; s.real.shed = q[3]; s.dust.emitting = q[3] > 0.0
		b.p().global_position = q[1]; b.face(q[2])
		await b.wait(1.5)
		var a := []
		var last := Time.get_ticks_usec()
		for k in 400:
			await b.get_tree().process_frame
			var now := Time.get_ticks_usec()
			a.append(now - last); last = now
		a.sort()
		print("  bench %-11s median %d fps, slowest 1%% %d fps, %.1fM triangles" % [q[0], 1000000 / a[200], 1000000 / a[395], Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])

## Going back and forth between the two looks must leave everything as it was.
func switch(b, s) -> void:
	b.p().global_position = Vector3(0, 20.1, 79.3); b.face(Vector3(0, 16, -170)); await b.wait(1)
	var was: bool = s.look.on
	var sums := []
	for k in 4:
		await b.key(KEY_F2); await b.wait(1.5)
		b.check(s.look.on != was, "F2 switches, %d" % (k + 1)); was = s.look.on
		await RenderingServer.frame_post_draw
		var im: Image = b.get_viewport().get_texture().get_image()
		im.resize(16, 9, Image.INTERPOLATE_LANCZOS)
		sums.append(im)
		await b.shot("sw%d" % k)
	for q in [[0, 2], [1, 3], [0, 1]]:
		var d := 0.0
		for y in 9:
			for x in 16: d += absf(sums[q[0]].get_pixel(x, y).get_luminance() - sums[q[1]].get_pixel(x, y).get_luminance()) / 144.0
		b.check(d < 0.02 if q[1] - q[0] == 2 else d > 0.02, "looks %d and %d %s (%.3f)" % [q[0], q[1], "match" if q[1] - q[0] == 2 else "differ", d])

## Tries every step a player could take underground, looking for a way out of the world.
func holes(b, s) -> void:
	for i in 4: Save.s.hooks[i] = true
	Save.s.core = 1; s._from_save()
	b.p().frozen = true
	await b.wait(0.5)
	for q in [["landing and passage", Vector3(-98, -43.95, -101), AABB(Vector3(-112, -60, -112), Vector3(100, 40, 96))], ["hall", Vector3(-11, -43.95, -9), AABB(Vector3(-50, -60, -40), Vector3(100, 40, 135))],
			["cellar", Vector3(1, 14.65, 78), AABB(Vector3(-20, 10, 60), Vector3(40, 9, 40))], ["workshop", Vector3(3.4, 20.05, 81), AABB(Vector3(-11, 13, 60), Vector3(24, 12, 40)), 8.0]]:
		var r: Dictionary = Hunt.holes(b, q[1], q[2], q[3] if q.size() > 3 else 3.0)
		b.check(r.steps > 300 and r.holes.is_empty(), "%s: %d steps tried, %d lead out of the world %s" % [q[0], r.steps, r.holes.size(), str(r.holes.slice(0, 4))])

const Hunt := preload("res://tests/hunt.gd")
const SPOTS := [[Vector3(0, 21.65, 80), Vector3(0, 14, -60)], [Vector3(5, 21.6, 82), Vector3(-3, 20.5, 74)], [Vector3(-4, 21.6, 76), Vector3(6, 22, 90)], [Vector3(-24, 16, 72), Vector3(-60, 6, -20)], [Vector3(-60, 13, 60), Vector3(20, 14, 70)], [Vector3(-14, 3, 40), Vector3(10, 3, -30)],
	[Vector3(66, 12, -92), Vector3(-90, 30, -110)], [Vector3(-85, 35.2, -110), Vector3(-98, 35, -110)], [Vector3(-98, -42.3, -103), Vector3(-90, -43, -93)], [Vector3(-90, -42.3, -93), Vector3(-20, -42, -23)], [Vector3(-11, -42.3, -10), Vector3(6, -36, 40)], [Vector3(20, -42.3, 9), Vector3(33, -41, 9)], [Vector3(1, 16.3, 80), Vector3(-6, 16, 88)], [Vector3(77.5, 13, -31), Vector3(84, 12, -34)]]
func flick(b, s) -> void:
	var n: int = await Hunt.flicker(b, s, SPOTS, "fl")
	b.check(n < 1500, "flickering points in all views: %d" % n)

## Which effect makes a still picture shimmer? Camera fixed, time stopped, one effect off at a time.
func noise(b, s, high := false) -> void:
	var ov: Array = preload("res://tests/overlap.gd").run(s)
	print("  overlap ", ov.size(), " pairs of faces share a plane; largest ", ov.slice(0, 14).map(func(q): return [snappedf(q[0], 0.01), q[1].snapped(Vector3.ONE * 0.1), q[2], q[3]]))
	var e: Environment = s.env
	b.p().set_physics_process(false); b.p().frozen = true
	for q in ([SPOTS[6]] if high else [SPOTS[0], SPOTS[2], SPOTS[6], SPOTS[9], SPOTS[10]]):
		b.p().global_position = q[0] - Vector3(0, 1.65, 0); b.face(q[1])
		await b.wait(1.5)
		Engine.time_scale = 0.0
		for off in (["as played", "no turf", "no lawn"] if high else ["as played"]):
			for n in s.look.turf: n.layers = 0 if off == "no turf" else 1
			for l in s.look.lawns:
				for t in l.tiles: t[0].layers = 0 if off == "no lawn" else 1
			for w in 12: await b.get_tree().process_frame
			var ims := []
			for j in 5:
				b.p().global_position = q[0] - Vector3(0, 1.65, 0) + Vector3(0.0005, 0.0003, 0.0004) * j
				for w in 2: await b.get_tree().process_frame
				await RenderingServer.frame_post_draw
				ims.append(b.get_viewport().get_texture().get_image())
			var bad := 0
			for y in range(0, ims[0].get_height(), 3):
				for x in range(0, ims[0].get_width(), 3):
					var path := 0.0
					var a: float = ims[0].get_pixel(x, y).get_luminance()
					var l := a
					for im in ims.slice(1):
						var m: float = im.get_pixel(x, y).get_luminance()
						path += absf(m - l); l = m
					if path - absf(l - a) > 0.05: bad += 1       # goes back and forth, which plain movement does not
			print("  noise at ", q[0], " with ", off, ": ", bad); await b.shot("nz_%d_%s" % [SPOTS.find(q), off.left(5)])
		Engine.time_scale = 1.0
	b.check(true, "measured")

## The ways a player got stuck, on purpose.
func escape(b, s) -> void:
	for i in 4: Save.s.hooks[i] = true
	Save.s.core = 1; s._from_save()
	var ov: Array = preload("res://tests/overlap.gd").run(s)
	b.check(ov.is_empty(), "no two box faces share a plane (%d do) %s" % [ov.size(), str(ov.slice(0, 5))])
	# land that hangs into the underground rooms
	var rooms := [[Transform3D(Basis(), Vector3(-98, -41.8, -104)), Vector3(9, 3.6, 14)], [Transform3D(Basis.looking_at(Vector3(1, 0, 1).normalized()), Vector3(-98, -41.8, -101)) * Transform3D(Basis(), Vector3(0, 0, -58)), Vector3(4.6, 3.6, 116)], [Transform3D(Basis(), Vector3(0, -28, 18)), Vector3(66, 30, 66)], [Transform3D(Basis(), Vector3(-98, 0, -110)), Vector3(5.6, 80, 5.6)]]
	var hangs := {}
	for mi: MeshInstance3D in s.real.find_children("*", "MeshInstance3D", true, false):
		if not mi.material_override in [Valley.land, Valley.earth] or not mi.is_visible_in_tree(): continue
		var tri := mi.mesh.get_faces()
		for r in rooms.size():
			var to: Transform3D = rooms[r][0].affine_inverse() * mi.global_transform
			var h: Vector3 = rooms[r][1] / 2
			for k in range(0, tri.size(), 3):
				var a := to * tri[k]
				var c := to * tri[k + 1]
				var d := to * tri[k + 2]
				for q: Vector3 in [a, c, d, (a + c) / 2, (c + d) / 2, (a + d) / 2, (a + c + d) / 3]:
					if absf(q.x) < h.x and absf(q.y) < h.y and absf(q.z) < h.z: hangs[r] = hangs.get(r, 0) + 1
	b.check(hangs.is_empty(), "no hillside hangs into the rooms below %s" % str(hangs))
	# every lift can be called from both ends, by someone standing where a person can stand
	for l: Lift in [s.works.shaft, s.shop.lift]:
		for k in 2:
			l.t = 1.0 - k; l.goal = l.t; l._place()
			var post: Vector3 = l.posts[k]
			var seen := false
			for a in 24:
				var at := post + Vector3(cos(a * TAU / 24) * 1.7, -1.1, sin(a * TAU / 24) * 1.7)
				b.p().global_position = at + Vector3(0, 0.15, 0); b.p().velocity = Vector3.ZERO
				await b.get_tree().physics_frame
				if b.p().test_move(Transform3D(Basis(), at + Vector3(0, 0.1, 0)), Vector3(0, 0.01, 0)) or not b.p().test_move(Transform3D(Basis(), at + Vector3(0, 0.1, 0)), Vector3(0, -0.5, 0)): continue
				b.face(post); await b.wait(0.1)
				if b.p().target and "Call" in b.p().target.get_meta("prompt").call(): seen = true; break
			b.check(seen, "the lift can be called from the %s" % ["bottom", "top"][k])
			if seen:
				b.p().do_use("act"); await b.until(func(): return not l.moving(), 20, "and it comes")
func riding(b, s) -> void:
	for i in 4: Save.s.hooks[i] = true
	Save.s.core = 1; s._from_save()
	# jumping all the way down, and all the way up
	for way in [1.0, 0.0]:
		var l: Lift = s.works.shaft
		l.t = way; l.goal = way; l._place()
		b.p().global_position = Vector3(Works.TX, l.body.global_position.y + 0.05, Works.TZ + 0.6); b.p().velocity = Vector3.ZERO
		await b.wait(0.4); l.go()
		var most := -9.0
		var least := 9.0
		while l.moving():
			if b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
			await b.get_tree().physics_frame
			var rel: float = b.p().global_position.y - l.body.global_position.y
			most = maxf(most, rel); least = minf(least, rel)
		await b.wait(0.5)
		b.check(most < 1.3 and least > -0.3 and b.p().is_on_floor(), "jumping in the lift stays in the lift, %s (%.2f to %.2f)" % ["down" if way > 0.5 else "up", least, most])
	# falling out of the world below puts you back below
	for q in [Vector3(-98, -43.9, -100.5), Vector3(-11, -43.9, -9)]:
		b.p().global_position = q; b.p().velocity = Vector3.ZERO; await b.wait(0.6)
		b.p().global_position = Vector3(-60, -50, 10); await b.wait(1.0)
		b.check(b.p().global_position.y < -43 and b.p().global_position.y > -44.5 and b.p().is_on_floor(), "a fall below ends below, at %s" % b.p().global_position)

## Walks a line past the trees and looks for frames that change far more than their neighbours.
func pop(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	Engine.time_scale = 0.0
	var worst := 0.0
	var sum := 0.0
	var n := 0
	var old: PackedByteArray
	for run in [[Vector3(-70, 13, 100), Vector3(-1, 0, -0.25)], [Vector3(78, 14, -20), Vector3(0.1, 0, 1)]]:
		old = PackedByteArray()
		for k in 90:
			var at: Vector3 = run[0] + run[1] * k * 0.4
			at.y = maxf(Valley.height(at.x, at.z), 6.0) + 1.65
			b.p().global_position = at - Vector3(0, 1.65, 0); b.face(at + run[1] * 9)
			await b.get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im: Image = b.get_viewport().get_texture().get_image()
			im.resize(80, 45, Image.INTERPOLATE_BILINEAR); im.convert(Image.FORMAT_L8)
			var px := im.get_data()
			if old.size() > 0 and k > 3:
				var d := 0.0
				for i in px.size(): d += absf(px[i] - old[i])
				d /= px.size()
				worst = maxf(worst, d); sum += d; n += 1
			old = px
	Engine.time_scale = 1.0
	b.check(worst < sum / n * 3.0, "no sudden change on a walk past the trees (average %.2f, worst %.2f)" % [sum / n, worst])

func clues(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	for i in 4: Save.s.ridge[i] = 1
	Save.s.west = 1; Save.s.core = 0; s._from_save(); s._show_held()
	b.check(HUD._carry.get_child_count() == 7, "the list shows five pieces")
	var was: String = s.current()
	b.p().do_use("alt"); b.check(s.current() != was, "Q brings the next piece to hand")
	for q in [["cl_rim", Vector3(0.6, 21.9, 79.4), Vector3(0, 20.6, 76.5)], ["cl_floor", Vector3(3.9, 21.65, 76.6), Vector3(3.9, 20, 74.4)], ["cl_shelf", Vector3(4.5, 21.6, 82), Vector3(8.2, 21.9, 83.4)], ["cl_sign", Vector3(-22.2, 16.2, 74.9), Vector3(-25.2, 16.2, 71.6)],
			["cl_shore", Vector3(-60, 9.5, 20), Vector3(-90, 3, -12)], ["cl_gap", Vector3(-79, 11.5, 10), Vector3(-90, 4, -14)], ["cl_landing", Vector3(-98, -42.3, -104), Vector3(-92, -42.4, -94)]]:
		b.p().global_position = q[1] - Vector3(0, 1.65, 0); b.face(q[2]); await b.wait(1.0); await b.shot(q[0])
	Save.s.hooks = [true, true, true, true]; Save.s.core = 1; s._from_save(); await b.wait(1)
	b.check(float(s.works.shaft_of_light.material_override.get_shader_parameter("power")) > 0.5 and s.works.spot.light_energy > 10, "the beam is on")
	b.p().global_position = Vector3(3, -44, 10.8); b.face(Vector3(0, -42, 5)); await b.wait(1); await b.shot("cl_beacon")
	b.p().global_position = Vector3(-11, -44, -12); b.face(Vector3(0, -38, 20)); await b.wait(1); await b.shot("cl_hall")

## Pictures taken mid-stride, to see whether smoothing leaves trails.
func smear(b, s) -> void:
	b.check(true, "pictures")
	for taa in [false, true]:
		b.get_viewport().use_taa = taa
		b.p().global_position = Valley.at(-40, 74, 0.1); b.face(Vector3(-80, 14, 60)); await b.wait(0.6)
		b.p().bot_dir = Vector3(-0.9, 0, -0.45); b.p().bot_fast = true
		for k in 30:
			b.p().look_dir(b.p().rotation.y + 0.012, 0.0); await b.get_tree().process_frame
		await b.shot("sm%d" % int(taa)); b.p().bot_dir = Vector3.ZERO

## Close views of the land and the buildings, from where a person walks.
func craft(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	var views := [[Vector3(62, 13, -94), Vector3(40, 16, -150)], [Vector3(50, 12, -110), Vector3(22, 20, -118)], [Vector3(22, 20, -112), Vector3(22, 20, -170)], [Vector3(22, 27, -138), Vector3(22, 18, -175)], [Vector3(-22, 30, -116), Vector3(-66, 30, -150)], [Vector3(-66, 36.2, -120), Vector3(-66, 34, -170)], [Vector3(-86, 36, -112), Vector3(-50, 30, -140)], [Vector3(0, 13, -78), Vector3(-30, 22, -100)],
		[Vector3(-26, 3, 14), Vector3(-34, 2.5, 24)], [Vector3(-20, 3.4, 22), Vector3(-46, 3, 6)], [Vector3(20, 3, 6), Vector3(38, 4, 14)], [Vector3(-66, 36, -128), Vector3(-66, 44, -170)], [Vector3(-62, 13.5, 50), Vector3(-80, 13, 34)], [Vector3(68, 11, -24), Vector3(80, 11, -32)], [Vector3(-72, 36, -106), Vector3(-98, 40, -110)], [Vector3(-70, 14, 40), Vector3(-135, 16, -60)],
		[Vector3(-20, 12, -52), Vector3(20, 16, -90)], [Vector3(-60, 11, 58), Vector3(-80, 13, 34)], [Vector3(80, 13, -28), Vector3(80, 15, -36)], [Vector3(-104, 12, 6), Vector3(-124, 16, -58)], [Vector3(-34, 2.5, 25.5), Vector3(-36, 2.5, 19)], [Vector3(-12, 18, 62), Vector3(0, 12, -90)], [Vector3(22, 18, -132), Vector3(66, 14, -160)], [Vector3(-34, 5, 40), Vector3(-34, 2, 24)]]
	for k in views.size():
		b.p().global_position = views[k][0] - Vector3(0, 1.65, 0); b.face(views[k][1]); await b.wait(0.7); await b.shot("cr%02d" % k)

## The spools the lines wind on, at rest and paid out.
func spools(b, s) -> void:
	Save.s = Save.fresh(); Save.s.west = 2; Save.s.wlevel = 0; Save.s.ridge = [2, 2, 2, 2]; Save.s.level = [3, 2, 1, 0]; s._from_save()
	b.p().set_physics_process(false); b.p().frozen = true
	var h: Dictionary = s.works.hooks[1]
	var rest: float = h.spool.rotation.z
	b.p().global_position = Vector3(23, -43.6, h.home.z + 6); b.face(h.spool.global_position); await b.wait(2); await b.shot("sp_wall")
	b.p().global_position = Vector3(27.5, -39.5, h.home.z + 3); b.face(h.spool.global_position); await b.wait(1); await b.shot("sp_near")
	b.p().global_position = Vector3(20, -44, h.home.z); s.works.held = h.id; await b.wait(1)
	b.check(absf(h.spool.rotation.z - rest) > 1.0, "the spool turns as its line is pulled out")

## What is that? Hides one thing at a time and counts how much of the picture changes.
func who(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-104, 10.4, 6); b.face(Vector3(-124, 16, -58)); await b.wait(1.5)
	print("  ok state west ", Save.s.west, " wlevel ", Save.s.wlevel, " water_y ", s.real.water_y, " seen ", s.real.water.visible, " at4 ", s.at[4], " fall ", s.real.fall)
	b.p().global_position = Vector3(-92, 14, 24); b.face(Vector3(-122, 6, -50)); await b.wait(1); await b.shot("who0")
	var k := 1
	for n in [s.real.water, s.look.sea if s.look.sea is Node else null, s.real.around, s.real.thumb]:
		if n == null: continue
		n.visible = false; await b.wait(0.7); await b.shot("who%d" % k); n.visible = true; k += 1
	b.check(true, "looked")

## Where the time goes in one frame.
func cost(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-11, -43.9, -10); b.face(Vector3(6, -30, 40)); await b.wait(2)
	var vp: RID = b.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for q in [["as it is", func(): pass], ["game asleep", func(): s.set_process(false); s.set_physics_process(false)]]:
		q[1].call(); await b.wait(1)
		var t := Time.get_ticks_usec()
		for k in 150: await b.get_tree().process_frame
		print("  cost %-12s frame %.1f ms, script %.1f, physics %.1f, drawing cpu %.1f gpu %.1f, objects %d, triangles %dk" % [q[0], (Time.get_ticks_usec() - t) / 150000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000,
			RenderingServer.viewport_get_measured_render_time_cpu(vp), RenderingServer.viewport_get_measured_render_time_gpu(vp), Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	b.check(true, "measured")

## The bell tower coming down, from close by.
func topple(b, s) -> void:
	Save.s.west = 2; Save.s.wlevel = 3; s._from_save()
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-86, 10, -48); b.face(s.real.tower.global_position + Vector3(0, 7, 0)); await b.wait(1.5); await b.shot("tp0")
	s.west_use(1)
	for k in 7: await b.wait(1.0); b.face(s.real.tower.global_position + Vector3(0, 5, 0)); await b.shot("tp%d" % (k + 1))
	await b.until(func(): return not s.moving() and not s.toppling, 25, "it all comes to rest"); await b.shot("tp8")
	b.check(s.real.fall == 1.0, "the bell tower is down")

## Fixed points on the land, watched while the camera walks: light on them must not change because someone moved.
const WALKS := {"home": [Vector3(54, 0, -22), Vector3(20, 0, 7), Vector3(-6, 4, 28)], "north": [Vector3(0, 0, -14), Vector3(0, 0, -62), Vector3(-6, 10, -100)], "nw": [Vector3(-30, 0, -14), Vector3(-44, 0, -68), Vector3(-44, 8, -100)], "between": [Vector3(-44, 0, -56), Vector3(-44, 0, -76), Vector3(-60, 12, -120)],
	"ridge": [Vector3(-22, 1, -96), Vector3(-22, 1, -136), Vector3(-66, 26, -150)], "west": [Vector3(-10, 0, -10), Vector3(-60, 0, -10), Vector3(-90, 8, -14)]}
func steady(b, s, w: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	b.p().set_physics_process(false); b.p().frozen = true
	var e: Environment = s.env
	var L: DirectionalLight3D = s.sun
	var tests := {"as played": func(_v): pass}
	if "--why" in OS.get_cmdline_user_args():
		tests.merge({"no bounce": func(v): e.sdfgi_enabled = not v, "no ssil ssr": func(v): e.ssil_enabled = not v; e.ssr_enabled = not v, "no ssao": func(v): e.ssao_enabled = not v,
			"wide sun": func(v): L.light_angular_distance = 0.5 if v else 0.0, "no trees": func(v): for n in s.look.added: n.visible = not v,
			"no sun shadow": func(v): L.shadow_enabled = not v, "no blend": func(v): L.directional_shadow_blend_splits = not v})
	var space: PhysicsDirectSpaceState3D = s.real.get_world_3d().direct_space_state
	await b.wait(2.5)
	var q: Array = WALKS[w]
	var ats := []
	for k in 13:
		var at: Vector3 = q[0].lerp(q[1], k / 12.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 90, 0), at - Vector3(0, 60, 0), 1))
		ats.append(hit.position + Vector3(0, 1.65, 0) if hit else at + Vector3(0, 12, 0))
	var pts := []
	b.p().global_position = ats[6] - Vector3(0, 1.65, 0); b.face(q[2]); await b.wait(0.5)
	var cam: Camera3D = b.p().cam
	var vs: Vector2 = b.get_viewport().get_visible_rect().size
	for y in 24:
		for x in 40:
			var sc := Vector2((x + 0.5) / 40.0, (y + 0.5) / 24.0) * vs
			var o := cam.project_ray_origin(sc)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + cam.project_ray_normal(sc) * 400, 1))
			if hit: pts.append(hit.position + hit.normal * 0.15)
	s.look.extra.visible = false
	b.get_viewport().debug_draw = Viewport.DEBUG_DRAW_LIGHTING
	for n in s.look.added:
		if n in s.look.turf: n.layers = 0
	Engine.time_scale = 0.0
	var share := 0.0
	for t in tests:
		tests[t].call(true)
		if t == "as played":            # come from the workshop on foot, as a player would
			for f in 240: b.p().global_position = Vector3(0, 21, 70).lerp(ats[0] - Vector3(0, 1.65, 0), f / 239.0); b.face(q[2]); await b.get_tree().process_frame
		b.p().global_position = ats[0] - Vector3(0, 1.65, 0); b.face(q[2])
		for f in 120: await b.get_tree().process_frame
		var big := 0
		var last := {}
		var bad := 0
		var n := 0
		for k in ats.size():
			b.p().global_position = ats[k] - Vector3(0, 1.65, 0); b.face(q[2])
			for f in 40: await b.get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im: Image = b.get_viewport().get_texture().get_image()
			im.resize(im.get_width() / 5, im.get_height() / 5, Image.INTERPOLATE_LANCZOS)
			im.save_png("%s/act_one_st_%s_%s_%02d.png" % [b.shots, w, t.replace(" ", ""), k])
			for i in pts.size():
				if cam.is_position_behind(pts[i]): last.erase(i); continue
				var sc := cam.unproject_position(pts[i]) / vs
				if not Rect2(0.01, 0.01, 0.97, 0.97).has_point(sc) or space.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, pts[i], 1)): last.erase(i); continue
				var l := im.get_pixel(int(sc.x * im.get_width()), int(sc.y * im.get_height())).get_luminance()
				if last.has(i):
					n += 1
					if absf(l - last[i]) > 0.09: bad += 1
					if absf(l - last[i]) > 0.25: big += 1
				last[i] = l
		tests[t].call(false)
		print("  steady %-8s %-14s %4d of %5d changed (%.1f%%), %d a lot" % [w, t, bad, n, bad * 100.0 / maxi(n, 1), big])
		if t == "as played": share = bad * 100.0 / maxi(n, 1)
	Engine.time_scale = 1.0
	b.check(share < 4.0, "light on the land stays put on the walk %s (%.1f%%)" % [w, share])

## Do scattered stones and ferns keep their shadows? Compares each view with and without their distance fade.
func litter(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	await b.wait(2.0)
	var mats := {}
	for n in s.look.extra.find_children("*", "MultiMeshInstance3D", true, false):
		if n.material_override is BaseMaterial3D: mats[n.material_override] = n.material_override.distance_fade_mode
	print("  built-in fades in use: ", mats.size())
	var k := 0
	for q in [[Vector3(-20, 4, 4), Vector3(-30, 1, -10)], [Vector3(14, 6, -8), Vector3(26, 0, 4)], [Vector3(-66, 12, 56), Vector3(-72, 9, 44)], [Vector3(66, 13, 30), Vector3(70, 9, 40)]]:
		b.p().global_position = q[0] - Vector3(0, 1.65, 0); b.face(q[1]); await b.wait(1.2)
		Engine.time_scale = 0.0
		var ims := []
		for off in [false, true]:
			for m in mats: m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_DISABLED if off else mats[m]
			for f in 40: await b.get_tree().process_frame
			await b.shot("lt%d%s" % [k, "b" if off else "a"])
			var im: Image = b.get_viewport().get_texture().get_image()
			im.resize(320, 180, Image.INTERPOLATE_LANCZOS); ims.append(im)
		var bad := 0
		for y in 180:
			for x in 320: if absf(ims[0].get_pixel(x, y).get_luminance() - ims[1].get_pixel(x, y).get_luminance()) > 0.08: bad += 1
		b.check(bad < 60, "scattered things keep their shadows, view %d (%d points differ)" % [k, bad])
		Engine.time_scale = 1.0; k += 1

## The sides of the ridges, from the places a player sees them.
func flanks(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	var views := [[Vector3(-30, 3, -14), Vector3(-44, 14, -100)], [Vector3(-44, 12, -70), Vector3(-60, 18, -120)], [Vector3(0, 13, -66), Vector3(-20, 20, -110)], [Vector3(44, 13, -70), Vector3(26, 12, -120)],
		[Vector3(-22, 27.5, -112), Vector3(-66, 26, -135)], [Vector3(22, 19.5, -100), Vector3(-22, 14, -130)], [Vector3(0, 21.65, 73), Vector3(-5, 14, -90)], [Vector3(-66, 36, -118), Vector3(-66, 33, -170)], [Vector3(-44, 16, -128), Vector3(-26, 22, -134)], [Vector3(66, 12, -136), Vector3(66, 22, -157)], [Vector3(63.5, 12.4, -151), Vector3(59.4, 14, -157)]]
	for k in views.size():
		b.p().global_position = views[k][0] - Vector3(0, 1.65, 0); b.face(views[k][1]); await b.wait(0.9); await b.shot("fk%02d" % k)

## Runs and jumps at the front of every raised ridge from many angles: the only way up must be the stair.
func climb(b, s, only: int) -> void:
	var from := {}
	var far := []
	var up := 0
	var n := 0
	for i in [only]:
		for lv in [1, 2, 3]:
			if lv != 1 and i != 3: if lv == 3 and i != 0: continue
			Save.s.level[i] = lv; s.at[i] = float(lv); s.real.lift[i] = float(lv); s.real.apply()
			for k in 9:
				var x: float = Valley.X[i] + (k - 4) * 5.2
				var hit: Vector3 = Valley.at(x, -71, 0.4)
				if Valley.edge(x, -71) > -1.0: continue
				b.p().global_position = hit; b.p().velocity = Vector3.ZERO
				var aim := Vector3(Valley.X[i] + (k - 4) * 2.0, 0, -100)
				for f in int(7.0 * 120):
					var d: Vector3 = aim - b.p().global_position; d.y = 0
					if d.length() < 1.0 or b.p().global_position.z < -112: break
					b.p().bot_dir = d.normalized().rotated(Vector3.UP, 0.7 * sin(f * 0.02)); b.p().bot_fast = true
					if b.p().is_on_floor() and f % 30 == 0: b.p().velocity.y = Player.JUMP
					await b.get_tree().physics_frame
				n += 1
				far.append(b.p().global_position.z)
				var top: float = Valley.top(lv)
				if b.p().global_position.y > top - 4.5 and absf(b.p().global_position.x - Valley.X[i]) < 19 and b.p().global_position.z < -84: up += 1; from["%d level %d from %.0f" % [i, lv, x]] = b.p().global_position.snapped(Vector3.ONE * 0.1)
				b.p().bot_dir = Vector3.ZERO
	far.sort(); b.check(far[far.size() / 2] < -78.0, "the runs reach the rock (halfway one ends at z %.0f)" % far[far.size() / 2])
	b.check(n > 8 and up == 0, "%d runs at raised ridges, %d got up %s" % [n, up, str(from)])

## The far mountains, close up and in every direction, from on top of the ridges.
func peaks(b, s) -> void:
	b.check(true, "pictures")
	for m in ["grass_near", "grass_far"]: print("  ", m, " triangles ", load("res://act_one/assets/baked/%s.res" % m).get_faces().size() / 3)
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(22, 26, -120)
	for k in 8:
		var a := k * TAU / 8 + 0.4
		b.p().look_dir(a, 0.08); b.p().cam.fov = 30.0; await b.wait(0.8); await b.shot("pk%d" % k)
	b.p().cam.fov = 72.0

## Running home from the East House: a frame every couple of metres, as it is drawn.
func home(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	await b.wait(2.0)
	for k in 16:
		var at := Vector3(56, 0, -24).lerp(Vector3(6, 0, 16), k / 15.0)
		at.y = Valley.height(at.x, at.z)
		b.p().global_position = at; b.face(Vector3(-6, 4, 28)); b.p().cam.fov = 45.0
		await b.wait(0.5); await b.shot("hm%02d" % k)
	b.p().cam.fov = 72.0

## The narrow shadow a chimney throws on its own wall: it must look the same from far off as from near.
func eaves(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var L: DirectionalLight3D = s.sun
	var cam: Camera3D = b.p().cam
	var set_to := func(bias: float, blur: float, far: float, a: float, c: float, d: float) -> void:
		L.shadow_normal_bias = bias; L.shadow_blur = blur; L.directional_shadow_max_distance = far
		L.directional_shadow_split_1 = a / far; L.directional_shadow_split_2 = c / far; L.directional_shadow_split_3 = d / far
	var tests := {"as played": Callable()}
	if "--why" in OS.get_cmdline_user_args():
		var more := [{"40 80 180": set_to.bind(0.4, 1.0, 480.0, 40.0, 80.0, 180.0), "50 100 200": set_to.bind(0.4, 1.0, 480.0, 50.0, 100.0, 200.0)}, {"60 110 220": set_to.bind(0.4, 1.0, 480.0, 60.0, 110.0, 220.0), "50 soft": set_to.bind(0.4, 1.3, 480.0, 50.0, 100.0, 200.0)}, {"70 140 260": set_to.bind(0.3, 1.0, 480.0, 70.0, 140.0, 260.0), "50 no bias": set_to.bind(0.1, 1.0, 480.0, 50.0, 100.0, 200.0)}]
		tests = more[int(b.part.right(1))]
	await b.wait(2.5)
	s.look.extra.visible = false
	for n in s.look.added: n.visible = false
	b.get_viewport().debug_draw = Viewport.DEBUG_DRAW_LIGHTING
	Engine.time_scale = 0.0
	var space: PhysicsDirectSpaceState3D = s.real.get_world_3d().direct_space_state
	var to_sun: Vector3 = L.global_basis.z
	var spots := []           # [point, in shade]
	var hh := Valley.houses()
	for h in hh:
		var o := Valley.at(h[0], h[1])
		var bs := Basis(Vector3.UP, h[4])
		for y in [0.7, 1.0]:
			for x in [0.9, 1.0, 1.1, 1.9, 2.1]:
				var from: Vector3 = o + bs * Vector3(-h[2] * 0.2 + x, y, -h[3] / 2 - 3.0)
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + bs * Vector3(0, 0, 4), 1))
				if not hit or absf((bs.inverse() * (hit.position - o)).z + h[3] / 2 + 0.31) > 0.15: continue
				var p: Vector3 = hit.position + hit.normal * 0.03
				spots.append([p, not space.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + to_sun * 60, 1)).is_empty()])
	print("  points: ", spots.size(), ", in shade ", spots.filter(func(q): return q[1]).size())
	var step := 0.0
	for t in tests:
		var was := -1.0
		if tests[t].is_valid(): tests[t].call()
		var line := ""
		for d in [12.0, 20.0, 30.0, 45.0, 60.0, 80.0, 105.0]:
			var sum := [0.0, 0.0]
			var n := [0, 0]
			for h in [hh[1], hh[4], hh[6], hh[8], hh[12]]:
				var o := Valley.at(h[0], h[1], 1.0)
				cam.global_position = o + Vector3(0.45, 0.25, -1).normalized() * d; b.p().global_position += cam.global_position - Vector3(0, 1.65, 0) - b.p().global_position; cam.position = Vector3(0, 1.65, 0); b.face(o)
				for f in 14: await b.get_tree().process_frame
				await RenderingServer.frame_post_draw
				var im: Image = b.get_viewport().get_texture().get_image()
				var k: float = im.get_width() / b.get_viewport().get_visible_rect().size.x
				for q in spots:
					if q[0].distance_to(o) > 9.0 or space.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, q[0], 1)): continue
					var c := cam.unproject_position(q[0]) * k
					if not Rect2(1, 1, im.get_width() - 2, im.get_height() - 2).has_point(c): continue
					sum[int(q[1])] += im.get_pixelv(Vector2i(c)).get_luminance(); n[int(q[1])] += 1
			var r: float = (sum[1] / maxi(n[1], 1)) / maxf(sum[0] / maxi(n[0], 1), 0.001)
			line += " %4dm %.2f" % [d, r]
			if was > 0.0: step = maxf(step, r - was)
			was = r
		print("  shade against light, %-10s%s" % [t, line])
	Engine.time_scale = 1.0
	b.check(spots.size() > 20 and step < 0.08, "chimney shadows fade evenly with distance (biggest step %.2f)" % step)

## Runs last in every frame, when everything has moved.
class Watch extends Node:
	var game
	var id := 1
	var most := 0.0
	var was := Vector3.INF
	func _process(_dt: float) -> void:
		var h: Dictionary = game.works.hooks.filter(func(q): return q.id == id)[0]
		var at: Vector3 = game.player.cam.global_transform.affine_inverse() * h.node.global_position
		if was != Vector3.INF: most = maxf(most, at.distance_to(was))
		was = at

## The end of a line must sit still in the hand on a run, a turn and a stop.
func carry(b, s) -> void:
	b.p().global_position = Vector3(24, -43.9, 2); b.p().velocity = Vector3.ZERO; await b.wait(0.5)
	s.works.held = 1; await b.wait(1.5)
	var w := Watch.new()
	w.game = s; w.process_priority = 1000; s.add_child(w)
	var t := 0.0
	while t < 5.0:
		b.p().bot_dir = Vector3(-1, 0, 0) if t < 2.5 else (Vector3(0, 0, 1) if t < 4 else Vector3.ZERO); b.p().bot_fast = true
		b.p().look_dir(PI / 2 + t * 0.35, 0.0)
		await b.get_tree().process_frame
		t += b.get_process_delta_time()
	b.p().bot_dir = Vector3.ZERO
	b.check(w.most < 0.002, "a carried line keeps still in the hand (it moved up to %.1f mm from one frame to the next)" % (w.most * 1000))

## The lines: hanging, carried, put on right, and lit.
func ropes(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	Save.s.hooks = [false, false, false, false]; s._from_save()
	for q in [["wall", Vector3(23, -42.3, 9), Vector3(33, -40.5, 9)], ["near", Vector3(29.5, -41.6, 9), Vector3(33, -39.6, 11)]]:
		b.p().global_position = q[1] - Vector3(0, 1.65, 0); b.face(q[2]); await b.wait(1.0); await b.shot("rp_" + q[0])
	b.p().global_position = Vector3(14, -44, 6); b.face(Vector3(33, -41, 9)); s.works.held = 1; await b.wait(1.5); await b.shot("rp_held")
	s.works.held = -1
	Save.s.hooks = [true, false, true, false]; s.works.lit(0); s.works.lit(2); await b.wait(2.5)
	for q in [["floor", Vector3(-11, -42.3, -10), Vector3(4, -43, 12)], ["sockets", Vector3(4, -42.3, 3), Vector3(-1, -43.4, 13)], ["close", Vector3(5.5, -42.6, 9), Vector3(3, -43.3, 12.6)], ["side", Vector3(12, -42.3, 4), Vector3(28, -42.5, 9)]]:
		b.p().global_position = q[1] - Vector3(0, 1.65, 0); b.face(q[2]); await b.wait(0.8); await b.shot("rp_" + q[0])

## Getting on and off a lift before it has quite stopped, and never underneath one.
func hop(b, s, only: int) -> void:
	for i in 4: Save.s.hooks[i] = true
	Save.s.core = 1; s._from_save()
	for q in [[["shaft", s.works.shaft, Vector3(0, 0, 1), Vector3(1, 0, 0)], ["cellar", s.shop.lift, Vector3(0, 0, -1), Vector3(0, 0, -1)]][only % 2]]:
		var l: Lift = q[1]
		var mid := Vector3(l.position.x, 0, l.position.z)
		for up in ([false, true] if only < 2 else []):
			l.t = 0.0 if up else 1.0; l.goal = l.t; l._place()
			var face: Vector3 = q[3] if up else q[2]
			b.p().global_position = mid + face * (l.size * 0.5 - 0.9) + Vector3(0, l.body.position.y + 0.05, 0); b.p().velocity = Vector3.ZERO
			await b.wait(0.4); l.go()
			var early := -1.0
			while l.moving():
				var gap := absf(l.body.position.y - (l.hi if up else l.lo))
				if gap < (0.7 if up else 1.9):
					b.p().bot_dir = face; b.p().bot_fast = true
					if up and b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
				await b.get_tree().physics_frame
				if early < 0.0 and (b.p().global_position - mid).dot(face) > l.size * 0.5 + 0.6: early = gap; b.p().bot_dir = Vector3.ZERO
			b.p().bot_dir = Vector3.ZERO; await b.wait(1.2)
			b.check(early > 0.2, "%s: off early at the %s, %.2f m to go" % [q[0], "top" if up else "bottom", early])
			b.check(absf(b.p().global_position.y - (l.hi if up else l.lo)) < 0.3, "%s: and standing on the floor" % q[0])
			# and on again just after it leaves
			b.p().global_position = mid + face * (l.size * 0.5 + 0.75) + Vector3(0, (l.hi if up else l.lo) + 0.05, 0); b.p().velocity = Vector3.ZERO; await b.wait(0.3)
			l.go(); b.p().bot_dir = -face; b.p().bot_fast = true
			if not up: b.p().velocity.y = Player.JUMP
			await b.wait(0.45); b.p().bot_dir = Vector3.ZERO
			await b.until(func(): return not l.moving(), 20, "%s: it goes" % q[0]); await b.wait(0.2)
			b.check(absf(b.p().global_position.y - (l.lo if up else l.hi)) < 0.3, "%s: jumped on as it left the %s, and rode it" % [q[0], "top" if up else "bottom"])
		# someone pushing at the opening the whole way must never end up under it, on its roof, or down the shaft
		for up in ([false, true] if only > 1 else []):
			var face: Vector3 = q[3] if up else q[2]
			var floor_y: float = l.hi if up else l.lo
			for toward in [true, false]:
				l.t = (0.0 if toward else 1.0) if up else (1.0 if toward else 0.0); l.goal = l.t; l._place()
				b.p().global_position = mid + face * (l.size * 0.5 + 1.0) + Vector3(0, floor_y + 0.05, 0); b.p().velocity = Vector3.ZERO
				await b.wait(0.2); l.go(); await b.wait(1.2 if not toward else 0.1)
				var bad := ""
				var f := 0
				while l.moving():
					f += 1
					b.p().bot_dir = -face; if f % 40 == 0 and b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
					await b.get_tree().physics_frame
					var rel: float = b.p().global_position.y - l.body.global_position.y
					var inside: bool = (b.p().global_position - mid).dot(face) < l.size * 0.5 - 0.1
					if inside and (rel < -0.4 or rel > 1.6) and bad == "": bad = "%.1f above the platform, platform %.1f from the floor" % [rel, l.body.position.y - floor_y]
				b.p().bot_dir = Vector3.ZERO; await b.wait(1.2)
				b.check(bad == "" and b.p().is_on_floor(), "%s: pushing at the %s while it %s is safe %s" % [q[0], "top" if up else "bottom", "comes" if toward else "leaves", bad])

func beam(b, s) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	for i in 4: Save.s.hooks[i] = true
	var k := 0
	for core in [0, 1]:
		Save.s.core = core; s._from_save(); await b.wait(2.0)
		for q in [[Vector3(-11, -42.3, -10), Vector3(0, -24, 14)], [Vector3(2, -42.3, 1), Vector3(0, -10, 6.0)], [Vector3(-14, -42.3, 10), Vector3(0, -38, 6)]]:
			b.p().global_position = q[0] - Vector3(0, 1.65, 0); b.face(q[1]); await b.wait(0.6); await b.shot("bm%d" % k); k += 1
	b.check(true, "pictures")

## The west ridge closing, from the window and from outside. Also: does it pass through the others?
func thumb(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	s.revealed = true
	s.real.fall = 1.0; s.real.shed = 1.0
	Valley.land.set_shader_parameter("mach", 0.5)
	var k := 0
	for c in [["close", 4.0], ["close", 6.0], ["close", 8.0], ["close", 10.0], ["close", 16.0], ["open", 14.5]]:      # as it goes in the game
		s.call(c[0] + "_at", c[1])
		b.p().cam.fov = 72.0
		b.p().global_position = Vector3(0, 20, 78.6); b.face(Vector3(-32, 50, -20)); await b.wait(0.5); await b.shot("th%d_in" % k)
		b.p().global_position = Vector3(-40, 120, 250); b.p().cam.fov = 50.0; b.face(Vector3(-20, 45, 0)); await b.wait(0.4); await b.shot("th%d_out" % k)
		if "--both" in OS.get_cmdline_user_args(): b.p().global_position = Vector3(-300, 90, 40); b.face(Vector3(-30, 45, 0)); await b.wait(0.4); await b.shot("th%d_west" % k)
		k += 1
	b.p().cam.fov = 72.0
	b.p().global_position = Vector3(40, 60, -80); b.p().cam.fov = 20.0; b.face(Vector3(590, 40, -800)); await b.wait(0.4); await b.shot("th_far")

## How far off grass can be seen, and how it thins.
func meadow(b, s) -> void:
	b.check(true, "pictures")
	b.p().set_physics_process(false); b.p().frozen = true
	var k := 0
	for q in [[Vector3(-60, 0, 90), Vector3(0, 0, -0.9)], [Vector3(-40, 0, 74), Vector3(-1, 0, -0.6)], [Vector3(66, 13, -100), Vector3(-0.4, -0.05, -1)], [Vector3(-66, 36, -108), Vector3(1, -0.2, 0.3)]]:
		var at: Vector3 = q[0] if q[0].y > 0 else Valley.at(q[0].x, q[0].z, 1.65)
		b.p().global_position = at - Vector3(0, 1.65, 0); b.face(at + q[1] * 20 - Vector3(0, 1.5, 0)); await b.wait(0.8); await b.shot("md%d" % k); k += 1

## A lift at rest below must show its own floor, not the one underneath. Looks at it from inside and from the doorway.
func sill(b, s, only: int) -> void:
	for i in 4: Save.s.hooks[i] = true
	Save.s.core = 1; s._from_save()
	b.p().set_physics_process(false); b.p().frozen = true
	var l: Lift = [s.works.shaft, s.shop.lift][only]
	if "--sunk" in OS.get_cmdline_user_args(): l.lo -= Lift.SILL          # as it was: the check must fail
	l.t = 0.0; l.goal = 0.0; l._place()
	var plate: MeshInstance3D = l.body.find_children("*", "MeshInstance3D", true, false)[0]
	var top: float = plate.global_position.y + plate.mesh.size.y / 2
	var over := 0
	for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if mi == plate or l.body.is_ancestor_of(mi) or not mi.is_visible_in_tree() or mi.mesh == null: continue
		var tri := PackedVector3Array()
		if not (mi.global_transform * mi.get_aabb()).intersects(AABB(l.body.global_position - Vector3(1.5, 0.3, 1.5), Vector3(3, 0.6, 3))): continue
		tri = mi.mesh.get_faces()
		for k in range(0, tri.size(), 3):
			var hit = Geometry3D.segment_intersects_triangle(l.body.global_position + Vector3(0.7, 1.0, 0.4), l.body.global_position + Vector3(0.7, -1.0, 0.4), mi.global_transform * tri[k], mi.global_transform * tri[k + 1], mi.global_transform * tri[k + 2])
			if hit != null and hit.y > top - 0.01: over += 1; print("  over it: ", mi.get_path(), " at ", hit.y, " plate ", top)
	b.check(over == 0, "nothing covers the floor of the %s when it is down" % ["tower lift", "cellar lift"][only])
	var out: Vector3 = [Vector3(0, 0, 1), Vector3(0, 0, -1)][only]
	b.p().global_position = l.body.global_position + out * (l.size * 0.5 + 2.5); b.face(l.body.global_position); await b.wait(1.0); await b.shot("sill%d_out" % only)
	b.p().global_position = l.body.global_position + Vector3(0.6, 0, 0.6); b.face(l.body.global_position - out * 1.0); await b.wait(0.6); await b.shot("sill%d_in" % only)

## Does the west ridge pass through any other while they close and open? Metres of overlap, moment by moment.
func fist(b, s) -> void:
	s.revealed = true; s.set_process(false)
	var worst := {}
	var hut := 0.0
	var ground := Valley.height(-80, 34)
	var pts := []
	for q in s.real.bones:
		if q[3] != 4: continue
		var v: PackedVector3Array = q[0].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var few := PackedVector3Array()
		for k in range(0, v.size(), 11): few.append(v[k])
		pts.append([q[0], few])
	for way in ["close", "open"]:
		for k in 61:
			var t: float = k / 60.0 * s.CLENCH[way]
			s.call(way + "_at", t)
			s.real.apply()
			var line := {}
			for p in pts:
				for v in p[1]:
					var g: Vector3 = p[0].global_transform * v
					hut = maxf(hut, minf(minf(4.7 - absf(g.x + 80), 4.7 - absf(g.z - 34)), minf(g.y - ground, ground + 6.5 - g.y)))
				for q in s.real.bones:
					if q[3] == 4: continue
					var to: Transform3D = q[0].global_transform.affine_inverse() * p[0].global_transform
					var w: float = q[1]
					var deep := 0.0
					for v in p[1]:
						var x: Vector3 = to * v
						if x.z > 0.0 or x.z < -q[2]: continue
						var r := Valley._rad(-x.z, q[2])
						if r < 0.05: continue
						deep = maxf(deep, (1.0 - Vector2(x.x / (Valley.RX * w * r), (x.y + Valley.RY * w) / (Valley.RY * w * r)).length()) * Valley.RY * w * r)
					if deep > 0.0: line[q[3]] = maxf(line.get(q[3], 0.0), deep)
			for i in line: worst["%s %d" % [way, i]] = maxf(worst.get("%s %d" % [way, i], 0.0), line[i])
			if k % 4 == 0: print("  %-5s %4.1fs curl %s fold %.2f  overlap %s" % [way, t, s.real.curl.map(func(c): return snappedf(c, 0.01)), s.real.fold, str(line)])
	# when each is a tenth, half and nine tenths of the way round: they should follow one another closely, as one motion
	for way in ["close", "open"]:
		var turn := []
		for k in 201:
			s.call(way + "_at", k / 200.0 * s.CLENCH[way]); s.real.apply()
			var row := []
			for i in 4: row.append(s.real.ridges[i][0].rotation.x + s.real.ridges[i][1].rotation.x + s.real.ridges[i][2].rotation.x)
			row.append(Basis(s.real.thumb.basis))
			row.append(s.real.tip.rotation.x)
			turn.append(row)
		var when := []
		for i in 5:
			var go := []
			for k in 201:
				var a = turn[k]
				go.append(absf(a[i] - turn[0][i]) if i < 4 else (turn[0][4].get_rotation_quaternion().angle_to(a[4].get_rotation_quaternion()) + absf(a[5] - turn[0][5])))
			var at := []
			for share in [0.1, 0.5, 0.9]:
				for k in 201:
					if go[k] >= share * go[200]: at.append(k / 200.0 * s.CLENCH[way]); break
			when.append(at)
		print("  %s, seconds to a tenth, half, nine tenths: west ridge %s, others west to east %s" % [way, when[4], when.slice(0, 4)])
		for j in 3:
			var t: Array = when.map(func(q): return q[j]); t.sort()
			var gap := 0.0
			for i in 4: gap = maxf(gap, t[i + 1] - t[i])
			b.check(gap < 1.0, "%s: they follow each other closely (longest gap %.1f s, all within %.1f s)" % [way, gap, t[4] - t[0]])
		if way == "close": b.check(when[4][0] < when.slice(0, 4).map(func(q): return q[0]).min(), "the west ridge moves first")
	var most := 0.0
	for i in worst: most = maxf(most, worst[i])
	b.check(hut < 0.3, "the west ridge clears the winding house (%.1f m into it)" % hut)
	b.check(most < 2.5, "the west ridge clears the others, or only rests against them (most %.1f m) %s" % [most, str(worst)])

## The ridges answer until someone has ridden down the tower, and never again after that.
func lock(b, s) -> void:
	Save.s.below = false
	b.p().set_physics_process(false); b.p().frozen = true
	var free := func(): return range(4).all(func(i): return s.ridge_prompt(i) != "")
	b.p().global_position = Vector3(3.4, 20.1, 81); await b.wait(0.3)
	b.check(Save.s.level == [3, 2, 1, 0] and free.call(), "with the stair made they still answer")
	b.p().global_position = Vector3(Works.TX, Works.DOOR + 0.1, Works.TZ); await b.wait(0.3)
	b.check(not Save.s.below and free.call(), "and at the top of the tower")
	b.p().global_position = Vector3(Works.TX, Works.Y + 0.1, Works.TZ); await b.wait(0.3)
	b.check(Save.s.below, "not once someone is down")
	b.p().global_position = Vector3(3.4, 20.1, 81); await b.wait(0.3)
	b.check(range(4).all(func(i): return s.ridge_prompt(i) == "" and s.ridge_alt(i) == ""), "no prompt on any of them")
	for i in 4: s.ridge_use(i, 1); s.ridge_use(i, -1); s.ridge_use(i, -1)
	b.check(Save.s.level == [3, 2, 1, 0], "and nothing moves them")
	for q in [["hooks", [true, false, false, false], true], ["core", 1, true], ["place", "hall", true], ["place", "rim", false]]:
		Save.chapter(2); Save.s[q[0]] = q[1]; Save.s.below = true; Save.infer()
		b.check(Save.s.below == q[2], "an older save with %s %s %s" % [q[0], q[1], "is past them" if q[2] else "is not"])

## Falling off the land, anywhere, is only a fall. It must never count as having ridden down the tower, which retires the ridges for good.
func slip(b, s, west: bool) -> void:
	Save.s.west = 1; Save.s.ridge = [2, 2, 2, 2]; Save.s.place = "workshop"; s._from_save()
	var home := Vector3(3.4, 20.1, 81)
	var out := Vector3(Valley.TDIR.y, 0, -Valley.TDIR.x)          # away from the valley, across the west ridge
	var spots := []
	for t in range(0, 125, 14) if west else []: spots.append(["west ridge, %d along" % t, Valley.TROOT + Vector3(Valley.TDIR.x, 0, Valley.TDIR.y) * t + out * 14.0 + Vector3(0, 14, 0), out])
	for k in 0 if west else 16:
		var d := Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16))
		var r := 40.0
		while Valley.edge(d.x * r, d.z * r) < -1.0 and r < 200.0: r += 1.0
		spots.append(["rim, %d degrees" % int(k * 22.5), Valley.at(d.x * r, d.z * r, 3.0), d])
	var bad := []
	var mute := 0
	for q in spots:
		Save.s.below = false; Save.s.place = "workshop"; b.p().respawn = home
		b.p().global_position = q[1]; b.p().velocity = Vector3.ZERO; b.p().bot_dir = q[2]
		var low := 0.0
		var still := 0
		for k in 90:
			var was: Vector3 = b.p().global_position
			await b.wait(0.1)
			still = still + 1 if was.distance_to(b.p().global_position) < 0.02 else 0
			if still > 8: break
			low = minf(low, b.p().global_position.y)
			if b.p().global_position.distance_to(home) < 1.0: break
		b.p().bot_dir = Vector3.ZERO
		print("  slip %-24s lowest %.1f, ends %s, below %s, place %s" % [q[0], low, b.p().global_position.snapped(Vector3.ONE * 0.1), Save.s.below, Save.s.place])
		if Save.s.below or Save.s.place == "hall" or b.p().global_position.y < -20.0: bad.append(q[0])
		if s.ridge_prompt(0) == "": mute += 1
	b.check(bad.is_empty(), "a fall is only a fall (%d of %d went wrong) %s" % [bad.size(), spots.size(), str(bad)])
	b.check(mute == 0, "and the ridges still answer after every one")

func _views(b, tag: String, views: Array) -> void:
	b.p().set_physics_process(false); b.p().frozen = true
	for q in views:
		b.p().global_position = q[1] - Vector3(0, 1.65, 0); b.face(q[2]); await b.wait(0.8); await b.shot(tag + "_" + q[0])

## Where cables, lines and pipes meet the walls and each other.
func joins(b, s) -> void:
	b.check(true, "pictures")
	var n := Transform3D(Basis.looking_at(Vector3(1, 0, 1).normalized()), Vector3(-98, -44, -101))
	Save.s.hooks = [false, false, false, false]; s._from_save()
	await _views(b, "jn", [["wall", Vector3(9, -42.3, 9), Vector3(0, -18, -14)], ["gland", Vector3(-9, -21, -3), Vector3(-5, -17, -14)], ["pipe_in", n * Vector3(0.6, 1.65, -3), n * Vector3(-1.9, 2.4, -8)], ["pipe_out", n * Vector3(0.8, 1.65, -106.5), n * Vector3(-1.9, 2.4, -111.5)], ["pipe_far", n * Vector3(0.5, 1.65, -9), n * Vector3(-0.3, 2, -40)],
		["hook", Vector3(32.0, -42.2, 9.2), Vector3(33.1, -42.5, 8)], ["socket", Vector3(-2.2, -41.9, 11.4), Vector3(-3, -42.5, 13)]])
	s.works.held = 1; await b.wait(1.2)
	await _views(b, "jn", [["carried", Vector3(1.5, -42.3, 9.5), Vector3(3, -42.75, 13)]])
	s.works.held = -1
	Save.s.hooks = [true, true, false, false]; s.works.lit(0); s.works.lit(1); await b.wait(2.0)
	await _views(b, "jn", [["on", Vector3(-1.9, -41.9, 11.6), Vector3(-3, -42.5, 12.9)], ["taut", Vector3(-20, -30, 10), Vector3(-9, -17, -14)]])

## From where the game starts: walk to the note under the tally marks and read it.
func marks(b, s) -> void:
	await b.wait(1.0)
	await b.go(-1.5, 78.0); await b.go(-4.7, 75.2)
	await b.use(Vector3(-4.9, 16.28, 73.04), "the note under the marks")
	await b.wait(0.4)
	b.check(HUD._note.visible and HUD._note_b.text.contains("I have added mine"), "it opens")
	await b.shot("mk_read")
	HUD.close_note()

## Dropped anywhere round the western end of the lake, nobody may see it from below.
func under(b, s, half: int) -> void:
	Save.s.west = 0; Save.s.wlevel = 3; s._from_save(); await b.wait(0.5)
	var bad := []
	var k := 0
	for z in range(-35, 10, 3):         # further north there is no water overhead, and the boulders hide it
		for x in range(-104, -76, 3):
			k += 1
			if k % 2 != half: continue
			var from := Vector3(x, 15.5, z)
			b.p().velocity = Vector3.ZERO; b.p().global_position = from; await b.get_tree().physics_frame
			var still := 0
			for j in 600:         # until they have come to rest
				await b.get_tree().physics_frame
				if b.p().global_position.distance_to(Vector3(3.4, 20.1, 81)) < 2.0: break
				if b.p().cam.global_position.y < s.real.water_y + 0.1: bad.append([from, b.p().global_position.snapped(Vector3.ONE * 0.1)]); break
				still = still + 1 if b.p().is_on_floor() and b.p().get_real_velocity().length() < 0.2 else 0
				if still > 15: break
	b.check(k > 100 and bad.is_empty(), "the lake is never seen from below %s" % str(bad))

## Dropped in among the fallen boulders, there is always a way out.
func pile(b, s, half: int) -> void:
	Save.s.west = 2; Save.s.wlevel = 0; s._from_save(); await b.wait(0.5)
	var stuck := []
	var k := 0
	for z in range(-42, -20, 3):
		for x in range(-114, -97, 3):
			k += 1
			if k % 2 != half: continue
			var out := false
			for a in 6:
				b.p().velocity = Vector3.ZERO; b.p().global_position = Vector3(x, -8.0, z)
				if a == 0 and b.p().test_move(b.p().global_transform, Vector3.ZERO): out = true; break          # inside the bank: nobody can be there
				await b.wait(1.2)
				var from: Vector3 = b.p().global_position
				b.p().bot_dir = Vector3(cos(a * TAU / 6), 0, sin(a * TAU / 6)); b.p().bot_fast = true
				for j in 15:
					if b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
					await b.wait(0.1)
				b.p().bot_dir = Vector3.ZERO
				if from.distance_to(b.p().global_position) > 5.0: out = true; break
			if not out: stuck.append([x, z, b.p().global_position.snapped(Vector3.ONE)])
	b.check(k > 30 and stuck.is_empty(), "nobody is wedged in among them %s" % str(stuck))

## The boulders that close the lake's western end go with the water, and come to rest on the ground.
func tumble(b, s) -> void:
	Save.s.west = 2; Save.s.wlevel = 3; s._from_save(); await b.wait(0.5)
	var stones: Array = s.real.jammed.get_children()
	b.check(s.real.slip == 0.0 and stones[0].global_position.y > 3.0, "held up while the lake is in")
	Save.s.wlevel = 0
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-84, 8.5, -18); b.face(Vector3(-97, -2, -29))
	await b.until(func(): return s.real.slip > 0.0, 60.0, "they go when the water does"); await b.shot("tu_0")
	for k in 4: await b.wait(1.0); await b.shot("tu_%d" % (k + 1))
	await b.until(func(): return s.real.slip >= 1.0 and s.real.water_y < -1.9 and s.at[4] == 0.0, 60.0, "and come to rest")
	await b.wait(0.5)
	var sp: PhysicsDirectSpaceState3D = b.p().get_world_3d().direct_space_state
	var off := []
	var mine := []
	for n in stones: mine.append(n.get_rid())
	for k in stones.size():
		var at: Vector3 = stones[k].global_position
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 12, 0), at - Vector3(0, 40, 0), 1); q.exclude = mine
		var h := sp.intersect_ray(q)
		var high: float = at.y - h.position.y if h else 99.0
		print("  stone %d at %s, %.1f above the ground" % [k, at.snapped(Vector3.ONE * 0.1), high])
		if high > s.real.jam[k][0].y * 0.5 or high < -s.real.jam[k][0].y * 0.3: off.append(k)
	b.check(off.is_empty(), "every one lies on the ground %s" % str(off))
	s._from_save(); await b.wait(0.3)
	b.check(s.real.slip == 1.0 and stones[0].global_position.y < -8.0, "a saved game remembers")
	await _views(b, "tu", [["bed", Vector3(-80, -1, -13), Vector3(-95, 3, -28)], ["bank", Vector3(-90, 9.5, -27), Vector3(-104, -14, -30)], ["north", Vector3(-93, 10, -42), Vector3(-104, -12, -29)], ["ridge", Vector3(-112, -12, -18), Vector3(-107, -16, -31)], ["table", Vector3(-1.2, 22.1, 77.9), tb(-92, -14, 4)]])

## The very end of the lake, close up, from everywhere a player can stand and look down at it.
func seam(b, s) -> void:
	b.check(true, "pictures")
	Save.s.west = 0; Save.s.wlevel = 3; s._from_save(); await b.wait(0.5)
	var end := Vector3(-94, 5, -27)
	await _views(b, "sm", [["north", Vector3(-94.5, 9.5, -34), end], ["north_bank", Vector3(-90.5, 9.5, -32.5), end], ["north_ridge", Vector3(-100.5, 11, -32), end], ["south", Vector3(-99.5, 12, -21), end],
		["south_low", Vector3(-97.5, 9.5, -22.5), end], ["bank", Vector3(-88, 10, -25), end], ["above", Vector3(-94.5, 15, -27.5), end], ["lake", Vector3(-88, 7, -15), end]])

## Where the water runs out in the west, on the table and in the valley.
func brink(b, s) -> void:
	b.check(true, "pictures")
	Save.s.west = 0; Save.s.wlevel = 3; s._from_save(); await b.wait(0.5)
	await _views(b, "bk", [["t_top", Vector3(-1.2, 22.1, 77.9), tb(-92, -14, 4)], ["t_side", Vector3(-2.2, 21.65, 77.2), tb(-86, -12, 4)], ["t_south", Vector3(-0.4, 21.65, 79.0), tb(-90, -12, 4)], ["t_low", Vector3(-1.9, 21.2, 78.2), tb(-90, -10, 4)]])
	await _views(b, "bk", [["down", Vector3(-88, 48, -9), Vector3(-90, 3, -10)], ["down_s", Vector3(-80, 22, 14), Vector3(-90, 3, 4)], ["down_n", Vector3(-80, 22, -36), Vector3(-90, 3, -24)],
		["s_end", Vector3(-80, 11, 12), Vector3(-88, 4, 4)], ["n_end", Vector3(-78, 11, -32), Vector3(-90, 4, -24)], ["lake", Vector3(-62, 9, -10), Vector3(-90, 4, -10)], ["jam", Vector3(-88, 11.5, -17), Vector3(-95, 4, -29)], ["jam_ridge", Vector3(-103, 14, -20), Vector3(-94, 4, -29)], ["jam_back", Vector3(-88, 12, -40), Vector3(-96, 2, -29)], ["jam_below", Vector3(-99, 1.8, -39), Vector3(-95.5, 4, -27)], ["jam_below2", Vector3(-101, 3.5, -38), Vector3(-95.5, 4, -27)]])
	Save.s.west = 2; s._from_save(); await b.wait(0.5)
	await _views(b, "bk", [["t_in", Vector3(-1.2, 22.1, 77.9), tb(-92, -14, 4)]])
	for lv in [1, 0]:
		Save.s.wlevel = lv; s._from_save(); await b.wait(0.5)
		await _views(b, "bk", [["t_low%d" % lv, Vector3(-1.2, 22.1, 77.9), tb(-92, -14, 4)], ["jam_low%d" % lv, Vector3(-80, 13, -14), Vector3(-96, 1, -29)]])

func cog(b, s) -> void:
	b.check(true, "pictures")
	Save.s.west = 1; s._from_save(); s._show_held()
	var a: Node3D = s.out.west_piece.get_parent()
	await _views(b, "cg", [["door", a.to_global(Vector3(0.6, 1.7, 2.9)), a.to_global(Vector3(-1.2, 1.0, -3))], ["near", a.to_global(Vector3(-0.2, 1.7, -0.6)), a.to_global(Vector3(-1.75, 0.9, -2.9))], ["back", a.to_global(Vector3(0.8, 1.7, -0.4)), a.to_global(Vector3(-1.0, 0.6, 3.2))], ["left", a.to_global(Vector3(1.6, 1.8, 1.6)), a.to_global(Vector3(-3.4, 0.6, 0.6))], ["right", a.to_global(Vector3(-1.8, 1.8, 0.4)), a.to_global(Vector3(3.4, 0.7, 0.7))]])
	await _views(b, "cg", [["west_top", Vector3(-1.2, 22.1, 77.9), tb(-104, -2, 4)]])
	b.check(s.shop.ghost_key == "west", "the west ridge previewed")

func notes(b, s) -> void:
	b.check(true, "pictures")
	Save.s.west = 2; Save.s.wlevel = 0; s._from_save()
	await _views(b, "nt", [["start", Vector3(1.0, 16.6, 80.5), Vector3(-4.9, 16.6, 73)], ["marks", Vector3(-3.4, 16.25, 76.6), Vector3(-5.2, 16.9, 73)]])
	await _views(b, "nt", [["bench", Vector3(1.0, 21.65, 87), Vector3(1.6, 21.5, 90.3)], ["east", s.out.ridge_pieces[0].get_parent().to_global(Vector3(-0.5, 1.9, 0.5)), s.out.ridge_pieces[0].get_parent().to_global(Vector3(4.6, 1.7, -0.6))],
		["slate", Valley.at(-34, 24, 1.8) + Vector3(2.5, 0, 1.2), Valley.at(-34, 24) + Basis(Vector3.UP, 0.2) * Vector3(2.2, 1.3, -3.05)], ["hall", Vector3(-7, -42.3, -9.5), Vector3(-4.6, -42.3, -13.9)]])

## The faint shape that shows where the piece in hand would go.
func ghost(b, s) -> void:
	Save.s.west = 1; Save.s.ridge = [1, 1, 1, 1]; s._from_save(); s._show_held()
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-0.4, 20.05, 79.0)
	while s.current() != "r3": s._next()
	for i in 4:
		b.face(tb(Valley.X[i], -130, 3)); await b.wait(0.5)
		b.check(s.shop.ghost != null and s.shop.ghost_key == "r3 in %d" % i, "it shows in gap %d, right or wrong" % i)
		if i in [1, 3]: await b.shot("gh_%d" % i)
	s.ridge_use(1, 1); b.face(tb(Valley.X[1], -130, 3)); await b.wait(0.4)
	b.check(s.shop.ghost == null, "not where a piece already lies"); s.ridge_use(1, 1)
	b.face(tb(-104, -2, 4)); await b.wait(0.4); b.check(s.shop.ghost == null, "no ridge is shown in the west gap")
	while s.current() != "west": s._next()
	await b.wait(0.4); b.check(s.shop.ghost_key == "west", "the west ridge shows in its own"); await b.shot("gh_west")
	await b.wait(0.1); s.west_use(1); await b.wait(3.0); b.check(s.shop.ghost == null and Save.s.west == 2, "and it goes once the piece is in"); await b.shot("gh_west_set")
	b.face(Vector3(0, 24, 60)); await b.wait(0.3); b.check(s.shop.ghost == null, "nothing when looking away")

## The centre gap lies under the lake until the west ridge is down. It must say so, refuse the piece, and point to the west ridge.
func flooded(b, s) -> void:
	Save.s = Save.fresh(); Save.s.ridge = [2, 2, 2, 2]; Save.s.below = true; Save.s.place = "workshop"; s._from_save()
	b.p().set_physics_process(false); b.p().frozen = true
	b.p().global_position = Vector3(-0.3, 20.05, 79.3)
	b.face(tb(0, -5)); await b.wait(0.6)
	b.check("under the water" in s.core_prompt() and b.p().target == s.shop.slots.core, "before it is found, there is something down there: " + s.core_prompt()); await b.shot("fl_before")
	for k in 3:            # never fetched, carried, and fitted but still up
		Save.s.west = k; Save.s.core = 2; s._from_save(); s._show_held(); await b.wait(0.5)
		b.check("west ridge" in s.core_prompt(), "west %d: the prompt says why" % k)
		b.check(["winding house", "gap waiting", "Lower the west ridge"][k] in s.objective(), "west %d: and the hint says what next" % k)
		b.check(s.shop.ghost == null, "west %d: no preview under water" % k)
		b.p().do_use("act"); await b.wait(0.75); await b.shot("fl_splash%d" % k)
		b.check(not s.revealed and Save.s.core == 2, "west %d: the water will not take it" % k)
		await b.until(func(): return not s.busy, 4, "west %d: and it comes back" % k)
		b.check(s.shop.beckon > 0.0, "west %d: the west ridge glows" % k)
		b.face(tb(-60, -10)); await b.wait(0.3); await b.shot("fl_glow%d" % k); b.face(tb(0, -5))
		await b.until(func(): return s.shop.beckon <= 0.0, 8, "west %d: and stops" % k)
	s.west_use(1); await b.wait(3.0)
	b.check("water" in s.core_prompt() and "Wait" in s.core_prompt() and "Wait" in s.objective(), "while it drains: " + s.core_prompt())
	s.core_use(); await b.wait(0.2); b.check(not s.revealed, "not yet")
	await b.until(func(): return s.real.water_y < -1.9 and not s.moving(), 60, "it drains"); b.face(tb(0, -5)); await b.wait(0.5)
	b.check(s.core_prompt() == "Set the centre piece" and s.shop.ghost_key == "core", "now it can go in, and shows where"); await b.shot("fl_ready")
	b.p().do_use("act"); await b.wait(0.3); b.check(s.revealed and s.shop.ghost == null, "and it does")

## Running and jumping along a line of points. True if the player ended up at the last; false if they fell and were brought back.
func hop_along(b, way: Array) -> bool:
	for q: Vector2 in way:
		var ok := false
		for k in 160:
			var d: Vector3 = Vector3(q.x, 0, q.y) - b.p().global_position
			d.y = 0
			if d.length() < 3.0: ok = true; break
			b.p().bot_dir = d.normalized(); b.p().bot_fast = true
			if b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
			await b.wait(0.1)
			if b.p().global_position.distance_to(Vector3(3.4, 20.1, 81)) < 2.0: break
		b.p().bot_dir = Vector3.ZERO
		if not ok: print("  hop towards %s ended at %s" % [q, b.p().global_position.snapped(Vector3.ONE)]); return false
	await b.wait(0.5)
	return true

const OVER := [Vector2(-72, 27), Vector2(-82, 24), Vector2(-92, 20), Vector2(-99, 11), Vector2(-108, -12), Vector2(-113, -28), Vector2(-118, -40), Vector2(-78, -52), Vector2(-42, -65), Vector2(0, -66), Vector2(42, -66), Vector2(68, -54)]
## From the table to the northern shore while the water is still in: out by the west path, along the west ridge, and a jump.
func cross(b) -> void:
	await b.go(-3.4, 80); await b.go(-3.6, 75); await b.go(-6.5, 74.9); await b.go(-13, 74.9); await b.go(-24, 74.9); await b.go(-60, 52); await b.go(-73.5, 41)
	b.check(await hop_along(b, OVER), "across the water, without draining it")

## Somebody who finds the way across first, and does everything else before touching the west ridge.
func early(b, s) -> void:
	b.shots += "/early"; DirAccess.make_dir_recursive_absolute(b.shots)
	b.p().global_position = Vector3(-3.4, 20.1, 80); await b.wait(0.5)
	await cross(b); await b.go(70, -52); await b.go(72, -38)
	await hop_along(b, [Vector2(76, -31)])          # up on to the side of the ramp: its foot is behind the shoreline
	await b.go(77.5, -31.2)
	b.check(Save.s.west == 0 and s.real.water_y == Valley.WATER, "at the East House, with the water still in")
	await pieces(b, s)
	await b.go(74.5, -30.2); await hop_along(b, [Vector2(72, -40)])
	var home := OVER.duplicate(); home.reverse()
	if await hop_along(b, home + [Vector2(-73.5, 41)]): await b.go(-60, 52); await b.go(-24, 74.9); await b.go(-13, 74.9); await b.go(-6.5, 74.9); await b.go(-3.6, 75.5)
	b.check(b.p().global_position.y > 19.5, "back at the table with them")
	if b.part == "crossing": return
	await ridges(b, s); await deep(b, s)
	b.check(Save.s.core == 2 and Save.s.west == 0 and Save.s.wlevel == 3, "the centre piece found, and the west ridge never touched")
	await b.go(-2.4, 81); await b.go(-0.3, 79.3); await b.use(tb(0, -5), "the flooded middle"); await b.until(func(): return not s.busy, 4, "it comes back")
	b.check(not s.revealed and Save.s.core == 2, "the act cannot end yet")
	await b.go(-3.4, 80); await b.go(-3.6, 75.5); await west_trip(b, s)
	await b.go(-3.6, 75.5); await b.go(-3.4, 80); await reveal(b, s)

## From the far shore with the water in, heading for the west ridge or simply off the edge must always lead back to the workshop or on to the ridge.
func stranded(b, s, half: int) -> void:
	Save.s.ridge = [1, 1, 1, 1]; s._from_save()
	var home := Vector3(3.4, 20.1, 81)
	var bad := []
	var k := 0
	for from: Vector2 in [Vector2(-78, -52), Vector2(-84, -40), Vector2(-86, -34), Vector2(-74, -62)]:
		for t in [35, 50, 65, 80, 95]:
			k += 1
			if k % 2 != half: continue
			var to: Vector2 = Vector2(Valley.TROOT.x, Valley.TROOT.z) + Valley.TDIR * t
			b.p().respawn = Valley.at(70, -72, 0.3)          # as for someone who has just been there
			b.p().global_position = Valley.at(from.x, from.y, 0.4); b.p().velocity = Vector3.ZERO; await b.wait(0.3)
			var got := ""
			for j in 90:
				var d: Vector3 = Vector3(to.x, 0, to.y) - b.p().global_position
				d.y = 0
				# after a while anyone stuck in the gully tries the way down
				b.p().bot_dir = d.normalized() if j < 40 else Vector3(-0.45, 0, -0.9); b.p().bot_fast = true
				if b.p().is_on_floor(): b.p().velocity.y = Player.JUMP
				await b.wait(0.1)
				if b.p().global_position.distance_to(home) < 3.0: got = "home"; break
				if Foothills.west_dist(b.p().global_position.x, b.p().global_position.z).x < 10.0 and b.p().global_position.y > 10.5: got = "ridge"; break          # its top is at 12-14; nothing else there is as high
			b.p().bot_dir = Vector3.ZERO
			print("  from %s to %d along: %s at %s" % [from, t, got, b.p().global_position.snapped(Vector3.ONE)])
			if got == "": bad.append([from, t])
	b.check(bad.is_empty(), "nobody is stranded on the far shore %s" % str(bad))
