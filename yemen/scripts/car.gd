extends VehicleBody3D
# Vehicle Controller: old Hilux-style pickup with suspension
func block(pos: Vector3, size: Vector3, c: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c
	m.material_override = mt
	m.position = pos
	add_child(m)

func _ready() -> void:
	mass = 900
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0,0.1,0)
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(1.8,0.7,4.0)
	cs.shape = s
	cs.position.y = 0.55
	add_child(cs)
	var red := Color(0.65,0.12,0.08)
	block(Vector3(0,0.5,0), Vector3(1.8,0.5,4.0), red)
	block(Vector3(0,1.15,0.4), Vector3(1.7,0.8,1.5), red.lightened(0.2))
	block(Vector3(0,1.25,1.17), Vector3(1.5,0.5,0.05), Color(0.5,0.7,0.85))
	for x in [-0.6,0.6]:
		block(Vector3(x,0.55,2.02), Vector3(0.3,0.2,0.05), Color(1,1,0.8))
	for x in [-0.95,0.95]:
		for z in [1.35,-1.35]:
			var w := VehicleWheel3D.new()
			w.position = Vector3(x,0.45,z)
			w.wheel_radius = 0.42
			w.wheel_rest_length = 0.2
			w.suspension_travel = 0.3
			w.suspension_stiffness = 35
			w.damping_compression = 2.5
			w.damping_relaxation = 3.5
			w.wheel_friction_slip = 2.5
			w.use_as_steering = z > 0
			w.use_as_traction = z < 0
			var m := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.42
			cm.bottom_radius = 0.42
			cm.height = 0.3
			m.mesh = cm
			m.rotation.z = PI/2
			var mt := StandardMaterial3D.new()
			mt.albedo_color = Color(0.05,0.05,0.05)
			m.material_override = mt
			w.add_child(m)
			add_child(w)

func speed_kmh() -> float:
	return linear_velocity.length()*3.6

func drive(gas: bool, rev: bool, steer: float) -> void:
	var fwd := linear_velocity.dot(global_basis.z)
	engine_force = 0.0
	brake = 0.0
	if gas and speed_kmh() < 90: engine_force = 1800
	elif rev:
		if fwd > 0.5: brake = 25
		elif speed_kmh() < 20: engine_force = -900
	elif not gas: brake = 4
	var limit := lerpf(0.55, 0.18, clampf(speed_kmh()/80, 0, 1))
	steering = move_toward(steering, -steer*limit, 0.03)
