extends SceneTree
## Each source symbol is one native pixel. Only previews are enlarged.

func _initialize():
	var folder: String = get_script().resource_path.get_base_dir() + "/"
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder + "sprites.json"))
	var palette := {}
	for key: String in data.palette:
		palette[key] = Color(data.palette[key])
	var sprites: Array[Image] = []
	var atlas := Image.create(112, 16, false, Image.FORMAT_RGBA8)
	atlas.fill(Color.TRANSPARENT)
	for i in range(data.sprites.size()):
		var spec: Dictionary = data.sprites[i]
		assert(spec.rows.size() == 16)
		var sprite := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in range(16):
			assert(spec.rows[y].length() == 16)
			for x in range(16):
				sprite.set_pixel(x, y, palette[spec.rows[y][x]])
		assert(sprite.save_png(folder + spec.id + "-16.png") == OK)
		atlas.blit_rect(sprite, Rect2i(0, 0, 16, 16), Vector2i(i * 16, 0))
		sprites.append(sprite)
	assert(atlas.save_png(folder + "blackwind-front-atlas-16.png") == OK)
	var reference := Image.load_from_file(folder + "wukong-reference.png").get_region(Rect2i(0, 0, 16, 16))
	sprites.push_front(reference)
	var preview := Image.create(1024, 640, false, Image.FORMAT_RGBA8)
	preview.fill(Color("080a0b"))
	for i in range(sprites.size()):
		var x := (i % 4) * 256
		var y := floori(i / 4.0) * 320
		preview.fill_rect(Rect2i(x + 8, y + 8, 240, 304), Color("101b1b"))
		var large: Image = sprites[i].duplicate()
		large.resize(192, 192, Image.INTERPOLATE_NEAREST)
		preview.blend_rect(large, Rect2i(0, 0, 192, 192), Vector2i(x + 32, y + 24))
		var small: Image = sprites[i].duplicate()
		small.resize(64, 64, Image.INTERPOLATE_NEAREST)
		preview.blend_rect(small, Rect2i(0, 0, 64, 64), Vector2i(x + 96, y + 232))
	assert(preview.save_png(folder + "blackwind-front-preview.png") == OK)
	print("Rendered 7 hand-authored 16x16 sprites, atlas, and nearest-neighbor previews.")
	quit()
