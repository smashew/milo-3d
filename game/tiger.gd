extends "res://armor.gd"

var cat := Node3D.new()
var mandible:=Node3D.new()
var pupils:Array[MeshInstance3D]=[]
var muzzle := Node3D.new()
var paws := []
var sparks := []
var tail := []
var tiger := false
var lives := 20
var blocked := 0
var state := ""
var age := 0.0
var shield := false
var plating := Node3D.new()
var ending := -1.0
var stripes := paint("131320")
var gold := paint("fc771b")
var aqua := paint("31fff0",3)
var hit_count := 0

func _ready():
	super()
	titan.add_child(cat)
	cat.add_child(muzzle)
	muzzle.add_child(mandible)
	mandible.position=Vector3(0,-.59,1.08)
	var chin:=Detail.loft([Vector4(-.21,.68,.26,0),Vector4(.34,.77,.25,.02),Vector4(.76,.53,.14,.08)])
	part(mandible,chin,Vector3(0,-.48,0),gold)
	box(mandible,Vector3(0,-.28,.32),Vector3(1.16,.32,.59),stripes)
	for i in 6:
		box(mandible,Vector3((i-2.5)*.155,-.21,.64),Vector3(.117,.17,.094),chrome)
	Detail.weld(mandible)
	ship.add_child(plating)
	for side in [-1,1]:
		var x := float(side)
		box(plating,Vector3(1.18*x,.25,.33),Vector3(1.58,.24,.74),gold).rotation.y = -.49*x
		var ear = orb(muzzle,Vector3(1.27*x,.93,.02),.54,stripes)
		ear.scale.z = .48
		orb(muzzle,Vector3(1.27*x,.95,.21),.35,copper).scale.z = .25
		orb(muzzle,Vector3(.68*x,.06,1.09),.36,stripes).scale = Vector3(1.02,.56,.5)
		orb(muzzle,Vector3(.67*x,.05,1.32),.19,aqua)
		var pupil=orb(muzzle,Vector3(.67*x,.05,1.49),.1,black)
		pupil.scale.x=.07
		pupils.append(pupil)
		var brow = orb(muzzle,Vector3(.69*x,.39,1.18),.32,stripes)
		brow.scale = Vector3(1.33,.33,.5)
		brow.rotation.z = .32*x
		orb(muzzle,Vector3(.4*x,-.52,1.33),.56,chrome)
		for j in 3:
			var fang := CylinderMesh.new()
			fang.top_radius = .17
			fang.bottom_radius = .008
			fang.height = 1.03 if j==0 else .47
			part(muzzle,fang,Vector3(x*(.57-j*.21),-1.03 if j==0 else -.86,1.48),chrome)
			var blade = orb(muzzle,Vector3(1.22*x,.34-j*.43,.66),.42,gold)
			blade.scale = Vector3(1.6,.49,.78)
			blade.rotation.z = x*(.29-j*.34)
			box(muzzle,Vector3(1.26*x,.36-j*.43,1.01),Vector3(.76,.088,.1),stripes).rotation.z = blade.rotation.z
		orb(cat,Vector3(3*x,1.05,.27),1.38,gold)
		for j in 4:
			box(cat,Vector3(x*(2.46+j*.35),1.45,1.53),Vector3(.19,1.14,.14),stripes).rotation.z = x*.27
		var paw := Node3D.new()
		titan.add_child(paw)
		paws.append(paw)
		orb(paw,Vector3.ZERO,1.12,gold)
		for j in 3:
			var claw := CylinderMesh.new()
			claw.top_radius = .18
			claw.bottom_radius = .012
			claw.height = 1.58
			part(paw,claw,Vector3((j-1)*.54,-.79,1.01),chrome).rotation.x = -.47
			orb(paw,Vector3((j-1)*.54,.06,.89),.32,stripes)
		var cheek:=Detail.loft([Vector4(-.18,.61,.53,0),Vector4(.22,.52,.44,.06),Vector4(.45,.34,.21,.09)])
		for j in 3:
			part(muzzle,cheek,Vector3(x*(1.18+.07*j),.48-.5*j,1.04),gold).rotation.z=x*(.38-.44*j)
			box(muzzle,Vector3(x*1.27,.54-.5*j,1.51),Vector3(.38,.065,.08),stripes).rotation.z=x*(.38-.44*j)
			part(paw,cheek,Vector3((j-1)*.52,.37,.96),gold).scale=Vector3(.47,.84,.44)
		Detail.weld(paw)
	orb(muzzle,Vector3.ZERO,1.42,gold)
	orb(muzzle,Vector3(0,-.31,1.83),.28,black).scale.x=.85
	orb(muzzle,Vector3(0,-.98,.98),.62,black).scale.x=1.65
	for j in 3:
		box(muzzle,Vector3(0,.52+j*.23,1.34-j*.14),Vector3(.35+j*.31,.11,.11),stripes)
	Detail.weld(muzzle,pupils)
	Detail.weld(cat)
	for i in 23:
		tail.append(orb(cat,Vector3.ZERO,.28-.005*i,gold if i%4<2 else stripes))
	for i in 6:
		var mesh := TorusMesh.new()
		mesh.inner_radius=.88
		mesh.outer_radius=1.04
		var ring=part(view,mesh,Vector3.ZERO,aqua)
		ring.rotation.x=PI/2
		sparks.append(ring)
	restart_test()

