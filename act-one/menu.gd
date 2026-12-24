extends Control
var _v: VBoxContainer
var _bg: ColorRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg = ColorRect.new()
	_bg.color = Color(0.045, 0.05, 0.055)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	_v = VBoxContainer.new()
	_v.set_anchors_preset(Control.PRESET_CENTER)
	_v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_v.grow_vertical = Control.GROW_DIRECTION_BOTH
	_v.custom_minimum_size = Vector2(700, 0)
	_v.add_theme_constant_override("separation", 14)
	add_child(_v)
	_main()

func _clear() -> void:
	for c in _v.get_children():
		_v.remove_child(c)
		c.queue_free()

func _main() -> void:
	_clear()
	_l("Act One", 64, Color.WHITE)
	_l("Someone has to look after the valley.", 24, Color(1, 1, 1, 0.55))
	if Save.exists(): _b("Continue", func():
		if not Save.restore(): Save.s = Save.fresh()
		_go())
	_b("New game", func():
		if Save.exists(): _confirm()
		else: _new())
	_b("Chapters", _chapters)
	_b("Quit", func(): get_tree().quit())
	_l("WASD move     Shift run     Space jump     E or left click use     Q or right click second action     Esc pause     F11 window", 17, Color(1, 1, 1, 0.45))

func _confirm() -> void:
	_clear()
	_l("Start again?", 44, Color.WHITE)
	_l("This replaces your saved progress.", 24, Color(1, 1, 1, 0.55))
	_b("Start again", _new)
	_b("Keep my progress", _main)

func _chapters() -> void:
	_clear()
	_l("Chapters", 44, Color.WHITE)
	_l("For testing. These skip ahead, replace your saved progress and spoil what comes before.", 20, Color(1, 1, 1, 0.55))
	for q in [["1   The Workshop", 0], ["2   Across the Hollow", 1], ["3   The Deep Works", 2], ["4   The Centre Piece", 3]]:
		_b(q[0], func():
			Save.chapter(q[1])
			_go())
	_b("Back", _main)

func _new() -> void:
	Save.s = Save.fresh()
	_go()

func _go() -> void:
	_clear()
	_l("...", 44, Color(1, 1, 1, 0.6))
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://game.tscn")

func _b(t: String, f: Callable) -> void:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", 30)
	b.custom_minimum_size.y = 66
	b.pressed.connect(f)
	_v.add_child(b)

func _l(t: String, s: int, c: Color) -> void:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", s)
	l.add_theme_color_override("font_color", c)
	_v.add_child(l)
