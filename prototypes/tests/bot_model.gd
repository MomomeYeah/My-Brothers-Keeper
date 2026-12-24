extends RefCounted
func sock(i: int) -> Vector3:
	var a := i * TAU / 8
	return Vector3(cos(a) * 0.8, 1.1, sin(a) * 0.8)

func place(s, w: String) -> void:
	for i in s.board.keys():
		if s.board[i] == "tower": s.board.erase(i)
	s.board[4] = w
	s._show_small(w, s._socket_small(4), 4)
	s._put_real(w, 4, true)

func run(b, s) -> void:
	await b.wait(3.5)
	if b.part in ["", "1"]: await part1(b, s)
	if b.part == "2":
		place(s, "tower"); s.player.global_position = Vector3(-10, 0.1, -8)
	if b.part in ["", "2"]: await part2(b, s)
	if b.part == "3":
		place(s, "bridge"); s.plinth = "tower"; s._show_small("tower", Vector3(4.3, 1.28, 2.5), 0)
		s.player.global_position = Vector3(-10, 0.1, -8)
	if b.part in ["", "3"]: await part3(b, s)
	if b.part == "4":
		place(s, "bridge"); s.plinth = "tower"; s.player.global_position = Vector3(-250, 0.2, 0)
	if b.part in ["", "4"]: await part4(b, s)

func part1(b, s) -> void:
	b.face(Vector3(0, 1.0, 0)); await b.wait(0.5); await b.shot("01_room")
	await b.go(2.5, 3.6); await b.go(3.4, 2.5, false)
	b.face(Vector3(5, 1.37, 2.5)); await b.wait(2.2); await b.shot("02_own_shadow")
	b.check(s.door_open > 0.5, "standing in the beam opens the door")
	await b.go(3.0, 0.5); await b.wait(2.2)
	b.check(s.door_open < 0.1, "door shuts when you step away")
	await b.go(1.9, -1.4)
	await b.use(sock(7), "tower"); b.check(s.held == "tower", "holding tower")
	await b.wait(1.0); await b.shot("03_holding")
	await b.go(0.0, -2.4); await b.go(-1.7, -0.6)
	await b.use(sock(4), "west socket"); b.check(s.board.get(4) == "tower", "tower stands in the west")
	await b.go(-1.0, 3.4); b.face(Vector3(4, 1.2, -1)); await b.shot("04_light_before")
	await b.wait(4.5); await b.shot("05_light_after")
	await b.until(func(): return s.door_open == 1.0, 6.0, "door opens")
	await b.go(2.6, 0.5); await b.go(3.2, -2.8); await b.go(7, -2.8); await b.go(7, -8)
	b.face(Vector3(-10, 1.8, -8)); await b.wait(0.6); await b.shot("06_passage")
	await b.go(-10, -8); b.face(Vector3(-240, 70, 0)); await b.wait(2.5); await b.shot("07_reveal")
	b.face(Vector3(-170, 45, 170)); await b.wait(0.3); await b.shot("08_ring")

func part2(b, s) -> void:
	await b.go(-14.6, 11)
	await b.use(Vector3(-16, 1.2, 11), "bridge pickup"); b.check(s.held == "bridge", "holding bridge")
	await b.shot("09_bridge_piece")
	await b.go(-10, 0); await b.go(-10, -8); await b.go(7, -8); await b.go(7, -2.8); await b.go(3, -2.6)
	await b.go(0.0, -2.4); await b.go(-1.7, -0.6)
	await b.use(sock(4), "swap in west"); b.check(s.held == "tower" and s.board.get(4) == "bridge", "swapped")
	await b.wait(4.5); b.check(s.door_open < 1.0, "sun returns and the door shuts")
	await b.go(-1.7, 2.2); await b.go(2.9, 2.0, false)
	await b.use(Vector3(4.3, 1.4, 2.5), "stand"); b.check(s.plinth == "tower", "tower on stand")
	await b.wait(0.3); await b.shot("10_plinth")
	await b.until(func(): return s.door_open == 1.0, 6.0, "door opens again")
	await b.go(3.0, 0.5); await b.go(3.2, -2.8); await b.go(7, -2.8); await b.go(7, -8); await b.go(-10, -8)

func part3(b, s) -> void:
	await b.go(-19, -3); b.face(Vector3(-300, 40, 0)); await b.wait(1.0); await b.shot("11_bridge")
	await b.go(-24, 0); await b.go(-160, 0, true, 90); b.face(Vector3(0, 20, 0)); await b.wait(0.4); await b.shot("12_look_back")
	b.check(s.player.global_position.y > -0.5, "bridge carries the player")
	await b.go(-250, 0)

func part4(b, s) -> void:
	await b.go(-285, 0, true, 90); b.face(Vector3(-320, 30, 0)); await b.wait(3.0); await b.shot("13_gate")
	await b.go(-340, 0); b.face(Vector3(-1500, 30, 0)); await b.wait(6.0); await b.shot("14_others")
	await b.until(func(): return HUD._end.visible, 25.0, "end card")
	await b.shot("15_end")
