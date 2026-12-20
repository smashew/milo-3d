extends CanvasLayer

# The station and the original flight course use different scene scripts.
# Touch ownership stays with the original finger, even when it leaves the pad.
var trace:FileAccess
var scene_id := 0
var layout := ""
var buttons: Array[Button] = []
var fingers := {}
var stick_id:=-1
var stick_home:=Vector2(163,542)
var stick_origin:=stick_home
var thumb:=Vector2.ZERO
var flick:=0
var screen:=Vector2.ZERO
var edge:=0.0
var ink:=Control.new()
var active_weapon:=0
var braking:=false
var dock_info:=""
var dock_prompt:=""
var font:Font
var repeat_timer := 0.0
var firing:=false
var pulse:=0.0
var feedback:=""
var target:=Vector2.ZERO
var feedback_color:=Color.WHITE
var queued:=false
var inspect:=false
var inspection_finger:=-1
var hangar:Texture2D
var note_time:=0.0
const INSPECT=-3
const NAV_RACE = -1
const NAV_HOME = -2
const CYAN = Color("6bf4ff")
const GOLD = Color("ffce77")

func _ready():
	layer = 20
	process_priority=10
	font=ThemeDB.fallback_font
	ink.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(ink)
	ink.draw.connect(render_hud)
	get_tree().scene_changed.connect(sync_scene)
	if OS.get_name()=="iOS" and RenderingServer.get_current_rendering_method()=="gl_compatibility":
		get_window().scaling_3d_scale=1.0
		if OS.get_environment("STATION_UI_TEST")=="1":
			trace=FileAccess.open("user://controls.log",FileAccess.WRITE)
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://controls-test.cfg"))
	if ResourceLoader.exists("res://hangar.png"): hangar=load("res://hangar.png")
	set_enabled(OS.get_name()=="iOS" or OS.get_cmdline_user_args().has("--touch-test"))
	if visible and OS.get_name()!="iOS":
		Input.emulate_touch_from_mouse = true

# Scene swaps can finish after the process loop but before the first draw.
func sync_scene():
	if visible: _process(0.0)

func set_enabled(value: bool):
	if not value: release_all()
	visible = value
	set_process(value)
	set_process_input(value)
	layout = ""

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()
		if not visible or not is_inside_tree(): return
		var game = get_tree().current_scene
		if game and game.scene_file_path not in ["res://dock.tscn","res://intro.tscn"] and not game.paused and not game.won:
			send_key(KEY_ESCAPE,true)
			send_key(KEY_ESCAPE,false)

func send_key(key:int, down:bool):
	if key<0: return
	var event:=InputEventKey.new()
	event.keycode=key
	event.physical_keycode=key
	event.pressed=down
	Input.parse_input_event(event)

func release(index:int):
	if not fingers.has(index): return
	var b:Button=fingers[index]
	fingers.erase(index)
	if fingers.values().has(b): return
	b.modulate=Color.WHITE
	if b.text=="FIRE": firing=false
	else: send_key(b.get_meta("key"),false)

func release_all():
	inspection_finger=-1
	release_stick()
	for index in fingers.keys(): release(index)

func release_stick():
	if stick_id<0: return
	stick_id=-1
	thumb=Vector2.ZERO
	stick_origin=stick_home
	flick=0
	var game=get_tree().current_scene
	if game: game.mobile_axis=Vector2.ZERO
	ink.queue_redraw()

func steer(pos:Vector2):
	var game=get_tree().current_scene
	if not game: return
	thumb=(pos-stick_origin).limit_length(75)
	var amount:=clampf((thumb.length()-9)/66,0,1)
	game.mobile_axis=thumb.normalized()*Vector2(1,-1)*amount
	if layout=="boss":
		if absf(thumb.y)<22: flick=0
		if absf(thumb.y)>49 and absf(thumb.y)>absf(thumb.x) and flick!=signi(int(thumb.y)):
			flick=signi(int(thumb.y))
			var key:=KEY_UP if flick<0 else KEY_DOWN
			send_key(key,true)
			send_key(key,false)
	ink.queue_redraw()

