extends Node
## Automated player. Run with:  godot --path . -- --bot=model|wall|sleeper|menu
## It walks with real collisions and uses things through the real aim ray,
## so a passing run means the prototype can actually be finished.
var active := false
var which := ""
var shots := "user://shots"
var part := ""
var size := Vector2i(1600, 900)
var fails := 0
var checks := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot="): which = a.substr(6)
		if a.begins_with("--size="): size = Vector2i(int(a.substr(7).get_slice("x", 0)), int(a.substr(7).get_slice("x", 1)))
		if a.begins_with("--part="): part = a.substr(7)
		if a.begins_with("--shots="): shots = a.substr(8)
	if which == "": return
	active = true
	DirAccess.make_dir_recursive_absolute(shots)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(size)
	await get_tree().process_frame
	if which == "input":
		await _input_test()
	elif which == "menu":
		await wait(1.0)
		await shot("menu")
	else:
		get_tree().change_scene_to_file("res://%s/%s.tscn" % [which, which])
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
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [shots, which, n])
	print("  shot  %s  (%d fps)" % [n, Engine.get_frames_per_second()])

func face(at: Vector3) -> void:
	var d := at - p().cam.global_position
	p().look_dir(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))

func go(x: float, z: float, fast := true, limit := 60.0) -> void:
	var t := 0.0
	while true:
		var d := Vector3(x, 0, z) - p().global_position
		d.y = 0
		if d.length() < 0.25: break
		p().bot_dir = d.normalized() * minf(1.0, d.length())
		p().bot_fast = fast and d.length() > 2.0
		face(p().cam.global_position + d.normalized() * 5.0)
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		if t > limit:
			check(false, "walk to %.1f,%.1f stuck at %s" % [x, z, p().global_position])
			break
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

func _input_test() -> void:
	active = false
	await wait(0.6)
	for g in [["The Model", "Model"], ["Behind the Wall", "Wall"], ["The Sleeper", "Sleeper"], ["The Rows", "Rows"], ["The Rib Table", "Ribs"], ["Pour and Walk", "Pour"], ["The Heart", "Heart"], ["The Climb", "Climb"], ["The Ascent", "Ascent"], ["The Rings", "Rings"], ["The Cube", "Cube"]]:
		if part == "new" and not g[1] in ["Rows", "Ribs", "Pour", "Heart", "Climb", "Ascent"]: continue
		if part == "old" and g[1] in ["Rows", "Ribs", "Pour", "Heart", "Climb", "Ascent", "Rings", "Cube"]: continue
		if part in ["heart", "climb", "ascent", "rings", "cube"] and g[1].to_lower() != part: continue
		await click(button(get_tree().current_scene, g[0]))
		await wait(1.5)
		check(get_tree().current_scene.name == g[1], "menu opens " + g[0])
		var a := p().global_position
		await key(KEY_W, 0.6)
		check(p().global_position.distance_to(a) > 1.2, "W walks")
		var y := p().rotation.y
		var m := InputEventMouseMotion.new()
		m.relative = Vector2(200, 0)
		Input.parse_input_event(m)
		await wait(0.1)
		check(absf(p().rotation.y - y) > 0.2, "mouse looks")
		if g[1] == "Model":
			p().global_position = Vector3(3.2, 0.05, -0.6)
			active = true
			face(Vector3(4.96, 1.6, -0.6))
			active = false
			await wait(0.3)
			await key(KEY_E); check(HUD._note.visible, "E opens a note")
			await wait(2.5)
			var r: Rect2 = HUD._note.get_global_rect()
			check(r.position.y > 0 and r.end.y < get_viewport().get_visible_rect().size.y, "note fits on screen")
			await shot("note")
			await key(KEY_E); check(not HUD._note.visible, "E closes it")
		await key(KEY_ESCAPE)
		check(get_tree().paused and HUD._pause.visible, "Esc pauses"); await shot("pause")
		await click(button(HUD._pause, "Resume"))
		check(not get_tree().paused, "resume works")
		await key(KEY_ESCAPE)
		await click(button(HUD._pause, "Restart"))
		await wait(1.2)
		check(p() != null and not get_tree().paused and p().global_position.distance_to(a) < 0.5, "restart works")
		await key(KEY_ESCAPE)
		await click(button(HUD._pause, "Back to menu"))
		await wait(0.5)
		check(get_tree().current_scene.name == "Menu", "back to menu")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
