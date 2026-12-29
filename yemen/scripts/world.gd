extends Node3D
# World: ground with real potholes and speed bumps, streets, Sana'a-style houses
const HOLES := [Vector3(2,0,15),Vector3(-2,0,28),Vector3(1,0,-20),Vector3(25,0,1),Vector3(-30,0,-2)]
const BUMPS := [40.0, -40.0]

static func height(x: float, z: float) -> float:
	var h := 0.0
	for p in HOLES:
		var d := Vector2(x-p.x, z-p.z).length()
		if d < 1.4: h -= 0.22 * (1.0 - d/1.4)
	for b in BUMPS:
		if abs(x) < 5 and abs(z-b) < 0.9: h += 0.14 * cos((z-b)/0.9 * PI/2)
	return h

func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m

func box(pos: Vector3, size: Vector3, c: Color, solid := false) -> Node3D:
	var n: Node3D = StaticBody3D.new() if solid else Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(c)
	n.add_child(mi)
	if solid:
		var cs := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = size
		cs.shape = s
		n.add_child(cs)
	n.position = pos
	add_child(n)
	return n

func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 0.6
	for i in 200:
		for j in 200:
			var x := -60.0 + i*step
			var z := -60.0 + j*step
			for o in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
				var px: float = x + o[0]*step
				var pz: float = z + o[1]*step
				var y := height(px, pz)
				var road: bool = abs(px) < 5 or abs(pz) < 5
				var c := Color(0.2,0.2,0.21) if road else Color(0.62,0.5,0.36)
				if y < -0.02: c = Color(0.1,0.08,0.06)
				elif y > 0.02: c = Color(0.9,0.7,0.1)
				st.set_color(c)
				st.add_vertex(Vector3(px, y, pz))
	st.generate_normals()
	var ground := MeshInstance3D.new()
	ground.mesh = st.commit()
	var gm := mat(Color.WHITE)
	gm.vertex_color_use_as_albedo = true
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	ground.material_override = gm
	add_child(ground)
	ground.create_trimesh_collision()

	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var glass := [Color.RED, Color.GOLD, Color.DODGER_BLUE, Color.SEA_GREEN]
	for gx in [-48,-36,-24,-12,12,24,36,48]:
		for gz in [-48,-32,-14,14,32,48]:
			var w := rng.randf_range(7,9)
			var h := rng.randf_range(6,13)
			var c := Color(0.55,0.3,0.18).lightened(rng.randf()*0.25)
			box(Vector3(gx,h/2,gz), Vector3(w,h,w), c, true)
			box(Vector3(gx,h+0.2,gz), Vector3(w+0.4,0.4,w+0.4), Color.WHITE)
			var side := -signf(gx)
			var face: float = gx + side*(w/2+0.05)
			for fy in range(3, int(h), 3):
				for dz in [-2.0, 2.0]:
					box(Vector3(face,fy,gz+dz), Vector3(0.08,1.3,1.1), Color.WHITE)
					box(Vector3(face+side*0.05,fy+0.95,gz+dz), Vector3(0.08,0.5,1.1), glass[rng.randi()%4])
			box(Vector3(face,1.1,gz), Vector3(0.12,2.2,1.6), Color(0.15,0.25,0.3))
	for wall in [[Vector3(0,2,60),Vector3(120,4,1)],[Vector3(0,2,-60),Vector3(120,4,1)],[Vector3(60,2,0),Vector3(1,4,120)],[Vector3(-60,2,0),Vector3(1,4,120)]]:
		box(wall[0], wall[1], Color(0.45,0.33,0.22), true)
	sign_at("مطعم السلتة", Vector3(7,3,14))
	sign_at("بقالة الخير", Vector3(-7,3,-14))

func sign_at(text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://assets/DejaVuSans.ttf")
	l.font_size = 96
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = pos
	add_child(l)
