extends Control
# Mobile Touch UI: multitouch joystick, camera drag, buttons
var joy := Vector2.ZERO
var look := Vector2.ZERO
var held := {}
var pressed := {}
var driving := false
var fingers := {}
var joy_origin := Vector2.ZERO
var font: Font = preload("res://assets/DejaVuSans.ttf")

func buttons() -> Dictionary:
	var s := get_viewport_rect().size
	var names := ["بنزين","رجوع","نزول"] if driving else ["قفز","ركض","ركوب"]
	return {names[0]: s-Vector2(120,130), names[1]: s-Vector2(280,100), names[2]: s-Vector2(120,300)}

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			var role := "look"
			for n in buttons():
				if e.position.distance_to(buttons()[n]) < 75: role = n
			if role == "look" and e.position.x < get_viewport_rect().size.x*0.4:
				role = "joy"
				joy_origin = e.position
			fingers[e.index] = role
			if role != "joy" and role != "look":
				held[role] = true
				pressed[role] = true
		else:
			var r: String = fingers.get(e.index, "")
			if r == "joy": joy = Vector2.ZERO
			held.erase(r)
			fingers.erase(e.index)
		queue_redraw()
	elif e is InputEventScreenDrag:
		var r: String = fingers.get(e.index, "")
		if r == "joy":
			joy = ((e.position-joy_origin)/90.0).limit_length(1)
			queue_redraw()
		elif r == "look": look += e.relative

func _draw() -> void:
	var c := Vector2(180, get_viewport_rect().size.y-170)
	draw_circle(c, 100, Color(1,1,1,0.15))
	draw_circle(c+joy*70, 40, Color(1,1,1,0.5))
	for n in buttons():
		var p: Vector2 = buttons()[n]
		draw_circle(p, 70, Color(0,0,0,0.6 if held.has(n) else 0.35))
		draw_string(font, p+Vector2(-70,10), n, HORIZONTAL_ALIGNMENT_CENTER, 140, 30)
