extends "res://flight.gd"

var heading := 0.0
var view := Node3D.new()
var arc := -1.0
var direction := 1
var entry := Vector2.ZERO
var initial_angle := 0.0
var titan := Node3D.new()
var plates := []
var cores := []
var fists := []
var angle := 0.0
var sight := 0.0
var strike := 0.0
var hand := 0
var target_mark: MeshInstance3D
var steel := ShaderMaterial.new()
var mask := Node3D.new()
var pistons := []
var forearms:Array[Node3D]=[]
var shock:=0.0
var chrome := paint("b4c3cd")
var black := paint("10141f")
var optics := []
var dark := paint("202944")
var copper := paint("873426")
var lit := paint("ff2108",5)
var indicators:=[]
var pieces := []
var recovery := []
var readout: Label
var machinery_time := 0.0

func _ready():
	super()
	if enhanced: steel=metal_finish("668099",.97,.44)
	else: steel.shader = surface_shader(preload("res://iron.gdshader"),Vector3(.32,.45,.6))
	racer.hide()
	gates.hide()
	stars.hide()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14
	camera.position = Vector3(0,0,10)
	ship.scale = Vector3.ONE*.36
	add_child(titan)
	titan.position.z = -5
	box(titan,Vector3.ZERO,Vector3(3.8,4,3.8),dark)
	for i in 4:
		var face := Node3D.new()
		titan.add_child(face)
		face.rotation.y = i*PI/2
		var panel := box(face,Vector3(0,0,1.96),Vector3(3.72,3.72,.16),steel)
		plates.append(panel)
		pieces.append(20)
		recovery.append(0.0)
		for side in [-1,1]:
			box(panel,Vector3(1.52*side,0,.11),Vector3(.24,3.65,.15),copper)
			for j in 5:
				box(panel,Vector3(.93*side,-1.45+j*.68,.105),Vector3(.56,.14,.08),dark).rotation.z = side*.37
		var lamps:=[]
		for j in 5:
			lamps.append(box(panel,Vector3(0,-1.24+j*.62,.14),Vector3(.78,.145,.12),yellow))
		indicators.append(lamps)
		var core = orb(face,Vector3(0,0,1.91),.92,green)
		core.scale.z = .45
		cores.append(core)
	for panel in plates:
		for side in [-1,1]:
			for j in 6:
				orb(panel,Vector3(side*1.52,-1.55+.62*j,.2),.064,chrome)
			for j in 3:
				box(panel,Vector3(side*.94,1.58-j*.13,.14),Vector3(.67,.072,.15),chrome).rotation.z = side*.2
			box(panel,Vector3(side*.54,0,.14),Vector3(.045,3.36,.1),black)
	titan.add_child(mask)
	mask.position = Vector3(0,2.93,1.36)
	orb(mask,Vector3.ZERO,1.18,black)
	orb(mask,Vector3(0,.32,-.16),1.14,steel).scale.x = 2.65
	box(mask,Vector3(0,-.53,1.02),Vector3(1.29,.71,.52),dark)
	for j in range(-3,4):
		box(mask,Vector3(j*.154,-.56,1.32),Vector3(.105,.48-.049*abs(j),.13),chrome)
	for side in [-1,1]:
		var x := float(side)
		box(mask,Vector3(.56*x,.44,1.05),Vector3(1.38,.46,.52),steel).rotation.z = .38*x
		box(mask,Vector3(.52*x,.05,1.26),Vector3(.97,.25,.14),black).rotation.z = .34*x
		box(mask,Vector3(.52*x,.05,1.36),Vector3(.85,.092,.05),lit).rotation.z = .34*x
		optics.append(orb(mask,Vector3(.48*x,.04,1.42),.107,paint("ffca71",5)))
		box(mask,Vector3(.86*x,-.34,1.05),Vector3(.38,.85,.56),steel).rotation.z = -.47*x
		box(mask,Vector3(.67*x,-.71,1.23),Vector3(.2,.68,.24),chrome).rotation.z = -.22*x
		for j in 3:
			var horn := CylinderMesh.new()
			horn.top_radius = .025
			horn.bottom_radius = .24
			horn.height = 1.23-.24*j
			part(mask,horn,Vector3(x*(1.03+j*.14),.97-.34*j,-.13),steel).rotation.z = -x*(.43+j*.24)
		for j in 3:
			box(titan,Vector3(x*(2.66+j*.12),1.94-.29*j,.23),Vector3(1.98,.36,2.23),steel).rotation.z = -.32*x
		var rod := CylinderMesh.new()
		rod.height = 1
		rod.top_radius = .38
		rod.bottom_radius = .38
		var strut:=part(titan,rod,Vector3.ZERO,dark)
		pistons.append(strut)
		var sleeve:=Node3D.new()
		titan.add_child(sleeve)
		forearms.append(sleeve)
		orb(sleeve,Vector3(0,-.49,0),.59,dark).scale.y=.52
		for r in [-1,1]:
			box(sleeve,Vector3(.34*r,0,0),Vector3(.16,1,.25),chrome)
		for j in 4:
			var barrel:=CylinderMesh.new()
			barrel.height=.22
			barrel.top_radius=.59+j*.054
			barrel.bottom_radius=barrel.top_radius-.046
			part(sleeve,barrel,Vector3(0,-.34+j*.24,0),copper if j==1 else steel)
		Detail.weld(sleeve)
		for j in 3:
			var cuff:=CylinderMesh.new()
			cuff.height=.19
			cuff.radial_segments=10
			cuff.top_radius=.57-j*.045
			cuff.bottom_radius=cuff.top_radius-.06
			part(strut,cuff,Vector3(0,-.33+j*.23,0),chrome if j==1 else steel)
		for j in 3:
			box(titan,Vector3(x*.96,-2.52-.29*j,.83),Vector3(1.16,.18,.29),dark)
		box(titan,Vector3(side*.96,-2.8,0),Vector3(1.26,2,1.6),steel)
		box(titan,Vector3(side*.96,-3.85,.3),Vector3(1.48,.78,2.3),dark)
		orb(titan,Vector3(side*2.58,1.3,0),1.04,copper)
		var fist = box(titan,Vector3(side*3.2,-.2,.4),Vector3(1.55,1.8,1.6),steel)
		fists.append(fist)
		for j in 4:
			box(fist,Vector3(-.54+.36*j,.16,.86),Vector3(.31,1.2,.45),dark)
			orb(fist,Vector3(-.54+.36*j,.44,1.08),.162,chrome)
			box(fist,Vector3(-.54+.36*j,-.26,1.09),Vector3(.24,.37,.09),steel)
		box(fist,Vector3(0,.78,.89),Vector3(1.31,.07,.08),lit)
	var rim := DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees = Vector3(-24,-36,0)
	rim.light_color = Color("b6dcff")
	rim.light_energy = 1.65
	var cross := TorusMesh.new()
	cross.inner_radius = .48
	cross.outer_radius = .52
	target_mark = part(self,cross,Vector3.ZERO,lit)
	target_mark.rotation.x = PI/2
	add_child(view)
	camera.reparent(view)
	ship.reparent(view)
	target_mark.reparent(view)
	sky_mat.set_shader_parameter("tracking",true)
	readout = label_at(679,16,Color("a0dfff"))
	readout.text = "Up   Fly over     •     Down   Fly under     •     A / D   Circle     •     R   Restart     •     F   Full screen"
	hint.text = "Left / Right   Dodge     •     SPACE   Shoot     •     1 / 2 / 3   Change blaster"
	bar.show()
	build_ape()
	fit_armor()
	restart_test()

