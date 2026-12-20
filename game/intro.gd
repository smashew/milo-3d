extends Node2D

# Draw in a centred 1280 by 720 stage. The sky extends into wider phones.
const NAVY:=Color("081339")
const CREAM:=Color("fff9dd")
const GOLD:=Color("ffce38")
const AQUA:=Color("54f1ed")
const RED:=Color("ff6251")
const LENGTH:=3.85
var t:=0.
var leaving:=false
var stars:Array[Vector3]=[]
var halo:=GradientTexture2D.new()
var music:=AudioStreamPlayer.new()

func _ready():
	fit_stage()
	get_viewport().size_changed.connect(fit_stage)
	var rng:=RandomNumberGenerator.new()
	rng.seed=732
	for i in 120:
		stars.append(Vector3(rng.randf_range(-960,960),rng.randf_range(-450,450),rng.randf_range(.65,2.5)))
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.fill_from=Vector2(.5,.5)
	halo.fill_to=Vector2(1,.5)
	halo.width=512
	halo.height=512
	halo.gradient=Gradient.new()
	halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	add_child(music)
	music.stream=signature()
	music.play()

# A short original rising bell phrase, with a soft fifth on the star landing.
func signature() -> AudioStreamWAV:
	var sample:=AudioStreamWAV.new()
	sample.mix_rate=22050
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	var pcm:=PackedByteArray()
	pcm.resize(2*sample.mix_rate*3)
	for note in [Vector2(.28,392),Vector2(.44,494),Vector2(.60,587),Vector2(.76,784),Vector2(1.42,523.25),Vector2(1.50,1046.5),Vector2(1.58,1568)]:
		for i in 19845:
			var age:=i/22050.
			var a:float=age*TAU*note.y
			var amp:=minf(1,age*70)*exp(-age*6.5)
			var k:=(int(note.x*22050)+i)*2
			pcm.encode_s16(k,pcm.decode_s16(k)+int(3400*amp*(sin(a)+.18*sin(a*2.01))))
	sample.data=pcm
	return sample

