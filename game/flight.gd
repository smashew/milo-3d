extends Node3D

const Detail=preload("res://detail.gd")
var finishes:={}
var enhanced:=ResourceLoader.exists("res://reflection.png")
const ROUTE = [Vector2.ZERO, Vector2(4,1), Vector2(2,3), Vector2(-3,2), Vector2(-5,-2), Vector2(0,-3), Vector2(5,-1), Vector2(1,2)]
var software_sim := OS.get_name()=="iOS" and RenderingServer.get_current_rendering_method()=="gl_compatibility"
var ship := Node3D.new()
var camera := Camera3D.new()
var sky_mat := ShaderMaterial.new()
var gates := Node3D.new()
var jets: Array[MeshInstance3D] = []
var stars := Node3D.new()
var mobile_axis := Vector2.ZERO
var sky_panel:ColorRect
var hud := CanvasLayer.new()
var count: Label
var prompt: Label
var hint: Label
var started := false
var paused := false
var score := 0
var speed := 0.0
var exhaust_time:=0.
var velocity := Vector2.ZERO
var kickback:=0.0
var roll := Vector2.ZERO
var elapsed := 0.0
var flash := 0.0

func metal_finish(hex:String,plate_weight:=.8,polish:=.32) -> ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=preload("res://sim_hull.gdshader") if software_sim else preload("res://hull.gdshader")
	material.set_shader_parameter("finish",Color(hex))
	if not software_sim:
		material.set_shader_parameter("plates",load("res://alloy.png"))
		material.set_shader_parameter("capture",load("res://reflection.png"))
		material.set_shader_parameter("panel_weight",plate_weight)
	material.set_shader_parameter("polish",polish)
	return material

func paint(hex: String, glow := 0.0) -> Material:
	if enhanced and glow<.5:
		if not finishes.has(hex):
			var polished:=hex in ["0c3654","b4c3cd","758597","cdd9ed","ffab19"]
			finishes[hex]=metal_finish(hex,.04 if polished else .93,.79 if polished else .28)
		return finishes[hex]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	if software_sim: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.metallic = 0.38
	mat.roughness = 0.34
	if glow > 0 and not software_sim:
		mat.emission_enabled = true
		mat.emission = Color(hex)
		mat.emission_energy_multiplier = glow
	return mat

func surface_shader(full:Shader, tint:Vector3) -> Shader:
	if not software_sim: return full
	var simple:=Shader.new()
	simple.code="shader_type spatial; render_mode unshaded; void fragment(){ ALBEDO=vec3(%f,%f,%f)*(.5+.5*abs(NORMAL.z)); }" % [tint.x,tint.y,tint.z]
	return simple

func part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	if software_sim:
		if mesh is SphereMesh:
			mesh.radial_segments=8
			mesh.rings=4
		elif mesh is TorusMesh:
			mesh.rings=mini(mesh.rings,24)
			mesh.ring_segments=mini(mesh.ring_segments,6)
		elif mesh is CylinderMesh:
			mesh.radial_segments=mini(mesh.radial_segments,8)
	obj.mesh = mesh
	obj.material_override = mat
	parent.add_child(obj)
	obj.position = pos
	return obj

func box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent, mesh, pos, mat)