func rest_view():
	camera.size = 14
	arc = -1
	combat_camera()
	ship.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.36),Vector3(0,0,2))

func fly_arc(dt):
	arc = minf(1,arc+dt/1.7)
	var u := smoothstep(0,1,arc)
	view.rotation.y = heading+initial_angle*u
	var theta := u*PI
	var radial := Vector3(0,direction*sin(theta),cos(theta))
	var sweep := sin(theta)
	var frame := Basis(Vector3.UP,theta)
	var offset := entry*(1-u)
	var tangent := Vector3(0,direction*cos(theta),-sin(theta))
	var flight := (tangent*sweep*2.4-radial).normalized()
	var bank := Basis.looking_at(flight,Vector3.RIGHT).rotated(flight,-PI/2)
	var ship_frame := frame.slerp(bank,smoothstep(0,.65,sweep))
	camera.size = 14+6.5*sweep
	combat_camera(frame,sweep,direction*2.25*sweep)
	ship.transform = Transform3D(ship_frame.scaled(Vector3.ONE*(.36+.27*sweep)),titan.position+radial*7+frame.x*offset.x+frame.y*offset.y)
	track_sky()
	update_armor(dt)
	status.text = "OVER THE TOP" if direction>0 else "UNDER THE BOSS"
	if arc>=1:
		rest_view()
		heading = titan.rotation.y+PI
		view.rotation.y = heading
		angle = PI
		track_sky()
		aim = Vector2.ZERO
		sight = 0
		update_armor(0)

