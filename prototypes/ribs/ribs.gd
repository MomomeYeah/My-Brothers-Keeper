extends Node3D
## THE RIB TABLE: a ruined model of the chest. Fit its loose ribs so that the metal can cross where a rail is broken.
## The table and the hall are the same builder and the same numbers, so they cannot disagree.
const LEFT := [true, true, false, true, true, false]        # which stretches of each rail are still whole
const RIGHT := [false, true, true, false, true, true]
const N := 6
const STEP := 50.0
const TOP := 20.0
const DROP := 8.0
const Z0 := -60.0
const TINY := 1.0 / 200.0
const FLOW := 42.0

class Net extends Node3D:                                   # rails and ribs, at one size
	var rail_m := {}                                        # [side, stretch] -> material
	var cross: Array = []
	var cross_m: Array = []
	var bowl: ShaderMaterial
	var spill: MeshInstance3D
	var head: OmniLight3D

var hall: Cavern
var player: Player
var real: Net
var model: Net
var loose: Array = []                                       # ribs still lying about
var held := 0
var ribs := [0, 0, 0, 0, 0]                                 # 0 none, 1 left to right, -1 right to left
var flowing := false
var solved := false
var best := 0
var pours := 0
var lever: Node3D

static func high(i: int) -> float: return TOP - DROP * i

func _ready() -> void:
	hall = Cavern.new()
	add_child(hall)
	hall.build(14, -1, 24)
	hall.work_light()
	var deck := hall.mat(Color(0.3, 0.29, 0.28), 0.4, 0.7, 0.2)
	hall.heart = 0.2
	real = _net(1.0, deck, deck)
	hall.add_child(real)
	model = _net(TINY, Kit.stone(Color(0.42, 0.35, 0.25), 4.0, 0.5, 0.5, false), Kit.stone(Color(0.5, 0.42, 0.3), 4.0, 0.5, 0.5, false))
	model.position = Vector3(0, 0.90, -6.95)
	model.scale = Vector3.ONE * TINY
	add_child(model)
	_room(deck)
	player = Player.spawn(self, Vector3(0, 0.1, -1))
	player.step_sound = "step_metal"
	Cavern.cast_shadow_as(player, hall._figure(0, false))
	HUD.title("The Rib Table", "")
	Sfx.loop("drone_deep", -16.0, 4.0)
	await get_tree().create_timer(5.0, false).timeout
	HUD.now("The rails are broken. The ribs once carried the metal across.", 5.0)

