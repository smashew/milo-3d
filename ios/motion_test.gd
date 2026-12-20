extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://race.tscn")
	await scene_changed
	var g=current_scene
	g.set_process(false)
	g.started=true
	g.mobile_axis=Vector2.RIGHT
	g._process(.03)
	assert(g.velocity.x>0 and g.velocity.x<1 and g.ship.rotation.z<0)
	g.mobile_axis=Vector2.ZERO
	var last:float=g.velocity.x
	g._process(.03)
	assert(g.velocity.x>0 and g.velocity.x<last)
	for mode in [KEY_1,KEY_G,KEY_T]:
		root.set_meta("launch",mode)
		change_scene_to_file("res://flight.tscn")
		await scene_changed
		g=current_scene
		g.set_process(false)
		for tick in 170:
			g._process(.04)
			for i in 2:
				var upper=g.pistons[i]
				var lower=g.forearms[i]
				assert(upper.transform.is_finite() and lower.transform.is_finite())
				assert((upper.position+.5*upper.basis.y).distance_to(lower.position-.5*lower.basis.y)<.001)
				assert((lower.position+.5*lower.basis.y).distance_to(g.fists[i].position)<.001)
			assert(g.camera.is_position_in_frustum(g.ship.global_position))
			assert(g.camera.is_position_in_frustum(g.aim_world()))
		g.fire()
		var recoil:float=g.kickback
		assert(recoil>0)
		g.paused=true
		g._process(.04)
		assert(g.kickback==recoil)
		g.paused=false
		g._process(.04)
		assert(g.kickback<recoil)
	change_scene_to_file("res://octo.tscn")
	await scene_changed
	g=current_scene
	g.set_process(false)
	for x in [-9.,0.,9.]:
		for y in [-5.85,0.,5.3]:
			g.aim=Vector2(x,y)
			g._process(.03)
			assert(g.camera.is_position_in_frustum(g.ship.global_position))
			assert(g.camera.is_position_in_frustum(g.aim_world()))
	print("PASS acceleration, banking, arm articulation, camera framing and recoil")
	quit()
