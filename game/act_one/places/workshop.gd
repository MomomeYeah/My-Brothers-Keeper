class_name Workshop extends Node3D
## The workshop, its cellar and the table. The table faces the big north window.
const FLOOR := 20.0
const CELLAR := 14.6
const TABLE := Vector3(0, 20.98, 77.4)       # where the centre of the valley sits on the table

## The teeth on the broken end of each ridge piece, as [left, right], and the notches they fit.
const KEYS := [[[-0.095, -0.03]], [[-0.08, -0.035], [0.035, 0.08]], [[-0.035, 0.035]], [[0.0, 0.03], [0.06, 0.095]]]

var g                                        # the game
var mini: Valley
var lamps: Array = []
var door: Node3D
var door_block: StaticBody3D
var lift: Lift
var slots := {}
var glint: MeshInstance3D
var ghost: Node3D                            # where the piece in hand would go
var ghost_key := ""
static var _ghostly: ShaderMaterial
const BECKON := 4.5
var beckon := 0.0                            # seconds left of the west ridge glowing on the table, to say "here first"
var _call: ShaderMaterial
var _calling: Node3D                         # its shape in the empty gap, if it is not there yet
var _lit: Array = []                         # or the ridge itself

static func build(game: Node3D) -> Workshop:
	var w := Workshop.new()
	w.g = game
	game.add_child(w)
	w._shell()
	w._table()
	w._things()
	return w

func _shell() -> void:
	var m := Kit.stone(Color(0.5, 0.46, 0.4), 0.18, 0.92, 0.0, true, Vector2(1.6, 0.8), 0.03, 0.7)
	var fl := Kit.stone(Color(0.4, 0.36, 0.31), 0.3, 0.8, 0.0, true, Vector2(1.4, 1.4), 0.03, 0.7)
	var beam := Kit.stone(Color(0.27, 0.19, 0.13), 0.5, 0.85, 0.0, true, Vector2.ZERO, 0.02, 0.9)
	var W := func(ax, ay, az, bx, by, bz, mm = m): Kit.wall(self, Vector3(ax, ay, az), Vector3(bx, by, bz), mm)
	# foundations and cellar
	W.call(-9, 9, 71, 9, 20, 73); W.call(-9, 9, 89, 9, 20, 91)
	W.call(-9, 9, 73, -8, 20, 89); W.call(8, 9, 73, 9, 20, 89)
	W.call(-8, 13.8, 73, 3, CELLAR, 89, fl); W.call(7, 13.8, 73, 8, CELLAR, 89, fl)
	W.call(3, 13.8, 73, 7, CELLAR, 84, fl); W.call(3, 13.8, 88, 7, CELLAR, 89, fl)
	# lift housing in the cellar
	W.call(2.2, CELLAR, 84, 3, 19.4, 89); W.call(7, CELLAR, 84, 8, 19.4, 89); W.call(3, CELLAR, 88, 7, 19.4, 89)
	W.call(2.2, 18, 83.7, 8, 19.4, 84.1)
	# upper floor, open over the stairs
	W.call(-5.4, 19.4, 71, 9, FLOOR, 91, fl); W.call(-9, 19.4, 71, -5.4, FLOOR, 77, fl)
	W.call(-9, 19.4, 86.6, -5.4, FLOOR, 91, fl); W.call(-9, 19.4, 77, -8, FLOOR, 86.6, fl)
	_stairs(Vector3(-6.7, CELLAR, 86.5), Vector3(-6.7, FLOOR, 77), 2.6, fl)
	W.call(-5.4, FLOOR, 77.6, -5.1, 21.0, 86.9); W.call(-8, FLOOR, 86.6, -5.1, 21.0, 86.9)
	# upper walls: glass to the north and in the front corners
	W.call(-9, FLOOR, 71, 9, 20.7, 71.7)
	for x in [-9.0, -4.6, 4.2, 8.6]: W.call(x, 20.7, 71.1, x + 0.4, 27.2, 71.6, beam)
	W.call(-9, 27.2, 71, 9, 28, 71.8, beam)
	W.call(-9, FLOOR, 71.7, -8.4, 20.7, 73.0); W.call(-9, FLOOR, 73.0, -8.4, 28, 73.4, beam)
	W.call(-9, 23.4, 73.4, -8.4, 28, 76.4); W.call(-9, FLOOR, 76.4, -8.4, 28, 91)
	W.call(-9, 27.2, 71, -8.4, 28, 73)
	W.call(8.4, FLOOR, 71.7, 9, 20.7, 77); W.call(8.4, 27.2, 71, 9, 28, 77); W.call(8.4, FLOOR, 77, 9, 28, 91)
	W.call(-9, FLOOR, 90.4, 9, 28, 91)
	W.call(-9.6, 28, 70.4, 9.6, 28.6, 91.6)
	for z in [75.0, 80.0, 85.0, 89.5]: Kit.wall(self, Vector3(-8.4, 27.4, z), Vector3(8.4, 28, z + 0.4), beam, false)
	Kit.blocker(self, Vector3(18, 8, 0.4), Vector3(0, 24, 71.2))
	Kit.blocker(self, Vector3(0.4, 8, 2.2), Vector3(-8.7, 24, 72)); Kit.blocker(self, Vector3(0.4, 8, 6), Vector3(8.7, 24, 74))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.75, 0.85, 0.85, 0.05); glass.roughness = 0.02
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var gl := Kit.wall(self, Vector3(-8.6, 20.7, 71.3), Vector3(8.6, 27.2, 71.34), glass, false) as MeshInstance3D
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# way out: landing, stairs down to the west, and a sliding door that starts open
	W.call(-12, 13, 73.2, -9, FLOOR, 76.6, fl)
	_stairs(Vector3(-23.6, 14.0, 74.9), Vector3(-12, FLOOR, 74.9), 3.2, fl)
	door = Kit.box(self, Vector3(0.25, 3.3, 3.0), Vector3(-9.2, 21.7, 78.0), beam, false)
	door_block = Kit.blocker(self, Vector3(0.6, 3.4, 3.0), Vector3(-8.9, 21.7, 74.9))
	door_block.collision_layer = 0
	for p in [Vector3(-3.5, 25.4, 82), Vector3(3.8, 25.4, 82), Vector3(5.5, 25.0, 88)]:
		_lamp(p, 2.4, 12.0)
	_lamp(Vector3(-2, 18.2, 81), 2.0, 10.0)
	_lamp(Vector3(5, 18.4, 83), 1.0, 6.0)
	_lamp(Vector3(-3.0, 18.7, 75.4), 0.9, 5.5)          # for the tally marks

