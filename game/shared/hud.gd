extends CanvasLayer
## Crosshair, prompts, captions, notes, pause menu and fades.

const MENU := "res://menu.tscn"
const DUSK := 3.5                    # seconds for the last act to go black, and its sounds to die away with it
const DARK := 2.0                    # seconds of silent black after that, before the start menu
const DAWN := 1.0                    # seconds for the start menu to come up out of the black
var player: Player
var ending := false
var _dot: Panel
var _prompt: Label
var _cap: Label
var _fade: ColorRect
var _dawn: Tween
var _note: PanelContainer
var _note_t: Label
var _note_b: Label
var _pause: Control
var _goal: Label
var _title: Label
var _sub: Label
var _carry: VBoxContainer
var _queue: Array = []
var _cap_busy := false
var _cap_tw: Tween
var _gen := 0
var _cap_gen := 0

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind({"fwd": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
			"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "use": [KEY_E], "alt": [KEY_Q]})
	for p in [["use", MOUSE_BUTTON_LEFT], ["alt", MOUSE_BUTTON_RIGHT]]:
		var mb := InputEventMouseButton.new()
		mb.button_index = p[1]
		InputMap.action_add_event(p[0], mb)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(_fade)
	_dot = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.75)
	sb.set_corner_radius_all(4)
	_dot.add_theme_stylebox_override("panel", sb)
	_dot.set_anchors_preset(Control.PRESET_CENTER)
	_dot.offset_left = -3; _dot.offset_top = -3; _dot.offset_right = 3; _dot.offset_bottom = 3
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dot)
	_prompt = _label(26, 0.5, 40)
	_cap = _label(32, 1.0, -170)
	_title = _label(64, 0.4, 0)
	_sub = _label(26, 0.4, 90)

	_carry = VBoxContainer.new()
	_carry.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_carry.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_carry.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_carry.offset_right = -48; _carry.offset_bottom = -40; _carry.offset_left = -48; _carry.offset_top = -40
	_carry.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_carry)

	_note = PanelContainer.new()
	var ns := StyleBoxFlat.new()
	ns.bg_color = Color(0.07, 0.065, 0.06, 0.95)
	ns.border_color = Color(0.7, 0.6, 0.4, 0.5)
	ns.set_border_width_all(1)
	ns.set_content_margin_all(48)
	_note.add_theme_stylebox_override("panel", ns)
	_note.set_anchors_preset(Control.PRESET_CENTER)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BOTH
	_note.custom_minimum_size = Vector2(760, 0)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_note)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	_note.add_child(v)
	_note_t = _plain(v, 22, Color(0.85, 0.72, 0.45))
	_note_b = _plain(v, 28, Color(0.92, 0.9, 0.85))
	var hint := _plain(v, 18, Color(1, 1, 1, 0.45))
	hint.text = "[E] close"
	for l in [_note_t, _note_b, hint]: l.custom_minimum_size.x = 664
	_note.hide()

	_pause = Control.new()
	_full(_pause)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause.add_child(dim)
	var pv := VBoxContainer.new()
	pv.set_anchors_preset(Control.PRESET_CENTER)
	pv.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pv.grow_vertical = Control.GROW_DIRECTION_BOTH
	pv.custom_minimum_size = Vector2(620, 0)
	pv.add_theme_constant_override("separation", 18)
	_pause.add_child(pv)
	_plain(pv, 44, Color.WHITE).text = "Paused"
	_goal = _plain(pv, 24, Color(0.92, 0.82, 0.6))
	_goal.custom_minimum_size.x = 620
	_buttons(pv, [["Resume", toggle_pause], ["Back to menu", to_menu]])
	_plain(pv, 18, Color(1, 1, 1, 0.45)).text = "Progress is saved as you go."
	options(pv)
	_pause.hide()
	reset()

