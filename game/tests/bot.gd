extends Node
## Automated player. Run with:  godot --path . -- --bot=act_one --part=1..5|full   or --bot=act_two|input|menu
## It walks with real collisions and uses things through the real aim ray,
## so a passing run means the demo can actually be finished.
var active := false
var which := ""
var shots := "user://shots"
var part := ""
var size := Vector2i(1600, 900)
var speed := 1.0
var fails := 0
var checks := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot="): which = a.substr(6)
		if a.begins_with("--size="): size = Vector2i(int(a.substr(7).get_slice("x", 0)), int(a.substr(7).get_slice("x", 1)))
		if a.begins_with("--part="): part = a.substr(7)
		if a.begins_with("--speed="): speed = float(a.substr(8))
		if a.begins_with("--shots="): shots = a.substr(8)
	if which == "": return
	active = true
	DirAccess.make_dir_recursive_absolute(shots)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(size)
	await get_tree().process_frame
	if which not in ["settings", "crash"]: Save.opts.preset = "high"
	if which == "settings":
		await _settings_test()
	elif which == "crash":
		await _crash_test()
	elif which == "input":
		await _input_test()
	elif which == "menu":
		await wait(1.0)
		await shot("menu")
		var m := get_tree().current_scene
		check(button(m, "Chapters") != null, "the menu is there")
		var yaw: float = m._yaw; await wait(0.5)
		check(m._view != null and m._yaw > yaw, "the view behind it turns")
		for d in [0, 90, 180, 270]: m._yaw = deg_to_rad(d); await wait(0.1); await shot("menu_view%d" % d)
		check(not m._look_out("res://nothing.jpg") and m._bg.material == null, "with no picture it falls back to the plain background"); await shot("menu_plain")
		check(m._look_out(m.VIEW), "and the view comes back")
		m._chapters(); await wait(0.2); await shot("menu_chapters")
		var act_at := button(m, "Act one").global_position
		check(not button(m, "1   The Workshop").is_visible_in_tree() and not button(m, "6   Across").is_visible_in_tree(), "both acts start closed")
		for q in [["Act one", ["1   The Workshop", "5   The Ring of Stones", "Act two", "Back"], "6   Across"], ["Act two", ["1   The First Lever", "6   Across", "Act one", "Back"], "1   The Workshop"]]:
			await click(button(m, q[0])); await wait(0.2); await shot("menu_" + q[0].to_lower().replace(" ", "_"))
			for t in q[1]:
				var r := button(m, t).get_global_rect()
				check(button(m, t).is_visible_in_tree() and r.position.y > 0 and r.end.y < get_viewport().get_visible_rect().size.y, "%s open: '%s' shows and fits" % [q[0], t])
			check(not button(m, q[2]).is_visible_in_tree(), "and the other act is closed")
		check(button(m, "Act one").global_position == act_at, "nothing above has moved")
		await click(button(m, "Act two")); check(not button(m, "6   Across").is_visible_in_tree(), "clicking it again closes it")
		await click(button(m, "Act two")); await click(button(m, "3   The Upper Pipe")); await wait(0.1)
		check(Save.s.act == 2 and Save.s.stop == 1, "a stage starts in the right place")
	else:
		Engine.time_scale = speed
		Engine.physics_ticks_per_second = int(120 * speed)
		Engine.max_physics_steps_per_frame = 32
		Save.chapter({"2": 1, "3": 1, "4": 2, "5": 3, "7": 1, "8": 2, "9": 2, "holes": 2, "flick": 2, "look2": 1, "look4": 2, "look5": 3, "craft": 2, "topple": 1, "cost": 2, "who": 2, "spools": 2, "steady_ridge": 2, "litter": 2, "climb0": 2, "climb1": 2, "climb2": 2, "climb3": 2, "flanks": 2, "steady_north": 2, "steady_nw": 2, "steady_between": 2, "steady_west": 2, "steady_home": 2, "peaks": 2, "home": 2, "eaves": 2, "eaves0": 2, "eaves1": 2, "eaves2": 2, "ropes": 2, "carry": 2, "beam": 2, "thumb": 3, "fist": 3, "walk": 4, "fall": 4, "ride": 4, "smooth": 4, "hidden": 4, "body": 4, "lock": 2, "sill0": 2, "sill1": 2, "hop0": 2, "hop1": 2, "hop2": 2, "hop3": 2, "meadow": 2, "noise6": 0}.get(part, 0))
		if which == "act_two": Save.climb(-1)
		get_tree().change_scene_to_file(Save.scene())
		await get_tree().process_frame
		await get_tree().process_frame
		var s = load("res://tests/bot_%s.gd" % which).new()
		await s.run(self, get_tree().current_scene)
	if which != "menu" and part != "0" and checks == 0: check(false, "nothing was checked")
	print("BOT %s %s: %s" % [which, part, "PASS" if fails == 0 else "%d FAILURES" % fails])
	get_tree().quit(0 if fails == 0 else 1)

