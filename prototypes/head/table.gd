class_name MapTable extends Node3D
## A low table with a model on it. You look at a part of the model and turn that part, with no lever to find.

var area := Vector3(2.0, 0.5, 2.6)             # how big the model is, for aiming at
var tall := 0.62                               # how high the table top is
var mid := 0.15                                # the middle of `area`, above the top
var wide := 2.5                                # the step it stands on
var prompt: Callable
var act: Callable                              # act.call(1) or act.call(-1)
var other: Callable                            # what the second button does, in words
var table: Node3D                              # the model goes in here
var hit: StaticBody3D
var beam: ShaderMaterial

static func make(parent: Node3D, at: Vector3, face: float, set: Dictionary) -> MapTable:
	var p := MapTable.new()
	for k in set: p.set(k, set[k])
	p.position = at; p.rotation.y = face
	parent.add_child(p)
	return p

func _ready() -> void:
	var iron := Kit.stone(Color(0.33, 0.33, 0.35), 0.3, 0.55, 0.5, false, Vector2(1, 0.5), 0.03, 0.8)
	if wide > 0.0: Kit.cyl(self, wide, wide + 0.2, 2.0, Vector3(0, -0.92, 0), iron)
	Kit.cyl(self, 0.55, 0.8, tall, Vector3(0, tall * 0.5, 0), iron)
	table = Node3D.new(); table.position.y = tall
	add_child(table)
	hit = Kit.use(self, area, Vector3(0, tall + mid, 0), prompt, func(): act.call(1), func(): act.call(-1))
	hit.set_meta("alt_text", other)
	beam = Ground.beacon(self, Vector3.ZERO, Ground.BLUE, 1.5)

## Whether the player is looking at it
func aimed() -> bool: return HUD.player != null and HUD.player.target == hit

## Where the player is looking from and towards, as seen by something on the table
static func line(from: Node3D) -> Array:
	var c: Camera3D = HUD.player.cam; var t := from.global_transform.affine_inverse()
	var a := t * c.global_position
	return [a, (t * (c.global_position - c.global_basis.z) - a).normalized()]