func track_sky():
	view.position = titan.position-view.basis*titan.position
	sky_mat.set_shader_parameter("look",camera.global_basis)

func restart_test():
	heading = 0
	view.transform = Transform3D.IDENTITY
	rest_view()
	titan.rotation.y = 0
	hp = 10
	reset_ape()
	strength = 1
	paused = false
	won = false
	angle = 0
	sight = 0
	strike = 0
	aim = Vector2.ZERO
	pieces.fill(20)
	recovery.fill(0.0)
	pieces[2] = 0
	deaths = 0
	flash = 2
	prompt.text = "G   Test the gorilla"
	update_armor(0)

func facing() -> int:
	return posmod(roundi(-angle/(PI/2)),4)

func aim_world() -> Vector3:
	return view.to_global(Vector3(aim.x,aim.y,-2.74))

func fire():
	var index := facing()
	var local_ray := titan.to_local(view.to_global(Vector3(aim.x,aim.y,-5)))
	var dir := titan.basis.inverse()*view.basis*Vector3.BACK
	var point := local_ray+dir*(2.0/maxf(absf(dir.x),absf(dir.z)))
	var best := -INF
	for i in 4:
		var normal := Vector3.BACK.rotated(Vector3.UP,i*PI/2)
		var denom := dir.dot(normal)
		if denom <= .001: continue
		var t := (2-local_ray.dot(normal))/denom
		var candidate := local_ray+dir*t
		if absf(candidate.x)<=2.001 and absf(candidate.z)<=2.001 and -t>best:
			best = -t
			index = i
			point = candidate
	kickback=.19
	var beam := box(view,Vector3(aim.x,aim.y,-.5),Vector3(.08,.08,5),yellow)
	var tween := create_tween()
	tween.tween_property(beam,"scale:x",.01,.12)
	tween.tween_callback(beam.queue_free)
	if best == -INF or absf(point.y)>2: return
	shock=.26 if strength>=5 else .14
	if pieces[index]>0:
		pieces[index] = maxi(0,pieces[index]-strength)
		if pieces[index]==0: recovery[index] = 60
		chime(220)
	else:
		hp = maxi(0,hp-strength)
		if hp>0 and hp<=5 and not furious: transform_ape()
		chime(650)
		if hp==0:
			won = true
			prompt.text = "You beat the boss!"
			attack_label.text = ""
			target_mark.hide()
	update_armor(0)

