extends SceneTree
func _initialize():
	call_deferred("run")
func key(game,code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	game._input(e)
func run():
	var game = load("res://flight.tscn").instantiate()
	root.add_child(game)
	key(game,KEY_SPACE)
	key(game,KEY_ESCAPE)
	game._process(.03)
	assert(game.speed == 0)
	key(game,KEY_ESCAPE)
	Input.action_press("ui_right")
	for i in 89: game._process(.03)
	Input.action_release("ui_right")
	assert(game.score == 0 and game.distance < 2 and game.rival_distance < 2)
	key(game,KEY_SPACE)
	for i in 10: game._process(.05)
	assert(game.held >= .5 and game.burst <= 0)
	for i in 3200:
		if game.score == 8: break
		var d = game.gates.position-game.ship.position
		for action in ["ui_up","ui_down","ui_left","ui_right"]: Input.action_release(action)
		if abs(d.x) > .5: Input.action_press("ui_right" if d.x > 0 else "ui_left")
		if abs(d.y) > .5: Input.action_press("ui_up" if d.y > 0 else "ui_down")
		game._process(.03)
	assert(game.score == 8 and game.battle and game.rival_distance == 398)
	game.impact(Vector2.ZERO,1)
	assert(game.hp==4)
	var p = game.arms[0][4].position
	for i in 3: game.impact(Vector2(p.x,p.y),10)
	assert(game.timers[0]==60 and game.hp==4)
	game.hits[1]=2
	game.respawn()
	assert(game.hits[1]==0 and game.timers[0]==60 and game.hp==4)
	game.timers[0]=.01
	game.fight(.03)
	assert(game.timers[0]==0)
	key(game,KEY_2)
	key(game,KEY_SPACE)
	for i in 8: game._process(.03)
	assert(game.won)

	key(game,KEY_SPACE)
	assert(game.score == 0 and game.started)
	key(game,KEY_R)
	assert(not game.started)
	print("PASS pause, miss, steer, all gates, replay, reset")
	await create_timer(.7).timeout
	quit()
