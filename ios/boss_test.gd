extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	root.set_meta("launch", KEY_G)
	change_scene_to_file("res://flight.tscn")
	await scene_changed
	var g=current_scene
	assert(g.hp==15)
	g.strength=10
	for i in 4: g.fire()
	assert(g.won)
	g._process(3.5)
	await scene_changed
	assert(current_scene.locker.source=="Gorilla")
	root.set_meta("launch", KEY_T)
	change_scene_to_file("res://flight.tscn")
	await scene_changed
	g=current_scene
	g.strength=10
	g.fire()
	assert(g.hp==20)
	g.change("clash")
	g.animate_ape(1.2)
	for i in 3: assert(g.shoot_wave())
	assert(g.state=="dizzy")
	g.climb=true
	for i in 11: g._process(.05)
	g.fire()
	g.fire()
	assert(g.hp==0 and g.state=="roar")
	for i in 3:
		g.animate_ape(1.2)
		for j in 6: assert(g.shoot_wave())
		g.resolve_roar()
	assert(g.state=="dizzy" and g.lives==20)
	g.lives=5
	for i in 102: g._process(.05)
	assert(g.hp==20 and g.lives==20)
	for i in 21:
		g.change("dizzy")
		g.climb=true
		for step in 11: g._process(.05)
		g.fire()
		g.fire()
		assert(g.hp==0)
		if i<20:
			for j in 113: g._process(.05)
			assert(g.hp==20 and g.lives==19-i)
	assert(g.state=="last")
	for i in 198: g._process(.05)
	assert(not g.won)
	for i in 80: g._process(.05)
	assert(g.won)
	await scene_changed
	assert(current_scene.locker.source=="Tiger")
	change_scene_to_file("res://octo.tscn")
	await scene_changed
	g=current_scene
	g.impact(Vector2.ZERO,10)
	assert(g.hp==25)
	for round_index in 2:
		for i in 8:
			var p=g.arms[i][5].position
			for j in 10: g.impact(Vector2(p.x,p.y),10)
		assert(g.open_time==60)
		if round_index==0:
			g.open_time=.01
			g._process(.05)
			assert(g.hits.count(0)==8)
	g.impact(Vector2.ZERO,10)
	assert(g.hp==13)
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_B
	g._input(e)
	assert(g.back)
	for i in 2: g.impact(Vector2.ZERO,10)
	assert(g.won)
	await scene_changed
	assert(current_scene.locker.source=="Octopus" and current_scene.locker.parts==9)
	print("PASS gorilla, tiger waves, refill, 20 revivals, octopus regrowth, both cores and rewards")
	await create_timer(.8).timeout
	quit()
