extends Control
## The start menu, over a slowly turning view of the valley. The view is six ready-made pictures (tests/bake_menu.gd),
## so it costs next to nothing to draw. If they can't be loaded, the plain dark background stays.
const VIEW := "res://act_one/assets/baked/menu.jpg"
const TURN := 2.5                    # degrees a second
const AMBER := Color(1.0, 0.8, 0.45)
var _yaw := deg_to_rad(-20.0)        # starts a little west of north, towards the tower
var _view: ShaderMaterial
var _v: VBoxContainer
var _bg: ColorRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg = ColorRect.new()
	_bg.color = Color(0.045, 0.05, 0.055)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	_look_out(VIEW)
	_v = VBoxContainer.new()
	_v.set_anchors_preset(Control.PRESET_CENTER)
	_v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_v.grow_vertical = Control.GROW_DIRECTION_BOTH
	_v.custom_minimum_size = Vector2(700, 0)
	_v.add_theme_constant_override("separation", 14)
	add_child(_v)
	_main()

## Puts the view over the plain background. False if there is nothing to show.
func _look_out(path: String) -> bool:
	_bg.material = null; _view = null
	var pic := load(path) as TextureLayered if ResourceLoader.exists(path) else null
	if pic == null: return false
	_view = ShaderMaterial.new()
	_view.shader = load("res://menu_view.gdshader")
	_view.set_shader_parameter("view", pic)
	_bg.material = _view
	_turn(0.0)
	return true

func _turn(dt: float) -> void:
	if _view == null: return
	_yaw = wrapf(_yaw + deg_to_rad(TURN) * dt, -PI, PI)
	_view.set_shader_parameter("yaw", _yaw)
	_view.set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))

func _process(dt: float) -> void: _turn(dt)

func _clear() -> void:
	for c in _v.get_children():
		_v.remove_child(c)
		c.queue_free()
	_v.custom_minimum_size.y = 0
	_v.reset_size(); _v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func _main() -> void:
	_clear()
	_l("My Brother's Keeper", 64, Color.WHITE)
	_l("Someone has to look after the valley.", 24, Color(1, 1, 1, 0.8))
	if Save.crashed: _l("The game closed while it was loading last time, so graphics are now set to Low.\nYou can change this in Settings.", 22, AMBER)
	if Save.exists(): _b("Continue", func():
		if not Save.restore(): Save.s = Save.fresh()
		_go())
	_b("New game", func():
		if Save.exists(): _confirm()
		else: _new())
	_b("Chapters", _chapters)
	_b("Settings", _settings)
	_b("Quit", func(): get_tree().quit())
	_l("WASD move     Shift run     Space jump     E or left click use     Q or right click second action     Esc pause     F11 window", 17, Color(1, 1, 1, 0.8))

## Asked once, before any world is loaded.
func _ask() -> void:
	_clear()
	_l("Choose your graphics", 44, Color.WHITE)
	for k in Graphics.ABOUT:
		_b(k.capitalize() + ("   (recommended)" if k == Graphics.suggested() else ""), func(): Graphics.choose(k); _go())
		_l(Graphics.ABOUT[k], 22, Color(1, 1, 1, 0.8))
	_l("You can change this later in Settings.", 20, Color(1, 1, 1, 0.8))
	_b("Back", _main)

func _settings() -> void:
	_clear()
	_l("Settings", 44, Color.WHITE)
	_l("Graphics", 20, Color(1, 1, 1, 0.8))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_v.add_child(row)
	var about := Label.new()
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about.add_theme_font_size_override("font_size", 20)
	var now: String = Save.opts.preset if Save.opts.preset != "" else Graphics.suggested()
	var group := ButtonGroup.new()
	for k in Graphics.ABOUT:
		var b := _b(k.capitalize(), func(): Graphics.choose(k); about.text = Graphics.ABOUT[k], row, 26, 56)
		b.toggle_mode = true; b.button_group = group; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_color_override("font_pressed_color", AMBER); b.add_theme_color_override("font_hover_pressed_color", AMBER)
		b.set_pressed_no_signal(k == now)
	about.text = Graphics.ABOUT[now]
	_v.add_child(about)
	HUD.options(_v)
	_b("Back", _main)

func _confirm() -> void:
	_clear()
	_l("Start again?", 44, Color.WHITE)
	_l("This replaces your saved progress.", 24, Color(1, 1, 1, 0.8))
	_b("Start again", _new)
	_b("Keep my progress", _main)

## Each act opens to show its chapters, and closes the other.
const ACTS := [["Act one", ["1   The Workshop", "2   Across the Hollow", "3   The Deep Works", "4   The Centre Piece", "5   The Ring of Stones"]],
	["Act two", ["1   The First Lever", "2   The Lower Pipe", "3   The Upper Pipe", "4   The Last Pipe", "5   The Last Lever", "6   Across"]]]

func _chapters() -> void:
	_clear()
	_v.custom_minimum_size.y = 730                          # room for the longest list, so that nothing you have clicked moves
	_l("Chapters", 44, Color.WHITE)
	_l("For testing. These skip ahead, replace your saved progress and spoil what comes before.", 20, Color(1, 1, 1, 0.8))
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
	if Save.opts.preset == "" and not Graphics.forced():
		_ask(); return
	Save.crashed = false
	_clear()
	_l("...", 44, Color(1, 1, 1, 0.6))
	await get_tree().process_frame
	await get_tree().process_frame
	Save.enter()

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
