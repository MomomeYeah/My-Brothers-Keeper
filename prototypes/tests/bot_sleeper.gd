extends RefCounted
func run(b, s) -> void:
	await b.wait(4.5)
	if b.part in ["", "1"]: await part1(b, s)
	if b.part == "2":
		s.stage = 1; s.fog_target = 0.026; s.env.fog_density = 0.026
		s.player.global_position = s.ground(6, 80, 0.3)
	if b.part in ["", "2"]: await part2(b, s)
	if b.part == "3":
		s.stage = 2; s.fog_target = 0.0105; s.env.fog_density = 0.0105
		s.player.global_position = s.ground(30, 6, 0.3)
	if b.part in ["", "3"]: await part3(b, s)
	if b.part == "4":
		s.stage = 3; s.fog_target = 0.0105; s.env.fog_density = 0.0105
		s.player.global_position = s.ground(4, 10, 0.3)
	if b.part in ["", "4"]: await part4(b, s)

func part1(b, s) -> void:
	b.face(s.ground(0, 190, 1.4)); await b.shot("01_start")
	await b.go(1.5, 170); await b.go(10.6, 161.5)
	await b.use(s.ground(12, 160, 0.4), "cell"); b.check(s.has_cell, "holding cell")
	await b.go(3, 154); await b.go(0.6, 152.6)
	await b.use(s.ground(0, 150, 1.3), "socket"); b.check(s.stage == 1, "power 1")
	await b.go(3, 146); await b.wait(4.0); b.face(s.ground(4, 100, 2)); await b.shot("02_fog1")
	await b.go(3.5, 110); await b.go(4.5, 80)
	b.check(true, "walked the ridge")

func part2(b, s) -> void:
	await b.go(8, 70); await b.go(26, 48); b.face(s.ground(24, 44, 2.0)); await b.shot("03_stone")
	await b.go(46.3, 25.9)
	b.face(s.dial_nodes[1][0].global_position); await b.wait(0.2); await b.shot("04_dials")
	for i in 3:
		var n: int = posmod(s.ANSWER[i] - s.dials[i], 4)
		if n > 0: await b.use(s.dial_nodes[i][0].global_position, "dial %d" % i, n)
	b.check(s.stage == 2, "power 2")
	await b.go(41, 14); await b.go(26, -8); await b.wait(4.0); b.face(Vector3(0, 6, -120)); await b.shot("05_ridges")

func part3(b, s) -> void:
	await b.go(20, -16)
	for i in [3, 2, 1, 0]:
		var x: float = s.FINGERS[i][0]
		await b.go(x, -40.6)
		await b.use(s.ground(x, -43, 1.0), "lever %d" % i)
		if i == 3:
			b.face(Vector3(x, 10, -140)); await b.wait(2.6); await b.shot("06_hill_moves")
	await b.until(func(): return s.stage == 3, 6, "power 3")
	await b.go(-10, -20); await b.go(-3, -3.4); await b.wait(1.0)
	b.face(s.ground(0, 0, 0.7)); await b.shot("07_heart")

func part4(b, s) -> void:
	await b.go(3.4, 3.6)
	await b.use(s.ground(0, 0, 0.8), "heart")
	b.check(s.waking, "waking")
	b.face(Vector3(-335, 104, -70)); await b.wait(9.0); await b.shot("08_rising")
	await b.wait(4.5); await b.shot("09_cloud")
	await b.wait(5.0); await b.shot("10_above")
	await b.until(func(): return s.world.position.y < -259.9, 20, "fully risen")
	b.face(Vector3(-335, 104, -70)); await b.wait(1.5); await b.shot("11_face")
	await b.wait(7.5); await b.shot("12_eye")
	b.face(Vector3(0, 30, -140)); await b.shot("13_fingers")
	b.face(Vector3(-335, 104, -70)); await b.wait(5.0); await b.shot("14_how_long")
	b.check(s.player.global_position.y > -10, "player still on the hand")
	await b.until(func(): return HUD._end.visible, 25, "end card")
