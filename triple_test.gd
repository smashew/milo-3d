extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://flight.tscn").instantiate()
	root.add_child(g)
	g.transform_ape()
	g.order=[0,1,2]
	g.phase_time=0
	var warning=false
	for i in 4:
		var start=g.deaths
		while g.slot==i:
			g._process(.05)
			if i==0 and g.ripples[0].visible:
				assert(g.deaths==start)
				warning=true
		print(i," hits ",g.deaths-start)
		assert(g.deaths-start==[1,3,3,4][i])
	assert(warning)
	print("PASS warning, center wave and triple strikes")
	await create_timer(.7).timeout
	quit()
