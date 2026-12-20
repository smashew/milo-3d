extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://flight.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.transform_ape()
	assert(g.hp==15)
	g.pieces[0]=0
	g.strength=5
	for j in 3: g.fire()
	assert(g.shield and g.won)
	g._process(3.5)
	g.start_tiger()
	assert(g.hp==20 and g.lives==20 and g.shield)
	g.knocked_back()
	assert(not g.shield and g.deaths==0)
	g.hp=7
	for i in 270: g._process(.05)
	assert(g.hp==20 and g.lives==20)
	g.pieces[0]=0
	g.strength=10
	for j in 2: g.fire()
	assert(g.hp==0 and not g.won)
	for j in 3:
		for i in 24: g._process(.05)
		for k in 6: assert(g.shoot_wave())
		while g.age>1 and g.state=="roar": g._process(.05)
		assert(g.lives==20 and g.hp==0)
	assert(g.state=="dizzy")
	g.lives=5
	for i in 102: g._process(.05)
	assert(g.hp==20 and g.lives==20)
	for j in 20:
		g.fire()
		g.fire()
		assert(g.hp==0)
		for i in 113: g._process(.05)
		assert(g.hp==20 and g.lives==19-j)
	g.fire()
	g.fire()
	assert(g.state=="last")
	for i in 198: g._process(.05)
	assert(not g.won)
	for i in 80: g._process(.05)
	assert(g.won and g.titan.position.y < -15)
	print("PASS shield, heal, blocks, dizzy, refill, 20 revivals, final fall")
	await create_timer(1.4).timeout
	quit()