func update_armor(dt):
	for i in 4:
		if recovery[i]>0:
			recovery[i] = maxf(0,recovery[i]-dt)
			if recovery[i]==0: pieces[i]=20
		plates[i].visible = pieces[i]>0
		cores[i].visible = pieces[i]==0
		plates[i].material_override = copper if pieces[i]<11 else steel
		for j in 5: indicators[i][j].visible = pieces[i]>4*j
	var k := facing()
	var info := "ARMOR   %d / 20" % pieces[k]
	if pieces[k]==0: info = "WEAK SPOT   %ds" % ceili(recovery[k]) if k!=2 else "BACK   •   WEAK SPOT"
	status.text = info+"     •     BLASTER   %d" % strength+("     •     HIDDEN" if aim.y < -4.7 else "")
	count.text = "BOSS   %d / 10" % hp
	bar.size.x = 30*hp

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_F: super(event)
		KEY_R: restart_test()
		KEY_ESCAPE:
			if not won:
				paused = !paused
				prompt.text = "Paused" if paused else ""
	if paused or won: return
	if event.keycode in [KEY_1,KEY_2,KEY_3]: strength = [1,5,10][event.keycode-KEY_1]
	if arc>=0: return
	if event.keycode in [KEY_UP,KEY_DOWN]:
		direction = 1 if event.keycode == KEY_UP else -1
		arc = 0
		entry = aim
		initial_angle = angle
		target_mark.hide()
		strike = 0
		prompt.text = ""
		if not furious:
			for i in 2: fists[i].position = Vector3(-3.2+6.4*i,-.2,.4)
	if event.keycode == KEY_G and not furious:
		hp = 5
		transform_ape()
	if event.keycode == KEY_SPACE and not shoot_wave(): fire()

func _process(dt):
	if paused or won: return
	dt = minf(.05,dt)
	machinery_time += dt
	shock*=exp(-dt*11.)
	mask.rotation.x=lerpf(mask.rotation.x,clampf(-.07*aim.y-.14,-.36,.23)+shock,1.-exp(-dt*12.))
	mask.rotation.y = clampf(aim.x*.07,-.38,.38)+.045*sin(machinery_time*2)
	mask.position.y = 2.93+.045*sin(machinery_time*2.6)
	if furious: animate_ape(dt)
	if not furious:
		var wind:=smoothstep(3.38,4.04,strike)*(1.-smoothstep(4.04,4.53,strike))
		titan.position.y=.08*sin(machinery_time*2.34)-.24*wind
		titan.rotation.z=.026*sin(machinery_time*1.52)+(.082 if hand==0 else -.082)*wind
	titan.position.z=-5.-shock
	if furious or arc>=0: update_links()
	flash -= dt
	if flash <= 0: prompt.text = ""
	if arc>=0:
		fly_arc(dt)
		return
	aim.x += pilot_axis().x*dt*6
	aim = aim.clamp(Vector2(-8,-5.65),Vector2(8,4.7))
	var hidden := aim.y < -4.7
	var orbit := int(Input.is_key_pressed(KEY_A))-int(Input.is_key_pressed(KEY_D))
	heading -= orbit*dt*1.7
	angle = wrapf(titan.rotation.y-heading,-PI,PI)
	if orbit!=0: sight = 0
	if hidden: sight = 0
	else:
		sight += dt
		if sight>1.8: angle = move_toward(angle,0,dt*2.1)
	titan.rotation.y = heading+angle
	view.rotation.y = heading
	track_sky()
	update_armor(dt)
	pilot_pose(dt)
	ship.rotation.z+=orbit*.33
	if furious: return
	strike += dt
	if strike>5:
		strike = 0
		hand = 1-hand
	if strike<3.6: target = aim
	target_mark.visible = strike>3.6 and not hidden
	target_mark.position = Vector3(target.x,target.y,2.5)
	for i in 2:
		var rest := Vector3(-3.2+6.4*i,-.2,.4)
		var side:=float(2*i-1)
		rest+=Vector3(side*.12*sin(machinery_time*1.6),.16*sin(machinery_time*2.34+i),.15*cos(machinery_time*2.1))
		var pull:=smoothstep(3.37,4.05,strike) if i==hand and not hidden else 0.
		rest+=Vector3(side*.55,.98,-1.52)*pull*(1.-smoothstep(4.52,5.,strike))
		var reach := smoothstep(4.05,4.52,strike)*(1-smoothstep(4.52,5.,strike)) if i==hand and not hidden else 0.0
		fists[i].rotation.z=side*(.14+.28*pull-.58*reach)
		fists[i].scale=Vector3.ONE*(1.+reach*.14)
		fists[i].position = rest.lerp(titan.to_local(view.to_global(Vector3(target.x,target.y,2))),reach)
		if reach>.97 and aim.distance_to(target)<1:
			knocked_back()
			strike = 0
			hand = 1-hand
	update_links()