func _room(deck: Material) -> void:
	Kit.box(hall, Vector3(12, 0.4, 16), Vector3(0, -0.2, -4), deck)
	Kit.box(hall, Vector3(8, 80, 8), Vector3(0, -40.5, -3), hall.shell, false)
	for s in [-1.0, 1.0]: hall.rail(Vector3(6 * s, 0, 4), Vector3(6 * s, 0, -12))
	hall.rail(Vector3(-6, 0, -12), Vector3(6, 0, -12)); hall.rail(Vector3(-6, 0, 4), Vector3(6, 0, 4))
	Kit.box(self, Vector3(1.5, 0.1, 2.0), Vector3(0, 0.65, -8), deck)
	Kit.box(self, Vector3(0.9, 0.6, 1.4), Vector3(0, 0.3, -8), deck)
	# the ruined cage round the model: broken stumps, longer towards the far end
	var brass := Kit.stone(Color(0.4, 0.33, 0.22), 4.0, 0.5, 0.5, false)
	for i in N + 1:
		for s in [-1.0, 1.0]:
			var p := PackedVector3Array()
			for j in 9:
				var a := (0.15 + (0.55 + 0.35 * fposmod(i * 0.37 + s * 0.2, 1.0)) * j / 8.0) * PI / 2
				p.append(Vector3(s * 0.72 * sin(a), 0.70 + 0.62 * (1.0 - cos(a)), -7.25 - i * 0.25))
			Kit.shape(self, Cavern.tube(p, 0.014, 8), Vector3.ZERO, brass)
	for l in [Vector3(2.6, 2.6, -6.5), Vector3(-2.6, 2.6, -8.5)]: Kit.lamp(self, l, Color(1, 0.75, 0.5), 2.2, 8.0)
	Kit.lamp(self, Vector3(0, 2.7, -7.6), Color(1, 0.8, 0.6), 3.0, 4.5)
	# three loose ribs
	for q in [Vector3(-4.6, 0.75, -2), Vector3(4.7, 0.75, -4.5), Vector3(-4.2, 0.75, -10)]:
		var n := Node3D.new()
		n.position = q; n.rotation = Vector3(0.2, q.x, 0)
		add_child(n)
		Kit.box(n, Vector3(0.7, 0.7, 0.5), Vector3(0, -0.4, 0), deck)
		Kit.shape(n, _rib_mesh(TINY, brass), Vector3(0, 0.12, 0), null)
		loose.append(n)
		Kit.use(n, Vector3(0.9, 0.7, 0.8), Vector3(0, 0.1, 0), func(): return "Take the rib", func(): _take(n))
	for i in 5:
		var h := Kit.use(self, Vector3(0.5, 0.03, 0.2), model.position + Vector3(0, high(i) - 4.0, Z0 - (i + 1) * STEP) * TINY,
			func(): return _prompt(i), func(): _act(i), func(): _turn(i))
		h.set_meta("alt_text", func(): return "turn it round" if ribs[i] != 0 else "")
	Kit.box(self, Vector3(0.5, 1.0, 0.4), Vector3(1.5, 0.5, -6.6), deck)
	lever = Node3D.new()
	lever.position = Vector3(1.5, 1.0, -6.6); lever.rotation.x = 0.6
	add_child(lever)
	Kit.box(lever, Vector3(0.05, 0.45, 0.05), Vector3(0, 0.22, 0), hall.stone, false)
	Kit.ball(lever, 0.07, Vector3(0, 0.47, 0), Kit.mat(Color(0.9, 0.4, 0.15), 0.6, 0.0, 0.5))
	Kit.use(self, Vector3(0.6, 0.9, 0.7), Vector3(1.5, 1.3, -6.6), func(): return "" if flowing or solved else "Pour", pour)

# ------------------------------------------------------------ building

static func _rail_line(side: float, i: int) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 6: p.append(Vector3(side * 60, high(i) - 2.0 * j / 5.0, Z0 - (i + j / 5.0) * STEP))
	return p

## A rib that pours from left to right: a cup at the high end, a lip at the low one.
static func _rib_line() -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 13:
		var t := j / 12.0
		p.append(Vector3(lerpf(-60, 60, t), 2.5 - 5.0 * t - 8.0 * t * (1.0 - t) * 0.6, 0))
	return p

static func _rib_mesh(s: float, m: Material) -> ArrayMesh:
	var b := Batch.new()
	var line := _rib_line()
	var low := PackedVector3Array()
	for v in line: low.append(v - Vector3(0, 2.6, 0))
	b.add(Cavern.tube(low, 2.3, 8), Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO), m)
	var cup := CylinderMesh.new()
	cup.top_radius = 9.0 * s; cup.bottom_radius = 3.5 * s; cup.height = 6.0 * s; cup.radial_segments = 14; cup.cap_top = false
	b.add(cup, Transform3D(Basis.IDENTITY, (line[0] + Vector3(0, 0.5, 0)) * s), m)
	b.box(Vector3(7, 1.6, 3) * s, (line[-1] + Vector3(1, -1.4, 0)) * s, m, Vector3(0, 0, -0.35))
	return b.commit()

