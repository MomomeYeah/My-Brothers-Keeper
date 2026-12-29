extends Node3D
## POUR AND WALK: no model. Metal sets into bridges, and there is only ever enough for two of them.
const UNITS := 2
# name, from, to (ends of the bridge), where it joins the channel, which stands can work it
const SPANS := [
	["the first bridge", Vector3(0, 0, -12), Vector3(0, 0, -22), 17.0, [0, 1, 2]],
	["the side bridge", Vector3(4, 0, -28), Vector3(14, 0, -28), 28.0, [1]],
	["the second bridge", Vector3(0, 0, -34), Vector3(0, 0, -44), 39.0, [1, 2, 3]],
	["the third bridge", Vector3(0, 0, -56), Vector3(0, 0, -66), 61.0, [2, 3]],
]
const DECKS := [[-4, 4, 4, -12], [-4, 4, -22, -34], [-4, 4, -44, -56], [-4, 4, -66, -80], [14, 24, -22, -34]]     # x, x, z, z
const STANDS := [Vector3(-2.6, 0, -4), Vector3(-2.6, 0, -28), Vector3(-2.6, 0, -50), Vector3(-2.6, 0, -73)]
const START := -12.0                                        # the channel starts behind you, at z = 12

var hall: Cavern
var player: Player
var state := [0, 0, 0, 0]                                   # 0 empty, 1 changing, 2 set hard
var slab_m: Array = []
var solid: Array = []
var glow: Array = []
var handles := {}                                           # [stand, span] -> lever
var ingots: Array = []                                      # what is left in the ladle, shown on every stand
var channel: ShaderMaterial
var used := {}
var wheel := 0                                              # 0 lying on the far side, 1 carried, 2 fitted
var wheel_n: Node3D
var gate: Node3D
var busy := false
var solved := false
var moves := 0

func _ready() -> void:
	hall = Cavern.new()
	add_child(hall)
	hall.build(14, -1, 24)
	hall.work_light()
	var deck := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2)
	hall.heart = 0.16
	for d in DECKS: _deck(d, deck)
	for i in SPANS.size(): _span(i)
	for i in STANDS.size(): _stand(i, deck)
	var p := PackedVector3Array()
	for i in 126: p.append(Vector3(-6.0, -1.2, -START - i))
	channel = Cavern.melt(125.0, 0.2)
	Kit.shape(hall, Cavern.ribbon(p, 1.3), Vector3.ZERO, channel)
	Kit.box(hall, Vector3(1.8, 0.7, 125), Vector3(-6, -1.6, -50.5), hall.iron, false)
	_wheel()
	player = Player.spawn(self, Vector3(1.5, 0.1, 2))
	player.step_sound = "step_metal"
	player.kill_y = -25
	Cavern.cast_shadow_as(player, hall._figure(0, false))
	HUD.title("Pour and Walk", "")
	Sfx.loop("drone_deep", -16.0, 4.0)
	await get_tree().create_timer(5.0, false).timeout
	HUD.now("There is only enough metal for two bridges.", 5.0)

func free_metal() -> int: return UNITS - state.count(1) - state.count(2)

func _deck(d: Array, deck: Material) -> void:
	var a := Vector3(d[0], 0, d[2]); var c := Vector3(d[1], 0, d[3])
	Kit.box(hall, Vector3(c.x - a.x, 0.4, a.z - c.z), (a + c) / 2 - Vector3(0, 0.2, 0), deck)
	Kit.box(hall, Vector3(5, 90, 6), (a + c) / 2 - Vector3(0, 45.4, 0), hall.shell, false)
	Kit.lamp(hall, (a + c) / 2 + Vector3(2.4 if a.x < 0 else 0.0, 3.2, 0), Color(1, 0.75, 0.5), 2.6, 12.0)
	# railings, open only where a bridge can meet the deck
	for e in [[a, Vector3(c.x, 0, a.z)], [Vector3(a.x, 0, c.z), c], [a, Vector3(a.x, 0, c.z)], [Vector3(c.x, 0, a.z), c]]:
		var cut := Vector3.INF
		for s in SPANS:
			for k in [s[1], s[2]]:
				if Geometry3D.get_closest_point_to_segment(k, e[0], e[1]).distance_to(k) < 0.1: cut = k
		if cut == Vector3.INF: hall.rail(e[0], e[1]); continue
		var u: Vector3 = (e[1] - e[0]).normalized()
		hall.rail(e[0], cut - u * 1.2); hall.rail(cut + u * 1.2, e[1])