func _lamp(p: Vector3, e: float, r: float) -> void:
	var glow := Kit.mat(Color(1.0, 0.72, 0.4), 0.6, 0, 3.0)
	Kit.box(self, Vector3(0.05, 28 - p.y if p.y > 20 else 19.4 - p.y, 0.05), Vector3(p.x, (p.y + (28.0 if p.y > 20 else 19.4)) / 2, p.z), Kit.mat(Color(0.1, 0.09, 0.08)), false)
	Kit.cyl(self, 0.1, 0.34, 0.3, p + Vector3(0, 0.12, 0), Kit.mat(Color(0.15, 0.13, 0.11), 0.6, 0.5), false)
	Kit.ball(self, 0.13, p, glow)
	lamps.append([Kit.lamp(self, p - Vector3(0, 0.25, 0), Color(1.0, 0.72, 0.42), e, r, e > 2.0), glow, e])

func _stairs(a: Vector3, b: Vector3, w: float, m: Material) -> void:
	var d := b - a
	var bs := Basis.looking_at(d.normalized())
	var ramp := Kit.box(self, Vector3(w, 0.3, d.length() + 0.3), (a + b) / 2 - bs.y * 0.15, m, true, bs.get_euler())
	for c in ramp.get_children(): if c is MeshInstance3D: c.visible = false
	var n := int(absf(d.y) / 0.22)
	var across := Vector3(w, 0, 0) if absf(d.z) > absf(d.x) else Vector3(0, 0, w)
	for k in n:
		var p := a.lerp(b, (k + 0.5) / n)
		var run := Vector3(absf(d.x), 0, absf(d.z)) / n
		Kit.box(self, across + run + Vector3(0, 0.5, 0), p - Vector3(0, 0.27, 0), m, false)

# ------------------------------------------------------------ the table