func update_links():
	for i in 2:
		optics[i].scale = Vector3.ONE*(.19+.035*sin(machinery_time*4)+.09*smoothstep(3.4,4.4,strike))
		var side:=float(2*i-1)
		var shoulder:=Vector3(side*2.58,1.44,0)
		var wrist:Vector3=fists[i].position
		var axis:=wrist-shoulder
		# A pole vector keeps each elbow outside the rib cage as the arm unfolds.
		var pole:=Vector3(side,-.68,-.36).slide(axis.normalized()).normalized()
		var elbow:=shoulder.lerp(wrist,.49)+pole*sqrt(maxf(.04,3.8-axis.length_squared()*.25))
		span(pistons[i],shoulder,elbow)
		span(forearms[i],elbow,wrist)

func span(link:Node3D,a:Vector3,b:Vector3):
	var axis:=b-a
	var across:=axis.cross(Vector3.BACK).normalized()
	if across.is_zero_approx(): across=Vector3.RIGHT
	link.transform=Transform3D(Basis(across,axis,across.cross(axis).normalized()),(a+b)*.5)

var furious := false
var ape := Node3D.new()
var skull := Node3D.new()
var jaw := Node3D.new()
var boot := Node3D.new()
var attack_label: Label
var waves := []
var order := [0,1,2]
var slot := 0
var phase_time := 0.0
var ripples := []
var move_names := ["THREE WAVES   •   Shoot or fly", "THREE PUNCHES   •   Dodge", "THREE KICKS   •   Dodge", "TRIPLE COMBO!"]

