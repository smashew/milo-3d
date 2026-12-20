extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g = load("res://flight.tscn").instantiate()
	root.add_child(g)
	g.strength=5
	for i in 5: g.fire()
	assert(g.hp==5 and g.furious)
	var rounds=0
	var blasts=0
	var saved=g.order.duplicate()
	var sorted_moves=saved.duplicate()
	sorted_moves.sort()
	assert(sorted_moves==[0,1,2])
	for i in 1900:
		var previous=g.slot
		g._process(.05)
		if g.shoot_wave(): blasts+=1
		if previous==3 and g.slot==0:
			assert(g.order!=saved)
			saved=g.order.duplicate()
			rounds+=1
	assert(rounds==3 and blasts==18)
	g.restart_test()
	assert(not g.furious and g.hp==10)
	print("PASS ",rounds," rounds and ",blasts," waves")
	await create_timer(.65).timeout
	quit()
