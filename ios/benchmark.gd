# Appended only to a disposable simulator pack. Use a fixed camera and
# simulation step so a slower renderer sees the same attack poses.
func measure():
	await get_tree().process_frame
	var log_file=FileAccess.open("user://bench.txt",FileAccess.WRITE)
	for cycle in 2:
		for title in ["ship","robot","gorilla","tiger","octopus","race"]:
			var path="flight"
			match title:
				"ship": path="dock"
				"octopus": path="octo"
				"race": path="race"
				_: get_tree().root.set_meta("launch",{"robot":KEY_1,"gorilla":KEY_G,"tiger":KEY_T}[title])
			get_tree().change_scene_to_file("res://"+path+".tscn")
			await get_tree().scene_changed
			var g=get_tree().current_scene
			g.set_process(false)
			if title=="ship":
				inspect=true
				g.visible=true
				if g.has_method("start_inspection"): g.start_inspection()
				ink.queue_redraw()
			if title=="race": g.started=true
			for i in 38: g._process(.04)
			await get_tree().create_timer(1.5).timeout
			var samples=[]
			var start=Time.get_ticks_usec()
			var last=start
			while last-start<3500000:
				g._process(.01667)
				await get_tree().process_frame
				var now=Time.get_ticks_usec()
				samples.append((now-last)/1000.)
				last=now
			samples.sort()
			log_file.store_line("%d %s %.1f %.1f %d %d" % [cycle,title,1e6*samples.size()/(last-start),samples[int(samples.size()*.95)],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
			log_file.flush()
	log_file.store_line("done")
	log_file.close()