func build_ape():
	titan.add_child(ape)
	ape.add_child(skull)
	skull.add_child(jaw)
	var basalt := paint("222637")
	var brass := paint("ad6739")
	var hot := paint("ff6509",4)
	orb(ape,Vector3(0,1.3,-.2),1.0,basalt).scale = Vector3(7.8,3.75,3.7)
	orb(skull,Vector3.ZERO,1.46,basalt).scale.y = 3.14
	orb(skull,Vector3(0,.64,-.12),1.04,steel).scale.x = 2.45
	orb(skull,Vector3(0,-.4,1.2),.87,steel).scale = Vector3(2.04,1.18,1.2)
	orb(skull,Vector3(0,-.12,1.69),.44,black).scale = Vector3(1.16,.64,.38)
	jaw.position = Vector3(0,-.64,1.1)
	orb(jaw,Vector3(0,-.31,.16),.66,basalt).scale = Vector3(1.84,.87,1.06)
	for i in 7:
		box(jaw,Vector3((i-3)*.16,-.07,.59),Vector3(.13,.23,.16),chrome)
	for side in [-1,1]:
		var x := float(side)
		orb(skull,Vector3(x*1.37,.05,0),.41,brass)
		orb(skull,Vector3(x*.22,-.1,1.87),.102,dark)
		orb(skull,Vector3(x*.59,.25,1.36),.22,lit)
		orb(skull,Vector3(x*.59,.25,1.55),.097,hot)
		var brow = orb(skull,Vector3(x*.64,.59,1.35),.42,steel)
		brow.scale = Vector3(1.54,.57,.61)
		brow.rotation.z = x*.29
		var tusk := CylinderMesh.new()
		tusk.top_radius = .16
		tusk.bottom_radius = .017
		tusk.height = .67
		part(skull,tusk,Vector3(x*.72,-.94,1.62),chrome).rotation.z = -.18*x
		for j in 4:
			var cheek = orb(skull,Vector3(x*(1.19-j*.073),.14-j*.27,.68),.36,basalt if j%2 else steel)
			cheek.scale.y = 1.24
			cheek.rotation.z = x*.42
		orb(ape,Vector3(x*3.02,1.13,0),1.32,basalt)
		for j in 4:
			var ridge = orb(ape,Vector3(x*(3.05+j*.18),1.95-j*.4,.48),.74,steel if j%2==0 else brass)
			ridge.scale = Vector3(2.34,.76,1.76)
			ridge.rotation.z = -.45*x
	for lane in 3:
		var wave_mesh := TorusMesh.new()
		wave_mesh.inner_radius = .93
		wave_mesh.outer_radius = 1.04
		var wave = part(view,wave_mesh,Vector3.ZERO,hot)
		wave.rotation.x = PI/2
		waves.append(wave)
		for j in 2:
			var ring = part(ape,wave_mesh,Vector3.ZERO,green)
			ring.rotation.x = PI/2
			ring.hide()
			ripples.append(ring)
	ape.add_child(boot)
	box(boot,Vector3.ZERO,Vector3(1.72,1.2,2.12),steel)
	for i in 5: box(boot,Vector3(0,-.44+i*.22,1.1),Vector3(1.54,.11,.2),brass)
	attack_label = label_at(565,25,Color("ffd48a"))

func reset_ape():
	furious = false
	ape.hide()
	mask.show()
	titan.rotation.x = 0
	titan.rotation.z=0
	shock=0
	kickback=0
	titan.position.y = 0
	attack_label.text = ""
	for wave in waves: wave.hide()
	for ring in ripples: ring.hide()
	for fist in fists: fist.scale = Vector3.ONE
	target_mark.hide()

func shuffle_moves():
	var previous := order.duplicate()
	while previous==order: order.shuffle()
	slot = 0

func transform_ape():
	furious = true
	mask.hide()
	ape.show()
	target_mark.hide()
	shuffle_moves()
	phase_time = -1.4
	flash = 1.1
	prompt.text = "MECH GORILLA!"
	chime(110)

func shoot_wave() -> bool:
	for wave in waves:
		if wave.visible:
			wave.hide()
			chime(490)
			return true
	return false

func knocked_back():
	deaths += 1
	heading = titan.rotation.y
	view.rotation.y = heading
	track_sky()
	aim = Vector2.ZERO
	angle = 0
	flash = .42
	prompt.text = "Respawn!"

const BEAT := 2.1
const ROUND_TIME := 7.6

