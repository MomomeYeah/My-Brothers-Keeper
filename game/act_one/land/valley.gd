class_name Valley extends Node3D
## The valley. Built at full size in metres, then used three times: the real one, the one on the
## table (scaled down) and the closed one far away (mirrored). All three are posed by the same
## numbers through apply(), so the table and the world cannot disagree.

const X := [-66.0, -22.0, 22.0, 66.0]            # the Four Ridges, west to east
const LEN := [165.0, 190.0, 180.0, 150.0]
const CUT := [0.45, 0.32, 0.23]
const ROOT_Z := -80.0
const RX := 19.0
const RY := 15.0
const NAMES := ["the broken tower", "the arch", "the great tree", "the twin stones"]
const WATER := 5.0
const TINY := 1.0 / 150.0
const TROOT := Vector3(-92, 0, 30)               # West Ridge
const TDIR := Vector2(-0.35, -0.937)
const TL := [70.0, 54.0]
const CORE := Rect2(-20, -22.5, 40, 35)          # the middle of the Hollow

static var _n: FastNoiseLite
static var land: ShaderMaterial
static var earth: ShaderMaterial                 # the same, with silt under the waterline
static var masonry: ShaderMaterial
static var pale: ShaderMaterial
static var hewn: Array = []                     # three tones of cut stone
static var iron: ShaderMaterial
static var _cache := {}
static var _tex: NoiseTexture2D
static var groves: Array = []                    # [node, spots, kind]: where trees stand, for the new look
static var swards: Array = []                    # the old grass
static var rubble: Array = []
## Boulders jammed between the bank and the West Ridge, where the lake would otherwise be seen to stop. The ridge and the water hold
## them there: when both go, they tumble down the bank (see slip) and lie at its foot, on the lowered ridge. Entries: size, place, turn.
static var jam: Array = []
static var cobbles: Array = []
static var crags: Array = []                     # [ground, places]: boulders on the ridges, for the new look

var kind := "real"
var bare := false                                # the ground has gone from the ridges for good, however flat they lie
var ridges: Array = []                           # [root, joint2, joint3]
var thumb: Node3D
var tip: Node3D
var thumb_mesh: Node3D
var core: Node3D
var tower: Node3D
var water: MeshInstance3D
var jammed: Node3D
var jam_real: MultiMesh                          # the same boulders in the new look, and where each one starts
var jam_from: Array = []
var slip := 0.0                                  # how far the boulders have fallen, 0 to 1
var _slid := Vector2(-1, -1)
var shell: Array = []                            # the ground over the ridges, in pieces which slide away as they bend
var bones: Array = []                            # [part, width, length, ridge]: what is under it
var arm: Node3D                                   # the land south of the workshop, until the ride
var joints: Array = []                           # the machinery, hidden until something bends

# ---- pose ----
var lift := [0.0, 0.0, 0.0, 0.0]                 # height of each ridge, in levels
var curl := [0.0, 0.0, 0.0, 0.0]
var wlift := 3.0
var fold := 0.0
var dip := 0.0
var fall := 0.0
var water_y := WATER
var shed := 0.0                                  # the foothills falling away
var around: Foothills

static func setup() -> void:
	if _n: return
	_n = FastNoiseLite.new()
	_n.frequency = 0.03; _n.fractal_octaves = 4; _n.seed = 11
	_tex = NoiseTexture2D.new()
	_tex.width = 512; _tex.height = 512; _tex.seamless = true; _tex.generate_mipmaps = true
	var n := FastNoiseLite.new()
	n.frequency = 0.012; n.fractal_octaves = 5
	_tex.noise = n
	land = ShaderMaterial.new()
	land.shader = load("res://act_one/land/land.gdshader")
	land.set_shader_parameter("noise", _tex)
	earth = land.duplicate()
	earth.set_shader_parameter("noise", _tex)
	earth.set_shader_parameter("silt_y", WATER + 0.4)
	masonry = Kit.stone(Color(0.47, 0.44, 0.39), 0.12, 0.92, 0.0, false, Vector2(1.5, 0.7), 0.05, 0.8)
	pale = Kit.stone(Color(0.62, 0.59, 0.52), 0.1, 0.9, 0.0, false, Vector2.ZERO, 0.02, 0.8)
	hewn = [Kit.stone(Color(0.49, 0.45, 0.39), 0.12, 0.92, 0.0, false, Vector2.ZERO, 0.02, 0.8), Kit.stone(Color(0.42, 0.395, 0.355), 0.12, 0.92, 0.0, false, Vector2.ZERO, 0.02, 0.8), Kit.stone(Color(0.54, 0.485, 0.40), 0.12, 0.92, 0.0, false, Vector2.ZERO, 0.02, 0.8)]
	iron = Kit.stone(Color(0.3, 0.29, 0.28), 0.2, 0.55, 0.6, false, Vector2(3, 2), 0.06, 0.9)

# ------------------------------------------------------------ the shape of the land

static func _rr(x: float, z: float, hx: float, hz: float, r: float) -> float:
	var q := Vector2(absf(x) - hx, absf(z) - hz)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - r

static func edge(x: float, z: float) -> float:
	var a := _rr(x, z, 70, 62, 22)
	var b := Vector2(x, z - clampf(z, 84, 700)).length() - 46.0
	var h := clampf(0.5 + 0.5 * (b - a) / 26.0, 0, 1)
	return lerpf(b, a, h) - 26.0 * h * (1.0 - h)

