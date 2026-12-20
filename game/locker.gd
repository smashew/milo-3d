extends RefCounted
var SAVE := "user://hangar.cfg" if not OS.has_feature("editor") else "user://station-test.cfg"
var parts := 0
var guns := 0
var armor := 0
var level := 0
var guards := 0
var color := "62f5ff"
var source := ""
var gear := Node3D.new()
var host

func mount(game):
	host=game
	if game.software_sim and OS.get_environment("STATION_UI_TEST")=="1": SAVE="user://controls-test.cfg"
	var data:=ConfigFile.new()
	if data.load(SAVE)==OK:
		for key in ["parts","guns","armor","level","color","source"]:
			set(key,data.get_value("ship",key,get(key)))
	game.ship.add_child(gear)
	guards=armor+level
	refresh()

func save():
	var data:=ConfigFile.new()
	for key in ["parts","guns","armor","level","color","source"]:
		data.set_value("ship",key,get(key))
	data.save(SAVE)

func reward(boss:String):
	source=boss
	parts+=3
	guns+=1
	color={"Robot":"57e7ff","Tiger":"ff7521","Gorilla":"bf87ff","Octopus":"ffbf36"}[boss]
	save()
	refresh()

func convert():
	if guns>0:
		guns-=1
		armor+=1
		commit()

func restore():
	if armor>0:
		armor-=1
		guns+=1
		commit()

func upgrade():
	if parts>=3:
		parts-=3
		level+=1
		commit()

func commit():
	guards=armor+level
	save()
	refresh()
	host.chime(580)

func block():
	if guards<=0: return false
	guards-=1
	host.flash=.65
	host.prompt.text="Armor blocked it!"
	host.chime(320)
	return true

func refresh():
	for item in gear.get_children():
		gear.remove_child(item)
		item.queue_free()
	var glow=host.paint(color,1.6)
	var metal=host.paint("526784")
	for side in [-1,1]:
		var x:=float(side)
		for i in mini(guns,3):
			var pos:=Vector3(x*(1.4+i*.34),.21,.08+i*.25)
			host.box(gear,pos,Vector3(.26,.28,1.65),metal)
			host.box(gear,pos+Vector3(0,0,-.86),Vector3(.2,.18,.14),glow)
		for j in mini(armor,4):
			host.box(gear,Vector3(x*1.35,.24,.03+.28*j),Vector3(1.9,.15,.27),glow if j%2==0 else metal).rotation.y=-.45*x
		if level>0:
			var joint=Vector3(2.59*x,.28,.6)
			host.orb(gear,joint,.38,metal)
			host.box(gear,joint+Vector3(.31*x,.01,-.43),Vector3(.54,.68,1.36),metal)
			for k in 3:
				host.box(gear,joint+Vector3(.31*x,.37,-.81+k*.3),Vector3(.44,.06,.14),glow)
			for k in mini(level,4):
				host.box(gear,joint+Vector3(.3*x,.18*k-.3,-1.37),Vector3(.34,.13,.74),glow)
