extends SceneTree
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	current_scene._input(e)
func _initialize():
	call_deferred("run")
func run():
	change_scene_to_file("res://dock.tscn")
	await scene_changed
	var l=current_scene.locker
	l.guns=0
	l.parts=0
	l.level=0
	l.armor=0
	l.save()
	key(KEY_1)
	await scene_changed
	var g=current_scene
	g.knocked_back()
	key(KEY_3)
	for i in 3: key(KEY_SPACE)
	assert(g.won)
	await scene_changed
	assert(current_scene.locker.parts==3)
	key(KEY_M)
	key(KEY_A)
	assert(current_scene.locker.armor==1 and current_scene.locker.level==1)
	key(KEY_B)
	key(KEY_T)
	await scene_changed
	g=current_scene
	assert(g.locker.guns==1 and g.locker.guards==1 and g.tiger)
	g.change("clash")
	g.animate_ape(1.2)
	for i in 3: key(KEY_SPACE)
	assert(g.state=="dizzy")
	key(KEY_UP)
	for i in 10: g._process(.05)
	key(KEY_SPACE)
	assert(g.hp==18)
	key(KEY_H)
	await scene_changed
	key(KEY_O)
	await scene_changed
	g=current_scene
	for i in 8:
		var p=g.arms[i][5].position
		for j in 10: g.impact(Vector2(p.x,p.y),10)
	assert(g.open_time==60)
	print("PASS robot win, return, armor, mech, gun, tiger and octopus")
	await create_timer(.8).timeout
	quit()