static func height(x: float, z: float) -> float:
	setup()
	var n := _n.get_noise_2d(x, z)
	var bowl := _rr(x, z + 4.0, 38, 30, 20)
	var up := smoothstep(0.0, 20.0, bowl)
	var y := 9.0 * up + 5.0 * smoothstep(56.0, 70.0, z)
	# flat ground under the workshop, and along the way to the west path
	var pad := 1.0 - smoothstep(0.0, 8.0, maxf(absf(x + 4.0) - 24.0, absf(z - 82.0) - 14.0))
	y += n * lerpf(1.0, 2.6, up) * (1.0 - pad)
	y = lerpf(y, 14.0, pad * smoothstep(64.0, 70.0, z))
	# the gap in the western side, where the water would run out if nothing were in the way
	if x < -34.0:
		var c := smoothstep(6.0, 17.0, absf(z + 10.0)) 
		var k := smoothstep(-34.0, -58.0, x)
		y = lerpf(y, minf(y, -1.6 - 2.0 * k + n), (1.0 - c) * k)
	var d := edge(x, z)
	return y - 110.0 * smoothstep(0.0, 46.0, d) - 3.0 * smoothstep(-3.0, 1.0, d) + (n * 5.0 if d > 4.0 else 0.0)

static func at(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(x, height(x, z) + y, z)

static func top(level: float) -> float: return 10.0 + 8.0 * level

# ------------------------------------------------------------ mesh helpers

static func grid(w: int, h: int, f: Callable, keep := Callable()) -> ArrayMesh:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for j in h:
		for i in w: v.append(f.call(i, j))
	for j in h - 1:
		for i in w - 1:
			var a := j * w + i
			if keep.is_valid() and not keep.call(v[a], v[a + w + 1]): continue
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var nn := PackedVector3Array()
	nn.resize(v.size())
	for k in range(0, idx.size(), 3):
		var c := (v[idx[k + 2]] - v[idx[k]]).cross(v[idx[k + 1]] - v[idx[k]])
		for q in 3: nn[idx[k + q]] += c
	for k in nn.size(): nn[k] = nn[k].normalized() if nn[k].length_squared() > 0.0 else Vector3.UP
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

func _put(parent: Node3D, key: String, make: Callable, m: Material, solid := true) -> Node3D:
	if not _cache.has(key): _cache[key] = make.call()
	var am: ArrayMesh = _cache[key]
	return Kit.shape(parent, am, Vector3.ZERO, m, am.create_trimesh_shape() if solid and kind == "real" else null)

## Many boxes as one mesh, with a proper collider for each. Entries: [size, position, rotation, material]
func blocks(parent: Node3D, key: String, list: Array, solid := true) -> Node3D:
	if not _cache.has(key):
		var b := Batch.new()
		for q in list: b.box(Kit.proud(q[0]), q[1], q[3] if q.size() > 3 else masonry, q[2] if q.size() > 2 else Vector3.ZERO)
		_cache[key] = b.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _cache[key]
	parent.add_child(mi)
	if kind == "real" and solid:
		var sb := StaticBody3D.new()
		for q in list:
			var cs := CollisionShape3D.new()
			var s := BoxShape3D.new()
			s.size = q[0]
			cs.shape = s; cs.position = q[1]
			if q.size() > 2: cs.rotation = q[2]
			sb.add_child(cs)
		mi.add_child(sb)
	return mi

## Something the mason built, made once and shared.
func built(parent: Node3D, key: String, make: Callable, seed_ := 1) -> Node3D:
	key += "" if kind == "real" else "~"
	if not _cache.has(key):
		var q := Mason.start(seed_, kind == "real")
		make.call(q)
		_cache[key] = [q.b.commit(), q.solid]
	var mi := MeshInstance3D.new()
	mi.mesh = _cache[key][0]
	parent.add_child(mi)
	if kind != "real": return mi
	var sb := StaticBody3D.new()
	for q in _cache[key][1]:
		var cs := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = q[0]
		cs.shape = s; cs.position = q[1]; cs.rotation = q[2]
		sb.add_child(cs)
	mi.add_child(sb)
	return mi

## Lays the ground over a ridge. holders: [[node, how far along the ridge it sits, up to where it carries the ground], ...]
func cover(id: int, holders: Array) -> void:
	if kind == "far": return
	var l: float = Mantle.spec(id).l
	var key := "mantle%d" % id
	var cuts := [holders[0][2] * 0.5, holders[0][2]] if id == 4 else [l * 0.2, l * 0.42, l * 0.62, l * 0.82]
	if not _cache.has(key): _cache[key] = Mantle.make(id, cuts)
	var parts: Array = _cache[key][1]
	for k in parts.size():
		var q: Array = parts[k]
		var h: Array = holders[1] if holders.size() > 1 and q[2] >= holders[0][2] - 0.01 else holders[0]
		var mi := MeshInstance3D.new()
		mi.mesh = q[0]; mi.material_override = land
		h[0].add_child(mi)
		if kind == "real":
			var sb := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			if not _cache.has(key + "s%d" % k): _cache[key + "s%d" % k] = q[0].create_trimesh_shape()
			cs.shape = _cache[key + "s%d" % k]
			sb.add_child(cs); mi.add_child(sb)
		var o := Vector3(0, 0, h[1])
		mi.position = o
		shell.append({"node": mi, "c": q[1], "o": o, "id": id, "from": q[2], "to": q[3], "late": fmod(k * 0.618 + id * 0.27, 1.0), "turn": Vector3(0.5 if k % 2 else -0.4, 0.1, 0.35 if (k + id) % 2 else -0.35)})

func _ground(id: int, t: float) -> MeshInstance3D:
	for q in shell: if q.id == id and t >= q.from and t < q.to: return q.node
	return null

# ------------------------------------------------------------ building it

static func make(k: String) -> Valley:
	setup()
	var v := Valley.new()
	v.kind = k
	v._build()
	return v

func _build() -> void:
	var hole := func(a: Vector3, c: Vector3) -> bool:
		if minf(a.y, c.y) < -30.0: return false
		if CORE.has_point(Vector2((a.x + c.x) / 2, (a.z + c.z) / 2)): return false
		return not (a.x > 1.0 and c.x < 9.0 and a.z > 81.0 and c.z < 91.0)     # the lift comes up here
	_put(self, "land", func(): return grid(113, 96, func(i, j): return at(-140 + i * 2.5, -132.5 + j * 2.5), hole), earth)
	if kind != "mini":
		arm = _put(self, "arm", func(): return grid(71, 101, func(i, j): return at(-87.5 + i * 2.5, 105 + j * 2.5), hole), earth)
	else:       # the end of the table model, seen once the land around it has gone
		_put(self, "cut", func(): return grid(61, 2, func(i: int, j: int): return Vector3(-60 + i * 2, height(-60 + i * 2, 105) - 0.3 if j == 0 else -40.0, 104.8)), Kit.mat(Color(0.2, 0.13, 0.08), 0.6))
	core = Node3D.new()
	add_child(core)
	core_into(core)
	water = MeshInstance3D.new()
	if kind != "far":
		if not _cache.has("lake"): _cache["lake"] = _lake()
		water.mesh = _cache["lake"]
		var wm := ShaderMaterial.new()
		wm.shader = load("res://act_one/land/water.gdshader")
		wm.set_shader_parameter("noise", _tex)
		wm.set_shader_parameter("unit", TINY if kind == "mini" else 1.0)
		water.material_override = wm
		water.position = Vector3(0, WATER, 0)
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	if kind != "far":
		if jam.is_empty():
			for q in [[Vector3(7.0, 5.6, 5.6), Vector3(-94.9, 4.0, -27.9)], [Vector3(5.4, 5.0, 5.0), Vector3(-97.4, 3.8, -30.4)], [Vector3(4.6, 5.0, 4.4), Vector3(-95.4, 0.6, -31.6)],
					[Vector3(3.4, 3.2, 3.6), Vector3(-92.2, 5.3, -31.0)], [Vector3(5.0, 6.0, 5.0), Vector3(-97.0, -2.4, -33.0)], [Vector3(2.4, 2.2, 2.3), Vector3(-92.0, 5.7, -26.0)]]:
				var k := jam.size()
				jam.append([q[0], q[1], Vector3(0.25 * sin(k * 2.1), k * 1.3, 0.25 * cos(k * 3.7))])
		jammed = Node3D.new()
		add_child(jammed)
		for k in jam.size():
			var key := "jam%d" % k
			if not _cache.has(key): _cache[key] = _boulder(jam[k][0], k * 40.0)
			var bm: ArrayMesh = _cache[key]
			Kit.shape(jammed, bm, jam[k][1], land, bm.create_convex_shape() if kind == "real" else null, jam[k][2])
	for i in 4:
		var r := ridge(i)
		add_child(r[0])
		ridges.append(r)
	var t := west()
	add_child(t[0])
	thumb = t[0]; tip = t[1]; thumb_mesh = t[2]; tower = t[3]
	if kind != "far": _village()
	_woods()
	if kind != "far":
		around = Foothills.new()
		add_child(around)
		around.build(self)
	apply()

## Whether the lake on the table has nothing to hold it in: the West Ridge is not there.
func unheld(v: bool) -> void:
	water.material_override.set_shader_parameter("unheld", 1.0 if v else 0.0)

## How high the West Ridge stands where it closes the gap: the water can be no higher than this.
static func crest(level: float) -> float:
	return lerpf(6.0, 10.0, level / 3.0) + 42.0 * sin(deg_to_rad(lerpf(-19.0, 3.0, level / 3.0)))

## Water only where the ground holds it, ending inside the West Ridge and curling over it.
static func _lake() -> ArrayMesh:
	const S := 2.0
	var axis := func(z: float) -> float: return TROOT.x + TDIR.x * (z - TROOT.z) / TDIR.y
	var wet := {}
	var todo := [Vector2i(-5, 10)]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if wet.has(c): continue
		var x := c.x * S
		var z := c.y * S
		if x < axis.call(z) - 12.0 or absf(x) > 140 or absf(z) > 110: continue
		if x > -84.0 and (height(x, z) > WATER + 0.6 or edge(x, z) > 0.0): continue
		if x <= -84.0 and (z < -27.0 or z > 7.0): continue
		wet[c] = true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: todo.append(c + d)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for c: Vector2i in wet:
		var q := []
		for o in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var x: float = (c.x + o.x - 0.5) * S
			var z: float = (c.y + o.y - 0.5) * S
			# its northern tip, behind the jammed boulders, dips into the ground, so that no edge is left to see between them
			var tip_ := 4.0 * smoothstep(-24.0, -27.0, z) * smoothstep(-88.0, -91.0, x)
			q.append(Vector3(x, -0.09 * pow(maxf(0.0, axis.call(z) + 1.0 - x), 2.0) - tip_, z))
		for k in [0, 1, 2, 0, 2, 3]:
			# with no ridge on the table it runs down the bed instead, and has sunk into the ground before the brink
			var v: Vector3 = q[k]
			var out := smoothstep(-20.0, -3.0, edge(v.x, v.z)) * smoothstep(-58.0, -72.0, v.x)
			st.set_uv(Vector2(minf(0.0, height(v.x, v.z) - WATER - 1.0) * out, 0))
			st.add_vertex(v)
	return st.commit()

## Where each boulder comes to rest once the ridge is down. One more than in `jam`: the new look has an extra.
const JAM_REST := [Vector3(-106.0, -15.6, -28.6), Vector3(-108.2, -17.0, -33.6), Vector3(-106.2, -18.2, -38.2), Vector3(-111.0, -16.2, -27.4), Vector3(-111.6, -17.6, -37.2), Vector3(-107.6, -14.1, -24.2), Vector3(-111.4, -16.6, -31.6)]

func _tumble() -> void:
	var gone := clampf(fold * 6.0, 0.0, 1.0)          # when the ridge rises for good they drop away beneath it
	if _slid == Vector2(slip, gone): return
	_slid = Vector2(slip, gone)
	jammed.visible = gone < 1.0
	for k in JAM_REST.size():
		var from: Vector3 = jam[k][1] if k < jam.size() else jam_from[k].origin if k < jam_from.size() else Vector3.ZERO
		var u := clampf(slip * 1.6 - k * 0.1, 0.0, 1.0)
		var way: Vector3 = JAM_REST[k] - from
		var go := way * u * u + Vector3(0, -90.0 * gone * gone, 0)
		if u < 1.0: go.y += 0.7 * absf(sin(u * u * PI * 3.0)) * (1.0 - u)          # it bounces a little on the way down
		var roll := Basis(Vector3(-0.35, 0, 0.94).normalized(), u * u * (5.0 + 0.7 * k))
		var move := Transform3D(roll, from + go - roll * from)
		if k < jam.size(): (jammed.get_child(k) as Node3D).transform = move * Transform3D(Basis.from_euler(jam[k][2]), from)
		if jam_real and k < jam_from.size(): jam_real.set_instance_transform(k, (move * jam_from[k]) if gone < 1.0 else Transform3D(Basis.from_scale(Vector3.ONE * 0.001), from))

static func _boulder(size: Vector3, sid: float) -> ArrayMesh:
	return grid(19, 13, func(i, j):
		var a: float = -i * TAU / 18.0
		var u: float = PI / 2 - j * PI / 12.0
		var v := Vector3(cos(u) * cos(a), sin(u), cos(u) * sin(a))
		return v * size * 0.56 * (1.0 + 0.55 * _n.get_noise_3d(v.x * 20 + sid, v.y * 20, v.z * 20)))

func core_into(p: Node3D) -> void:
	_put(p, "core", func(): return grid(17, 15, func(i, j): return at(CORE.position.x + i * 2.5, CORE.position.y + j * 2.5)), earth)
	var l := []
	for i in 9:
		var a := i * TAU / 9 + 0.2
		var h := 3.2 + 1.4 * sin(i * 2.7)
		l.append([Vector3(1.5, h, 0.9), at(cos(a) * 11.5, sin(a) * 11.5 - 5, h / 2 - 0.5), Vector3(0.05 * sin(i * 3.0), -a + PI / 2, 0.06 * cos(i * 5.0)), pale])
	blocks(p, "corestones", l)
	l = []
	for i in 24:
		var a := i * TAU / 24
		l.append([Vector3(2.0, 0.5, 1.6), at(cos(a) * 7, sin(a) * 7 - 5, 0.0), Vector3(0, -a, 0), masonry])
	blocks(p, "corering", l, false)

static func _rad(t: float, l: float) -> float:
	var e := minf(t, l - t)
	return sqrt(clampf(1.0 - pow(1.0 - clampf(e / 15.0, 0, 1), 2.2), 0.0, 1.0))

func _seg(parent: Node3D, key: String, l: float, sid: float, w: float, quiet: bool, solid := true) -> Node3D:
	return _put(parent, key, func():
		var rows := int(l / 1.1) + 1
		return grid(97, rows, func(i, j):
			var t: float = j * l / (rows - 1)
			var r := _rad(minf(t * 3.0, l * 0.5) if quiet and t < l * 0.5 else t, l)      # the root is a cliff, not a dome
			var a: float = PI * 1.5 + i * TAU / 96.0
			var side := smoothstep(0.55, -0.1, sin(a))
			var n := _n.get_noise_3d(cos(a) * 24 + sid, sin(a) * 24, t) * lerpf(2.2, 5.0, side)
			if quiet: n *= maxf(side, smoothstep(64.0, 70.0, t))
			n *= minf(1.0, r * 1.6)
			# weathered flanks, always cut inwards so nothing grows into a path: gullies running down, ledges running along
			var yy: float = sin(a) * RY
			var gully := 1.0 - absf(_n.get_noise_3d(t * 1.5 + sid * 3.0, yy * 0.35, cos(a) * 9.0)) * 3.2
			var bed: float = yy * 0.42 + _n.get_noise_2d(t * 0.7 + sid, cos(a) * 12.0) * 3.0
			var ledge := smoothstep(0.0, 0.75, bed - floorf(bed)) * (0.6 + 0.8 * absf(_n.get_noise_2d(floorf(bed) * 37.0, t * 0.8 + sid)))
			var cut := side * minf(1.0, r * 1.4) * (3.4 * smoothstep(0.35, 0.95, gully) + 1.9 * ledge) * (1.0 if quiet else 0.5)
			n -= cut
			var bulge := 1.0 + 0.07 * sin(t * 0.13 + sid)
			return Vector3(cos(a) * (RX * w * r * lerpf(1.0, bulge, side) + n), sin(a) * (RY * w * r + n) - RY * w, -t + (_n.get_noise_3d(cos(a) * r * 30 + sid, sin(a) * r * 30, 5.0) * 9.0 * smoothstep(12.0, 0.0, t) if quiet else 0.0))), land, solid)

## One ridge, standing by itself with its root at the origin. One held in the hand is only ground, all of a piece.
func ridge(i: int, held := false) -> Array:
	var l: float = LEN[i]
	var a := Node3D.new()
	a.position = Vector3(X[i], 0, ROOT_Z)
	if not held: bones.append([_seg(a, "r%da" % i, l * CUT[0], i * 31.0, 1.0, true, false), 1.0, l * CUT[0], i])
	var b := Node3D.new()
	b.position = Vector3(0, 0, -l * CUT[0] + 7)
	a.add_child(b)
	if not held: bones.append([_seg(b, "r%db" % i, l * CUT[1] + 7, i * 31.0 + 9, 0.96, false, false), 0.96, l * CUT[1] + 7, i])
	var c := Node3D.new()
	c.position = Vector3(0, 0, -l * CUT[1])
	b.add_child(c)
	if not held: bones.append([_seg(c, "r%dc" % i, l * CUT[2] + 7, i * 31.0 + 17, 0.88, false, false), 0.88, l * CUT[2] + 7, i])
	for q in [[a, Vector3(0, -15, -3), 11.0], [b, Vector3(0, -15, -4), 12.0], [c, Vector3(0, -14, -4), 10.5]]:
		if not held: joints.append(Kit.cyl(q[0], q[2], q[2], 28, q[1], iron, false, Vector3(0, 0, PI / 2)))
	if kind != "far":
		if held: hold(a, i)
		else: cover(i, [[a, 0.0, l]])
		_steps(a, i)
	_landmark(b, i)
	return [a, b, c]

## The same ground, cut off short to sit in a hand or on a stand.
func hold(p: Node3D, id: int) -> void:
	_put(p, "held%d" % id, func(): return Mantle.make(id, [], 2.4, -16.0)[0], land, false)

## Old steps and a gangway. They only make a path when each ridge stands one level above its neighbour.
func _steps(a: Node3D, i: int) -> void:
	var l := []
	l.append([Vector3(8.4, 0.9, 8), Vector3(20.0, -9.05, -30)])
	l.append([Vector3(5, 5, 6), Vector3(17.6, -13.0, -30), Vector3(0, 0, 0.5)])
	ribbon(a, "ramp", [Vector3(20, -8.6, -32), Vector3(15.2, -3.6, -45), Vector3(11, -1.9, -51), Vector3(3.5, -0.24, -58)], 3.6, 3.0)
	l.append([Vector3(15, 0.8, 3.4), Vector3(-12.5, -1.0, -30)])          # gangway, top at -0.6
	for z in [-31.6, -28.4]:
		for k in 4: l.append([Vector3(0.4, 1.5, 0.4), Vector3(-8 - k * 3.8, 0.0, z), Vector3(0.03 * sin(k * 7.0 + z), 0.3 * k, 0.04 * cos(k * 5.0 + z)), pale])
	l.append([Vector3(3, 6, 3), Vector3(-13.5, -4.0, -30), Vector3(0, 0, -0.6)])
	blocks(a, "steps", l)
	built(a, "kerbs", func(q: Mason):
		for z in [-31.75, -28.25]:
			for k in 13: if k % 4 != 2: q.stone(Transform3D(Basis(), Vector3(-6.4 - k * 1.05, -0.5, z)), Vector3(1.05, 0.34, 0.5), pale)
		q.block(Transform3D(Basis(), Vector3(-12.5, -0.5, -31.75)), Vector3(14, 0.34, 0.5)); q.block(Transform3D(Basis(), Vector3(-12.5, -0.5, -28.25)), Vector3(14, 0.34, 0.5)), 5)
	if kind == "real":
		Kit.blocker(a, Vector3(20, 16, 2), Vector3(0, -13.0, -5.0))      # no scrambling up the end of a raised ridge

## One unbroken sloping path through the given points, so nothing catches a foot.
func ribbon(p: Node3D, key: String, pts: Array, w: float, deep: float) -> Node3D:
	return _put(p, key, func(): return grid(4, pts.size(), func(i: int, j: int):
		var d: Vector3 = pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]
		var side := Vector3(-d.z, 0, d.x).normalized() * w * 0.5
		return pts[j] + side * (1.0 if i < 2 else -1.0) - Vector3(0, deep if i == 0 or i == 3 else 0.0, 0)), masonry)

