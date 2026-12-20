extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	change_scene_to_file("res://flight.tscn")
	await scene_changed
	var e=InputEventKey.new()
	e.keycode=KEY_O
	e.pressed=true
	current_scene._input(e)
	await scene_changed
	var g=current_scene
	assert(g.hp==25 and g.arms.size()==8)
	for power in [10,10,5]:
		g.strength=power
		e.keycode=KEY_SPACE
		g._input(e)
		for i in 5: g._process(.04)
		print("Health ",g.hp)
	assert(g.won and g.hp==0)
	g.start_octo()
	assert(g.hp==25 and not g.won)
	await create_timer(.7).timeout
	print("PASS")
	quit()