func animate_ape(dt):
	var before := phase_time
	phase_time += dt
	if phase_time>=ROUND_TIME:
		slot += 1
		if slot>=4: shuffle_moves()
		phase_time = 0
		before = 0
	var move: int = order[slot] if slot<3 else 3
	var n := clampi(int(phase_time/BEAT),0,2)
	var t := phase_time-BEAT*n
	var grow := smoothstep(-1.4,-.25,t)
	var breath := sin(machinery_time*3.6)
	var punch := move==1 or move==3
	var kick := move==2 or move==3
	var pound := move==0 or move==3
	attack_label.text = move_names[move]+"     %d / 3" % (n+1) if t>=0 and t<BEAT else ""
	ape.scale = Vector3(1.+.022*breath,1.+.023*breath,1.+.042*breath)*(.55+.45*grow)
	var thump := smoothstep(.42,.78,t)*(1-smoothstep(.78,1.06,t)) if pound else 0.0
	skull.position = Vector3(0,2.58+.085*breath,1.76+.08*breath-.21*thump)
	skull.rotation.y = clampf(aim.x*.085,-.45,.45)
	skull.rotation.z=.09*breath+.14*thump*(1 if n==1 else -1)
	skull.rotation.x = -.1+shock+.04*breath-.54*(1-grow)+.18*thump
	jaw.rotation.x = -.23-.19*breath-.54*(1-grow)-.34*thump
	var leap := clampf((t-.86)/.81,0,1) if kick else 0.0
	var crouch := smoothstep(.32,.81,t)*(1-smoothstep(.81,1.08,t))
	titan.position.y = 1.42*4*leap*(1-leap)-.36*crouch+.045*breath
	titan.rotation.x = TAU*smoothstep(0,.98,leap) if leap<1 else 0.0
	var extension := smoothstep(1.52,1.79,t)*(1-smoothstep(1.81,2.08,t))
	if t<.72: target = aim
	var dest := titan.to_local(view.to_global(Vector3(target.x,target.y,2)))
	target_mark.visible = (kick or punch) and t>.72 and t<1.8 and arc<0
	target_mark.position = Vector3(target.x,target.y,2.5)
	boot.visible = kick and extension>0
	boot.position = Vector3(.94 if n!=1 else -.94,-3.6,.5).lerp(dest,extension)
	for i in 2:
		var x := -1.0 if i==0 else 1.0
		fists[i].scale = Vector3.ONE*(1+.53*grow)
		var rest := Vector3(x*3.62,-1.43+.14*breath,1.27)
		if pound and i==n%2:
			var wind := smoothstep(.04,.43,t)*(1-smoothstep(.8,1.36,t))
			rest = rest.lerp(Vector3(x*4.1,2.35,3.8),wind)
			rest = rest.lerp(Vector3(x*.89,.37,3.45),thump)
		if punch: rest = rest.lerp(dest+Vector3(x*1.02,.18,0),extension)
		fists[i].position = rest
		fists[i].rotation.z=x*(.19-.45*extension+.65*thump)
	for lane in 3:
		var impact_time := lane*BEAT+.78
		if pound and before<impact_time and phase_time>=impact_time: chime(125)
		for j in 2:
			var ripple: MeshInstance3D = ripples[2*lane+j]
			var age := (phase_time-impact_time-j*.14)/.48
			ripple.visible = pound and age>=0 and age<1
			if ripple.visible:
				ripple.position = Vector3(-.89 if lane!=1 else .89,.37,3.58)
				ripple.scale = Vector3.ONE*(.26+age*1.64)
		var start := impact_time+.56
		var wave: MeshInstance3D = waves[lane]
		if pound and before<start and phase_time>=start:
			wave.show()
			chime(260)
		if wave.visible:
			var progress := (phase_time-start)/1.37
			var center := (lane-1)*4.6
			wave.position = Vector3(center*smoothstep(0,.83,progress),0,-2+4*progress)
			wave.scale = Vector3.ONE*(.51+progress*1.79)
			if progress>=1:
				wave.hide()
				if arc<0 and absf(aim.x-center)<=2.3: knocked_back()
	if (kick or punch) and before<n*BEAT+1.79 and t>=1.79:
		if arc<0 and aim.distance_to(target)<(2.22 if punch else 1.2): knocked_back()