func _net(s: float, m: Material, rib_mat: Material) -> Net:
	var n := Net.new()
	var grain := 0.12 if s == 1.0 else 0.03
	for side in 2:
		var sx := -1.0 if side == 0 else 1.0
		for i in N:
			var p := _rail_line(sx, i)
			var whole: bool = (LEFT if side == 0 else RIGHT)[i]
			if whole:
				var low := PackedVector3Array()
				for v in p: low.append(v - Vector3(0, 2.2, 0))
				Kit.shape(n, Cavern.tube(low, 2.4, 8), Vector3.ZERO, m)
				var f := Cavern.melt(Cavern.length_of(p), grain)
				Kit.shape(n, Cavern.ribbon(p, 3.2 if s == 1.0 else 4.6), Vector3(0, 0.45, 0), f)
				n.rail_m[[side, i]] = f
			else:                                           # a stump at each end, so that the gap reads as a break
				for e in [[0, 1], [4, 5]]:
					var a: Vector3 = p[e[0]] - Vector3(0, 2.2, 0)
					var c: Vector3 = p[e[1]] - Vector3(0, 2.2, 0)
					if e[0] == 0: c = a.lerp(c, 0.5)
					else: a = a.lerp(c, 0.5)
					Kit.shape(n, Cavern.tube(PackedVector3Array([a, c]), 2.4, 8), Vector3.ZERO, m)
	for i in 5:
		var c := Node3D.new()
		c.position = Vector3(0, high(i) - 6.0, Z0 - (i + 1) * STEP)
		n.add_child(c)
		Kit.shape(c, _rib_mesh(1.0, rib_mat), Vector3.ZERO, null)
		var f := Cavern.melt(Cavern.length_of(_rib_line()), grain)
		Kit.shape(c, Cavern.ribbon(_rib_line(), 2.8 if s == 1.0 else 4.2, Vector3.BACK), Vector3(0, 0.4, 0), f)
		c.visible = false
		n.cross.append(c); n.cross_m.append(f)
	var end := Vector3(60, high(5) - 9.0, Z0 - N * STEP - 6)
	Kit.cyl(n, 13, 8, 10, end, m, false)
	n.bowl = Cavern.melt(1.0, 0.8)
	var disc := PlaneMesh.new()
	disc.size = Vector2(17, 17)
	Kit.shape(n, disc, end + Vector3(0, 5.2, 0), n.bowl)
	Kit.cyl(n, 7, 7, 8, Vector3(-60, high(0) + 1, Z0 + 5), m, false)        # where it comes in
	n.spill = MeshInstance3D.new()
	n.spill.visible = false
	n.add_child(n.spill)
	n.head = OmniLight3D.new()
	n.head.light_color = Color(1, 0.45, 0.15); n.head.light_energy = 0.0
	n.head.omni_range = 140.0 if s == 1.0 else 0.8; n.head.omni_attenuation = 1.2
	n.add_child(n.head)
	return n

# ------------------------------------------------------------ the puzzle

func _take(n: Node3D) -> void:
	held += 1
	loose.erase(n); n.queue_free()
	Sfx.play("click", -6.0, 0.7)

func _prompt(i: int) -> String:
	if flowing or solved: return ""
	if ribs[i] != 0: return "Take the rib out"
	return "Fit a rib" if held > 0 else ""

func _act(i: int) -> void:
	if ribs[i] != 0:
		ribs[i] = 0; held += 1
	else:
		ribs[i] = 1; held -= 1
	Sfx.play("thump", -5.0, 1.1)
	_place(i, true)

func _turn(i: int) -> void:
	if ribs[i] == 0 or flowing or solved: return
	ribs[i] = -ribs[i]
	Sfx.play("click", -5.0, 0.8)
	_place(i, false)

