extends SceneTree
var controls

func _initialize():
	call_deferred("run")

func frames():
	for i in 4: await process_frame

func press(title:String,index:=0,down:=true):
	var e:=InputEventScreenTouch.new()
	e.pressed=down
	e.index=index
	var found:=false
	for button in controls.buttons:
		if button.text==title:
			found=true
			e.position=button.get_rect().get_center()+controls.offset
	assert(found,"Missing "+title+" in "+controls.layout)
	root.push_input(e,true)
	Input.flush_buffered_events()

func tap(title:String):
	press(title)
	var up:=InputEventScreenTouch.new()
	up.pressed=false
	root.push_input(up,true)
	Input.flush_buffered_events()
	await frames()

func stick(delta:Vector2,down:=true):
	var e:=InputEventScreenTouch.new()
	e.position=controls.stick_home+controls.offset+delta
	e.pressed=down
	root.push_input(e,true)
	Input.flush_buffered_events()

func run():
	create_timer(15).timeout.connect(func(): quit(1))
	change_scene_to_file("res://intro.tscn")
	await scene_changed
	assert(current_scene.name=="MiloProductions")
	var skip:=InputEventScreenTouch.new()
	skip.pressed=true
	skip.position=Vector2(374,511)
	root.push_input(skip,true)
	await scene_changed
	assert(current_scene.scene_file_path=="res://dock.tscn")
	skip.pressed=false
	root.push_input(skip,true)
	controls=root.get_node("MobileControls")
	await frames()
	assert(controls.visible)
	await tap("ROBOT")
	assert(controls.layout=="boss")
	stick(Vector2(-80,0))
	press("FIRE",1)
	await frames()
	assert(current_scene.mobile_axis.x<-.9 and controls.firing)
	assert(current_scene.pieces[0]<20)
	var drag:=InputEventScreenDrag.new()
	drag.position=controls.stick_home+controls.offset+Vector2(38,-25)
	root.push_input(drag,true)
	assert(current_scene.mobile_axis.x>0 and current_scene.mobile_axis.y>0 and current_scene.mobile_axis.length()<.8)
	stick(Vector2.ZERO,false)
	assert(current_scene.mobile_axis==Vector2.ZERO and controls.firing)
	press("FIRE",1,false)
	assert(not controls.firing)
	await tap("3")
	assert(current_scene.strength==10)
	await tap("PAUSE")
	assert(current_scene.paused)
	await tap("RESUME")
	assert(not current_scene.paused)
	# Win through the touch layer, then test the station save across scenes.
	var previous_parts:int=current_scene.locker.parts
	var previous_guns:int=current_scene.locker.guns
	var previous_level:int=current_scene.locker.level
	var previous_armor:int=current_scene.locker.armor
	for shot in 3:
		if not current_scene.won: await tap("FIRE")
	assert(current_scene.won)
	await scene_changed
	await frames()
	assert(controls.layout=="dock")
	assert(current_scene.locker.parts==previous_parts+3)
	assert(current_scene.locker.guns==previous_guns+1)
	await tap("Mech arms   ·   3 parts")
	await tap("Blaster → Armor")
	assert(current_scene.locker.armor==previous_armor+1)
	await tap("Armor → Blaster")
	assert(current_scene.locker.guns==previous_guns+1)
	await tap("TIGER")
	assert(current_scene.locker.level==previous_level+1)
	assert(current_scene.locker.parts==previous_parts)
	assert(current_scene.locker.armor==previous_armor)
	assert(current_scene.locker.guns==previous_guns+1)
	assert(current_scene.tiger)
	await tap("FIRE")
	assert(controls.feedback=="SHIELDED" and current_scene.hp==20)
	current_scene.change("clash")
	current_scene.animate_ape(1.2)
	for i in 3: await tap("FIRE")
	assert(current_scene.state=="dizzy")
	stick(Vector2(0,-80))
	stick(Vector2.ZERO,false)
	await frames()
	assert(current_scene.climb)
	await create_timer(.6).timeout
	await tap("FIRE")
	assert(current_scene.hp<20)
	await tap("STATION")
	await tap("GORILLA")
	assert(current_scene.furious)
	press("FIRE")
	await create_timer(.55).timeout
	press("FIRE",0,false)
	assert(current_scene.pieces[0]<=14)
	var stopped=current_scene.pieces[0]
	await create_timer(.25).timeout
	assert(current_scene.pieces[0]==stopped)
	await tap("STATION")
	await tap("OCTOPUS")
	assert(current_scene.hp==25)
	var arm=current_scene.arms[3][1].position
	current_scene.aim=Vector2(arm.x,arm.y)
	await tap("FIRE")
	await create_timer(.24).timeout
	assert(current_scene.hits[3]==1)
	press("FIRE")
	await create_timer(.65).timeout
	press("FIRE",0,false)
	assert(current_scene.hits[3]>=3)
	await tap("STATION")
	await tap("RACE")
	await tap("LAUNCH")
	assert(current_scene.started)
	await tap("BOOST")
	assert(current_scene.burst>0)
	press("BOOST")
	await create_timer(.65).timeout
	assert(current_scene.held>=.5 and current_scene.burst<=0)
	press("BOOST",0,false)
	assert(not current_scene.holding)
	current_scene.begin_fight()
	await frames()
	await tap("FIRE")
	await create_timer(.24).timeout
	assert(current_scene.hp==4)
	press("FIRE")
	await create_timer(1.2).timeout
	assert(current_scene.won and not controls.firing)
	await tap("STATION")
	assert(controls.layout=="dock")
	controls.set_enabled(false)
	assert(not controls.visible)
	print("PASS touch win, saved upgrades, all four boss launches, race, simultaneous steering/fire, release, pause, boost and brake")
	await create_timer(.8).timeout
	quit()