func _input(e):
	if not e is InputEventScreenTouch and not e is InputEventScreenDrag: return
	var pos:Vector2=e.position-offset
	if inspect and layout=="dock" and e.index==inspection_finger:
		if e is InputEventScreenDrag:
			get_tree().current_scene.rotate_model(e.relative)
		elif not e.pressed: inspection_finger=-1
		return
	if e is InputEventScreenTouch and not e.pressed:
		if stick_id==e.index: release_stick()
		release(e.index)
		ink.queue_redraw()
		return
	if e is InputEventScreenDrag:
		if stick_id==e.index: steer(pos)
		return
	if layout in ["race","boss","metal","battle"] and pos.x<380-edge and pos.y>290:
		if stick_id<0:
			stick_id=e.index
			stick_origin=stick_home if pos.distance_to(stick_home)<114 else pos.clamp(Vector2(100-edge,390),Vector2(285-edge,580))
			steer(pos)
		return
	ink.queue_redraw()
	for b in buttons:
		if inspect and b.get_meta("key")!=INSPECT: continue
		if not b.get_rect().has_point(pos): continue
		var key:int=b.get_meta("key")
		var first:=not fingers.values().has(b)
		fingers[e.index]=b
		if not first: return
		b.modulate=Color(.52,1,.64)
		if b.text=="FIRE":
			firing=true
			repeat_timer=.26
			discharge()
		elif key==INSPECT:
			inspect=not inspect
			get_tree().current_scene.visible=inspect
			get_tree().current_scene.start_inspection()
			inspection_finger=-1
			b.position=Vector2(906+edge,34) if inspect else Vector2(896,335)
		elif key==NAV_RACE or key==NAV_HOME:
			release_all()
			get_tree().change_scene_to_file("res://race.tscn" if key==NAV_RACE else "res://dock.tscn")
		else:
			send_key(key,true)
		return
	if inspect and inspection_finger<0: inspection_finger=e.index

func pad(title:String,key:int,x:int,y:int,w:int,h:int,color:=CYAN):
	var b:=Button.new()
	b.text=title
	b.set_meta("key",key)
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.visible=false
	add_child(b)
	buttons.append(b)

func build(mode:String):
	release_all()
	for b in buttons:
		remove_child(b)
		b.queue_free()
	buttons.clear()
	queued=false
	pulse=0
	layout=mode
	ink.queue_redraw()
	stick_home=Vector2(164-edge,538)
	stick_origin=stick_home
	if mode=="dock":
		inspect=false
		if hangar:
			get_tree().current_scene.visible=false
		for i in 5:
			pad(["RACE","ROBOT","GORILLA","TIGER","OCTOPUS"][i],[NAV_RACE,KEY_1,KEY_G,KEY_T,KEY_O][i],46+214*i,439,204,110)
		for i in 3:
			pad(["Mech arms   ·   3 parts","Blaster → Armor","Armor → Blaster"][i],[KEY_M,KEY_A,KEY_B][i],46+357*i,568,347,84,GOLD)
		if hangar: pad("View ship",INSPECT,896,335,210,84)
		return
	pad("STATION",NAV_HOME,28-edge,23,148,84)
	if mode=="won":
		pad("REPLAY",KEY_SPACE,436,530,280,102,GOLD)
		return
	if mode=="paused":
		pad("RESUME",KEY_ESCAPE,426,302,300,108,GOLD)
		return
	if mode!="start": pad("PAUSE",KEY_ESCAPE,1005+edge,23,119,84)
	if mode=="start":
		pad("LAUNCH",KEY_SPACE,436,536,280,98,GOLD)
		return
	if mode=="race":
		pad("BOOST",KEY_SPACE,895+edge,445,190,190)
		return
	pad("FIRE",KEY_SPACE,895+edge,445,190,190)
	for i in 3: pad(str(i+1),KEY_1+i,798+edge+i*103,330,96,96)
	if mode=="boss":
		pad("Orbit L",KEY_A,661+edge,555,100,100)
		pad("Orbit R",KEY_D,772+edge,555,100,100)
	if mode=="metal": pad("TURN",KEY_B,715+edge,555,153,96)