func _table() -> void:
	var wood := Kit.stone(Color(0.3, 0.2, 0.13), 0.9, 0.55, 0.0, true, Vector2.ZERO, 0.02, 0.9)
	var slate := Kit.stone(Color(0.13, 0.14, 0.15), 0.6, 0.85, 0.0, true, Vector2.ZERO, 0.02, 0.6)
	Kit.box(self, Vector3(2.9, 0.86, 3.0), Vector3(0, 20.43, 76.95), slate)
	for s in [-1.0, 1.0]: Kit.box(self, Vector3(0.12, 0.96, 3.24), Vector3(1.51 * s, 20.46, 76.95), wood)
	for s in [-1.0, 1.0]: Kit.box(self, Vector3(3.14, 0.96, 0.12), Vector3(0, 20.46, 76.95 + 1.56 * s), wood)
	mini = Valley.make("mini")
	mini.position = TABLE
	mini.scale = Vector3.ONE * Valley.TINY
	add_child(mini)
	# broken sockets where the pieces belong: each takes only the piece whose edge fits it
	for i in 4:
		var n := Node3D.new()
		n.position = Vector3(Valley.X[i], 0, Valley.ROOT_Z - 15) * Valley.TINY + Vector3(0, 20.875, TABLE.z)
		add_child(n)
		Kit.box(n, Vector3(0.23, 0.07, 0.05), Vector3(0, 0, 0.02), Valley.pale, false)
		var x := -0.115
		for q in KEYS[i] + [[0.115, 0.115]]:
			if q[0] - x > 0.004: Kit.box(n, Vector3(q[0] - x, 0.07, 0.05), Vector3((q[0] + x) / 2, 0, -0.03), Valley.pale, false)
			x = q[1]
	# which way is which: north is the way the window looks
	for q in [["N", 0.0, 75.39], ["S", 0.0, 78.51], ["W", -1.51, 76.95], ["E", 1.51, 76.95]]:
		Kit.text(self, q[0], Vector3(q[1], 20.952, q[2]), Vector3(-PI / 2, 0, 0), 0.0014, Color(0.95, 0.76, 0.42))
	Kit.compass(self, Vector3(3.9, FLOOR + 0.02, 74.6), 0.75)
	var tm := Valley.TROOT + Vector3(Valley.TDIR.x, 0, Valley.TDIR.y) * 34.0

	# hands-on parts
	var T := func(v: Vector3) -> Vector3: return v * Valley.TINY + TABLE
	for i in 4:
		slots["r%d" % i] = Kit.use(self, Vector3(0.27, 0.3, 0.98), T.call(Vector3(Valley.X[i], 0, Valley.ROOT_Z - 74)) + Vector3(0, 0.06, 0),
			g.ridge_prompt.bind(i), g.ridge_use.bind(i, 1), g.ridge_use.bind(i, -1), g.ridge_alt.bind(i))
	var ws := Kit.use(self, Vector3(0.27, 0.26, 0.46), T.call(tm) + Vector3(0, 0.03, 0), g.west_prompt, g.west_use.bind(1), g.west_use.bind(-1), g.west_alt)
	ws.rotation.y = atan2(-Valley.TDIR.x, -Valley.TDIR.y)
	slots["west"] = ws
	var bp := Valley.TROOT + Vector3(Valley.TDIR.x, 0, Valley.TDIR.y) * 92.0
	var bl := Kit.use(self, Vector3(0.26, 0.4, 0.28), T.call(bp) + Vector3(0, 0.1, 0), func(): return "" if g.busy or g.revealed or g.fallen() else "Press the loose hill", g.press_bell)
	bl.rotation.y = ws.rotation.y
	slots["bell"] = bl
	slots["core"] = Kit.use(self, Vector3(0.34, 0.12, 0.3), T.call(Vector3(0, 0, -5)) + Vector3(0, 0.03, 0), g.core_prompt, g.core_use)
	glint = Kit.ball(self, 0.012, T.call(bp) + Vector3(0, 0.27, 0), Kit.mat(Color(1, 0.75, 0.4), 1, 0, 4.0))

