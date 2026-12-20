extends "res://octo.gd"
var locker=preload("res://locker.gd").new()
var bars: Array[Label]=[]
var returning:=false
var back:=false
var core
var open_time:=0.0

func _ready():
	super()
	locker.mount(self)
	core=orb(racer,Vector3(0,0,-1.88),.87,green)
	for i in 8:
		var l:=Label.new()
		hud.add_child(l)
		l.add_theme_font_size_override("font_size",16)
		l.add_theme_constant_override("outline_size",5)
		bars.append(l)
	hint.text="Arrows   Move     •     Hold SPACE   Fire     •     B   Turn     •     H   Station"

func respawn():
	if locker.block(): return
	var saved=hits.duplicate()
	super()
	hits=saved

func aim_world() -> Vector3:
	if open_time>0: return Vector3(aim.x,aim.y,-3.04)
	# Project the reticle onto the same moving segment tested by impact().
	for i in 8:
		if hits[i]>=10: continue
		for arm in arms[i]:
			var p:Vector3=arm.position
			if aim.distance_to(Vector2(p.x,p.y))<arm.scale.x*.5+.18:
				return racer.to_global(Vector3(aim.x,aim.y,p.z+arm.scale.x*.5))
	return super()

func impact(pos:Vector2,power:int):
	if open_time>0:
		if pos.length()<=.94:
			hp=maxi(0,hp-power-locker.guns)
			chime(630)
			if hp==0: won=true
		return
	for i in 8:
		if hits[i]>=10: continue
		for arm in arms[i]:
			var p:Vector3=arm.position
			if pos.distance_to(Vector2(p.x,p.y))<arm.scale.x*.5+.18:
				hits[i]+=1
				chime(200+hits[i]*15)
				if hits[i]==10:
					timers[i]=INF # Regrowth starts only when the final arm falls.
					if hits.all(func(h):return h==10):
						open_time=60
						timers.fill(60.)
				return

func _input(e):
	if returning: return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_H:
			get_tree().change_scene_to_file("res://dock.tscn")
			return
		if e.keycode==KEY_B and open_time>0 and not paused:
			back=not back
			racer.rotation.y=PI if back else 0.
		if e.keycode==KEY_O: return
	super(e)

var delay:=0.
func _process(dt):
	if returning or paused: return
	delay-=dt
	if Input.is_key_pressed(KEY_SPACE) and delay<=0:
		var event:=InputEventKey.new()
		event.pressed=true
		event.keycode=KEY_SPACE
		super_fire(event)
		delay=.11
	super(dt)
	for i in 8:
		var xy=camera.unproject_position(arms[i][9].global_position)
		bars[i].position=xy-hud.offset+Vector2(-36,-38)
		bars[i].text="▰".repeat(10-hits[i])
		bars[i].add_theme_color_override("font_color",Color("ffe884"))
		bases[i].hide()
	if open_time>0:
		open_time-=minf(dt,.05)
		status.text="Weak spots open   %d s     •     B   Turn" % ceili(open_time)
		if open_time<=0:
			hits.fill(0)
			timers.fill(0.)
			back=false
			racer.rotation.y=0
	else: status.text="Arms left   %d     •     Shields   %d" % [8-hits.count(10),locker.guards]
	if won:
		returning=true
		locker.reward("Octopus")
		prompt.text="Victory!   Returning to station"
		await get_tree().create_timer(1.2).timeout
		get_tree().change_scene_to_file("res://dock.tscn")

func super_fire(e):
	_input(e)