func p() -> Player: return HUD.player
func wait(t: float) -> void: await get_tree().create_timer(t).timeout

func check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FAIL  ") + what)
	checks += 1
	if not ok: fails += 1

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [shots, which, n if n != "stuck" else "stuck" + part])
	print("  shot  %s  (%d fps)" % [n, Engine.get_frames_per_second()])

func face(at: Vector3) -> void:
	var d := at - p().cam.global_position
	p().look_dir(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))

func go(x: float, z: float, fast := true, limit := 60.0) -> void:
	var t := 0.0
	var last := Vector3.INF
	while true:
		var d := Vector3(x, 0, z) - p().global_position
		d.y = 0
		if d.length() < 0.25: break
		p().bot_dir = d.normalized() * minf(1.0, d.length())
		p().bot_fast = fast and d.length() > 2.0
		face(p().cam.global_position + d.normalized() * 5.0)
		await get_tree().physics_frame
		t += speed / Engine.physics_ticks_per_second
		if fmod(t, 2.0) < speed / Engine.physics_ticks_per_second:
			if last.distance_to(p().global_position) < 0.3: t = limit + 1.0
			last = p().global_position
		if t > limit:
			check(false, "walk to %.1f,%.1f stuck at %s" % [x, z, p().global_position])
			await shot("stuck")
			print("BOT stopped early: FAILURES")
			get_tree().quit(1)
			await wait(100)
	p().bot_dir = Vector3.ZERO
	await wait(0.15)

func use(at: Vector3, what: String, times := 1, which_act := "act") -> void:
	face(at)
	await wait(0.12)
	face(at)
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var pr := ""
	if p().target: pr = p().target.get_meta("prompt").call()
	check(pr != "", "use %s -> '%s'" % [what, pr])
	for i in times:
		p().do_use(which_act)
		await wait(0.3)

func until(f: Callable, limit: float, what: String) -> void:
	var t := 0.0
	while not f.call() and t < limit:
		await wait(0.1)
		t += 0.1
	check(f.call(), what)

# ---- real keyboard and mouse events, from the menu onwards ----
func key(k: Key, hold := 0.05) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().create_timer(hold if down else 0.1).timeout

func click(b: Button) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = get_viewport().get_screen_transform() * b.get_global_rect().get_center()
		e.global_position = e.position
		e.pressed = down
		Input.parse_input_event(e)
		await wait(0.1)

