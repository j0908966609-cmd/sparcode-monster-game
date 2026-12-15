extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	root.size = Vector2i(1280, 800)
	var g = load("res://main.tscn").instantiate()
	g.save_path = "user://_town_v8_reference.cfg"
	g.tips.keep = false
	root.add_child(g)
	for i in 4:
		await process_frame
	g.settings.sfx = 0
	g.settings.music = 0
	g.start_run()
	for i in 100:
		await process_frame
	await RenderingServer.frame_post_draw
	var path = ProjectSettings.globalize_path("res://art_drafts/town_hub_v8_2026-12-15/reference/battle.png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var result = root.get_texture().get_image().save_png(path)
	print("Battle reference captured: ", result, " ", path)
	quit(result)
