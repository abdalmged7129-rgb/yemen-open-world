extends CharacterBody3D
# Player Controller: white thobe, coloured ma'awaz
var shape: CollisionShape3D

func part(y: float, r: float, h: float, c: Color) -> void:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	m.mesh = cm
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c
	m.material_override = mt
	m.position.y = y
	add_child(m)

func _ready() -> void:
	shape = CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.35
	s.height = 1.7
	shape.shape = s
	shape.position.y = 0.85
	add_child(shape)
	part(0.4, 0.3, 0.8, Color(0.1,0.35,0.3))
	part(1.1, 0.28, 0.6, Color(0.92,0.92,0.88))
	part(1.57, 0.18, 0.32, Color(0.7,0.5,0.35))
	part(1.78, 0.21, 0.14, Color(0.6,0.1,0.1))

func move(dir: Vector3, run: bool, jump: bool, delta: float) -> void:
	var speed := 8.0 if run else 4.0
	velocity.x = dir.x*speed
	velocity.z = dir.z*speed
	if not is_on_floor(): velocity.y -= 18*delta
	elif jump: velocity.y = 6.5
	if dir.length() > 0.1: rotation.y = atan2(dir.x, dir.z)
	move_and_slide()