func _things() -> void:
	var wood := Kit.stone(Color(0.32, 0.22, 0.15), 0.9, 0.7, 0.0, true, Vector2.ZERO, 0.02, 0.9)
	Kit.wall(self, Vector3(-1.5, 20.85, 89.0), Vector3(4.5, 20.97, 90.3), wood)
	for x in [-1.3, 4.3]: Kit.wall(self, Vector3(x - 0.1, 20, 89.1), Vector3(x + 0.1, 20.85, 90.2), wood)
	for k in 4:       # books and a jar on the bench; nothing that could pass for a piece of the table
		Kit.box(self, Vector3(0.34 - 0.03 * k, 0.05, 0.25 - 0.02 * k), Vector3(-0.7, 21.0 + 0.052 * k, 89.7), Kit.mat([Color(0.24, 0.11, 0.08), Color(0.13, 0.17, 0.13), Color(0.27, 0.2, 0.11), Color(0.12, 0.13, 0.18)][k], 0.75), false, Vector3(0, 0.3 * k - 0.4, 0))
	Kit.cyl(self, 0.08, 0.1, 0.24, Vector3(3.6, 21.09, 89.8), Kit.mat(Color(0.42, 0.25, 0.16), 0.6), false)
	for k in 4: Kit.wall(self, Vector3(8.0, 20.6 + k * 0.9, 80), Vector3(8.4, 20.68 + k * 0.9, 87), wood, false)
	for k in 11: _books(k)
	# tally marks: one stroke for every time someone has started work here
	var chalk := Kit.mat(Color(0.8, 0.78, 0.72), 0.95)          # plain, because a stone surface is lost against the wall
	for k in 143: Kit.box(self, Vector3(0.025, 0.2, 0.012), Vector3(-7.4 + (k % 29) * 0.13 + 0.05 * floor((k % 29) / 5.0), 18.4 - (k / 29) * 0.36, 73.01), chalk, false, Vector3(0, 0, 0.05 * sin(k * 3.0)))
	Kit.note(self, Vector3(-4.9, 16.28, 73.04), 0.0, "UNDER THE MARKS, IN NARROW SLANTING WRITING", "I do not remember making these marks.\n\nI have added mine.\n\nThe stairs are behind you. Begin with the table.")
	Kit.note(self, Vector3(1.6, 21.5, 90.34), PI, "PINNED OVER THE BENCH, IN NARROW SLANTING WRITING", "Missing from the table:\n\nThe west ridge. In the winding house, end of the west path.\n\nThe four ridges. East House, across the water. Lower the west ridge first and the water lets itself out.\n\nThe middle. Below. I put it where it would be hard to reach, and I had a reason.")
	# cellar: crates, no bed, no stove
	for q in [[-3.2, 74.2, 1.0], [-2.0, 74.0, 0.8], [-2.7, 74.1, 0.7], [6.6, 75.0, 1.1]]:
		Kit.box(self, Vector3.ONE * q[2], Vector3(q[0], CELLAR + q[2] / 2 + (0.95 if q[2] == 0.7 else 0.0), q[1]), wood, true, Vector3(0, q[0], 0))
	Kit.box(self, Vector3(2.4, 0.35, 1.1), Vector3(1.0, CELLAR + 0.17, 80.5), Valley.masonry)      # the slab you wake on

## Plainly books and jars, so nobody takes them for pieces of the table.
func _books(k: int) -> void:
	var y := 20.68 + 0.9 * (k % 4)
	var z := 80.3 + fmod(k * 2.37, 5.6)
	if k % 4 == 3:
		Kit.cyl(self, 0.07, 0.09, 0.22, Vector3(8.2, y + 0.11, z), Kit.mat(Color(0.42, 0.25, 0.16), 0.6), false)
		return
	for i in 5 + k % 4:
		var h := 0.22 + 0.05 * fmod(i * 0.618 + k * 0.3, 1.0)
		var c: Color = [Color(0.24, 0.11, 0.08), Color(0.13, 0.17, 0.13), Color(0.27, 0.2, 0.11), Color(0.12, 0.13, 0.18)][(i + k) % 4]
		Kit.box(self, Vector3(0.17, h, 0.045), Vector3(8.24, y + h / 2, z + i * 0.052), Kit.mat(c, 0.75), false, Vector3(0.1 if i == 0 else 0.0, 0, 0))

