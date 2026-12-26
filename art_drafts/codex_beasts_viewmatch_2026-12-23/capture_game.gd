extends SceneTree
# Render the actual main.tscn with the normal camera/art, using an isolated save.
# godot --path . -s art_drafts/codex_beasts_viewmatch_2026-12-23/capture_game.gd

var game: Node
const Sprites := preload("res://view/sprites.gd")

class RoadGuide extends Node2D:
	var center: Vector2
	func _draw() -> void:
		var begin := center + Vector2(-650, 76)
		var end := center + Vector2(-150, 76)
		draw_line(begin, end, Color("66ffff"), 3)
		draw_line(end, end + Vector2(-24, -12), Color("66ffff"), 3)
		draw_line(end, end + Vector2(-24, 12), Color("66ffff"), 3)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.size = Vector2i(1280, 800)
	game = load("res://main.tscn").instantiate()
	game.save_path = "user://_beast_view_reference.cfg"
	game.tips.keep = false
	root.add_child(game)
	for i in 4:
		await process_frame
	game.start_run()
	for i in 60:
		await process_frame
	game.set_process(false)
	if OS.get_cmdline_user_args().has("sample"):
		# Preview-only RAM override. No production texture or game source changes.
		var empty := Image.create(48, 48, false, Image.FORMAT_RGBA8)
		empty.fill(Color.TRANSPARENT)
		Sprites.textures["horse"] = ImageTexture.create_from_image(empty)
		var candidate := Sprite2D.new()
		candidate.texture = ImageTexture.create_from_image(Image.load_from_file("res://art_drafts/codex_beasts_viewmatch_2026-12-23/sample/pixel/beast_mammoth.png"))
		candidate.centered = false
		candidate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		candidate.position = game.sim.beast + Vector2(515, -62)
		candidate.z_index = 2
		game.add_child(candidate)
		game.camera.position = game.sim.beast + Vector2(260, 30)
		game.camera.zoom = Vector2.ONE
		game.camera.force_update_scroll()
		game.main_menu.visible = false
		var layer := CanvasLayer.new()
		layer.layer = 20
		game.add_child(layer)
		var note := Label.new()
		note.text = "單隻視角樣本｜僅供方向驗收，尚未接入遊戲"
		note.position = Vector2(20, 245)
		note.add_theme_font_size_override("font_size", 20)
		note.add_theme_color_override("font_color", Color("fff3cf"))
		note.add_theme_color_override("font_outline_color", Color("18131e"))
		note.add_theme_constant_override("outline_size", 8)
		layer.add_child(note)
		game.queue_redraw()
	if OS.get_cmdline_user_args().has("guide"):
		var guide := RoadGuide.new()
		guide.center = game.sim.beast
		guide.z_index = 100
		game.add_child(guide)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var captured_size := image.get_size()
	var path := "res://art_drafts/codex_beasts_viewmatch_2026-12-23/reference/game_actual.png"
	if OS.get_cmdline_user_args().has("guide"):
		path = path.replace("game_actual.png", "game_road_guide.png")
	if OS.get_cmdline_user_args().has("sample"):
		path = "res://art_drafts/codex_beasts_viewmatch_2026-12-23/sample/preview/in_scene.png"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := image.save_png(path)
	if OS.get_cmdline_user_args().has("sample"):
		image.resize(1280, 800, Image.INTERPOLATE_NEAREST)
		image.save_png(path.replace("in_scene.png", "in_scene_1280.png"))
	print("ACTUAL_GAME_CAPTURE ", captured_size, " ", path, " error=", err)
	quit(err)
