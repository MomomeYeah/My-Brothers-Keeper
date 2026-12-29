extends RefCounted
func run(b, s) -> void:
	await b.wait(4.5)
	if b.part == "0": return
	if b.part == "bench": await bench(b, s); return
	if b.part == "2": await after(b, s); return
	print("  figures: ", s.hall.count)
	b.face(Vector3(0, 6, -200)); await b.shot("01_dark")
	await b.go(0, -18.6)
	await b.use(Vector3(-1.4, 1.3, -20), "lever")
	b.check(s.opened, "gate opened")
	await b.go(0, -30); b.face(Vector3(0, 14, -200))
	await b.wait(3.0); await b.shot("02_metal")
	await b.wait(4.0); await b.shot("03_first_ribs")
	await b.wait(5.0); await b.shot("04_running")
	await b.until(func(): return s.lit, 30, "all lit"); await b.shot("05_all")
	b.face(Vector3(-90, 30, -90)); await b.wait(0.3); await b.shot("06_side")
	b.face(Vector3(9, -30, -50)); await b.wait(0.3); await b.shot("07_down")
	if b.part == "": await after(b, s)

## Once everything is lit: the rows close up, the empty place, and the end.
func after(b, s) -> void:
	if b.part == "2":
		s.opened = true; s.lit = true; s.hall.heart = 0.8; s.hall.chan = 1300.0; s.hall.front = 1500.0; s.lamp.light_energy = 90.0; s._rib = 24
	var z: float = Cavern.spot(0, s.EMPTY)
	await b.go(0, z); await b.go(5, z)
	for i in 3:
		s.show_look(i); b.face(Vector3(12.4, 1.1, z - 0.4)); await b.wait(0.4); await b.shot("08_look%d" % (i + 1))
	s.show_look(0)
	await b.go(10.9, z); b.face(Vector3(12, 1.35, z - 2.5)); await b.wait(0.3); await b.shot("09_close")
	b.face(Vector3(14.4, 1.2, z)); await b.wait(0.3); await b.shot("10_empty")
	await b.use(Vector3(14.4, 1.2, z), "empty place")
	await b.go(5, z); await b.go(0, z); await b.go(0, -300)
	b.check(s.player.global_position.y > -0.5, "walked down the hall"); b.face(Vector3(0, 8, -900)); await b.wait(0.3); await b.shot("11_far")
	await b.until(func(): return HUD._end.visible, 25, "end card")

## Frame rate with everything lit. Run it alone.
func bench(b, s) -> void:
	s.opened = true; s.lit = true; s.hall.heart = 0.8; s.hall.chan = 1300.0; s.hall.front = 1500.0; s.lamp.light_energy = 90.0; s._rib = 24
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for v in [["down the hall", Vector3(0, 0.1, -30), Vector3(0, 14, -400)], ["at the rows", Vector3(0, 0.1, -60), Vector3(-90, 30, -90)], ["the empty place", Vector3(6, 0.1, -36), Vector3(14, 2, -36)]]:
		s.player.global_position = v[1]; b.face(v[2]); await b.wait(1.0)
		var n := Engine.get_frames_drawn(); var t := Time.get_ticks_usec()
		await b.wait(4.0)
		print("  bench %s: %.0f fps at %s" % [v[0], (Engine.get_frames_drawn() - n) * 1e6 / (Time.get_ticks_usec() - t), b.get_viewport().get_texture().get_size()])
	b.check(true, "measured")