func clear_rings():
	for ring in sparks: ring.hide()
	for ring in waves: ring.hide()
	for ring in ripples: ring.hide()
	target_mark.hide()

func restart_test():
	for panel in plates:
		panel.position=Vector3(0,0,1.96)
		panel.scale=Vector3.ONE
	tiger=false
	ending=-1
	cat.hide()
	titan.scale=Vector3.ONE
	titan.position=Vector3(0,0,-5)
	for paw in paws: paw.hide()
	for fist in fists: fist.show()
	plating.visible=shield
	super()
	clear_rings()
	prompt.text="T   Tiger     •     G   Gorilla     •     O   Octopus"
	flash=5
	hint.text="T   Tiger     •     G   Gorilla     •     O   Octopus     •     SPACE   Fire     •     1  2  3   Blasters"

func transform_ape():
	super()
	hp=15
	update_armor(0)

func start_tiger():
	restart_test()
	furious=true
	tiger=true
	hp=20
	lives=20
	blocked=0
	mask.hide()
	cat.show()
	for paw in paws: paw.show()
	for fist in fists: fist.hide()
	hint.text="Left / Right   Dodge     •     SPACE   Shoot     •     1  2  3   Blasters"
	prompt.text="MECH TIGER"
	flash=1.3
	change("slash")
	update_armor(0)

func update_armor(dt):
	super(dt)
	if tiger:
		count.text="TIGER   %d / 20     •     COMEBACKS   %d" % [hp,lives]
		bar.size.x=15*hp
	elif furious:
		count.text="GORILLA   %d / 15" % hp
		bar.size.x=20*hp
	if shield: status.text+="     •     ARMOR"

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_O:
			get_tree().change_scene_to_file("res://octo.tscn")
			return
		if event.keycode==KEY_T and not tiger:
			start_tiger()
			return
		if tiger and event.keycode==KEY_G: return
		if ending>=0 and event.keycode not in [KEY_F,KEY_R]: return
	super(event)

func change(next: String):
	state=next
	age=0
	hit_count=0
	clear_rings()

func fire():
	if tiger and hp==0:
		if state=="dizzy":
			hit_count+=1
			chime(460)
		return
	super()
	if not won: return
	if tiger:
		won=false
		prompt.text=""
		change("roar" if lives>0 else "last")
	elif furious: finish()

func finish():
	clear_rings()
	won=true
	ending=0
	attack_label.text=""
	prompt.text="Tiger defeated!" if tiger else "Gorilla armor earned!"
	if not tiger: shield=true
	chime(760)

func knocked_back():
	if shield:
		shield=false
		plating.hide()
		prompt.text="Armor saved you!"
		flash=.75
	else: super()

func shoot_wave() -> bool:
	if not tiger: return super()
	for ring in sparks:
		if ring.visible:
			ring.hide()
			chime(550)
			return true
	return false

func heal():
	if hp==0:
		if lives==0:
			change("last")
			return
		lives-=1
	hp=20
	blocked=0
	change("slash")

func resolve_roar():
	for ring in sparks:
		if ring.visible:
			knocked_back()
			heal()
			return
	blocked+=1
	if blocked==3:
		blocked=0
		change("dizzy")
	else:
		change("roar" if hp==0 else "slash")

