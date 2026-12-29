extends Node3D
# Glue: camera, enter/exit car, delivery mission, save/load
const SAVE := "user://save.cfg"
var world = preload("res://scripts/world.gd").new()
var player = preload("res://scripts/player.gd").new()
var car = preload("res://scripts/car.gd").new()
var touch = preload("res://scripts/touch.gd").new()
var cam := Camera3D.new()
var hud := Label.new()
var marker: Node3D
var driving := false
var money := 500
var job := 0
var time_left := 90.0
var yaw := PI
var save_path := SAVE
const JOBS := [Vector3(30,0,0), Vector3(0,0,-50), Vector3(-45,0,0), Vector3(0,0,50)]

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50,35,0)
	sun.light_color = Color(1,0.93,0.8)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55,0.73,0.9)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5,0.48,0.45)
	add_child(env)
	add_child(world)
	car.position = Vector3(2.5,0.3,4)
	add_child(car)
	player.position = Vector3(-1,0.1,4)
	add_child(player)
	add_child(cam)
	var ui := CanvasLayer.new()
	add_child(ui)
	touch.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(touch)
	hud.position = Vector2(60,30)
	hud.add_theme_font_size_override("font_size", 28)
	ui.add_child(hud)
	marker = world.box(JOBS[0]+Vector3.UP*4, Vector3(1,8,1), Color(0.2,1,0.3))
	load_game()

func toggle_car() -> void:
	if not driving:
		if player.position.distance_to(car.position) > 4: return
		driving = true
		player.visible = false
		player.shape.disabled = true
	else:
		if car.speed_kmh() > 8: return
		driving = false
		player.position = car.position + car.global_basis.x*2.0 + Vector3.UP*0.3
		player.velocity = Vector3.ZERO
		player.visible = true
		player.shape.disabled = false
	touch.driving = driving
	touch.held.clear()
	touch.queue_redraw()

func save_game() -> void:
	var c := ConfigFile.new()
	c.set_value("p","money",money)
	c.set_value("p","job",job)
	c.save(save_path)

func load_game() -> void:
	var c := ConfigFile.new()
	if c.load(save_path) == OK:
		money = c.get_value("p","money",500)
		job = c.get_value("p","job",0)

func key(k: Key) -> bool:
	return Input.is_physical_key_pressed(k)

func _physics_process(delta: float) -> void:
	var move: Vector2 = touch.joy
	var kb := Vector2(int(key(KEY_D))-int(key(KEY_A)), int(key(KEY_S))-int(key(KEY_W)))
	if kb != Vector2.ZERO: move = kb
	if touch.pressed.has("ركوب") or touch.pressed.has("نزول") or (key(KEY_E) and not touch.held.has("e")):
		toggle_car()
	if key(KEY_E): touch.held["e"] = true
	else: touch.held.erase("e")
	touch.pressed.clear()
	yaw -= touch.look.x*0.006
	touch.look = Vector2.ZERO
	var target: Node3D = car if driving else player
	if driving:
		car.drive(touch.held.has("بنزين") or kb.y < 0, touch.held.has("رجوع") or kb.y > 0, move.x)
		player.position = car.position
		var f: Vector3 = car.global_basis.z
		yaw = lerp_angle(yaw, atan2(-f.x,-f.z), 3*delta)
	else:
		car.drive(false, false, 0)
		car.brake = 25
		var dir := Basis(Vector3.UP, yaw) * Vector3(move.x,0,move.y)
		player.move(dir, touch.held.has("ركض") or key(KEY_SHIFT), touch.held.has("قفز") or key(KEY_SPACE), delta)
	var off := Basis(Vector3.UP,yaw) * Vector3(0, 3.5, 8.0 if driving else 5.0)
	cam.position = cam.position.lerp(target.position+off, minf(1, 8*delta))
	cam.look_at(target.position+Vector3.UP*1.2)
	mission(target.position, delta)

func mission(pos: Vector3, delta: float) -> void:
	var goal: Vector3 = JOBS[job % JOBS.size()]
	marker.position = goal + Vector3.UP*4
	var dist := Vector2(pos.x-goal.x, pos.z-goal.z).length()
	if driving:
		time_left -= delta
		if dist < 4:
			money += 200
			job += 1
			time_left = 90
			save_game()
		elif time_left <= 0:
			money = maxi(0, money-50)
			time_left = 90
			save_game()
	hud.text = "الرصيد: %d ريال\nوصّل الغداء للعمود الأخضر: %d متر | %d ثانية\n%s" % [money, dist, time_left, ("السرعة: %d كم/س" % car.speed_kmh()) if driving else "قرّب من السيارة واضغط ركوب"]