func _process(dt):
	var game=get_tree().current_scene
	if not game: return
	var path:String=game.scene_file_path.get_file()
	var mode:String={"dock.tscn":"dock","flight.tscn":"boss","race.tscn":"race","octo.tscn":"metal"}.get(path,"")
	if mode=="": return
	var sz:=get_viewport().get_visible_rect().size
	if screen!=sz or scene_id!=game.get_instance_id():
		screen=sz
		offset=(sz-Vector2(1152,720))*.5
		edge=maxf(0,offset.x-100)
		if not game.bolt_impact.is_connected(report_hit): game.bolt_impact.connect(report_hit)
		game.hud.offset=offset
		game.sky_panel.size=sz
		game.status.add_theme_font_size_override("font_size",21)
		game.hint.add_theme_font_size_override("font_size",20)
		layout=""
	game.hint.visible=mode=="race" and game.started and not game.battle and not game.paused
	if mode=="dock":
		for item in game.hud.get_children(): item.hide()
		if dock_info!=game.inventory.text or dock_prompt!=game.prompt.text:
			dock_info=game.inventory.text
			dock_prompt=game.prompt.text
			note_time=2.8
			ink.queue_redraw()
		if note_time>0:
			note_time-=dt
			if note_time<=0: ink.queue_redraw()
	elif mode=="boss":
		game.readout.hide()
		game.prompt.text=game.prompt.text.replace("Tap Up!","Push the stick up").replace("then Up!","then push up!")
		game.attack_label.text=game.attack_label.text.replace("Tap SPACE", "Tap FIRE").replace("R   Restart","").replace("T   Tiger     •     ","")
		game.status.text=game.status.text.replace("Up + Space","↑ + FIRE")
		if "Space" in game.prompt.text or "Press" in game.prompt.text:
			game.prompt.text="Push up to fly over the robot"
		if game.won: game.attack_label.hide()
	elif mode=="metal":
		game.status.text=game.status.text.replace("B   Turn","Tap TURN")
	elif mode=="race":
		if not game.started: mode="start"
		elif game.won: mode="won"
		elif game.battle: mode="battle"
		else:
			game.hint.text="Tap for boost  •  Hold to brake"
	var brake:bool=mode=="race" and game.holding and game.held>=.5
	if active_weapon!=game.strength or brake!=braking:
		active_weapon=game.strength
		braking=brake
		ink.queue_redraw()
	if mode in ["metal","battle","boss"]:
		if game.prompt.get_theme_font_size("font_size")>28:
			game.prompt.add_theme_font_size_override("font_size",28)
	game.prompt.visible=not game.paused and mode!="dock"
	if game.paused: mode="paused"
	if scene_id!=game.get_instance_id() or layout!=mode:
		scene_id=game.get_instance_id()
		build(mode)
	var show_sight:bool=mode in ["boss","metal","battle"] and not game.won and (mode!="boss" or game.arc<0)
	if show_sight:
		var next:Vector2=game.camera.unproject_position(game.aim_world())-offset
		if not aiming or next.distance_squared_to(sight_point)>.2:
			sight_point=next
			ink.queue_redraw()
	if aiming!=show_sight:
		aiming=show_sight
		ink.queue_redraw()
	if trace and stick_id>=0 and mode=="race" and game.mobile_axis.length()>.4 and not has_meta("steered"):
		trace.store_line("steered %d %d" % [Time.get_ticks_msec(),Engine.get_process_frames()])
		trace.flush()
		set_meta("steered",true)
	if trace:
		var state:=mode
		if mode=="boss":
			state="tiger" if game.tiger else ("gorilla" if game.furious else "robot")
			if state=="robot": state+="-%d-%d" % [game.strength,game.pieces[0]]
		if mode=="dock":
			state+="-%d-%d-%d-%d" % [game.locker.parts,game.locker.guns,game.locker.armor,game.locker.level]
		if state!=get_meta("last_state",""):
			trace.store_line("%s %d %d" % [state,Time.get_ticks_msec(),Engine.get_process_frames()])
			trace.flush()
			set_meta("last_state",state)
	if pulse>0:
		pulse=maxf(0,pulse-dt)
		ink.queue_redraw()
	if queued and mode=="boss" and game.arc<0:
		discharge()
		repeat_timer=.19
	elif firing and mode in ["boss","battle","metal"] and not game.won:
		repeat_timer-=minf(dt,.1)
		if repeat_timer<=0:
			discharge()
			repeat_timer=.12 if mode=="metal" else .19