func _landmark(b: Node3D, i: int) -> void:
	var z := -17.0
	if i != 2:
		built(b, "mark%d" % i, func(q: Mason): [q.keep, q.arch, Callable(), q.pair][i].call(), 11 + i).position = Vector3(0, 0, z)
		return
	if not _cache.has("oak"):
		var t := Batch.new()
		var bark := Kit.mat(Color(0.23, 0.18, 0.14))
		var leaf := [Kit.mat(Color(0.17, 0.25, 0.1)), Kit.mat(Color(0.24, 0.31, 0.12)), Kit.mat(Color(0.33, 0.35, 0.13))]
		t.cyl(1.1, 2.4, 13, Vector3(0, 5.5, z), bark, Vector3.ZERO, 12)
		for k in 5:
			var a := k * TAU / 5
			t.cyl(0.3, 0.8, 9, Vector3(cos(a) * 3, 13.5, z + sin(a) * 3), bark, Vector3(sin(a) * 0.75, 0, -cos(a) * 0.75), 7)
		for k in 16:
			var a := k * 2.4
			var rr := 7.2 * sqrt(k / 16.0)
			var sm := SphereMesh.new()
			sm.radius = 4.6 - 1.2 * (rr / 7.2); sm.height = sm.radius * 1.5; sm.radial_segments = 14; sm.rings = 8
			t.add(sm, Transform3D(Basis(Vector3.UP, a), Vector3(cos(a) * rr, 20.5 - rr * 0.45 + sin(k * 1.9), z + sin(a) * rr)), leaf[k % 3])
		_cache["oak"] = t.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _cache["oak"]
	mi.add_to_group("oak")
	b.add_child(mi)

