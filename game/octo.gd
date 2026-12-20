extends "res://flight.gd"

const MAX_HP := 25
var silver := paint("cdd9ed")
var brass := paint("ffab19",.38)
var obsidian := paint("152135")
var hot_metal:=paint("ff592e",1.6)
var rotor := Node3D.new()

func _ready():
	super()
	var rim := DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees = Vector3(-30,-42,0)
	rim.light_energy=1.35
	if not enhanced:
		silver.metallic=.58
		silver.roughness=.23
	for obj in racer.get_children():
		if obj is MeshInstance3D and obj.material_override==purple: obj.material_override=silver
	racer.add_child(rotor)
	rotor.position.z=1.47
	for i in 3:
		var collar:=TorusMesh.new()
		collar.inner_radius=.89+i*.107
		collar.outer_radius=collar.inner_radius+.099
		part(rotor,collar,Vector3.ZERO,brass if i!=1 else obsidian).rotation.x=PI/2
	for j in 24:
		var a:=TAU*j/24
		var bolt=box(rotor,Vector3(cos(a),sin(a),.071)*1.1,Vector3(.18,.09,.13),silver if j%3 else yellow)
		bolt.rotation.z=a
	var scale_plate:=Detail.loft([Vector4(-.1,.28,.23,0),Vector4(.13,.21,.29,.05),Vector4(.21,.12,.22,.08)])
	for j in 12:
		var angle:=TAU*j/12
		var outward:=Vector3(cos(angle),sin(angle),0)
		part(rotor,scale_plate,outward*1.28,obsidian).rotation.z=angle-PI*.5
		box(rotor,outward*1.28+Vector3.BACK*.229,Vector3(.19,.049,.04),brass).rotation.z=angle+.3
	for i in 8:
		for cup in cups[i]: cup.material_override=brass
		for j in 12:
			var band:=CylinderMesh.new()
			band.height=.18
			band.radial_segments=7 if software_sim else 14
			band.cap_top=false
			band.cap_bottom=false
			band.top_radius=.39-j*.022
			band.bottom_radius=band.top_radius
			part(limbs[i][j],band,Vector3.ZERO,brass if j%2==0 else obsidian)
	Detail.weld(rotor)
	start_octo()

func start_octo():
	reset()
	started=true
	clock=0
	target=Vector2.ZERO
	hp=MAX_HP
	begin_fight()
	prompt.text="GOLD & SILVER"
	flash=1.1
	hint.text="Arrows   Move    •    SPACE   Fire    •    1 / 2 / 3   Blasters    •    R   Boss room"

func arm_finish(i:int,reach:float) -> Material:
	if reach>.2: return hot_metal
	if hits[i]>=7: return brass
	return silver

func fight(dt):
	super(dt)
	rotor.rotation.z+=dt*.35
	count.text="MECH OCTOPUS     %d / %d" % [hp,MAX_HP]
	bar.size.x=300.0*hp/MAX_HP
	if won: hint.text="O   Play again    •    R   Boss room"

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R: get_tree().change_scene_to_file("res://flight.tscn")
			KEY_O: start_octo()
			KEY_F:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_ESCAPE:
				if not won:
					paused=not paused
					prompt.text="Paused" if paused else ""
			KEY_SPACE:
				if not paused and not won:
					launch_bolt()
			KEY_1,KEY_2,KEY_3: strength=[1,5,10][event.keycode-KEY_1]