var sight_point:=Vector2.ZERO
var muzzle_point:=Vector2.ZERO
var aiming:=false

func report_hit(point:Vector2,result:String):
	var g=get_tree().current_scene
	if not g or layout not in ["metal","battle"]: return
	target=g.camera.unproject_position(Vector3(point.x,point.y,-3))-offset
	pulse=.31
	feedback=result
	if result=="MISS" and layout=="metal" and g.open_time<=0 and point.length()<.8:
		feedback="AIM AT ARMS"
	feedback_color=GOLD if result=="MISS" else AQUA
	ink.queue_redraw()

func discharge():
	var g=get_tree().current_scene
	if not g or g.paused or g.won: return
	pulse=.34
	muzzle_point=g.camera.unproject_position(g.ship.global_position)-offset
	target=g.camera.unproject_position(g.aim_world())-offset
	feedback_color=AQUA
	feedback=""
	ink.queue_redraw()
	if layout=="boss":
		if g.arc>=0:
			queued=true
			feedback="FIRE QUEUED"
			return
		queued=false
		var health:int=g.hp
		var armor:int=0
		for value in g.pieces: armor+=value
		if g.shoot_wave():
			feedback="WAVE CLEARED"
		else:
			g.fire()
			for value in g.pieces: armor-=value
			if g.hp<health:
				feedback="−%d  HP" % (health-g.hp)
				feedback_color=Color("88ffd7")
			elif armor>0:
				feedback="−%d  ARMOR" % armor
				feedback_color=GOLD
			elif g.tiger:
				feedback="CLIMB TO HEAD" if g.state=="dizzy" else "SHIELDED"
				feedback_color=GOLD
			else: feedback="MISS"
	else:
		g.launch_bolt()
		if layout=="metal" and g.open_time<=0 and g.aim.length()<.8:
			feedback="AIM AT ARMS"
			feedback_color=GOLD
	if trace:
		trace.store_line("shot:%s %d %d" % [layout,Time.get_ticks_msec(),Engine.get_process_frames()])
		trace.flush()

func draw_burst():
	var alpha:=clampf(pulse*4.0,0,1)
	var glow:=Color(feedback_color,alpha)
	var p:=target
	var v:=1.-pulse/.34
	if feedback!="FIRE QUEUED":
		for side in [-1,1]:
			var start:=muzzle_point+Vector2(side*41,-5)
			var end:=p+Vector2(side*4,0)
			line(start.lerp(end,minf(v*2.7,1.)),end,Color(feedback_color,alpha*.25),14)
			line(start.lerp(end,minf(v*2.7,1.)),end,glow,6)
			line(start.lerp(end,minf(v*2.7,1.)),end,Color(ICE,alpha),2)
		for i in 9:
			var dir:=Vector2.from_angle(i*TAU/9+.31)*(.48+.17*(i%5))
			var center:=p+Vector2(0,v*v*16)
			line(center+dir*(10+v*31),center+dir*(19+v*35),glow,3)
	if feedback!="":
		# Keep sustained fire feedback outside the boss silhouette.
		var label_pos:=Vector2(154-edge,213-v*12)
		plate(Rect2(label_pos-Vector2(114,22),Vector2(228,44)),NIGHT,glow,15)
		caption(feedback,label_pos,21,glow)

const ICE=Color("edf8ff")
const AQUA=Color("74edff")
const NIGHT=Color("08162bf2")
const MUTED=Color("a8c3df")
const ACCENTS=[Color("72edff"),Color("ff9668"),Color("c6a4ff"),Color("ffcd68"),Color("7aefc9")]