## The West Ridge, with Bell Hill at the end of it.
func west() -> Array:
	var a := Node3D.new()
	a.position = TROOT
	a.rotation.y = atan2(-TDIR.x, -TDIR.y)
	var m := Node3D.new()
	a.add_child(m)
	bones.append([_seg(m, "ta", TL[0], 77.0, 1.0, false, false), 1.0, TL[0], 4])
	joints.append(Kit.cyl(m, 11, 11, 28, Vector3(0, -15, -TL[0] + 3), iron, false, Vector3(0, 0, PI / 2)))
	var b := Node3D.new()
	b.position = Vector3(0, 0, -TL[0] + 7)
	a.add_child(b)
	bones.append([_seg(b, "tb", TL[1], 91.0, 0.93, false, false), 0.93, TL[1], 4])
	cover(4, [[m, 0.0, TL[0] - 5.0], [b, TL[0] - 7.0, 999.0]])
	var tw := Node3D.new()
	tw.position = Vector3(0, 0, -22)
	b.add_child(tw)
	if kind != "far":
		built(tw, "belltower", func(q: Mason): q.belfry(), 21)
		var bell := Node3D.new()
		bell.name = "Bell"
		bell.position = Vector3(0, 15.6, 0)
		tw.add_child(bell)
		var brass := Kit.mat(Color(0.75, 0.52, 0.22), 0.32, 0.9)
		Kit.cyl(bell, 0.9, 2.0, 3.4, Vector3(0, -2.4, 0), brass, false)
		Kit.cyl(bell, 2.05, 2.25, 0.5, Vector3(0, -4.2, 0), brass, false)
		Kit.cyl(bell, 0.14, 0.14, 1.4, Vector3(0, -0.4, 0), iron, false)
	return [a, b, m, tw]

