class_name Machine
## Machinery, as one mesh: a panel 70 m across, sunk into its frame, with a glowing socket in the middle and cogs that mesh round it.
## All of it is drawn with one material (works.gdshader), so that one number turns every cog.

const IRON := Color(0.055, 0.058, 0.07)
const DARK := Color(0.025, 0.026, 0.032)
const BRASS := Color(0.42, 0.25, 0.07)
const COPPER := Color(0.36, 0.13, 0.055)
const GLOW := Color(0.16, 0.62, 1.0, 0.0)
static var _panel: ArrayMesh
var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray()
var u := PackedVector2Array(); var w := PackedVector2Array()

func tri(a: Vector3, b: Vector3, d: Vector3, col: Color, mid := Vector2.ZERO, spin := Vector2.ZERO) -> void:
	var up := (d - a).cross(b - a).normalized()
	for p in [a, b, d]: v.append(p); n.append(up); c.append(col); u.append(mid); w.append(spin)
func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, mid := Vector2.ZERO, spin := Vector2.ZERO) -> void:
	tri(a, b, d, col, mid, spin); tri(a, d, e, col, mid, spin)

func box(size: Vector3, at: Vector3, col: Color) -> void:
	var h := size * 0.5
	for a in 3: for s: float in [-1.0, 1.0]:
		var o := Vector3.ZERO; o[a] = h[a] * s
		var x := Vector3.ZERO; x[(a + 1) % 3] = h[(a + 1) % 3]
		var y := Vector3.ZERO; y[(a + 2) % 3] = h[(a + 2) % 3] * s
		quad(at + o - x - y, at + o - x + y, at + o + x + y, at + o + x - y, col)

## A flat shape given by how far out it goes at each angle, from y0 up to y1. Its sides too.
func plate(mid: Vector2, seg: int, out: Callable, y0: float, y1: float, col: Color, spin := 0.0, r := 0.0) -> void:
	var s := Vector2(spin, r)
	var at := func(i: int, y: float) -> Vector3:
		var a := (i % seg) * TAU / seg; var q: float = out.call(i % seg)
		return Vector3(mid.x + cos(a) * q, y, mid.y + sin(a) * q)
	for i in seg:
		tri(Vector3(mid.x, y1, mid.y), at.call(i, y1), at.call(i + 1, y1), col, mid, s)
		quad(at.call(i, y0), at.call(i + 1, y0), at.call(i + 1, y1), at.call(i, y1), col, mid, s)

## `phase`: where its first tooth is, as a part of one tooth
func cog(mid: Vector2, r: float, teeth: int, y0: float, y1: float, col: Color, spin: float, phase := 0.0) -> void:
	plate(mid, teeth * 8, func(i: int) -> float:
		var t := fposmod(i / 8.0 + phase, 1.0); t = absf(t - 0.5) * 2.0          # 1 in the middle of a tooth
		return r + 1.15 * (clampf((t - 0.5) * 4.0, -1.0, 1.0)), y0, y1, col, spin, r)
	plate(mid, 24, func(_i: int) -> float: return r * 0.2, y1, y1 + 0.5, IRON, spin, 0.0)

func commit() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = w
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

## Face up, from y = -3 to 0
static func panel() -> ArrayMesh:
	if _panel: return _panel
	var k := Machine.new()
	k.box(Vector3(69, 0.4, 69), Vector3(0, -2.9, 0), DARK)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(69.1, 3.0, 4.0), Vector3(0, -1.5, s * 32.55), IRON); k.box(Vector3(4.0, 3.0, 61.1), Vector3(s * 32.55, -1.5, 0), IRON)
		for q: float in [-1.0, 1.0]:
			k.box(Vector3(1.2, 0.9, 15), Vector3(s * (26.0 + q * 2.0), -2.3, 0), COPPER); k.box(Vector3(15, 0.9, 1.2), Vector3(0, -2.3, s * (26.0 + q * 2.0)), COPPER)          # pipes
			k.box(Vector3(5.5, 1.0, 5.5), Vector3(s * 31.4, -0.35, q * 31.4), BRASS)                # clamps in the corners
		k.box(Vector3(2.0, 1.6, 14), Vector3(s * 20.5, -2.0, 0), IRON); k.box(Vector3(14, 1.6, 2.0), Vector3(0, -2.0, s * 20.5), IRON)
	k.cog(Vector2.ZERO, 13.0, 26, -2.6, -1.3, BRASS, 1.0)
	for q in 4:
		var a := PI / 4 + q * PI / 2
		var has := fposmod(a * 26.0 / TAU, 1.0)
		# its teeth go into the gaps of the one in the middle
		k.cog(Vector2(cos(a), sin(a)) * 24.0, 11.0, 22, -2.5, -1.4, COPPER if q % 2 else BRASS, -13.0 / 11.0, 0.5 - has - fposmod((a + PI) * 22.0 / TAU, 1.0))
	k.plate(Vector2.ZERO, 40, func(_i: int) -> float: return 7.0, -1.4, -0.5, IRON)
	k.plate(Vector2.ZERO, 40, func(_i: int) -> float: return 4.6, -0.6, -0.35, GLOW)
	_panel = k.commit()
	return _panel

## A great toothed ring lying flat, teeth inwards
static func ring(r: float, thick: float, tall: float, teeth: int) -> ArrayMesh:
	var k := Machine.new(); var seg := teeth * 8
	var inner := func(i: int) -> float: return r - 2.5 * clampf((absf(fposmod(i / 8.0, 1.0) - 0.5) * 2.0 - 0.5) * 4.0, -1.0, 1.0)
	var at := func(i: int, q: float, y: float) -> Vector3: return Vector3(cos((i % seg) * TAU / seg) * q, y, sin((i % seg) * TAU / seg) * q)
	for i in seg:
		var a: float = inner.call(i % seg); var b: float = inner.call((i + 1) % seg); var s := Vector2(1.0, 0.001)
		k.quad(at.call(i, a, tall), at.call(i, r + thick, tall), at.call(i + 1, r + thick, tall), at.call(i + 1, b, tall), BRASS, Vector2.ZERO, s)
		k.quad(at.call(i, a, 0), at.call(i, a, tall), at.call(i + 1, b, tall), at.call(i + 1, b, 0), BRASS, Vector2.ZERO, s)
	return k.commit()
