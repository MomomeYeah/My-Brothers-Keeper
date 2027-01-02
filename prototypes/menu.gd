extends Control
const ACTS := {
	"Act one": [
		["The Model", "A quiet room. A table. A door that will not open.", "res://model/model.tscn"],
		["Behind the Wall", "Please enjoy these clean, well-lit tests.", "res://wall/wall.tscn"],
		["The Sleeper", "Fog, old machinery, and some very regular hills.", "res://sleeper/sleeper.tscn"],
	],
	"Act two": [
		["The Rows", "Test 1. One lever in the dark.", "res://rows/rows.tscn"],
		["The Rib Table", "Test 2. Rebuild the model so that the metal can cross.", "res://ribs/ribs.tscn"],
		["Pour and Walk", "Test 3. Build your own way over, with too little metal.", "res://pour/pour.tscn"],
		["The Heart", "Test 4. The opening, and one full loop.", "res://heart/heart.tscn"],
		["The Climb", "Test 5. The same puzzle, climbing towards the heart.", "res://climb/climb.tscn"],
		["The Ascent", "Act two, start to finish. F1 to F5 jump to a level or the end.", "res://ascent/ascent.tscn"],
	],
	"Act three": [
		["The Rings", "Test 1. Ride the turning rings of a broken face. F2 frees every ring, F3 skips to the end, F4 changes how the map lies.", "res://rings/rings.tscn"],
		["The Cube", "Test 2. Put a mind back together from the hills it fell into. F2 finds every piece, F3 skips to the end.", "res://cube/cube.tscn"],
	],
}
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.055, 0.065)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.custom_minimum_size = Vector2(820, 0)
	v.add_theme_constant_override("separation", 14)
	add_child(v)
	_l(v, "Prototypes", 48, Color.WHITE)
	_l(v, "Throwaway prototypes. Notice where you stop just to look.", 24, Color(1, 1, 1, 0.6))
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 48)
	v.add_child(acts)
	for name_ in ACTS:
		var col := VBoxContainer.new()
		col.custom_minimum_size.x = 480
		col.add_theme_constant_override("separation", 6)
		acts.add_child(col)
		_l(col, name_, 32, Color(1.0, 0.8, 0.5))
		for g in ACTS[name_]:
			var b := Button.new()
			b.text = g[0]
			b.add_theme_font_size_override("font_size", 24)
			b.custom_minimum_size.y = 44
			b.pressed.connect(func(): get_tree().change_scene_to_file(g[2]))
			col.add_child(b)
			var l := _l(col, g[1], 18, Color(1, 1, 1, 0.5))
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(480, 58)
	var q := Button.new()
	q.text = "Quit"
	q.add_theme_font_size_override("font_size", 24)
	q.pressed.connect(func(): get_tree().quit())
	v.add_child(q)
	_l(v, "WASD move   Shift run   Space jump   E or left click use   Q or right click turn back   Esc pause   F11 window", 18, Color(1, 1, 1, 0.45))

func _l(p: Node, t: String, s: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", s)
	l.add_theme_color_override("font_color", c)
	p.add_child(l)
	return l