static func houses() -> Array:   # x, z, width, depth, turn
	return [[-34, 24, 9, 7, 0.2], [-19, 31, 7, 8, -0.1], [-46, 6, 8, 7, 0.5], [-32, 4, 7, 7, 0.1], [30, 22, 9, 8, -0.3],
		[42, 6, 8, 7, 0.15], [21, 15, 6, 6, -0.1], [-28, -34, 8, 7, 0.3], [-8, -39, 9, 7, 0.0], [12, -40, 7, 7, -0.2],
		[32, -30, 9, 8, 0.4], [51, -4, 7, 6, 0.0], [14, 30, 6, 7, 0.1]]

func _village() -> void:
	var hh := houses()
	for k in hh.size():
		var h: Array = hh[k]
		var o := at(h[0], h[1])
		var bs := Basis(Vector3.UP, h[4])
		var n := built(self, "house%d" % k, func(q: Mason):
			q.house(k, h[2], h[3])
			var lie := func(x: float, z: float) -> float: return height((o + bs * Vector3(x, 0, z)).x, (o + bs * Vector3(x, 0, z)).z) - o.y
			var s := 1.0 if k % 2 else -1.0
			q.heap(Vector3(s * h[2] / 2, 0, h[3] * 0.2), 2.1, 34, 0.62, lie)
			q.heap(Vector3(-s * h[2] * 0.34, 0, h[3] / 2 + 0.6), 1.3, 16, 0.5, lie)
			q.heap(Vector3(s * h[2] * 0.2, 0, -h[3] / 2 - 0.7), 2.0, 24, 0.55, lie), 100 + k)
		n.position = o; n.basis = bs
	var pave := []
	# two lanes of paving, from the old steps to the East House and round the stones
	for k in 30:
		var t := k / 29.0
		var p := Vector2(-14, 46).lerp(Vector2(-3, 14), clampf(t * 2, 0, 1)) if t < 0.5 else Vector2(-3, 14).lerp(Vector2(58, -24), t * 2 - 1)
		if not CORE.has_point(p): pave.append([Vector3(2.6, 0.3, 1.7), at(p.x, p.y, -0.03), Vector3(0, k * 1.3, 0), pale])
	var s0 := at(-14, 43.0, 0.0)
	var s1 := at(-14, 71.5, 0.02)
	ribbon(self, "shorestair", [s0, s1], 5.0, 5.0)
	for k in 30: pave.append([Vector3(5.2, 0.5, 1.0), s0.lerp(s1, (k + 0.5) / 30.0) - Vector3(0, 0.2, 0), Vector3.ZERO, pale])
	for run in [[Vector2(56, -24), Vector2(76, -30)]]:    # steps down, steps up
		var a: Vector2 = run[0]
		var c: Vector2 = run[1]
		for k in 22:
			var p := a.lerp(c, k / 21.0)
			pave.append([Vector3(5, 0.5, 1.3), at(p.x, p.y, -0.12), Vector3(0, atan2((c - a).x, (c - a).y), 0), pale])
	var cob := []
	for k in 90:         # stones the water left
		var a := k * 2.399
		var r := 6.0 * sqrt(k)
		var s := 0.5 + 1.1 * fmod(k * 0.618, 1.0)
		var q := Vector2(cos(a) * r, sin(a) * r * 0.85 - 4)
		var clear := true
		for run in [[Vector2(-14, 66), Vector2(-14, 44)], [Vector2(-14, 46), Vector2(-3, 14)], [Vector2(-3, 14), Vector2(76, -34)], [Vector2(18, 8), Vector2(58, -24)]]:
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, run[0], run[1])) < 3.5: clear = false
		if not clear: continue
		if not CORE.has_point(Vector2(cos(a) * r, sin(a) * r * 0.85 - 4)) and height(cos(a) * r, sin(a) * r * 0.85 - 4) < 4.0:
			cob.append([Vector3(s * 1.5, s, s * 1.2), at(cos(a) * r, sin(a) * r * 0.85 - 4, s * 0.15), Vector3(k * 0.3, k, k * 0.2), earth])
	blocks(self, "paving", pave, false)
	var cn := blocks(self, "cobbles", cob)
	if kind == "real":
		cobbles = cob
		cn.name = "Cobbles"