func animate_ape(dt):
	if not tiger:
		super(dt)
		return
	var prev:=age
	age+=dt
	var breathing:=sin(machinery_time*3.1)
	var roar:=state=="roar"
	var slash:=state=="slash"
	var clash:=state=="clash"
	var dizzy:=state=="dizzy" or state=="last"
	var lunge:=sin(PI*clampf((fmod(age,2.1)-.66)/1.35,0.,1.)) if slash else 0.
	var side_load:=(1. if age<2.1 else -1.)*lunge
	muzzle.position=Vector3(.34*side_load,2.75+.094*breathing-.26*lunge,1.64+.43*lunge)
	mandible.rotation.x=lerpf(mandible.rotation.x,(.66 if roar else .05+.31*lunge)+.047*breathing,1.-exp(-dt*9.))
	for i in 2:
		pupils[i].position.x=(2*i-1)*.67+clampf(aim.x*.024,-.09,.09)
		pupils[i].scale.x=.066+.034*breathing
	titan.rotation.z=.085*side_load
	titan.position.y=.084*breathing-.19*lunge
	muzzle.rotation=Vector3(.26 if roar else -.09,clampf(aim.x*.1,-.5,.5),.38*sin(age*5) if dizzy else .035*breathing)
	for i in tail.size():
		var u:=i/22.0
		tail[i].position=Vector3(1.1+u*4.8,-1.7+u*2.6+u*sin(5*u+machinery_time*2),-1.7-u*cos(4*u+machinery_time))
	var cycle:=fmod(age,2.1)
	if slash and cycle<.65: target=aim
	target_mark.visible=slash and cycle>.65 and cycle<1.48 and arc<0
	target_mark.position=Vector3(target.x,target.y,2.5)
	for i in 2:
		var x:=i*2.0-1
		var pos:=Vector3(x*3.64,-.54+.16*breathing,1.45)
		if roar or clash:
			var fold:=smoothstep(0,.87,age)
			pos=pos.lerp(Vector3(x*(.87 if roar else .46),.46,3.35),fold)
		if slash and i==int(age/2.1):
			var dest:=titan.to_local(view.to_global(Vector3(target.x,target.y,2)))
			var swing:=smoothstep(1.03,1.83,cycle)
			pos=pos.lerp(dest+Vector3(x*(3-6*swing),2.8-4.6*swing,0),smoothstep(.54,1.2,cycle)*(1-smoothstep(1.68,2.08,cycle)))
		paws[i].position=pos
		paws[i].rotation.z=x*(.65 if clash else .21)+.68*side_load
		paws[i].rotation.x=-.34*lunge+.09*breathing
		fists[i].position=pos
	if slash:
		attack_label.text="Claw slash   •   Dodge!"
		for instant in [1.43,3.53]:
			if prev<instant and age>=instant and arc<0 and aim.distance_to(target)<1.45: knocked_back()
		if age>=4.2: change("clash")
	elif roar or clash:
		var total:=6 if roar else 3
		var duration:=4.5 if roar else 2.1
		attack_label.text="Healing roar   •   Tap SPACE to clear all six!" if roar else "Claw clash   •   Three waves!"
		if prev<1 and age>=1:
			chime(104)
			for j in total: sparks[j].show()
		var progress:=clampf((age-1)/duration,0,1)
		for j in total:
			var axis:=Vector2.from_angle(j*TAU/total) if roar else Vector2(j-1,0)
			sparks[j].position=Vector3(axis.x*5*progress,axis.y*4*progress,-1+progress*3)
			sparks[j].scale=Vector3.ONE*(.35+progress*1.1)
		if age>=duration+1:
			if roar: resolve_roar()
			else:
				for j in 3:
					if sparks[j].visible and absf(aim.x-(j-1)*5)<2.5 and arc<0: knocked_back()
				change("roar" if hp<20 else "slash")
	elif dizzy:
		var wait:=10 if state=="last" else 5
		attack_label.text="Dizzy   •   %d" % ceili(wait-age)
		if age>=wait:
			if state=="last": finish()
			elif hp>0: change("slash")
			elif lives==5:
				lives=20
				hp=20
				change("slash")
			else: heal()

func _process(dt):
	if ending<0:
		super(dt)
		return
	ending+=dt
	var u:=clampf(ending/3.4,0,1)
	if tiger:
		titan.position.y=-19*u*u
		titan.scale=Vector3.ONE*(1-.89*u)
		camera.position.y=-4*smoothstep(0,1,u)
		ship.position.y=camera.position.y
	else:
		titan.rotation.x=-1.64*smoothstep(0,.54,u)
		titan.position.y=-15*u*u
		for i in plates.size():
			var p: MeshInstance3D=plates[i]
			p.visible=u<.82
			p.global_position=view.to_global(Vector3((i-1.5)*5*sin(PI*u),3*sin(TAU*u),-4+7*u)).lerp(ship.global_position,smoothstep(.45,.82,u))
			p.scale=Vector3.ONE*(1-.96*u)
		plating.visible=u>=.8
	attack_label.text="T   Tiger     •     R   Restart" if not tiger else "R   Restart"