func _span(i: int) -> void:
	var a: Vector3 = SPANS[i][1]; var c: Vector3 = SPANS[i][2]
	var mid := (a + c) / 2
	var n := Node3D.new()
	n.position = mid; n.basis = Basis.looking_at((c - a).normalized())
	hall.add_child(n)
	for s in [-1.0, 1.0]: Kit.box(n, Vector3(0.12, 0.3, 10), Vector3(s * 1.2, -0.12, 0), hall.iron, false)      # the empty mould
	for j in 6: Kit.box(n, Vector3(2.4, 0.08, 0.1), Vector3(0, -0.24, -5 + j * 2), hall.iron, false)
	var m := Cavern.melt(10.0, 0.35, true, 2.2)
	Kit.shape(n, Cavern.ribbon(PackedVector3Array([Vector3(0, 0, 5), Vector3(0, 0, 0), Vector3(0, 0, -5)]), 2.3), Vector3(0, -0.02, 0), m)
	Kit.shape(n, Cavern.ribbon(PackedVector3Array([Vector3(0, 0, 5), Vector3(0, 0, 0), Vector3(0, 0, -5)]), 2.3), Vector3(0, -0.2, 0), m)
	slab_m.append(m)
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 0.3, 10.1)
	cs.shape = box; cs.position.y = -0.17; cs.disabled = true
	b.add_child(cs); n.add_child(b)
	solid.append(cs)
	for s in [-1.0, 1.0]: Kit.blocker(n, Vector3(0.1, 3, 10), Vector3(s * 1.2, 1.5, 0))
	glow.append(Kit.lamp(n, Vector3(0, 1.2, 0), Color(1, 0.42, 0.12), 0.0, 14.0))

func _stand(i: int, deck: Material) -> void:
	var at: Vector3 = STANDS[i]
	# a slab laid out like the decks around it: ahead is ahead, behind is behind
	Kit.box(hall, Vector3(1.0, 0.95, 1.5), at + Vector3(0, 0.475, 0), deck)
	for k in SPANS.size():
		if not i in SPANS[k][4]: continue
		var mid: Vector3 = (SPANS[k][1] + SPANS[k][2]) / 2 - Vector3(0, 0, DECKS[i][2] + DECKS[i][3]) / 2.0
		var spot := Vector3(0.3 if k == 1 else -0.05, 0.95, 0.0 if k == 1 else clampf(mid.z * 0.035, -0.55, 0.55))
		var h := Node3D.new()
		h.position = at + spot; h.rotation.x = 0.5
		hall.add_child(h)
		Kit.box(h, Vector3(0.04, 0.26, 0.04), Vector3(0, 0.13, 0), hall.stone, false)
		Kit.ball(h, 0.05, Vector3(0, 0.28, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.4))
		handles[[i, k]] = h
		Kit.use(hall, Vector3(0.24, 0.42, 0.24), at + spot + Vector3(0, 0.18, 0), func(): return _prompt(k), func(): work(k))
	for u in UNITS:
		var m := Kit.mat(Color(1, 0.4, 0.1), 0.7, 0.0, 2.5)
		Kit.box(hall, Vector3(0.1, 0.06, 0.24), at + Vector3(-0.38, 0.99, -0.2 + u * 0.4), m, false)
		ingots.append([u, m])

func _wheel() -> void:
	wheel_n = Node3D.new()
	wheel_n.position = Vector3(20, 0.95, -28)
	hall.add_child(wheel_n)
	Kit.box(hall, Vector3(1, 0.9, 1), Vector3(20, 0.45, -28), hall.iron)
	var t := TorusMesh.new()
	t.inner_radius = 0.32; t.outer_radius = 0.42
	Kit.shape(wheel_n, t, Vector3.ZERO, hall.stone)
	for j in 3: Kit.box(wheel_n, Vector3(0.72, 0.05, 0.06), Vector3.ZERO, hall.stone, false, Vector3(0, j * PI / 3, 0))
	Kit.use(hall, Vector3(1, 0.7, 1), Vector3(20, 1.1, -28), func(): return "Take the wheel" if wheel == 0 else "", func():
		wheel = 1; wheel_n.hide(); Sfx.play("click", -5.0, 0.6))
	gate = Node3D.new()
	gate.position = Vector3(0, 0, -79)
	hall.add_child(gate)
	for s in [-1.0, 1.0]: Kit.box(gate, Vector3(0.5, 3.4, 0.5), Vector3(s * 1.4, 1.7, 0), hall.iron)
	Kit.box(gate, Vector3(3.3, 0.5, 0.5), Vector3(0, 3.4, 0), hall.iron, false)
	Kit.cyl(gate, 0.09, 0.09, 0.5, Vector3(0, 1.4, 0.1), hall.iron, false, Vector3(PI / 2, 0, 0))
	Kit.box(gate, Vector3(2.4, 0.3, 0.2), Vector3(0, 1.4, -0.1), hall.iron, false)
	Kit.use(hall, Vector3(1.6, 1.6, 0.8), Vector3(0, 1.4, -78.7), func():
		if solved: return ""
		return ["The wheel is missing", "Fit the wheel", "Turn the wheel"][wheel], _gate)

