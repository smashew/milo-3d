extends "res://tiger.gd"
var locker=preload("res://locker.gd").new()
var returning:=false
var climb:=false
var crown:=Node3D.new()
var stripes_kit:=Node3D.new()
var armor_paint:=paint("f47a21")

func _ready():
	super()
	locker.mount(self)
	cat.add_child(stripes_kit)
	muzzle.add_child(crown)
	crown.position=Vector3(0,1.66,0)
	orb(crown,Vector3.ZERO,.39,aqua)
	var shell:=Detail.loft([Vector4(-.24,.84,.31,0),Vector4(.08,.99,.26,0),Vector4(.29,.76,.19,0)])
	for i in 4:
		var face:=Node3D.new()
		stripes_kit.add_child(face)
		face.rotation.y=i*PI/2
		for side in [-1,1]:
			for j in 6:
				var y:=1.51-j*.55
				var scale_x:=1.06-j*.065
				var segment:=part(face,shell,Vector3(side*(scale_x+.08),y,2.14),armor_paint if j%3!=1 else gold)
				segment.scale.x=scale_x
				segment.rotation.z=side*.26
				box(face,Vector3(side*(scale_x+.32),y+.09,2.45),Vector3(.84,.105,.06),stripes).rotation.z=side*.29
			box(face,Vector3(side*.21,0,2.12),Vector3(.15,3.1,.22),black)
		for j in 6: box(face,Vector3(0,1.1-j*.42,2.23),Vector3(.31,.084,.09),aqua)
		Detail.weld(face)
	var launch=get_tree().root.get_meta("launch",KEY_1)
	get_tree().root.set_meta("launch",KEY_1)
	if launch==KEY_G: transform_ape()
	if launch==KEY_T: start_tiger()
	if launch==KEY_1:
		prompt.text="Up   Fly over     •     3   Rare blaster     •     Space   Fire"
		prompt.add_theme_font_size_override("font_size",27)
	hint.text="H   Station     •     SPACE   Fire     •     1 / 2 / 3   Blasters"

func restart_test():
	climb=false
	super()

func _input(e):
	if returning: return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_H:
			get_tree().change_scene_to_file("res://dock.tscn")
			return
		if tiger and not paused and not won and arc<0:
			if e.keycode==KEY_UP:
				climb=true
				return
			if e.keycode==KEY_DOWN: climb=false
	super(e)

func transform_ape():
	if hp==10: super()

func knocked_back():
	if locker.block(): return
	climb=false
	super()

func update_armor(dt):
	super(dt)
	if tiger:
		for i in 4:
			plates[i].hide()
			cores[i].hide()
		crown.visible=state=="dizzy"
		status.text=("HEAD OPEN   •   Up + Space" if crown.visible else "Unbreakable   •   Shoot 3 claw waves")+"     •     "+("High" if climb else "Low")
	if locker.host!=null: count.text+="     •     Shields %d" % locker.guards

func shoot_wave():
	var was_clash:=tiger and state=="clash"
	var fired:=super()
	if was_clash and fired and not sparks.any(func(r): return r.visible):
		change("dizzy")
	return fired

func aim_world() -> Vector3:
	if tiger and climb and state=="dizzy": return crown.global_position
	return super()

func fire():
	var original:=strength
	strength+=locker.guns
	if tiger:
		kickback=.19
		if climb and aim.y>=3 and state=="dizzy" and hp>0:
			shock=.24
			hp=maxi(0,hp-strength)
			chime(670)
			if hp==0: change("roar" if lives>0 else "last")
		else:
			prompt.text="Block all 3 waves, then Up!" if state!="dizzy" else "Tap Up!"
			flash=.55
	else: super()
	strength=original

func _process(dt):
	if returning: return
	super(dt)
	if tiger and arc<0 and not won and not paused:
		aim.y=move_toward(aim.y,3.4 if climb else 0.,dt*7)
		ship.position.y=aim.y
		if climb: ship.rotation.x=.4
		else: ship.rotation.x=0
	if won and (ending<0 or ending>3.4):
		returning=true
		locker.reward("Tiger" if tiger else ("Gorilla" if furious else "Robot"))
		prompt.text="Victory!   Returning to station"
		await get_tree().create_timer(1.2).timeout
		get_tree().change_scene_to_file("res://dock.tscn")