func _process(dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	glint.visible = not g.fallen() and not g.rung and not g.busy and not g.moving()
	glint.scale = Vector3.ONE * (1.0 + 0.35 * sin(t * 3.0))
	_aim()
	_beckon(dt)

## The gap being looked at shows the piece in hand lying in it, faintly. Right or wrong it looks the same: it says where, not whether.
func _aim() -> void:
	var id: String = g.current()
	var key := ""
	if id != "" and not g.busy and not g.revealed and is_instance_valid(g.player) and g.player.target:
		var t: Node = g.player.target
		if t == slots.core:
			if Save.s.core == 2 and not g.drowned() and not g.moving(): key = "core"; id = "core"
		elif id == "west":
			if t == slots.west and Save.s.west < 2: key = "west"
		elif id != "core":
			for i in 4: if t == slots["r%d" % i] and Save.s.ridge[i] < 2 and g.loose[i] < 0: key = "%s in %d" % [id, i]
	if key == ghost_key: return
	ghost_key = key
	if ghost: ghost.queue_free()
	ghost = null
	if key == "": return
	if _ghostly == null: _ghostly = _amber()
	ghost = _faint(id, int(key.right(1)), _ghostly)

## Drawn twice, after the water: first only its depth, then its colour, so that parts which overlap inside it never show.
static func _amber() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/places/ghost.gdshader")
	m.set_shader_parameter("hollow", true)
	m.render_priority = 1
	m.next_pass = m.duplicate()
	m.next_pass.set_shader_parameter("hollow", false)
	m.next_pass.render_priority = 2
	return m

## The faint shape of a piece, lying where it would lie on the table. `gap` matters only for the four ridges.
func _faint(id: String, gap: int, m: Material) -> Node3D:
	var n: Node3D
	if id == "west":         # exactly the ground that will appear, so that none of it runs into the hill with the bell tower
		n = Node3D.new()
		for q: MeshInstance3D in mini.thumb_mesh.find_children("*", "MeshInstance3D", true, false):
			if not q.visible: continue
			var c := MeshInstance3D.new()
			c.mesh = q.mesh
			c.transform = global_transform.affine_inverse() * q.global_transform
			n.add_child(c)
	else: n = g.out.piece(id)
	if id == "west": pass
	elif id == "core": n.position = TABLE + Vector3(0, 0.004, 0)
	else: n.position = Vector3(Valley.X[gap], 0, Valley.ROOT_Z) * Valley.TINY + TABLE
	add_child(n)
	if g.look: g.look.refresh()
	for q: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return n

## The west ridge glows for a few seconds, or its gap does if it has not been fitted.
func _beckon(dt: float) -> void:
	if beckon <= 0.0 and _calling == null and _lit.is_empty(): return
	beckon = maxf(0.0, beckon - dt)
	var fitted: bool = Save.s.west == 2
	if g.revealed or g.fallen(): beckon = 0.0
	if beckon == 0.0 or fitted and _calling or ghost_key == "west":        # over, or answered
		if _calling: _calling.queue_free()
		_calling = null
		for n in _lit: if is_instance_valid(n): n.material_overlay = null
		_lit.clear()
		if beckon == 0.0 or ghost_key == "west": return
	if _call == null: _call = _amber()
	_call.next_pass.set_shader_parameter("power", smoothstep(0.0, 0.8, beckon) * smoothstep(0.0, 0.5, BECKON - beckon) * (0.75 + 0.45 * sin(beckon * 5.0)))
	if fitted and _lit.is_empty():
		for n: MeshInstance3D in mini.thumb_mesh.find_children("*", "MeshInstance3D", true, false):
			n.material_overlay = _call; _lit.append(n)
	elif not fitted and _calling == null: _calling = _faint("west", 0, _call)

func lights(k: float) -> void:
	for l in lamps:
		l[0].light_energy = l[2] * k
		l[1].emission_energy_multiplier = 3.0 * k

func shut(on: bool) -> void:
	door_block.collision_layer = 8 if on else 0
	create_tween().tween_property(door, "position:z", 74.9 if on else 78.0, 0.5 if on else 2.0).set_trans(Tween.TRANS_CUBIC)
	Sfx.play("door", -4.0, 1.4 if on else 0.9)