# ------------------------------------------------------------ plants

static func tree_mesh() -> ArrayMesh:
	if not _cache.has("tree"):
		var b := Batch.new()
		var bark := Kit.mat(Color(0.2, 0.15, 0.11))
		var leaf := Kit.mat(Color(0.13, 0.2, 0.1))
		var leaf2 := Kit.mat(Color(0.18, 0.26, 0.12))
		b.cyl(0.12, 0.24, 3, Vector3(0, 1.5, 0), bark, Vector3.ZERO, 7)
		for i in 5: b.cyl(0.05, 1.75 - i * 0.3, 1.9, Vector3(0.05 * (i % 2), 2.3 + i * 1.05, 0), leaf if i % 2 else leaf2, Vector3(0.04, i * 0.7, 0), 9)
		_cache["tree"] = b.commit()
	return _cache["tree"]

func _trees(parent: Node3D, spots: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = tree_mesh()
	mm.instance_count = spots.size()
	for i in spots.size():
		var s: float = spots[i][1]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 2.1).scaled(Vector3(s, s * 1.1, s)), spots[i][0]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	parent.add_child(mi)
	groves.append([mi, spots, kind])

func _woods() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var out := []
	while out.size() < 180:
		var x := rng.randf_range(-92, 92)
		var z := rng.randf_range(-82, 230)
		var s := rng.randf_range(0.9, 2.2)
		var y := height(x, z)
		if y < 6.5 or edge(x, z) > -3.0: continue
		if absf(x + 4) < 34 and z > 40 and z < 100: continue               # keep the view, and the workshop, clear
		if z > 30 and z < 100 and x < 0 and Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(-28, 78), Vector2(-80, 36))) < 6: continue
		if Vector2(x + 80, z - 34).length() < 13 or Vector2(x - 80, z + 32).length() < 14: continue
		if z < -48 or (x > 50 and z < -30 and rng.randf() < 0.75): continue
		if kind == "mini" and z > 100: continue
		out.append([Vector3(x, y - 0.2, z), s])
		if kind == "real": Kit.blocker(self, Vector3(0.5, 4, 0.5), Vector3(x, y + 2, z))
	_trees(self, out)
	for i in 4:
		for j in 3:
			var l: float = LEN[i] * CUT[j]
			var a := []
			for k in 9:
				var t := rng.randf_range(8, l - 6)
				if j == 0 and t > 22 and t < 66: continue
				if j == 1 and absf(t - 17) < 11: continue
				var u := rng.randf_range(-0.5, 0.5)
				_plant(a, i, t, u, [0.0, LEN[i] * CUT[0] - 7.0, LEN[i] * (CUT[0] + CUT[1]) - 7.0][j], l + (0.0 if j == 0 else 7.0), [1.0, 0.96, 0.88][j], rng.randf_range(1.0, 2.3))
			_trees(ridges[i][j], a)
	for q in [[thumb_mesh, TL[0]], [tip, TL[1]]]:
		var a := []
		for k in 12:
			var t := rng.randf_range(16, q[1] - 6)
			if q[0] == tip and absf(t - 22) < 9: continue
			var u := rng.randf_range(0.2, 0.55) * (1 if k % 2 else -1)
			_plant(a, 4, t, u, TL[0] - 7.0 if q[0] == tip else 0.0, q[1], 0.93 if q[0] == tip else 1.0, rng.randf_range(1.0, 2.2))
		_trees(q[0], a)
	for p in _apart: _trees(p, _apart[p])          # these go down with the ground they stand on
	_apart.clear()
	if kind == "real": _grass()

