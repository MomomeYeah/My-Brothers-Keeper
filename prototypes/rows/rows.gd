extends Node3D
## THE ROWS: only the reveal of act two. One lever, and the light runs away from you.
const EMPTY := 14                                # the empty place, counted from the forge
var hall: Cavern
var player: Player
var opened := false
var lit := false
var done := false
var runs: Array = []
var lever: Node3D
var lamp: SpotLight3D
var _rib := 0

func _ready() -> void:
	hall = Cavern.new()
	add_child(hall)
	hall.build(0, EMPTY)
	hall.heart = 0.0; hall.env.ambient_light_energy = 0.012      # the rows must not show before the light reaches them
	for q in [5, -4, -12]: Kit.lamp(hall, Vector3(0, 1.6, q), Color(1, 0.7, 0.45), 0.5, 4.5)
	var z := Cavern.spot(0, EMPTY)
	hall.walkway(12, -420, Vector2(z + 1.6, z - 1.6))
	hall.rail(Vector3(-2, 0, 12), Vector3(2, 0, 12)); hall.rail(Vector3(-2, 0, -420), Vector3(2, 0, -420))
	for i in 9: Kit.box(hall, Vector3(1.6, 60, 2.4), Vector3(0, -30.4, -i * 50.0), hall.iron, false)
	# the way across to the first row, and the stretch of it that can be walked
	Kit.box(hall, Vector3(8.6, 0.3, 3.2), Vector3(6.2, -0.16, z), hall.iron)
	hall.rail(Vector3(2, 0, z + 1.6), Vector3(10.4, 0, z + 1.6)); hall.rail(Vector3(2, 0, z - 1.6), Vector3(10.4, 0, z - 1.6))
	Kit.wall(hall, Vector3(10.4, -1, z - 14), Vector3(15.4, 0, z + 14), hall.shell)
	Kit.blocker(hall, Vector3(0.4, 4, 28), Vector3(13.6, 2, z))
	for s in [-1.0, 1.0]:
		Kit.blocker(hall, Vector3(6, 4, 0.2), Vector3(13, 2, z + s * 14.0))
		Kit.blocker(hall, Vector3(0.2, 4, 12.4), Vector3(10.4, 2, z + s * 7.8))
		for i in range(1, 6): Kit.blocker(hall, Vector3(0.6, 2, 0.6), Vector3(12, 1, z + s * i * 2.5))
	for i in 23: Kit.box(hall, Vector3(0.02, 0.2, 0.025), Vector3(15.36, 0.9 + 0.32 * floorf(i / 8.0), z - 0.45 + (i % 8) * 0.12), Kit.mat(Color(0.8, 0.78, 0.7)), false, Vector3(0.12, 0, 0))
	Kit.use(hall, Vector3(1.4, 2.2, 1.6), Vector3(14.4, 1.2, z), func(): return "Look closer" if lit and not done else "", _closer)
	# two channels beside the walkway
	for s in [-1.0, 1.0]:
		var p := PackedVector3Array()
		for i in 131: p.append(Vector3(s * 7.0, -2.0, 34.0 - i * 10.0))
		var m := Cavern.melt(1300.0, 0.12)
		Kit.shape(hall, Cavern.ribbon(p, 1.6), Vector3.ZERO, m)
		runs.append(m)
		Kit.box(hall, Vector3(2.2, 0.8, 1300), Vector3(s * 7.0, -2.45, -616), hall.iron, false)
	Kit.box(hall, Vector3(0.7, 1.0, 0.5), Vector3(-1.4, 0.5, -20), hall.iron)
	lever = Node3D.new()
	lever.position = Vector3(-1.4, 1.0, -20); lever.rotation.x = 0.6
	hall.add_child(lever)
	Kit.box(lever, Vector3(0.06, 0.6, 0.06), Vector3(0, 0.3, 0), hall.stone, false)
	Kit.ball(lever, 0.08, Vector3(0, 0.62, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.5))
	Kit.use(hall, Vector3(0.9, 1.2, 0.8), Vector3(-1.4, 1.3, -20), func(): return "" if opened else "Open the last gate", open)
	Kit.lamp(hall, Vector3(-1.4, 2.6, -19.6), Color(1, 0.6, 0.3), 0.7, 5.0)
	lamp = SpotLight3D.new()                      # throws your shadow on the wall beside theirs
	lamp.position = Vector3(3.5, 1.9, z + 0.1); lamp.rotation.y = -PI / 2
	lamp.spot_range = 24; lamp.spot_angle = 38; lamp.light_color = Color(1, 0.5, 0.2); lamp.light_energy = 0.0; lamp.shadow_enabled = true
	hall.add_child(lamp)
	player = Player.spawn(self, Vector3(0, 0.1, 6))
	player.step_sound = "step_metal"
	player.kill_y = -30
	Cavern.cast_shadow_as(player, hall._figure(0, false))
	HUD.title("The Rows", "")
	Sfx.loop("drone_deep", -16.0, 4.0)

func open() -> void:
	opened = true
	create_tween().tween_property(lever, "rotation:x", -0.7, 0.5).set_trans(Tween.TRANS_BACK)
	Sfx.play("clang", -6.0, 0.8)
	await get_tree().create_timer(1.6, false).timeout
	Sfx.play("rumble", -4.0, 0.7)
	player.shake(0.5)
	create_tween().tween_property(hall, "heart", 0.8, 3.0)
	create_tween().tween_property(hall.env, "ambient_light_energy", 0.1, 8.0)
	var a := create_tween()                       # past you first, slowly
	a.tween_property(hall, "chan", 90.0, 7.0).from(-34.0)
	a.tween_property(hall, "chan", 1300.0, 17.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(5.5, false).timeout
	Sfx.play("awe_sleeper", -3.0)
	var b := create_tween()                       # and then the ribs, one after another
	b.tween_property(hall, "front", 160.0, 6.5).from(0.0)
	b.tween_property(hall, "front", 1500.0, 15.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	create_tween().tween_property(lamp, "light_energy", 90.0, 8.0)
	await b.finished
	lit = true
	HUD.now("Keys 1, 2 and 3 change the figures, and your shadow.", 6.0)

func _closer() -> void:
	done = true
	HUD.now("The same marks as in the cellar.", 4.0)
	HUD.say("The place is exactly your height.", 5.0)
	await get_tree().create_timer(16.0, false).timeout
	HUD.end_card("The Rows", "How big did it feel, and when did you see what they were?\n\nWhich of the three figures (keys 1, 2 and 3) felt right?")

func _process(_dt: float) -> void:
	for m in runs: m.set_shader_parameter("hi", hall.chan + 34.0)
	if hall.front > _rib * 50.0 + 6.0 and _rib < 24:
		Sfx.play("boom", -7.0 - _rib * 0.9, 0.75 + _rib * 0.012)
		if _rib < 5: player.shake(0.4 - _rib * 0.06)
		_rib += 1
	var k := Cavern.keys()
	if k > 0 and k - 1 != hall.look and not HUD.blocking():
		show_look(k - 1)

func show_look(i: int) -> void:
	hall.dress(i)
	Cavern.cast_shadow_as(player, hall._figure(0, false))
	HUD.now(Figure.NAMES[i], 2.5)
