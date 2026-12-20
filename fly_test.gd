extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g = load("res://flight.tscn").instantiate()
	root.add_child(g)
	for code in [KEY_UP,KEY_DOWN]:
		g.restart_test()
		var event = InputEventKey.new()
		event.keycode = code
		event.pressed = true
		g._input(event)
		for i in 17: g._process(.05)
		assert(g.ship.position.y*g.direction>6)
		for i in 19: g._process(.05)
		assert(g.facing()==2 and g.arc<0)
		g.fire()
		assert(g.hp==9)
	print("PASS both arcs and back damage")
	await create_timer(.7).timeout
	quit()
