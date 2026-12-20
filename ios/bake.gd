# Bake the existing procedural sky once for the simulator's CPU renderer.
extends SceneTree
func _initialize():
	call_deferred("render")
func render():
	var view:=SubViewport.new()
	view.size=Vector2i(1600,800)
	root.add_child(view)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var sky:=ColorRect.new()
	sky.size=view.size
	var mat:=ShaderMaterial.new()
	mat.shader=load("res://orbit.gdshader")
	sky.material=mat
	view.add_child(sky)
	for frame in 4: await RenderingServer.frame_post_draw
	var img:=view.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	quit(img.save_png(OS.get_cmdline_user_args()[0]))