func _input(event):
	if (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		get_viewport().set_input_as_handled()
		finish()

func finish():
	if leaving: return
	leaving=true
	get_tree().change_scene_to_file("res://dock.tscn")

func _process(dt):
	t+=dt
	if t>=LENGTH: finish()
	else: queue_redraw()

func glow(p:Vector2,r:Vector2,c:Color):
	draw_texture_rect(halo,Rect2(p-r,r*2),false,c)

func spark(p:Vector2,r:float,c:Color):
	if r<1.: return
	var points:=PackedVector2Array()
	for j in 8:
		points.append(p+Vector2.from_angle(j*PI/4)*(r if j%2==0 else r*.27))
	draw_colored_polygon(points,c)

func star(p:Vector2,r:float,c:Color,spin:float):
	if r<1.: return
	var points:=PackedVector2Array()
	for j in 10:
		points.append(p+Vector2.from_angle(j*PI/5-PI*.5+spin)*(r if j%2==0 else r*.57))
	draw_colored_polygon(points,c)
	

func stroke(path:PackedVector2Array,width:float,c:Color,dy:=0.):
	for i in path.size(): path[i].y+=dy
	for i in path.size()-1: draw_line(path[i],path[i+1],c,width,true)
	for v in path: draw_circle(v,width*.5,c,true,-1,true)

func letter(index:int):
	var u:=clampf((t-.22-.16*index)/.49,0,1)
	if u<.01: return
	var s:=1.+2.6*pow(u-1,3)+1.6*pow(u-1,2)
	var x:float=[-207,-34,68,213][index]
	var y:float=[-22,13,-24,11][index]
	var col:Color=[GOLD,AQUA,RED,Color("60baff")][index]
	draw_set_transform(Vector2(x,y+80*(1-u)),(1-u)*(-.2 if index%2 else .17),Vector2.ONE*s)
	var path:PackedVector2Array=[
		PackedVector2Array([Vector2(-90,76),Vector2(-80,-76),Vector2(0,21),Vector2(80,-76),Vector2(90,76)]),
		PackedVector2Array([Vector2(0,-30),Vector2(0,41)]),
		PackedVector2Array([Vector2(0,-81),Vector2(0,78)]),
		PackedVector2Array()][index]
	var depth:Color=[Color("e57722"),Color("0997be"),Color("c82e58"),Color("3652c9")][index]
	for layer in 4:
		var w:float=[78,65,65,55][layer]
		var offset:float=[8,13,0,1][layer]
		var paint:Color=[NAVY,depth,col.lightened(.52),col][layer]
		if index==3: draw_arc(Vector2(0,offset),54,0,TAU,72,paint,w,true)
		else: stroke(path.duplicate(),w,paint,offset)
	if index==3:
		draw_set_transform(Vector2(x,y+80*(1-u)),-.35,Vector2.ONE*s)
		var ring:=PackedVector2Array()
		for j in 41:
			var a:float=-.7+j*(PI+1.4)/40.
			ring.append(Vector2(112*cos(a),22*sin(a)))
		draw_polyline(ring,NAVY,16,true)
		draw_polyline(ring,CREAM,9,true)
		draw_circle(ring[7],9,GOLD)
	else:
		draw_arc(path[1 if index==0 else 0],21,3.48,4.64,12,Color("ffffffbb"),6,true)

func rocket_pos(time:float) -> Vector2:
	var u:=1.-pow(1.-clampf(time/1.52,0,1),2)
	return Vector2(lerpf(-950,365,u),-105-66*sin(u*PI*2.4)+8*sin(time*4))

func rocket():
	var p:=rocket_pos(t)
	for j in range(36,0,-1):
		var u:=j/36.
		var at:=rocket_pos(t-j*.013)
		var width:=(1-u)*10
		draw_circle(at-Vector2(40,0),width,Color(AQUA,(1-u)*.58))
	draw_set_transform(p,-.38+.09*sin(t*4),Vector2.ONE*1.04)
	glow(Vector2(-65,0),Vector2(91,59),Color("ff921c70"))
	for side in [-1,1]:
		var fin:=PackedVector2Array([Vector2(-12,side*24),Vector2(-56,side*54),Vector2(-45,side*19)])
		draw_colored_polygon(fin,RED)
	var flame:=88+9*sin(t*41)
	draw_colored_polygon(PackedVector2Array([Vector2(-43,-16),Vector2(-flame,0),Vector2(-43,16)]),Color("ff862b"))
	draw_colored_polygon(PackedVector2Array([Vector2(-46,-10),Vector2(-flame*.86,0),Vector2(-46,10)]),CREAM)
	draw_rect(Rect2(-52,-21,19,42),Color("6984b6"))
	draw_rect(Rect2(-52,-19,6,38),AQUA)
	var hull:=PackedVector2Array()
	for i in 41:
		var a:=TAU*i/41
		hull.append(Vector2(9+59*cos(a),35*sin(a)*(1.-.29*cos(a))))
	draw_colored_polygon(hull,Color("b3d4ed"))
	for i in hull.size(): hull[i].y=hull[i].y*.86-4
	draw_colored_polygon(hull,CREAM)
	draw_colored_polygon(PackedVector2Array([Vector2(39,-26),Vector2(55,-18),Vector2(66,-9),Vector2(70,0),Vector2(66,9),Vector2(55,18),Vector2(39,26)]),RED)
	draw_rect(Rect2(-37,-26,7,52),RED)
	draw_circle(Vector2(4,0),25,Color("3874a9"))
	draw_circle(Vector2(4,0),21,NAVY)
	for side in [-1,1]:
		var eye:=Vector2(4+side*9,-3)
		if side==1 and absf(t-2.26)<.11: draw_line(eye-Vector2(4,0),eye+Vector2(4,0),AQUA,3,true)
		else: draw_circle(eye,3.6,AQUA)
	draw_arc(Vector2(4,4),7,.22,PI-.22,16,Color.WHITE,2.6,true)

func fit_stage():
	var size:=get_viewport_rect().size
	var zoom:=minf(size.x/1280.,size.y/720.)
	# Use the node transform for the stage so individual shapes can animate locally.
	position=size*.5
	scale=Vector2.ONE*zoom
	queue_redraw()

func _draw():
	draw_rect(Rect2(-1600,-1200,3200,2400),Color("060e2a"))
	glow(Vector2(-180,0),Vector2(850,590),Color("203c87bd"))
	glow(Vector2(360,30),Vector2(660,480),Color("58288970"))
	for v in stars:
		var f:=.62+.35*sin(t*2.5+v.x)
		draw_circle(Vector2(v.x,v.y),v.z,Color(.8,.93,1,f))
	for v in [Vector2(-381,-156),Vector2(-337,97),Vector2(361,76),Vector2(139,-179),Vector2(-203,209),Vector2(284,184)]:
		spark(v,11+6*sin(v.x+t*4),GOLD if v.y>0 else AQUA)
	for i in 4: letter(i)
	draw_set_transform(Vector2.ZERO)
	var rise:=smoothstep(.94,1.36,t)
	var font:=ThemeDB.fallback_font
	var word:="productions"
	for i in word.length():
		var w:=font.get_string_size(word[i],HORIZONTAL_ALIGNMENT_LEFT,-1,52).x
		draw_string(font,Vector2((i-5)*45-w*.5,177+22*(1-rise)),word[i],HORIZONTAL_ALIGNMENT_LEFT,-1,52,Color(CREAM,rise))
	rocket()
	draw_set_transform(Vector2.ZERO)
	if t>.84:
		var u:=clampf((t-.84)/.65,0,1)
		var p:=Vector2(lerpf(rocket_pos(.84).x,-34,u),lerpf(rocket_pos(.84).y,-87,u)-146*sin(PI*u))
		var r:=39*smoothstep(0,.19,u)+7*sin(PI*clampf((t-1.49)*3.4,0,1))
		var spin:=TAU*u+.11*sin(t*4)
		glow(p,Vector2.ONE*r*2,Color("ffbf312e"))
		star(p+Vector2.DOWN*6,r+4,NAVY,spin)
		star(p+Vector2.DOWN*5,r,Color("ec8322"),spin)
		star(p,r,GOLD,spin)
		spark(p+Vector2(-6,-6),8*u,CREAM)
		var pop:=clampf((t-1.48)/.52,0,1)
		if pop>0 and pop<1:
			for j in 7: spark(p+Vector2.from_angle(j*TAU/7)*(42+pop*61),8*sin(pop*PI),CREAM)
	var shade:=maxf(1.-smoothstep(0,.22,t),smoothstep(LENGTH-.28,LENGTH,t))
	if shade>0: draw_rect(Rect2(-1600,-1200,3200,2400),Color(.017,.037,.09,shade))
