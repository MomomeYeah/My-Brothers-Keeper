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
	_v.custom_minimum_size.y = 0
	_v.reset_size(); _v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func _main() -> void:
	_clear()
	_l("My Brother's Keeper", 64, Color.WHITE)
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

## Each act opens to show its chapters, and closes the other.
const ACTS := [["Act one", ["1   The Workshop", "2   Across the Hollow", "3   The Deep Works", "4   The Centre Piece", "5   The Ring of Stones"]],
	["Act two", ["1   The First Lever", "2   The Lower Pipe", "3   The Upper Pipe", "4   The Last Pipe", "5   The Last Lever", "6   Across"]]]

func _chapters() -> void:
	_clear()
	_v.custom_minimum_size.y = 730                          # room for the longest list, so that nothing you have clicked moves
	_l("Chapters", 44, Color.WHITE)
	_l("For testing. These skip ahead, replace your saved progress and spoil what comes before.", 20, Color(1, 1, 1, 0.55))
	var lists := []; var arrows := []
	for a in ACTS.size():
		var head := _b(ACTS[a][0], func():
			for i in lists.size():
				lists[i].visible = i == a and not lists[i].visible
				arrows[i].rotation = PI / 2 if lists[i].visible else 0.0)
		var arrow := Polygon2D.new()
		arrow.polygon = PackedVector2Array([Vector2(-6, -9), Vector2(8, 0), Vector2(-6, 9)])
		arrow.color = Color(1, 1, 1, 0.75); arrow.position = Vector2(34, 33)
		head.add_child(arrow); arrows.append(arrow)
		var inset := MarginContainer.new()
		for side in ["margin_left", "margin_right"]: inset.add_theme_constant_override(side, 50)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 6)
		inset.add_child(list); inset.hide()
		_v.add_child(inset); lists.append(inset)
		for i in ACTS[a][1].size():
			_b(ACTS[a][1][i], func():
				if a == 0: Save.chapter(i)
				else: Save.climb(i - 1)
				_go(), list, 24, 48)
	_b("Back", _main)

func _new() -> void:
	Save.s = Save.fresh()
	_go()

func _go() -> void:
	_clear()
	_l("...", 44, Color(1, 1, 1, 0.6))
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(Save.scene())

func _b(t: String, f: Callable, on: Control = _v, font := 30, tall := 66) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", font)
	b.custom_minimum_size.y = tall
	b.pressed.connect(f)
	on.add_child(b)
	return b

func _l(t: String, s: int, c: Color) -> void:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", s)
	l.add_theme_color_override("font_color", c)
	_v.add_child(l)