func fit_armor():
	var guard:=Detail.loft([Vector4(-.31,1.03,.77,0),Vector4(.19,1.14,.66,.04),Vector4(.46,.88,.47,.025)])
	var lens:=Detail.loft([Vector4(0,.62,.51,0),Vector4(.34,.48,.35,.05),Vector4(.52,.29,.24,.04)])
	var accent:=paint("da622b")
	var carapace:=Detail.loft([Vector4(-.65,.76,.52,0),Vector4(.25,1.17,.75,.08),Vector4(.84,.93,.58,.12),Vector4(1.07,.71,.34,.08)])
	var brow_plate:=Detail.loft([Vector4(.0,.64,.23,0),Vector4(.27,.65,.18,.04),Vector4(.45,.48,.12,.08)])
	for side in [-1,1]:
		var x:=float(side)
		var pauldron:=part(titan,carapace,Vector3(x*2.96,1.82,.53),steel)
		pauldron.rotation.z=-x*.31
		part(mask,brow_plate,Vector3(.56*x,.41,1.21),steel).rotation.z=.34*x
		part(skull,brow_plate,Vector3(.66*x,.54,1.45),steel).rotation.z=.27*x
		for j in 3:
			var ridge:=part(ape,carapace,Vector3(x*(3.16+j*.19),1.94-.36*j,1.21-.13*j),copper if j==1 else steel)
			ridge.rotation.z=-.44*x
			ridge.scale=Vector3(1.12,.49,.76)
		for j in 4:
			box(titan,Vector3(x*(2.52+.29*j),2.06-.094*j,1.621),Vector3(.16,.137,.07),accent if j==0 else black).rotation.z=-x*.31
		for j in 3:
			var tusk:=part(jaw,lens,Vector3(x*(.4+.16*j),-.08,.63),chrome)
			tusk.scale=Vector3(.11,.42-.06*j,.2)
		var cheek:=part(mask,guard,Vector3(x*.82,-.37,1.14),dark)
		cheek.scale=Vector3(.33,.67,.53)
		cheek.rotation.z=-x*.28
	for i in 4:
		var panel=plates[i]
		for side in [-1,1]:
			var x:=float(side)
			for j in 3:
				var bevel:=part(panel,guard,Vector3(x*1.05,1.2-j*1.19,.22),steel if j!=1 else dark)
				bevel.scale=Vector3(.53,.69,.39)
				bevel.rotation.z=.21*x
				box(panel,Vector3(x*.95,1.18-j*1.19,.43),Vector3(.62,.046,.06),accent).rotation.z=.21*x
			for j in 6:
				box(panel,Vector3(x*.43,.29*j-.7,.24),Vector3(.09,.16,.13),chrome)
		Detail.weld(panel,indicators[i])
	for side in [-1,1]:
		var x:=float(side)
		part(titan,guard,Vector3(x*2.83,1.78,1.21),steel).rotation.z=-x*.32
		part(titan,lens,Vector3(x*.96,-2.94,.79),copper)
		part(titan,guard,Vector3(x*.96,-3.82,1.19),dark).scale=Vector3(.65,.52,.6)
		part(mask,lens,Vector3(x*.91,-.21,1.16),steel).scale=Vector3(.58,.98,.59)
		part(skull,lens,Vector3(x*1.09,-.29,1.02),copper).scale=Vector3(.58,1.3,.83)
		for j in 3:
			box(mask,Vector3(x*.95,-.29-j*.122,1.54),Vector3(.34,.048,.06),black).rotation.z=x*.25
			box(skull,Vector3(x*1.07,-.22-j*.16,1.51),Vector3(.36,.055,.08),black).rotation.z=x*.25
			box(titan,Vector3(x*2.97,1.53+j*.11,1.74),Vector3(.9,.053,.1),dark).rotation.z=-x*.32
	for fist in fists:
		for j in 4:
			var finger:=part(fist,lens,Vector3(-.54+.36*j,-.14,1.13),steel)
			finger.scale=Vector3(.27,.59,.29)
			box(fist,Vector3(-.54+.36*j,-.18,1.284),Vector3(.2,.044,.02),black)
		Detail.weld(fist)
	Detail.weld(mask,optics)
	Detail.weld(ape,ripples)
	Detail.weld(skull)
	Detail.weld(jaw)
	Detail.weld(boot)
	Detail.weld(titan,pistons+fists)