func caption(t:String,p:Vector2,size:int,c:=ICE):
	var extent=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size)
	ink.draw_string(font,p.round()+Vector2(-extent.x*.5,size*.34).round(),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func plate(r:Rect2,fill:Color,stroke:Color,radius:=23):
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=stroke
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.anti_aliasing=true
	ink.draw_style_box(style,r)

func line(a:Vector2,b:Vector2,c:Color,w:=4.0):
	ink.draw_line(a,b,c,w,true)

func hoop(p:Vector2,r:float,c:Color,w:=3.0):
	ink.draw_arc(p,r,0,TAU,64,c,w,true)

func badge(i:int,p:Vector2,c:Color):
	if i==0:
		hoop(p,23,c,3)
		for y in [-5,6]:
			for d in [-1,1]: line(p+Vector2(0,y-5),p+Vector2(d*10,y+3),c)
	elif i==4:
		ink.draw_circle(p+Vector2(0,-7),16,c)
		ink.draw_circle(p+Vector2(0,-7),7,NIGHT)
		for d in [-1,1]:
			for j in 3:
				var a=p+Vector2(d*(4+j*5),3-j*3)
				line(a,a+Vector2(d*(2+j*4),17-j*3),c)
	else:
		for d in [-1,1]:
			if i==3:
				ink.draw_colored_polygon(PackedVector2Array([p+Vector2(d*22,-23),p+Vector2(d*7,-11),p+Vector2(d*21,1)]),c)
			if i==2: ink.draw_circle(p+Vector2(d*19,1),8,c)
			if i==1: line(p+Vector2(0,-14),p+Vector2(0,-24),c)
		plate(Rect2(p-Vector2(19,15),Vector2(38,32)),c,c,8 if i==1 else 14)
		for d in [-1,1]:
			line(p+Vector2(d*4,0),p+Vector2(d*14,-5),NIGHT,6)
		if i==2: plate(Rect2(p+Vector2(-13,5),Vector2(26,17)),NIGHT,c,8)
		else: line(p+Vector2(-6,10),p+Vector2(6,10),NIGHT)

func render_hud():
	if layout=="dock":
		if inspect:
			var close_rect:Rect2=buttons[-1].get_rect()
			plate(close_rect,Color("06121aea"),Color("7bb4ce"),32)
			caption("‹   Hangar",close_rect.get_center(),26)
			plate(Rect2(355,605,442,60),NIGHT,Color("466578"))
			caption("Drag to rotate your ship",Vector2(576,635),23)
			return
		if hangar and not inspect:
			var ratio:=maxf(screen.x/hangar.get_width(),screen.y/hangar.get_height())
			var extent:=hangar.get_size()*ratio
			ink.draw_texture_rect(hangar,Rect2(-offset+(screen-extent)*.5,extent),false)
		var left:=-offset.x
		for i in 45:
			ink.draw_rect(Rect2(left,420+i*7,screen.x,7),Color(.015,.04,.09,minf(.98,i*.09)))
		for j in 34:
			ink.draw_rect(Rect2(left,-offset.y+j*5,screen.x,5),Color(.008,.022,.046,.88*(1.-j/34.)))
		caption("SECRET  STATION",Vector2(207,57),34)
		line(Vector2(50,93),Vector2(92,93),GOLD,4)
		caption("ORBITAL HANGAR",Vector2(211,93),20,ICE)
		plate(Rect2(450,24,659,69),Color("06101edb"),Color("7793a955"),20)
		caption(dock_info,Vector2(780,58),22,ICE)
		if note_time>0 and dock_prompt!="Pick a boss to earn parts":
			plate(Rect2(46,363,570,57),NIGHT,Color("375975"))
			caption(dock_prompt,Vector2(331,391),23,GOLD)
	elif layout=="paused":
		ink.draw_rect(Rect2(-offset,screen),Color("010a1bbc"))
		caption("Flight paused",Vector2(576,234),40)
	elif layout in ["race","battle","boss","metal"]:
		var p:=stick_origin
		ink.draw_circle(p,105,Color("08172c86"))
		hoop(p,103,Color("b6e6ff9c"),3)
		hoop(p,68,Color("90d4ff46"),2)
		for i in 4:
			var v:=Vector2.from_angle(i*PI*.5)
			for d in [-1,1]: line(p+v*94,p+v*82+v.orthogonal()*12*d,ICE,4)
		if stick_id>=0: line(p,p+thumb,Color("51dcff77"),32)
		ink.draw_circle(p+thumb,41,Color("72ebffd9") if stick_id>=0 else Color("c6ecffad"))
		hoop(p+thumb,41,ICE,2)
		hoop(p+thumb,31,Color("ffffff77"),2)
	if aiming:
		for i in 4:
			var dir:=Vector2.from_angle(i*PI*.5)
			line(sight_point+dir*10,sight_point+dir*22,NIGHT,6)
			line(sight_point+dir*11,sight_point+dir*21,AQUA,2)
		ink.draw_circle(sight_point,3,ICE)
	if pulse>0: draw_burst()
	for i in buttons.size():
		var b=buttons[i]
		var r:Rect2=b.get_rect()
		var p:=r.get_center()
		var held:=fingers.values().has(b)
		var t:String=b.text
		if held:
			r=r.grow(-3)
		if layout=="dock" and i>=5:
			var title:=("Hangar" if inspect else "3D ship") if t=="View ship" else t
			plate(r,Color("194362ee") if held else Color("071321df"),Color("7490a994"),16)
			caption(title,p,23,ICE)
		elif layout=="dock" and i<5:
			var c:Color=ACCENTS[i]
			plate(r,c if i==0 or held else Color("081222eb"),c if i==0 else Color("557389"),16)
			var tint:=NIGHT if i==0 or held else c
			badge(i,p-Vector2(0,17),tint)
			caption(t,p+Vector2(0,28),22,NIGHT if i==0 or held else ICE)
		elif t in ["FIRE","BOOST"]:
			var color:=Color("ff9761") if t=="FIRE" or braking else AQUA
			ink.draw_circle(p,94,Color("061326bb"))
			hoop(p,91,color,4)
			ink.draw_circle(p,72 if held else 80,Color(color,.95 if held else (.65 if pulse>0 else .26)))
			var fg:=NIGHT if held else ICE
			var center:=p-Vector2(0,16)
			if t=="FIRE":
				hoop(center,20,fg)
				for j in 4:
					var v:=Vector2.from_angle(j*PI*.5)
					line(center+v*13,center+v*29,fg)
				ink.draw_circle(center,4,fg)
			else: badge(0,center,fg)
			caption("BRAKE" if braking else t,p+Vector2(0,33),24,fg)
		elif t in ["1","2","3"]:
			var selected:bool=active_weapon==[1,5,10][int(t)-1]
			ink.draw_circle(p,43,AQUA if selected else Color("081830cc"))
			hoop(p,43,ICE if selected else Color("86bbcf99"),2)
			caption(t,p,32,NIGHT if selected else ICE)
		else:
			var primary:=t in ["RESUME","REPLAY","LAUNCH"]
			var fill:=AQUA if primary or held else Color("0a1b32e8")
			var fg:=NIGHT if primary or held else ICE
			plate(r,fill,Color("47627e"),int(r.size.y*.5))
			if t=="PAUSE":
				for d in [-1,1]: line(p+Vector2(d*9,-15),p+Vector2(d*9,15),fg,9)
			elif t.begins_with("Orbit"):
				var d:float=-1 if t=="Orbit L" else 1
				ink.draw_arc(p,23,-2.6,-.54,22,fg,4,true)
				line(p+Vector2(21*d,-10),p+Vector2(8*d,-11),fg)
				line(p+Vector2(21*d,-10),p+Vector2(22*d,-24),fg)
				caption("Orbit",p+Vector2(0,11),20,fg)
			else: caption(t,p,27 if primary else 22,fg)