var _apart := {}
## Roots a tree on the ground of a ridge. If there is nothing firm just under it, it belongs to the ground and will fall with it.
func _plant(list: Array, id: int, t: float, u: float, off: float, l: float, w: float, s: float) -> void:
	if kind == "far":
		list.append([Vector3(u * RX, RY * 0.95 * (sqrt(1 - u * u) - 1) - 0.7, -t), s]); return
	var p := Mantle.top(Mantle.spec(id), t + off, u)
	var rr := _rad(t, l)
	var under := RY * w * (sqrt(maxf(0.0, rr * rr - pow(p.x / (RX * w), 2.0))) - 1.0)
	p.y -= 0.35
	if absf(p.y - under) < 1.6: list.append([p + Vector3(0, 0, off), s]); return
	var g := _ground(id, t + off)
	if g == null: return
	if not _apart.has(g): _apart[g] = []
	_apart[g].append([p, s])

func _grass() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a * 1.7), 0, sin(a * 1.7)) * 0.13
		var d := Vector3(cos(a), 0, sin(a)) * 0.028
		for q in [[o - d, 0.0], [o * 2.0 + Vector3(0, 0.34 + 0.07 * (k % 3), 0), 1.0], [o + d, 0.0]]:
			st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.add_vertex(q[0])
	var blade := st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://act_one/land/blade.gdshader")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var sets := [[self, 70000, func():
		for t in 20:
			var x := rng.randf_range(-92, 92)
			var z := rng.randf_range(-84, 118)
			if Vector2(x + 80, z - 34).length() < 6.5 or Vector2(x - 80, z + 32).length() < 7.5: continue
			if edge(x, z) > -1.0 or height(x, z) < 6.4 or (absf(x) < 10 and z > 70 and z < 92): continue
			return at(x, z, -0.03)
		return at(-60, 60, -0.03)]]
	for h in shell:
		var sp := Mantle.spec(h.id)
		sets.append([h.node, int((h.to - h.from) * 105.0), func():
			var t := rng.randf_range(maxf(h.from, 3.0), minf(h.to, sp.l - 6.0))
			var u := rng.randf_range(-0.74, 0.74)
			var p := Mantle.top(sp, t, u)
			if absf(t - sp.mark) < 5.5 and absf(p.x) < 5.5: p.y -= 3.0
			return p - Vector3(0, 0.06, 0)])
		var a := []
		for k in int((h.to - h.from) * 0.42):
			var t := rng.randf_range(maxf(h.from, 6.0), minf(h.to, sp.l - 12.0))
			var u := rng.randf_range(0.45, 0.84) * (1.0 if rng.randf() < 0.5 else -1.0)
			if Mantle.wild(sp, t) < 0.6: continue
			var s := 0.5 + 1.7 * pow(rng.randf(), 3.0)
			a.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, 0)).scaled(Vector3.ONE * s), Mantle.top(sp, t, u) - Vector3(0, s * 0.45, 0)))
		crags.append([h.node, a])
	for q in sets:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = blade
		mm.instance_count = q[1]
		for i in q[1]:
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.9)), q[2].call()))
			mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, 0))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q[0].add_child(mi)
		swards.append(mi)