func _prompt(k: int) -> String:
	if busy or solved: return ""
	if state[k] == 2: return "Melt %s and take the metal back" % SPANS[k][0]
	return "Pour %s" % SPANS[k][0] if free_metal() > 0 else "No metal left. Melt a bridge first"

func work(k: int) -> void:
	if busy or solved: return
	if state[k] == 0 and free_metal() == 0:
		Sfx.play("clang", -14.0, 1.4)
		return
	busy = true
	moves += 1
	for key in handles:
		if key[1] == k: create_tween().tween_property(handles[key], "rotation:x", 0.5 if state[k] == 2 else -0.5, 0.3)
	Sfx.play("clang", -9.0, 0.9)
	if state[k] == 0: await _fill(k)
	else: await _melt(k)
	busy = false

func _fill(k: int) -> void:
	state[k] = 1
	var m: ShaderMaterial = slab_m[k]
	var to: float = SPANS[k][3] - START
	Sfx.play("rumble", -11.0, 0.9)
	await _along(0.0, to)
	m.set_shader_parameter("cool", 0.0)
	Sfx.play("sizzle", -12.0, 0.6)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), 0.0, 10.2, 1.4)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 1.4)
	t.tween_interval(0.5)
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 0.0, 1.0, 2.0)
	t.parallel().tween_property(glow[k], "light_energy", 0.7, 2.0)
	await t.finished
	solid[k].set_deferred("disabled", false)
	state[k] = 2
	Sfx.play("thump", -4.0, 0.8)
	if not used.has(k):                                     # every new bridge leaves the hall a little brighter
		used[k] = true
		create_tween().tween_property(hall, "front", used.size() * 62.0, 3.0).from(maxf(hall.front, 0.0))
		create_tween().tween_property(hall, "heart", 0.16 + used.size() * 0.09, 3.0)
		Sfx.play("boom", -9.0, 0.8)

func _melt(k: int) -> void:
	state[k] = 1
	solid[k].set_deferred("disabled", true)
	var m: ShaderMaterial = slab_m[k]
	Sfx.play("sizzle", -12.0, 0.5)
	var t := create_tween()
	t.tween_method(func(v: float): m.set_shader_parameter("cool", v), 1.0, 0.0, 0.8)
	t.parallel().tween_property(glow[k], "light_energy", 3.5, 0.8)
	t.tween_method(func(v: float): m.set_shader_parameter("hi", v), 10.2, 0.0, 1.0)
	t.parallel().tween_property(glow[k], "light_energy", 0.0, 1.0)
	await t.finished
	await _along(SPANS[k][3] - START, 0.0)
	state[k] = 0

## A slug of metal in the channel, going from one place to another.
func _along(a: float, b: float) -> void:
	var t := create_tween()
	t.tween_method(func(v: float):
		var tail := v - signf(b - a) * minf(absf(v - a), 14.0)
		channel.set_shader_parameter("lo", minf(v, tail)); channel.set_shader_parameter("hi", maxf(v, tail)), a, b, absf(b - a) / 38.0)
	await t.finished
	channel.set_shader_parameter("lo", 0.0); channel.set_shader_parameter("hi", 0.0)

func _gate() -> void:
	if wheel == 0 or busy:
		Sfx.play("clang", -16.0, 1.3)
		return
	if wheel == 1:
		wheel = 2
		wheel_n.reparent(gate, false)
		wheel_n.position = Vector3(0, 1.4, 0.4); wheel_n.rotation = Vector3(PI / 2, 0, 0); wheel_n.show()
		Sfx.play("clang", -5.0, 1.0)
		return
	solved = true
	create_tween().tween_property(wheel_n, "rotation:z", TAU, 2.5).set_trans(Tween.TRANS_QUAD)
	Sfx.play("groan", -5.0, 0.9)
	await get_tree().create_timer(2.0, false).timeout
	# everything you built melts behind you and goes on ahead
	for k in 4:
		if state[k] == 2:
			var m: ShaderMaterial = slab_m[k]
			create_tween().tween_method(func(v: float): m.set_shader_parameter("cool", v), 1.0, 0.0, 1.5)
			create_tween().tween_property(glow[k], "light_energy", 4.0, 1.5)
	var c := create_tween()
	c.tween_method(func(v: float): channel.set_shader_parameter("hi", v), 0.0, 126.0, 4.0)
	Sfx.play("awe_sleeper", -4.0)
	player.shake(0.4)
	create_tween().tween_property(hall, "heart", 0.9, 5.0)
	var t := create_tween()
	t.tween_interval(2.0)
	t.tween_property(hall, "front", 1500.0, 15.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	await get_tree().create_timer(6.0, false).timeout
	HUD.end_card("Pour and Walk", "You worked the metal %d times. The fewest is 6.\n\nWas it good to build your own way across?" % moves)

func _process(_dt: float) -> void:
	for q in ingots: q[1].emission_energy_multiplier = 2.5 if q[0] < free_metal() else 0.02