## The settings that can change at any time. The pause menu and the start menu both show them.
func options(p: Node) -> void:
	_plain(p, 20, Color(1, 1, 1, 0.8)).text = "Mouse sensitivity"
	_slider(p, "sens", 0.0005, 0.006, 0.0001)
	_plain(p, 20, Color(1, 1, 1, 0.8)).text = "Volume"
	_slider(p, "volume", 0.0, 1.0, 0.02)
	var ck := CheckButton.new()
	ck.text = "Screen shake"
	ck.button_pressed = Save.opts.shake
	ck.add_theme_font_size_override("font_size", 20)
	ck.toggled.connect(func(x): Save.opts.shake = x; Save.store_opts())
	ck.visibility_changed.connect(func(): ck.set_pressed_no_signal(Save.opts.shake))
	p.add_child(ck)

func _slider(p: Node, key: String, lo: float, hi: float, st: float) -> void:
	var sl := HSlider.new()
	sl.min_value = lo; sl.max_value = hi; sl.step = st; sl.value = Save.opts[key]
	sl.custom_minimum_size.y = 26
	sl.value_changed.connect(func(x): Save.opts[key] = x; Save.store_opts())
	sl.visibility_changed.connect(func(): sl.set_value_no_signal(Save.opts[key]))      # it may have been changed in the other menu
	p.add_child(sl)

func _bind(m: Dictionary) -> void:
	for a in m:
		InputMap.add_action(a)
		for k in m[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)

func _full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(c)

