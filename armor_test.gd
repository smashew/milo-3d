extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g = load("res://flight.tscn").instantiate()
	root.add_child(g)
	g.strength = 10
	g.fire()
	assert(g.pieces[0]==10 and g.hp==10)
	g.fire()
	assert(g.pieces[0]==0 and g.hp==10)
	g.strength = 1
	g.fire()
	assert(g.hp==9)
	g.update_armor(59)
	assert(g.pieces[0]==0)
	g.update_armor(1)
	assert(g.pieces[0]==20)
	g.titan.rotation.y = PI
	g.fire()
	assert(g.hp==8)
	print("PASS armor, weak spots and regrowth")
	await create_timer(.7).timeout
	quit()