func button(root: Node, text: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		if n.text == text: return n
	return null

## The player's own files, set aside while a test writes real ones.
func _keep() -> void:
	for f in [Save.PATH, "user://settings.cfg"]:
		if FileAccess.file_exists(f): DirAccess.copy_absolute(f, f + ".kept")

func _put_back() -> void:
	for f in [Save.PATH, "user://settings.cfg"]:
		if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
		if FileAccess.file_exists(f + ".kept"): DirAccess.rename_absolute(f + ".kept", f)

func _fits(m: Node, what: String) -> void:
	var r: Rect2 = m._v.get_global_rect()
	check(r.position.y > 0 and r.end.y < get_viewport().get_visible_rect().size.y, what + " fits on screen")

## The question before the first world, the settings page, and what Low really turns off.
func _settings_test() -> void:
	_keep()
	active = false
	Save.opts.preset = ""
	await wait(0.6)
	var m := get_tree().current_scene
	await click(button(m, "New game"))
	if button(m, "Start again"): await click(button(m, "Start again"))
	await wait(0.2)
	var low: Button = null
	for n in m.find_children("*", "Button", true, false): if n.text.begins_with("Low"): low = n
	check(low != null and get_tree().current_scene == m, "the first game asks about graphics before loading"); await shot("ask"); _fits(m, "the question")
	print("  adapter type %d, suggests %s" % [RenderingServer.get_video_adapter_type(), Graphics.suggested()])
	await click(low); await wait(0.3)
	var t := 0.0
	while (HUD.player == null or not get_tree().current_scene.look) and t < 30.0: await wait(0.1); t += 0.1
	var s := get_tree().current_scene
	check(s.name == "ActOne" and not s.look.on and not s.look.built, "Low never builds the realistic look")
	check(get_window().msaa_3d == Viewport.MSAA_DISABLED and not s.env.ssao_enabled, "and has the cheaper edges and shade")
	check(FileAccess.file_exists(Save.MARK), "the loading mark is there at first")
	t = 0.0
	while FileAccess.file_exists(Save.MARK) and t < 20.0: await wait(0.2); t += 0.2
	check(not FileAccess.file_exists(Save.MARK), "and goes once the world is running"); await shot("low")
	HUD.to_menu(); await wait(0.6)
	m = get_tree().current_scene
	await click(button(m, "Settings")); await wait(0.2)
	check(button(m, "Low").button_pressed, "Settings shows the choice"); _fits(m, "the settings page")
	await click(button(m, "High")); await shot("page")
	var c := ConfigFile.new()
	check(c.load("user://settings.cfg") == OK and c.get_value("o", "preset") == "high", "High is chosen and saved")
	Save.opts.volume = 0.3
	HUD._pause.show()
	check(is_equal_approx(HUD._pause.find_children("*", "HSlider", true, false)[1].value, 0.3), "the pause menu follows the settings page")
	HUD._pause.hide()
	await click(button(m, "Back")); check(button(m, "Settings") != null, "and back")
	_put_back()
	active = true

## Two runs, one after the other: the first is killed while loading on High, the second must notice.
func _crash_test() -> void:
	active = false
	await wait(0.6)
	var m := get_tree().current_scene
	if part == "1":
		_keep()
		Graphics.choose("high")
		Save.s = Save.fresh(); m._go()
		var t := 0.0
		while not FileAccess.file_exists(Save.MARK) and t < 5.0: await get_tree().process_frame; t += 0.02
		check(FileAccess.file_exists(Save.MARK), "marked before the world is up")
		print("BOT crash 1: %s" % ("PASS" if fails == 0 else "FAILURES"))
		OS.kill(OS.get_process_id())
	else:
		check(Save.crashed and Save.opts.preset == "low", "after a crash on High the preset is Low")
		check(not FileAccess.file_exists(Save.MARK), "and it is noticed only once")
		check(m.find_children("*", "Label", true, false).any(func(l): return "set to Low" in l.text), "the menu says so"); await shot("notice"); _fits(m, "the menu with the notice")
		_put_back()
	active = true

func _input_test() -> void:
	active = false
	await wait(0.6)
	await click(button(get_tree().current_scene, "Chapters")); await shot("chapters")
	await click(button(get_tree().current_scene, "Act one")); await wait(0.2)
	await click(button(get_tree().current_scene, "1   The Workshop"))
	await wait(6.0)
	check(get_tree().current_scene.name == "ActOne", "menu starts the game")
	var a := p().global_position
	await key(KEY_W, 0.5)
	check(p().global_position.distance_to(a) > 1.0, "W walks")
	var y := p().rotation.y
	var m := InputEventMouseMotion.new()
	m.relative = Vector2(200, 0)
	Input.parse_input_event(m)
	await wait(0.1)
	check(absf(p().rotation.y - y) > 0.2, "mouse looks")
	p().global_position = Vector3(1.6, 20.05, 88.2)
	face(Vector3(1.6, 21.5, 90.3))
	await wait(0.4)
	await key(KEY_E); check(HUD._note.visible, "E opens a note")
	await wait(0.5)
	var r: Rect2 = HUD._note.get_global_rect()
	check(r.position.y > 0 and r.end.y < get_viewport().get_visible_rect().size.y, "note fits on screen"); await shot("note")
	await key(KEY_E); check(not HUD._note.visible, "E closes it")
	Save.s.west = 2; Save.s.wlevel = 3; get_tree().current_scene._from_save()
	p().global_position = Vector3(-0.8, 20.05, 79.1)
	face(Vector3(-0.72, 20.95, 77.35))
	await wait(0.4); await shot("table_prompt")
	await key(KEY_E); check(Save.s.wlevel == 0, "E lowers the west ridge")
	await wait(2.0)
	await key(KEY_E); check(Save.s.wlevel == 0, "and it stays down")
	await key(KEY_ESCAPE)
	check(get_tree().paused and HUD._pause.visible, "Esc pauses"); await shot("pause")
	r = HUD._pause.get_child(1).get_global_rect()
	check(r.position.y > 0 and r.end.y < get_viewport().get_visible_rect().size.y, "pause menu fits")
	await click(button(HUD._pause, "Resume")); check(not get_tree().paused, "resume works")
	await key(KEY_ESCAPE)
	await click(button(HUD._pause, "Back to menu")); await wait(0.5)
	check(get_tree().current_scene.name == "Menu", "back to menu")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# saving round trip, on a separate copy of the file
	var had := FileAccess.get_file_as_string(Save.PATH) if Save.exists() else ""
	Save.chapter(2); Save.s.core = 1; Save.store()
	Save.s = Save.fresh()
	check(Save.restore() and Save.s.level == [3, 2, 1, 0] and Save.s.core == 1 and Save.s.place == "rim", "save and load")
	if had == "": DirAccess.remove_absolute(Save.PATH)
	else: FileAccess.open(Save.PATH, FileAccess.WRITE).store_string(had)
