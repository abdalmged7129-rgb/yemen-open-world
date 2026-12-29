extends SceneTree
var fails := 0
func check(ok: bool, name: String) -> void:
	print(("PASS " if ok else "FAIL ")+name)
	if not ok: fails += 1
func wait(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.save_path = "user://test.cfg"
	DirAccess.remove_absolute(m.save_path)
	root.add_child(m)
	await wait(90)
	check(m.player.position.y > -0.3, "player stands on ground")
	var z0: float = m.player.position.z
	m.touch.joy = Vector2(0,-1)
	await wait(40)
	m.touch.joy = Vector2.ZERO
	check(absf(m.player.position.z-z0) > 1, "walking")
	m.player.position = m.car.position+Vector3(-2,0,0)
	m.toggle_car()
	check(m.driving, "enter car")
	z0 = m.car.position.z
	m.touch.held["بنزين"] = true
	await wait(150)
	check(m.car.position.z-z0 > 5, "car drives forward %.1f m" % (m.car.position.z-z0))
	check(m.car.global_basis.y.y > 0.7 and m.car.position.y > -0.5, "car upright over potholes")
	m.touch.held.erase("بنزين")
	m.touch.held["رجوع"] = true
	await wait(50)
	m.touch.held.clear()
	m.touch.held["رجوع"] = true
	var v: float = m.car.speed_kmh()
	print("speed after braking ", v)
	m.car.linear_velocity = Vector3.ZERO
	m.touch.held.clear()
	m.toggle_car()
	check(not m.driving, "exit car")
	m.toggle_car()
	var money: int = m.money
	m.car.position = m.JOBS[0]+Vector3.UP*0.5
	await wait(3)
	check(m.money == money+200, "delivery reward")
	m.money = 0
	m.load_game()
	check(m.money == money+200, "save and load")
	quit(fails)