func tube(pos: Vector3, radius: float, length_z: float, mat: Material, taper := 1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 16
	mesh.top_radius = radius*taper
	mesh.bottom_radius = radius
	mesh.height = length_z
	var obj := part(ship, mesh, pos, mat)
	obj.rotation.x = PI/2
	return obj

func build_ship():
	add_child(ship)
	var pearl := paint("d4e3ec")
	var graphite := paint("27364b")
	var amber := paint("ff6021")
	var glass := paint("0c3654")
	var neon := paint("32dfff", 4)
	var core := paint("ccffff", 6)
	var titanium:=paint("758597")
	if not enhanced:
		titanium.metallic=.84
		titanium.roughness=.24
		glass.roughness=.09
		glass.metallic=.62
	# Recessed canopy sill, avionics spine and pitot nose.
	var sill:=part(ship,SphereMesh.new(),Vector3(0,.22,-.44),graphite)
	sill.scale=Vector3(.81,.65,2.26)
	tube(Vector3(0,0,-2.59),.105,.34,graphite,.18)
	tube(Vector3(0,0,-2.32),.125,.13,amber,1.18)
	tube(Vector3(0,0,1.41),.39,.18,titanium,.82).scale.z=.68
	part(ship,Detail.loft([Vector4(-2.53,.09,.07,-.02),Vector4(-1.65,.31,.19,0),Vector4(-.36,.61,.34,.02),Vector4(.61,.68,.42,0),Vector4(1.27,.49,.31,0)]),Vector3.ZERO,pearl)
	var foil_rows:=[Vector4(.27,.97,.15,-.02),Vector4(.87,.83,.115,.08),Vector4(2.35,.32,.058,.95),Vector4(2.64,.18,.044,1.04)]
	var flap_rows:=[Vector4(.84,.112,.014,.07),Vector4(2.41,.077,.012,.97)]
	var keel:=Detail.loft([Vector4(0,.42,.067,.0),Vector4(.79,.21,.043,.34),Vector4(.98,.18,.033,.42)],-1.)
	tube(Vector3(0,0,1.22),.57,.3,graphite,.76).scale.z = .75
	var canopy := part(ship,SphereMesh.new(),Vector3(0,.28,-.45),glass)
	canopy.scale = Vector3(.68,.68,2.1)
	part(ship,Detail.loft([Vector4(.39,.12,.04,.38),Vector4(.79,.225,.08,.43),Vector4(1.27,.16,.05,.35)]),Vector3.ZERO,amber)
	tube(Vector3(0,0,1.51),.35,.056,graphite).scale.z=.65
	for j in 5:
		box(ship,Vector3(0,.065*(j-2),1.55),Vector3(.5-.046*abs(j-2),.027,.035),titanium)
	for j in 3:
		var brace:=part(ship,SphereMesh.new(),Vector3(0,.282,-.94+.45*j),graphite)
		brace.scale=Vector3(.69,.70,.048)*(1.0-absf(j-1)*.095)
	for side in [-1,1]:
		var x := float(side)
		# Swept leading edges, access panels and wing-mounted cannons.
		var spar:=box(ship,Vector3(x*1.31,-.035,.01),Vector3(2.64,.105,.22),graphite)
		spar.rotation.y=-.49*x
		for i in 5:
			var span:=1.2+i*.211
			var z:=.54+(span-1.28)*.535
			var panel:=box(ship,Vector3(span*x,.065,z),Vector3(.195,.019,.59),titanium if i==0 else pearl)
			panel.rotation.y=-.49*x
			box(ship,Vector3(span*x,.085,z+.12),Vector3(.085,.015,.14),graphite).rotation.y=-.49*x
		tube(Vector3(x*2.33,.035,.48),.087,.94,titanium,.8)
		tube(Vector3(x*2.33,.035,-.07),.054,.29,graphite)
		tube(Vector3(x*2.33,.035,-.22),.042,.025,neon)
		var foil:=Detail.loft(foil_rows,x)
		var flap:=Detail.loft(flap_rows,x)
		for layer in [0,1]:
			var wing:=part(ship,foil if layer==0 else flap,Vector3(0,.105*layer,0),pearl if layer==0 else amber)
			# Foil cross-sections use local Y for thickness and X for chord.
			wing.basis=Basis(Vector3.BACK*-x,Vector3.UP,Vector3.RIGHT*x)
		box(ship,Vector3(2.37*x,0,1),Vector3(.15,.2,1.26),graphite)
		box(ship,Vector3(2.38*x,.1,1),Vector3(.09,.055,.8),neon)
		tube(Vector3(.77*x,.08,.42),.31,2.1,graphite,1.18)
		tube(Vector3(.77*x,.08,.14),.325,1.28,pearl,1.12)
		tube(Vector3(.77*x,.08,.82),.37,.14,amber)
		for j in 4:
			tube(Vector3(.77*x,.08,1+j*.14),.38,.06,graphite)
		for blade in 12:
			var a:=TAU*blade/12
			var petal:=box(ship,Vector3(.77*x+.356*cos(a),.08+.356*sin(a),1.24),Vector3(.064,.131,.39),titanium)
			petal.rotation.z=a
		tube(Vector3(.77*x,.08,1.46),.372,.07,graphite)
		tube(Vector3(.77*x,.08,1.51),.29,.075,neon)
		tube(Vector3(.77*x,.08,1.56),.245,.05,graphite)
		tube(Vector3(.77*x,.08,1.59),.194,.045,core)
		for notch in 8:
			var az:=notch*TAU/8.
			box(ship,Vector3(x*.77+.268*cos(az),.08+.268*sin(az),1.559),Vector3(.076,.022,.032),titanium).rotation.z=az
		jets.append(tube(Vector3(.77*x,.08,1.8),.16,.5,neon,.04))
		var fin:=part(ship,keel,Vector3(.93*x,.24,.71),pearl)
		fin.basis=Basis(Vector3.BACK,Vector3.RIGHT,Vector3.UP).rotated(Vector3.BACK,-.33*x)
		var tip := box(ship,Vector3(1.226*x,1.08,1.10),Vector3(.103,.15,.385),amber)
		tip.rotation.z=-.33*x
		for j in 5:
			box(ship,Vector3(.28*x,.4,.42+j*.13),Vector3(.16,.065,.06),graphite)

	Detail.weld(ship,jets)

func build_gate():
	add_child(gates)
	var gold := paint("ffa52c",2.2)
	var white := paint("fff2ae",3)
	var truss:=paint("535e6c")
	var ceramic:=paint("dde2e6")
	for radius in [2.85,3.18]:
		var ring := TorusMesh.new()
		ring.inner_radius = radius-.065
		ring.outer_radius = radius+.065
		part(gates,ring,Vector3.ZERO,gold).rotation.x = PI/2
	for i in 16:
		var a := i*TAU/16
		var v:=Vector3(cos(a),sin(a),0)
		box(gates,v*3.07,Vector3(.56,.44,.48),truss).rotation.z=a
		box(gates,v*3.07+Vector3.BACK*.25,Vector3(.34,.36,.05),ceramic).rotation.z=a
		box(gates,v*3.07+Vector3.BACK*.29,Vector3(.59,.112,.08),white).rotation.z = a
		for d in [-1,1]:
			var arm:=Vector3(cos(a+.121*d),sin(a+.121*d),0)
			box(gates,arm*3.03,Vector3(.082,.59,.17),truss).rotation.z=a+d*.45

func label_at(y: int, size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = Vector2(0,y)
	l.size.x = 1152
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.add_theme_constant_override("outline_size",6)
	l.add_theme_color_override("font_outline_color",Color("071322aa"))
	hud.add_child(l)
	return l

func _ready():
	var backdrop := CanvasLayer.new()
	backdrop.layer = -2
	add_child(backdrop)
	var sky := ColorRect.new()
	sky_panel=sky
	backdrop.add_child(sky)
	sky.size = Vector2(1152,720)
	sky_mat.shader = preload("res://orbit.gdshader")
	if software_sim:
		# This texture is rendered from orbit.gdshader on the Mac.
		var starscape:=TextureRect.new()
		sky.add_child(starscape)
		starscape.texture=load("res://orbit.png")
		starscape.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		starscape.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		starscape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		sky.material = sky_mat
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	var env := world.environment
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9ebaff")
	env.ambient_light_energy = .85
	env.glow_enabled = not software_sim
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if software_sim else Environment.TONE_MAPPER_ACES
	add_child(world)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-40,130,0)
	sun.light_energy = 2.8
	sun.light_color = Color("ffe3c4")
	add_child(camera)
	camera.fov = 58
	build_ship()
	build_gate()
	Detail.weld(gates)
	alien()
	add_child(stars)
	var ice := paint("92d4ff",1.8)
	if scene_file_path.ends_with("race.tscn") or not enhanced:
		for j in 6:
			var band:=Node3D.new()
			stars.add_child(band)
			band.position.z=4-j*17
			for i in 36:
				box(band,Vector3(randf_range(-38,38),randf_range(-22,22),randf_range(-16,0)),Vector3(.035,.035,.21),ice)
			Detail.weld(band)
	add_child(hud)
	count = label_at(24,22,Color("ffe4a1"))
	prompt = label_at(102,48,Color.WHITE)
	hint = label_at(646,23,Color.WHITE)
	reset()

var racer := Node3D.new()
var holding := false
var held := 0.0
var burst := 0.0
var distance := 0.0
var rival_distance := 0.0
var rival_speed := 0.0
var battle := false
var won := false
var hp := 5
var hits := []
var timers := []
var arms := []
var bases := []
var shots := []
signal bolt_impact(point:Vector2, result:String)
var aim := Vector2.ZERO
var target := Vector2.ZERO
var strength := 1
var clock := 0.0
var deaths := 0
var status: Label
var eye: MeshInstance3D
var bar := ColorRect.new()
var green := paint("51fff0",2)
var purple := ShaderMaterial.new()
var limbs := []
var cups := []
var lids := []
var gaze := Node3D.new()
var pink := paint("ff5177",1.5)
var yellow := paint("ffbd45",1)

func orb(parent, pos, radius, mat):
	var ball := part(parent,SphereMesh.new(),pos,mat)
	ball.scale = Vector3.ONE*radius*2
	return ball

func alien():
	add_child(racer)
	purple.shader = surface_shader(preload("res://skin.gdshader"),Vector3(.55,.15,.45))
	var iris := ShaderMaterial.new()
	iris.shader = surface_shader(preload("res://iris.gdshader"),Vector3(1,.44,.02)) if scene_file_path.ends_with("race.tscn") else preload("res://iris.gdshader")
	var mantle = orb(racer,Vector3(0,.35,-.35),1.46,purple)
	mantle.scale.y *= 1.32
	orb(racer,Vector3.ZERO,1.37,purple)
	racer.add_child(gaze)
	gaze.position.z = 1.04
	eye = orb(gaze,Vector3.ZERO,.94,iris)
	orb(gaze,Vector3(-.31,.27,.85),.082,paint("fffaff",3))
	orb(gaze,Vector3(-.18,.36,.85),.035,paint("fffaff",2))
	for side in [-1,1]:
		var lid = orb(racer,Vector3(side*.56,.72,1.52),.66,purple)
		lid.scale *= Vector3(1.12,.4,.5)
		lid.rotation.z = side*.36
		lids.append(lid)
	var rim := paint("dc8b87")
	var ring := TorusMesh.new()
	ring.inner_radius = .44
	ring.outer_radius = 1
	ring.rings = 8 if software_sim else 12
	ring.ring_segments = 4 if software_sim else 6
	for k in 30:
		var a := k*TAU/30
		var rivet=orb(racer,Vector3(cos(a)*1.08,sin(a)*1.08,1.08),.08+.04*sin(k*7.),purple)
		rivet.mesh.radial_segments=6
		rivet.mesh.rings=3
	for i in 8:
		arms.append([])
		limbs.append([])
		cups.append([])
		hits.append(0)
		timers.append(0.0)
		bases.append(orb(racer,Vector3.ZERO,.32,green))
		for j in 13:
			var radius := .37-j*.022
			var joint=orb(racer,Vector3.ZERO,radius,purple)
			joint.mesh.radial_segments=7 if software_sim else 14
			joint.mesh.rings=3 if software_sim else 6
			arms[i].append(joint)
			var cup = part(racer,ring,Vector3.ZERO,rim)
			cup.rotation.x = PI/2
			cup.scale = Vector3.ONE*radius*.39
			cups[i].append(cup)
			if j>0:
				var tube_mesh := CylinderMesh.new()
				tube_mesh.top_radius = radius
				tube_mesh.bottom_radius = radius+.022
				tube_mesh.height = 1
				tube_mesh.radial_segments = 7 if software_sim else 14
				tube_mesh.cap_top=false
				tube_mesh.cap_bottom=false
				limbs[i].append(part(racer,tube_mesh,Vector3.ZERO,purple))
	status = label_at(57,18,Color("83f8ff"))
	hud.add_child(bar)
	bar.color = Color("56f6cb")
	bar.position = Vector2(426,14)
	bar.size = Vector2(300,7)

func reset():
	battle = false
	won = false
	bar.hide()
	status.text = ""
	for shot in shots: shot.queue_free()
	shots.clear()
	distance = 0
	rival_distance = 0
	rival_speed = 0
	holding = false
	held = 0
	burst = 0
	racer.scale = Vector3.ONE*.23
	ship.scale = Vector3.ONE
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	clock = 0
	hits.fill(0)
	timers.fill(0.0)
	deaths = 0
	strength = 1
	hp = 5
	score = 0
	started = false
	paused = false
	ship.position = Vector3.ZERO
	velocity = Vector2.ZERO
	roll = Vector2.ZERO
	camera.fov=58
	speed = 0
	flash = 0
	prompt.text = "MILO’S FIRST FLIGHT"
	hint.text = "SPACE   Start race     •     F   Full screen"
	count.text = ""
	move_gate(-27)

func move_gate(z: float):
	var goal: Vector2 = ROUTE[score]
	gates.position = Vector3(goal.x,goal.y,z)
	gates.visible = true

func _input(event):
	if event is InputEventKey and not event.echo:
		if event.pressed and event.keycode == KEY_F:
			var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		if not event.pressed:
			if event.keycode == KEY_SPACE and holding:
				if held < .5 and not paused: burst = 1.0
				holding = false
			return
		if battle and not won and not paused:
			if event.keycode in [KEY_1,KEY_2,KEY_3]:
				strength = [1,5,10][event.keycode-KEY_1]
			if event.keycode == KEY_SPACE:
				launch_bolt()
				return
		match event.keycode:
			KEY_R: reset()
			KEY_ESCAPE:
				if started and not won:
					paused = !paused
					prompt.text = "Paused" if paused else ""
					hint.text = "ESC   Resume     •     R   Restart" if paused else controls()
			KEY_SPACE:
				if paused: return
				if won: reset()
				if started:
					holding = true
					held = 0
				if not started:
					started = true
					prompt.text = ""
					hint.text = controls()
					count.text = "RINGS    0 / 8"

func launch_bolt():
	kickback=.18
	var shot = orb(self,Vector3(aim.x,aim.y,2),.092,yellow)
	shot.scale.z=.92
	shot.set_meta("power",strength)
	shots.append(shot)

func controls():
	if battle: return "Arrows   Move     •     SPACE   Fire     •     1 / 2 / 3   Blasters     •     ESC   Pause"
	return "Arrows   Steer     •     Tap SPACE   Boost     •     Hold ½ sec   Brake     •     ESC   Pause"

var sound_cache:={}
func chime(pitch: float):
	if not sound_cache.has(pitch):
		sound_cache[pitch]=make_sound(pitch)
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = sound_cache[pitch]
	player.finished.connect(player.queue_free)
	player.play()

func make_sound(pitch:float) -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var noise:=RandomNumberGenerator.new()
	noise.seed=int(pitch)
	var data := PackedByteArray()
	data.resize(22050)
	for i in 11025:
		var t := i/22050.0
		var tone:=sin(TAU*pitch*t)*exp(-10*t)
		if pitch<=320:
			# Low mechanical thump, followed by the ringing shell.
			tone=sin(TAU*(pitch*.55*t+1.3*(1.-exp(-42*t))))*exp(-13*t)
			tone+=.44*sin(TAU*pitch*2.76*t)*exp(-18*t)+noise.randf_range(-.51,.51)*exp(-68*t)
		data.encode_s16(i*2,int(7200*tone*minf(1,t*420)))
	wave.data = data
	return wave

func pilot_axis() -> Vector2:
	if not mobile_axis.is_zero_approx(): return mobile_axis
	return Input.get_vector("ui_left","ui_right","ui_down","ui_up")

func _process(dt):
	if paused: return
	dt = minf(dt,.05)
	elapsed += dt
	gates.rotation.z += dt*.24
	if battle:
		fight(dt)
		return
	var steer := Vector2.ZERO
	var active := started and score < ROUTE.size()
	if active:
		steer = pilot_axis()
		var delta := gates.position - ship.position
		var assist := Vector2(delta.x,delta.y)
		if gates.position.z > -15 and assist.length() < 4 and steer.is_zero_approx():
			steer = assist.limit_length()*.5
		velocity=velocity.lerp(steer,1.0-exp(-dt*(14 if steer.is_zero_approx() else 10)))
		ship.position += Vector3(velocity.x,velocity.y,0)*dt*7
		ship.position = ship.position.clamp(Vector3(-7,-5,0),Vector3(7,5,0))
		if holding: held = snappedf(held+dt,0.000001)
		var brake := holding and held >= .5
		if brake: burst = 0
		speed = move_toward(speed,5 if brake else (24 if burst > 0 else 11),dt*40)
		burst -= dt
		rival_speed = move_toward(rival_speed,11,dt*40)
		distance += dt*speed
		rival_distance = minf(398,rival_distance+dt*rival_speed)
		gates.position.z = distance-(27+53*score)+(53 if not gates.visible else 0)
		var mode := "BRAKE" if brake else ("BOOST" if burst > 0 else "CRUISE")
		status.text = mode+"     •     ALIEN   %d / 8" % clampi(int(floor((rival_distance+26)/53)),0,8)
		if gates.position.z >= 0 and gates.visible:
			if Vector2(gates.position.x-ship.position.x,gates.position.y-ship.position.y).length() <= 3.05:
				score += 1
				chime(330*pow(2.0,score/8.0))
				count.text = "RINGS    %d / 8" % score
				gates.visible = false
				flash = .65
				prompt.text = "Great flying!"
				if score == ROUTE.size():
					begin_fight()
					return
			else:
				reset()
				started = true
				count.text = "RINGS    0 / 8"
				hint.text = controls()
				prompt.text = "Both back to the start!"
				flash = .8
		if gates.position.z > 9 and score < ROUTE.size():
			move_gate(-44)
		flash -= dt
		if flash <= 0 and score < ROUTE.size(): prompt.text = ""
	var k := clampi(int(floor((rival_distance+26)/53)),0,7)
	var last: Vector2 = ROUTE[maxi(k-1,0)]
	var xy := last.lerp(ROUTE[k],clampf((rival_distance-27-53*(k-1))/53,0,1))
	racer.position = Vector3(xy.x+1.65,xy.y+.95,distance-rival_distance)
	pose(false)
	roll = roll.lerp(steer,dt*8)
	ship.rotation = Vector3(roll.y*.23,-roll.x*.18,-roll.x*.55)
	var thrust:=clampf((speed-11.)/13.,-.46,1.)
	camera.fov=lerpf(camera.fov,58.+thrust*6.,1.-exp(-dt*6))
	camera.position = ship.position + Vector3(-roll.x*.54,2.35-roll.y*.36,8.+thrust*.32)
	camera.rotation = Vector3(-.115,0,-roll.x*.052)
	
	sky_mat.set_shader_parameter("drift", Vector2(ship.position.x,-ship.position.y)*.006)
	for jet in jets:
		jet.scale.y = .65+speed*.085+sin(elapsed*47)*.09
		jet.position.z = 1.57+.25*jet.scale.y
	for star in stars.get_children():
		star.position.z += dt*maxf(speed,1.)
		if star.position.z > 22: star.position.z -= 102

func aim_world() -> Vector3:
	return Vector3(aim.x,aim.y,-3.9)

# Follow a fraction of the steering motion to keep the near ship in frame.
func combat_camera(frame:=Basis.IDENTITY, sweep:=0., lift:=0.):
	var screen_size:=get_viewport().get_visible_rect().size
	var limit:=maxf(2.3,4.17*screen_size.aspect()-1.54)
	var follow:=aim.x-clampf(aim.x*.82,-limit,limit)
	var focus:=Vector3(0,-.38,-5)+frame*Vector3(follow,aim.y*(.69 if aim.y<0 else .21)+lift,0)
	var rig:=frame*Basis(Vector3.RIGHT,-.36+.18*sweep)
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.fov=36
	camera.transform=Transform3D(rig,focus+rig.z*(21.7+10*sweep+kickback))

func pilot_pose(dt):
	kickback*=exp(-dt*13.)
	roll=roll.lerp(pilot_axis(),1.-exp(-dt*10.))
	ship.position=Vector3(aim.x,aim.y,2+kickback)
	ship.rotation=Vector3(.06*roll.y+kickback*.29,-.14*roll.x,-.48*roll.x)
	exhaust_time+=dt
	for jet in jets:
		jet.scale.y=.88+.56*roll.length()+.09*sin(exhaust_time*42.)
		jet.position.z=1.57+.25*jet.scale.y
	combat_camera()

func begin_fight():
	battle = true
	holding = false
	gates.hide()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14
	camera.position = Vector3(0,0,10)
	camera.rotation = Vector3.ZERO
	racer.position = Vector3(0,0,-5)
	racer.scale = Vector3.ONE
	ship.scale = Vector3.ONE*.36
	ship.rotation = Vector3.ZERO
	aim = Vector2.ZERO
	prompt.text = "Boss time!"
	flash = 1
	hint.text = controls()
	bar.show()
	fight(0)

func arm_finish(i:int,reach:float) -> Material:
	return pink if reach>.2 or hits[i]==2 else (yellow if hits[i]==1 else purple)

func pose(swing: bool):
	var look := aim.limit_length(3) if battle else Vector2.ZERO
	gaze.position = Vector3(look.x*.045,look.y*.045,1.04)
	var blink := pow(maxf(0,cos(elapsed*1.37)),180)
	gaze.rotation.y=look.x*.083
	gaze.rotation.x=-look.y*.076
	eye.scale.y = 1.88*(1-.89*blink)
	for lid in lids: lid.position.y = .72-.45*blink+.035*sin(elapsed*3)
	for i in 8:
		var a := i*TAU/8+sin(elapsed*1.4)*.09
		var axis := Vector2.from_angle(a)
		var root := axis*1.18
		bases[i].position = Vector3(root.x,root.y,.8)
		bases[i].visible = timers[i]>0
		var reach := 0.0
		if swing and i == int(clock/3)%8:
			reach = smoothstep(.4,1.9,fmod(clock,3.0))*(1-smoothstep(2.2,3.,fmod(clock,3.0)))
		for j in 13:
			var arm: MeshInstance3D = arms[i][j]
			arm.visible = timers[i]<=0
			var cup: MeshInstance3D = cups[i][j]
			cup.visible = arm.visible and battle and j%2==0
			if j>0: limbs[i][j-1].visible = arm.visible
			if not arm.visible: continue
			var u := j/12.0
			var curl:=sin(5*u-elapsed*1.9+i*.94)
			var point := root+axis*(3.5+.24*curl)*u+axis.orthogonal()*sin(6*u-elapsed*1.8+i)*u*1.12
			point = point.lerp(root.lerp(target,u)+axis.orthogonal()*sin(PI*u)*.65,reach)
			arm.position = Vector3(point.x,point.y,.75+reach*u*6.3+u*curl*.76*(1.-reach))
			cup.position = arm.position+Vector3(axis.y*.09,-axis.x*.09,.96)*arm.scale.x*.5
			var skin:Material=arm_finish(i,reach)
			arm.material_override = skin
			if j>0:
				var link: MeshInstance3D = limbs[i][j-1]
				var d: Vector3 = arm.position-arms[i][j-1].position
				var across := d.cross(Vector3.BACK).normalized()
				if across.is_zero_approx(): across = Vector3.RIGHT
				link.transform = Transform3D(Basis(across,d,across.cross(d).normalized()),arm.position-d*.5)
				link.material_override = skin

func impact(pos: Vector2, power: int):
	for i in 8:
		if timers[i]>0: continue
		for arm in arms[i]:
			var p: Vector3 = arm.position
			if pos.distance_to(Vector2(p.x,p.y)) <= arm.scale.x*.5+.12:
				hits[i] += 1
				if hits[i]>=3:
					timers[i] = 60.0
					hits[i] = 0
				chime(220)
				return
	var weak := pos.length() <= .9
	for i in 8:
		var p: Vector3 = bases[i].position
		if timers[i]>0 and pos.distance_to(Vector2(p.x,p.y)) < .44: weak = true
	if weak:
		hp = maxi(0,hp-power)
		chime(660)
		if hp == 0:
			won = true
			prompt.text = "Level complete!"
			hint.text = "SPACE   Race again"

func respawn():
	deaths += 1
	aim = Vector2.ZERO
	hits.fill(0)
	prompt.text = "Back in action!"
	flash = .6

func fight(dt):
	if won: return
	flash -= dt
	if flash <= 0: prompt.text = ""
	aim += pilot_axis()*dt*6
	aim = aim.clamp(Vector2(-9,-5.85),Vector2(9,5.3))
	var hidden := aim.y < -4.9
	if not hidden:
		clock += dt
		if fmod(clock,3.0) < 1.1: target = aim
	for i in 8: timers[i] = maxf(0,timers[i]-dt)
	pose(not hidden)
	for shot in shots.duplicate():
		shot.position.z -= dt*30
		if shot.position.z <= -3:
			var before:=hp
			var old_hits:=hits.duplicate()
			var pos:=Vector2(shot.position.x,shot.position.y)
			impact(pos,shot.get_meta("power"))
			var result:="MISS"
			if hp<before: result="−%d  HP" % (before-hp)
			elif old_hits!=hits: result="ARM HIT"
			bolt_impact.emit(pos,result)
			shots.erase(shot)
			shot.queue_free()
			if won: break
	if not won:
		for i in 8:
			var tip: Vector3 = arms[i][-1].position
			if timers[i]<=0 and tip.z>6.5 and Vector2(tip.x,tip.y).distance_to(aim)<.46:
				respawn()
				break
	pilot_pose(dt)
	bar.size.x = 60*hp
	count.text = "BOSS    %d / 5" % hp
	status.text = ("HIDDEN" if hidden else "BLASTER   %d" % strength)+"    •    RESPAWNS   %d" % deaths
