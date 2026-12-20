extends "res://flight.gd"
var locker=preload("res://locker.gd").new()
var inventory: Label
var banner: Label
var turntable:=Node3D.new()

func _ready():
	super()
	locker.mount(self)
	racer.hide()
	gates.hide()
	stars.hide()
	camera.position=Vector3(0,3.4,8.6)
	camera.look_at(Vector3(0,-.35,0))
	var lamp:=DirectionalLight3D.new()
	add_child(lamp)
	lamp.rotation_degrees=Vector3(-50,-25,10)
	lamp.light_energy=1.7
	var iron=paint("23324b")
	var teal=paint("2df7ed",2)
	var amber=paint("ffab35",2)
	var pad:=CylinderMesh.new()
	pad.top_radius=4.1
	pad.bottom_radius=4.3
	pad.height=.48
	pad.radial_segments=64
	part(self,pad,Vector3(0,-1.57,0),iron)
	add_child(turntable)
	for r in [2.2,3.55,4.0]:
		var hoop:=TorusMesh.new()
		hoop.inner_radius=r-.026
		hoop.outer_radius=r+.026
		part(self,hoop,Vector3(0,-1.31,0),teal)
	for i in 36:
		var a:=i*TAU/36
		box(turntable,Vector3(sin(a)*3.77,-1.29,cos(a)*3.77),Vector3(.22,.04,.14),amber if i%3==0 else iron).rotation.y=a
	for side in [-1,1]:
		for j in 4:
			var p:=Vector3(side*(5.6+.62*j),0,-1.5*j)
			box(self,p,Vector3(.6,11,1),iron)
			box(self,p+Vector3(-side*.32,0,.43),Vector3(.11,7,.18),teal)
			for k in 6:
				box(self,p+Vector3(0,k*.53-1,.55),Vector3(.65,.23,.15),amber)
	Detail.weld(turntable)
	Detail.weld(self)
	count.text="SECRET STATION    /    MILO’S WORKSHOP"
	prompt.position.y=56
	prompt.add_theme_font_size_override("font_size",32)
	prompt.text=locker.source+" win!   +3 parts   +1 blaster" if locker.source!="" else "Pick a boss to earn parts"
	inventory=label_at(110,22,Color("74fff2"))
	refresh_inventory()
	banner=label_at(533,21,Color("ffde99"))
	banner.text="M   Build mech arms (3 parts)     •     A   Blaster to armor     •     B   Armor to blaster"
	hint.position.y=603
	hint.text="1   Robot        G   Gorilla        T   Tiger        O   Octopus"
	label_at(659,17,Color("badff9")).text="Each blaster adds 1 damage. Each armor plate or mech upgrade blocks 1 hit per battle."
	chime(820)

var spin:=-.72
var tilt:=0.0
var idle:=0.0

func start_inspection():
	spin=-.72
	tilt=0
	idle=2.2
	camera.position=Vector3(0,2.5,6.45)
	camera.look_at(Vector3(0,0,0))
	camera.fov=42
	ship.rotation=Vector3(0,spin,0)

func rotate_model(delta:Vector2):
	spin+=delta.x*.009
	tilt=clampf(tilt+delta.y*.007,-.82,.51)
	idle=3

func _process(dt):
	elapsed+=dt
	idle-=dt
	if idle<=0: spin+=dt*.31
	ship.rotation=Vector3(tilt,spin,0)
	ship.position.y=.06*sin(elapsed*2)
	turntable.rotation.y=-elapsed*.18
	refresh_inventory()

func refresh_inventory():
	inventory.text="Parts   %d       Blasters   %d       Armor   %d       Mech level   %d" % [locker.parts,locker.guns,locker.armor,locker.level]

func _input(e):
	if not e is InputEventKey or not e.pressed or e.echo: return
	match e.keycode:
		KEY_A:
			prompt.text="Armor fitted!" if locker.guns else "Win a blaster first"
			locker.convert()
		KEY_B:
			prompt.text="Blaster fitted!" if locker.armor else "No armor to convert"
			locker.restore()
		KEY_M:
			prompt.text="Mech upgraded!" if locker.parts>=3 else "Win 3 more parts"
			locker.upgrade()
		KEY_O: get_tree().change_scene_to_file("res://octo.tscn")
		KEY_1,KEY_G,KEY_T:
			get_tree().root.set_meta("launch",e.keycode)
			get_tree().change_scene_to_file("res://flight.tscn")
		KEY_F: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
