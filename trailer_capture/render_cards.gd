# Renders transparent 1920x1080 cartoon title/name/callout PNG cards using a 1920x1080 SubViewport
extends SceneTree

const CARDS := {
	"card_colin": {"title": "COLIN NEILENS", "sub": "Playable Hero  •  Red Comet Driver", "pos": "bottom_left"},
	"card_hansel": {"title": "HANSEL IP", "sub": "Cloud Nine Mall  •  Dept. of Going Up", "pos": "bottom_left"},
	"card_andrew": {"title": "ANDREW CLEMENTS", "sub": "Clipboard Enforcer  •  Bus Playlist Rebel", "pos": "bottom_left"},
	"card_zeke": {"title": "ZEKE ARANY-LUCAS", "sub": "The Cache Bar  •  Raincheck TV Host", "pos": "bottom_left"},
	"call_drive": {"title": "ARCADE DRIVING", "sub": "", "pos": "top_right"},
	"call_bus": {"title": "SCHOOL BUS RUNS", "sub": "", "pos": "top_right"},
	"call_escalator": {"title": "30M ESCALATOR", "sub": "", "pos": "top_right"},
	"call_chase": {"title": "DODGE ENFORCEMENT", "sub": "", "pos": "top_right"},
	"title_main": {"title": "REDMOND RUNAROUND", "sub": "DRIVING  •  MISSIONS  •  CHAOS", "pos": "center"},
}

func _initialize() -> void:
	call_deferred("_render_all")

func _render_all() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/cards"))

	for id in CARDS:
		var spec: Dictionary = CARDS[id]
		var svp := SubViewport.new()
		svp.size = Vector2i(1920, 1080)
		svp.transparent_bg = true
		svp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(svp)

		var root_ctrl := Control.new()
		root_ctrl.size = Vector2(1920, 1080)
		svp.add_child(root_ctrl)

		var panel := PanelContainer.new()
		var box := StyleBoxFlat.new()
		box.bg_color = Color("241c36f0") if spec.pos == "center" else Color("fff6dfee")
		box.border_color = Color("ffbd31") if spec.pos == "center" else Color("241c36")
		box.set_border_width_all(6)
		box.set_corner_radius_all(22)
		box.content_margin_left = 36
		box.content_margin_right = 36
		box.content_margin_top = 18
		box.content_margin_bottom = 18
		box.shadow_color = Color("241c3688")
		box.shadow_size = 10
		box.shadow_offset = Vector2(5, 6)
		panel.add_theme_stylebox_override("panel", box)
		root_ctrl.add_child(panel)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		panel.add_child(vbox)

		var title := Label.new()
		title.text = spec.title
		title.add_theme_font_size_override("font_size", 88 if spec.pos == "center" else 54)
		title.add_theme_color_override("font_color", Color("ffbd31"))
		title.add_theme_color_override("font_outline_color", Color("241c36"))
		title.add_theme_constant_override("outline_size", 14 if spec.pos == "center" else 10)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if spec.pos == "center" else HORIZONTAL_ALIGNMENT_LEFT
		vbox.add_child(title)

		if spec.sub != "":
			var sub := Label.new()
			sub.text = spec.sub
			sub.add_theme_font_size_override("font_size", 30 if spec.pos == "center" else 24)
			sub.add_theme_color_override("font_color", Color("fff6df") if spec.pos == "center" else Color("241c36"))
			sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if spec.pos == "center" else HORIZONTAL_ALIGNMENT_LEFT
			vbox.add_child(sub)

		await process_frame
		if spec.pos == "center":
			panel.position = Vector2((1920.0 - panel.size.x) * 0.5, (1080.0 - panel.size.y) * 0.48)
		elif spec.pos == "top_right":
			panel.position = Vector2(1920.0 - panel.size.x - 64.0, 56.0)
		else:
			panel.position = Vector2(64.0, 1080.0 - panel.size.y - 64.0)

		await process_frame
		await RenderingServer.frame_post_draw
		var img := svp.get_texture().get_image()
		img.save_png("res://build/cards/%s.png" % id)
		svp.queue_free()
		await process_frame

	print("Rendered %d 1920x1080 cards" % CARDS.size())
	quit()