func _place(i: int, fresh: bool) -> void:
	var yaw := 0.0 if ribs[i] >= 0 else PI
	var m: Node3D = model.cross[i]
	m.visible = ribs[i] != 0; m.rotation.y = yaw
	var r: Node3D = real.cross[i]
	var y := high(i) - 6.0
	Sfx.play("groan", -9.0, 0.9)
	var t := create_tween()
	if r.has_meta("tw"): r.get_meta("tw").kill()
	r.set_meta("tw", t)
	if ribs[i] == 0:
		t.tween_property(r, "position:y", y + 150.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func(): r.visible = false)
		return
	r.visible = true
	if fresh:
		if r.position.y < y + 1.0: r.position.y = y + 150.0
		r.rotation.y = yaw
	t.tween_property(r, "position:y", y, 2.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(r, "rotation:y", yaw, 2.6).set_trans(Tween.TRANS_CUBIC)

## Follows the metal. Returns the parts it runs through, and whether it reached the bowl.
func trace() -> Dictionary:
	var side := 0
	var parts := []
	for i in N:
		if not (LEFT if side == 0 else RIGHT)[i]: return {"parts": parts, "ok": false, "side": side, "at": i}
		parts.append(["rail", side, i])
		if i < N - 1 and ((ribs[i] == 1 and side == 0) or (ribs[i] == -1 and side == 1)):
			parts.append(["rib", i])
			side = 1 - side
	return {"parts": parts, "ok": side == 1, "side": side, "at": N}

func pour() -> void:
	flowing = true
	pours += 1
	Sfx.play("clang", -7.0, 0.8); Sfx.play("rumble", -8.0, 0.8)
	var tl := create_tween()
	tl.tween_property(lever, "rotation:x", -0.7, 0.4)
	create_tween().tween_property(hall, "heart", minf(0.5, 0.25 + 0.07 * pours), 2.0)
	var way := trace()
	for p in way.parts:
		var line: PackedVector3Array
		var ms: Array
		var base := Vector3.ZERO
		var yaw := 0.0
		if p[0] == "rail":
			line = _rail_line(-1.0 if p[1] == 0 else 1.0, p[2])
			ms = [real.rail_m[[p[1], p[2]]], model.rail_m[[p[1], p[2]]]]
		else:
			line = _rib_line()
			ms = [real.cross_m[p[1]], model.cross_m[p[1]]]
			base = real.cross[p[1]].position; base.y = high(p[1]) - 6.0
			yaw = 0.0 if ribs[p[1]] > 0 else PI
			Sfx.play("sizzle", -16.0, 0.6)
		await _run(ms, line, base, yaw)
		if p[0] == "rail" and p[2] + 1 > best:              # every new stretch leaves the hall a little brighter
			best = p[2] + 1
			create_tween().tween_property(hall, "front", 60.0 + best * 55.0, 2.5).from(maxf(hall.front, 0.0))
			Sfx.play("boom", -12.0, 0.8 + best * 0.04)
	if way.ok: await _win()
	else: await _lost(way)

func _run(ms: Array, line: PackedVector3Array, base: Vector3, yaw: float) -> void:
	var length := Cavern.length_of(line)
	var turn := Basis(Vector3.UP, yaw)
	var tw := create_tween()
	tw.tween_method(func(d: float):
		for m in ms: m.set_shader_parameter("hi", d)
		var k := clampf(d / length, 0.0, 1.0) * (line.size() - 1)
		var at := base + turn * line[int(k)].lerp(line[mini(int(k) + 1, line.size() - 1)], k - int(k))
		real.head.position = at + Vector3(0, 6, 0); model.head.position = at + Vector3(0, 25, 0)
		real.head.light_energy = 22.0; model.head.light_energy = 1.6
	, 0.0, length + 0.1, length / FLOW)
	await tw.finished

func _lost(way: Dictionary) -> void:
	# off the broken end and down into the dark
	var i: int = way.at
	var from := Vector3(-60.0 if way.side == 0 else 60.0, high(i) + 0.3, Z0 - i * STEP)
	var p := PackedVector3Array()
	for j in 14: p.append(from + Vector3(0, -1.1 * j * j, -3.0 * j))
	var f := Cavern.melt(Cavern.length_of(p), 0.12, true)
	for n in [real, model]:
		n.spill.mesh = Cavern.ribbon(p, 3.0 if n == real else 4.6, Vector3.RIGHT); n.spill.material_override = f
		n.spill.visible = true
	Sfx.play("rumble", -10.0, 0.6)
	await _run([f], p, Vector3.ZERO, 0.0)
	await get_tree().create_timer(1.2, false).timeout
	var all: Array = [f]
	for n in [real, model]: all += n.rail_m.values() + n.cross_m
	var tw := create_tween()
	tw.tween_method(func(c: float):
		for m in all: m.set_shader_parameter("cool", c), 0.0, 1.0, 2.0)
	tw.parallel().tween_property(real.head, "light_energy", 0.0, 2.0)
	tw.parallel().tween_property(model.head, "light_energy", 0.0, 2.0)
	await tw.finished
	for m in all: m.set_shader_parameter("hi", 0.0); m.set_shader_parameter("cool", 0.0)
	for n in [real, model]: n.spill.visible = false
	create_tween().tween_property(lever, "rotation:x", 0.6, 0.4)
	flowing = false

func _win() -> void:
	solved = true
	for n in [real, model]: n.bowl.set_shader_parameter("hi", 2.0)
	Sfx.play("awe_sleeper", -4.0)
	player.shake(0.4)
	create_tween().tween_property(hall, "heart", 0.9, 4.0)
	var t := create_tween()
	t.tween_property(hall, "front", 1500.0, 15.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	await get_tree().create_timer(6.0, false).timeout
	HUD.end_card("The Rib Table", "You poured %d time%s.\n\nDid the table feel new, or like act one again?" % [pours, "" if pours == 1 else "s"])