# ------------------------------------------------------------ moving it

## What the ridges are underneath can be stood on, once it can be reached. Ready-made shapes, so only the first time takes long.
func harden(k: int) -> void:
	var m: MeshInstance3D = bones[k][0]
	var key := "bone%d" % k
	if not _cache.has(key): _cache[key] = m.mesh.create_trimesh_shape()
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = _cache[key]
	sb.add_child(cs); m.add_child(sb)

func copy(o: Valley) -> void:
	lift = o.lift; curl = o.curl; wlift = o.wlift; fold = o.fold; dip = o.dip; fall = o.fall; water_y = o.water_y; shed = o.shed; slip = o.slip; bare = o.bare
	apply()

func apply() -> void:
	if around: around.pose(shed)
	for j in joints: j.visible = bare or curl[1] > 0.02 or fold > 0.02
	for q in shell:
		var u: float = 1.0 if bare else clampf((fold if q.id == 4 else curl[q.id]) * 9.0 - q.late * 0.8, 0.0, 1.0)
		if q.get("u") == u: continue            # moving its solid shape costs time, so only when it has moved
		q.u = u
		q.node.visible = u < 1.0
		var turn := Basis.from_euler(q.turn * u * u)
		q.node.transform = Transform3D(turn, q.o + q.c - turn * q.c - Vector3(0, 75.0 * u * u, 0))
	for q in bones:
		if kind == "far": break
		var u: float = 1.0 if bare else clampf((fold if q[3] == 4 else curl[q[3]]) * 9.0, 0.0, 1.0)
		if q.size() > 4 and q[4] == u: continue
		if q.size() > 4: q[4] = u
		else: q.append(u)
		var s := lerpf(0.78, 1.0, u)
		q[0].visible = u > 0.0
		q[0].scale = Vector3.ONE * s
		q[0].position = Vector3(0, -RY * q[1], -q[2] / 2) * (1.0 - s)
	for i in 4:
		var c: float = curl[i]
		var r: Array = ridges[i]
		r[0].position.y = lerpf(top(lift[i]), 14.0, minf(1.0, c * 4.0))
		r[0].rotation.x = smoothstep(0.0, 0.8, c) * deg_to_rad(80)
		r[1].rotation.x = smoothstep(0.12, 0.95, c) * deg_to_rad(84)
		r[2].rotation.x = smoothstep(0.2, 1.0, c) * deg_to_rad(62)
	var yaw := atan2(-TDIR.x, -TDIR.y)
	var tilt := deg_to_rad(lerpf(-19.0, 3.0, wlift / 3.0))
	var low := lerpf(6.0, 10.0, wlift / 3.0)
	if kind == "far":
		thumb.basis = Basis(Vector3.UP, yaw - fold * 0.95) * Basis(Vector3.RIGHT, tilt * (1.0 - fold) + fold * 0.55)
		thumb.position.y = lerpf(low, 12.0, fold)
		tip.rotation = Vector3(fold * 0.35, -fold * 0.7, 0)
	else:
		# It rears up and rolls until its top faces inwards, then bends over at the joint, under where the others will come
		# down. Pose and order were chosen together so that nothing touches: after changing either, run the check "fist".
		var u := smoothstep(0.0, 0.77, fold)
		var out := Vector3(0.36, 0.31, -0.11).normalized()
		var face := Vector3(1.07, -0.01, 0.45)
		face = (face - out * face.dot(out)).normalized()
		thumb.basis = (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)).slerp(Basis(out.cross(face), face, -out), u)
		thumb.position = Vector3(TROOT.x, low, TROOT.z).lerp(Vector3(-88, 7, 20), u)
		tip.rotation = Vector3(-0.17 * dip + smoothstep(0.38, 1.0, fold) * deg_to_rad(55.6), 0, 0)
	tower.rotation = Vector3(0, 0, fall * 1.5)
	tower.position.y = -fall * 1.5
	water.position.y = water_y
	water.visible = water_y > -1.4
	if jammed: _tumble()