func _label(size: int, anchor_y: float, off: float) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_left = 0.15; l.anchor_right = 0.85
	l.anchor_top = anchor_y; l.anchor_bottom = anchor_y
	l.offset_top = off
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _plain(p: Node, size: int, c: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return l

func _buttons(p: Node, defs: Array) -> void:
	for d in defs:
		var b := Button.new()
		b.text = d[0]
		b.add_theme_font_size_override("font_size", 26)
		b.custom_minimum_size.y = 56
		b.pressed.connect(d[1])
		p.add_child(b)

func reset() -> void:
	if _dawn: _dawn.kill()
	_gen += 1
	_cap_gen += 1
	get_tree().paused = false
	player = null
	ending = false
	_queue.clear()
	_cap_busy = false
	for l in [_prompt, _cap, _title, _sub]:
		l.text = ""
	_note.hide(); _pause.hide()
	_dot.hide()
	carry([], 0)
	_fade.color = Color(0, 0, 0, 0)

func capture(on: bool) -> void:
	_dot.visible = on
	if Bot.active:
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE

func blocking() -> bool:
	return _note.visible or _pause.visible

func prompt(t: String, alt := "") -> void:
	if t == "":
		_prompt.text = ""
	else:
		_prompt.text = (t.substr(1) if t.begins_with("~") else "[E] " + t) + ("" if alt == "" else "          [Q] " + alt)

## What you are carrying, bottom right, with the piece in hand picked out.
func carry(names: Array, at: int) -> void:
	for c in _carry.get_children():
		_carry.remove_child(c); c.queue_free()
	if names.is_empty(): return
	var rows := [["CARRYING", 17, Color(1, 1, 1, 0.5)]]
	for i in names.size(): rows.append([("\u203a " if i == at else "") + names[i], 24, Color(1, 0.86, 0.58) if i == at else Color(1, 1, 1, 0.6)])
	if names.size() > 1: rows.append(["[Q] next piece", 17, Color(1, 1, 1, 0.5)])
	for q in rows:
		var l := _plain(_carry, q[1], q[2])
		l.text = q[0]
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		l.add_theme_constant_override("shadow_outline_size", 6)

func note(title: String, body: String) -> void:
	_note_t.text = title
	_note_b.text = body
	_note.show()
	_note.reset_size.call_deferred()
	Sfx.play("page", -8.0)

func close_note() -> void:
	_note.hide()

## Drops whatever is waiting and says this straight away. Use for the first line of a new beat.
func now(t: String, dur := 3.5) -> void:
	_queue.clear()
	_cap_gen += 1
	_cap_busy = false
	say(t, dur)

## Queues a caption; captions play one after another.
func say(t: String, dur := 3.5) -> void:
	_queue.append([t, dur])
	if not _cap_busy:
		_run_caps()

func _run_caps() -> void:
	_cap_busy = true
	_cap_gen += 1
	var g := _cap_gen
	if _cap_tw: _cap_tw.kill()
	while not _queue.is_empty():
		var q: Array = _queue.pop_front()
		_cap.text = q[0]
		_cap.modulate.a = 1.0
		_cap.visible_ratio = 0.0
		Sfx.play("blip", -20.0)
		var tw := create_tween()
		_cap_tw = tw
		tw.tween_property(_cap, "visible_ratio", 1.0, minf(q[0].length() * 0.03, 1.6))
		await get_tree().create_timer(q[1], false).timeout
		if g != _cap_gen: return
		var t2 := create_tween()
		_cap_tw = t2
		t2.tween_property(_cap, "modulate:a", 0.0, 0.4)
		await get_tree().create_timer(0.42, false).timeout
		if g != _cap_gen: return
	_cap.text = ""
	_cap_busy = false

func title(t: String, s: String) -> void:
	_title.text = t
	_sub.text = s
	if _dawn: _dawn.kill()                      # Continue may be pressed before the menu is fully up
	_fade.color = Color.BLACK
	var tw := create_tween()
	for l in [_title, _sub]:
		l.modulate.a = 1.0
	tw.tween_interval(1.4)
	tw.tween_property(_fade, "color:a", 0.0, 2.5)
	tw.tween_property(_title, "modulate:a", 0.0, 1.5)
	tw.parallel().tween_property(_sub, "modulate:a", 0.0, 1.5)

func flash() -> void:
	if ending: return                           # falling off in the dark must not light it up
	_fade.color = Color(1, 1, 1, 1)
	create_tween().tween_property(_fade, "color:a", 0.0, 1.2)

## How dark the picture is, 0 to 1. For a fade that keeps step with something else.
func darken(v: float) -> void: _fade.color = Color(0, 0, 0, v)

## Straight into whatever has been saved, staying black until it is ready.
func onward() -> void:
	reset()
	_fade.color = Color.BLACK
	Sfx.stop_loops()
	Save.enter()

## The end of the last act: slowly to black as the sounds die away, a moment of silent dark, then the start menu comes up.
func finish() -> void:
	if ending: return
	ending = true
	var g := _gen
	_fade.color = Color(0, 0, 0, 0)
	var tw := create_tween()
	Sfx.die_away(DUSK)
	tw.tween_property(_fade, "color:a", 1.0, DUSK)
	tw.tween_interval(DARK)
	await tw.finished
	if g != _gen: return
	Sfx.silence()
	to_menu()
	_fade.color = Color.BLACK
	g = _gen
	for i in 3: await get_tree().process_frame  # loading the menu makes one long frame, which would swallow the fade
	if g != _gen: return
	_dawn = create_tween()
	_dawn.tween_property(_fade, "color:a", 0.0, DAWN)

func toggle_pause() -> void:
	if player == null or ending: return
	_pause.visible = not _pause.visible
	var g := get_tree().current_scene
	_goal.text = g.objective() if g.has_method("objective") else ""
	get_tree().paused = _pause.visible
	capture(not _pause.visible)

func to_menu() -> void:
	reset()
	Save.unmark()
	Sfx.stop_loops()
	capture(false)
	get_tree().change_scene_to_file(MENU)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_F11:
			var w := DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if w == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif e.physical_keycode == KEY_ESCAPE:
			if _note.visible: close_note()
			else: toggle_pause()
			get_viewport().set_input_as_handled()
			return
	if _note.visible and not Bot.active and e.is_action_pressed("use"):
		close_note()
		get_viewport().set_input_as_handled()
