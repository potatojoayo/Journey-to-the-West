class_name RoomDesign
extends "res://scripts/room.gd"
## 방 디자인 보기: 캐릭터·전투 없이 기호 타일과 나무만으로 방 하나를 채운다(그림 스타일 시안을 이어받음).
## - 방 짓기는 room.gd 그대로(프로토타입 M6 산기슭 숲: 나무 무리·연못·바위·문 안쪽 비우기, 둘레 숲과 문 밖 숲길)
## - 그 위에 흙길(첫 문에서 다른 문으로 가는 가장 짧은 길 + 문 밖 숲길을 잡음으로 넓힘, 물 둘레 한 칸 제외)과 석등
## - 그림은 인덱스 색(회색 8단계 = 팔레트 번호. art/glyph_kit.py → godot/art/glyph/tiles.png). 방 전체에 palette.gdshader를 씌워
##   번호를 장면 팔레트 8색으로 바꾼다: 0 바탕·1 짙은 그늘·2 그늘 쪽 색·3 빛 받는 쪽 색·4 밝은 빛·5 땅·길·6 강조·7 강조2
## - 나무는 한 칸 폭 두 칸 높이(위 칸으로 솟아 숲이 겹친다), 한 줄 건너 칠한 줄무늬, 빛 받는 왼쪽과 그늘 오른쪽이 다른 색
## 조작: 방향키·WASD 화면 옮기기, 마우스 휠·Z 확대/전체(전체 보기는 도트 하나가 화면 한 점), R 다음 방, Shift+R 이전 방,
##   P 팔레트(산기슭 숲·달밤·요괴 굴), L 어둠과 석등 빛

const GL := "res://art/glyph/"
## 팔레트 8칸: 바탕 · 짙은 그늘 · 그늘 쪽 · 빛 쪽 · 밝은 빛 · 땅·길 · 강조 · 강조2(금빛)
const PALETTES := [
	{name = "산기슭 숲", c = ["080a0b", "12302e", "2c8a86", "9bd34f", "eef3dc", "b0703a", "e24b3b", "f4c64e"]},
	{name = "달밤", c = ["08070f", "1d1840", "4a43a8", "8fb3ff", "eef0ff", "8a4fb0", "ff5a7a", "ffd36a"]},
	{name = "요괴 굴", c = ["0d0807", "351d18", "7a3a2c", "d0884a", "f6e2c8", "5a6a78", "5fd3c9", "ffe07a"]},
]
const K := 2                  # 도트 → 화면 픽셀(칸 32 = 도트 16)
const NIGHT := Color(0.46, 0.46, 0.5)
const PAN_SPEED := 420.0
const ZOOMS := [1.0, 0.5]     # 0.5면 방 전체가 거의 다 보이고 도트 하나가 화면 한 점

var pal_i := 0
var mat: ShaderMaterial
var dirt := {}                # 칸 → 흙길
var pond := {}                # 칸 → 물
var night: CanvasModulate
var light_tex: GradientTexture2D
var info: Label
var zoom_i := 1


static func cell_hash(x: int, y: int, salt: int) -> int:
	var n := (x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func ix(i: int, a := 1.0) -> Color:
	var v := i / 7.0
	return Color(v, v, v, a)


func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = load(GL + "palette.gdshader")
	material = mat
	get_tree().node_added.connect(_inherit_palette)
	light_tex = GradientTexture2D.new()
	light_tex.width = 256
	light_tex.height = 256
	light_tex.fill = GradientTexture2D.FILL_RADIAL
	light_tex.fill_from = Vector2(0.5, 0.5)
	light_tex.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.55, Color(1, 1, 1, 0.75))
	light_tex.gradient = g
	_build_hud()
	super()               # room.gd: 방 짓기 → 그림 데이터 → 땅 → 나무·바위 → (손오공 대신) 카메라
	_place_lanterns()
	night = CanvasModulate.new()
	night.color = NIGHT
	night.visible = false
	add_child(night)
	_apply_palette()
	set_zoom(1)


## 방 아래 그림은 모두 방의 팔레트 셰이더를 물려받는다(화면 위 글은 CanvasLayer라 빠진다)
func _inherit_palette(n: Node) -> void:
	if n is CanvasItem and is_ancestor_of(n) and (n as CanvasItem).get_canvas_layer_node() == null:
		(n as CanvasItem).use_parent_material = true


func pcol(i: int) -> Color:
	return Color(PALETTES[pal_i].c[i])


func _apply_palette() -> void:
	for i in 8:
		mat.set_shader_parameter("c%d" % i, pcol(i))
	RenderingServer.set_default_clear_color(pcol(0))
	_update_info()


func cycle_palette() -> void:
	pal_i = (pal_i + 1) % PALETTES.size()
	_apply_palette()


# ---------- 다시 짓기 ----------
## 같은 자리에서 다른 방(seed)으로 다시 짓는다
func regenerate(seed_: int) -> void:
	room_seed = seed_
	for c in get_children():
		if not (c is CanvasLayer):
			remove_child(c)
			c.queue_free()
	t = PackedByteArray()
	dark.clear()
	water.clear()
	border_trees.clear()
	dirt.clear()
	pond.clear()
	rng.seed = room_seed
	_gen_room()
	_build_visual_data()
	_build_ground()
	_build_props()
	_spawn_player(door_in(doors[1] if doors.size() > 1 else doors[0]))
	_place_lanterns()
	night = CanvasModulate.new()
	night.color = NIGHT
	night.visible = false
	add_child(night)
	set_zoom(zoom_i)
	_update_info()


# ---------- 그림 데이터: 둘레 숲(room.gd), 물, 흙길 ----------
func _build_visual_data() -> void:
	super()
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == WATER:
				pond[Vector2i(x, y)] = true
	var a := door_in(doors[0])
	var path := {}
	for d in doors:
		for c in _floor_path(a, door_in(d)):
			path[c] = true
		for i in BORDER + 1:   # 문에서 바깥 숲길로 이어진다
			path[door_at(d) + D4[d] * i] = true
	var nz := FastNoiseLite.new()
	nz.seed = room_seed + 11
	nz.frequency = 0.25
	for c in path:
		dirt[c] = true
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n: Vector2i = c + Vector2i(dx, dy)
				if nz.get_noise_2d(n.x, n.y) > (0.0 if dx == 0 or dy == 0 else 0.35):
					dirt[n] = true
	for c in dirt.keys():
		if not _dirt_ok(c):
			dirt.erase(c)


func near_water(c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if pond.has(c + Vector2i(dx, dy)):
				return true
	return false


func _dirt_ok(c: Vector2i) -> bool:
	if near_water(c):
		return false
	return at(c) == FLOOR if in_map(c) else not border_trees.has(c)


## 빈 땅으로 가장 짧은 길(물가 한 칸은 되도록 피한다). 없으면 걸을 수 있는 칸으로
func _floor_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	for strict in [true, false]:
		var prev := {a: a}
		var q: Array[Vector2i] = [a]
		while not q.is_empty():
			var c: Vector2i = q.pop_front()
			if c == b:
				var out: Array[Vector2i] = []
				while c != a:
					out.append(c)
					c = prev[c]
				out.append(a)
				return out
			for d in D4:
				var n: Vector2i = c + d
				if prev.has(n) or not walkable(n):
					continue
				if strict and (at(n) != FLOOR or near_water(n)):
					continue
				prev[n] = c
				q.append(n)
	return []


# ---------- 땅·나무·석등 ----------
func _build_ground() -> void:
	var g := GlyphGround.new()
	g.room = self
	g.tex = load(GL + "tiles.png")
	add_child(g)


func _glyph(region: Rect2, at_cell: Vector2i, offset := Vector2(-8, -15)) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(GL + "tiles.png")
	s.centered = false
	s.region_enabled = true
	s.region_rect = region
	s.scale = Vector2(K, K)
	s.offset = offset
	s.position = foot(at_cell)
	world.add_child(s)
	return s


func _build_props() -> void:
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 7 + 1
	var cells: Array[Vector2i] = border_trees.duplicate()
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == TREE or at(Vector2i(x, y)) == ROCK:
				cells.append(Vector2i(x, y))
	for p in cells:
		if in_map(p) and at(p) == ROCK:
			_glyph(Rect2(Vector2(0 if pr.randf() < 0.75 else 1, 5) * 16, Vector2(16, 16)), p)
		elif in_map(p) and pr.randf() < 0.15:
			_glyph(Rect2(Vector2(2, 5) * 16, Vector2(16, 16)), p)
		else:
			# 나무(16×32, 위 칸으로 솟는다): 큰 전나무·중간·작은 둘·잎나무. 도트 단위로 조금 흔들어 줄 서 보이지 않게.
			# 빛이 늘 왼쪽에서 오므로 좌우는 뒤집지 않는다
			var s := _glyph(Rect2(Vector2(pr.randi_range(0, 3) * 16, 48), Vector2(16, 32)), p, Vector2(-8, -31))
			s.position += Vector2(pr.randi_range(-2, 2), pr.randi_range(-2, 0)) * K


## 손오공 대신 자유 카메라
func _spawn_player(_at_cell: Vector2i) -> void:
	player = null
	camera = Camera2D.new()
	camera.position = Vector2(MW, MH) * CS / 2.0
	add_child(camera)
	camera.make_current()


## 흙길 옆 빈 땅에 석등 셋(어둠을 켜면 따뜻한 빛)
func _place_lanterns() -> void:
	var spots: Array = []
	for c in dirt:
		if not in_map(c):
			continue
		for d in D4:
			var n: Vector2i = c + d
			if in_map(n) and at(n) == FLOOR and not dirt.has(n) and not spots.has(n):
				spots.append(n)
	var taken: Array = []
	for i in range(0, spots.size(), maxi(1, spots.size() / 4)):
		var n: Vector2i = spots[i]
		if taken.any(func(o): return absi(o.x - n.x) + absi(o.y - n.y) < 8):
			continue
		taken.append(n)
		var s := _glyph(Rect2(Vector2(4, 5) * 16, Vector2(16, 16)), n)
		var l := PointLight2D.new()
		l.texture = light_tex
		l.texture_scale = 2.8 * CS * 2.0 / 256.0
		l.color = Color(1.0, 0.85, 0.55)
		l.energy = 0.6
		l.position = Vector2(0, -10)
		s.add_child(l)
		if taken.size() >= 3:
			break


# ---------- 조작 ----------
func set_zoom(i: int) -> void:
	zoom_i = clampi(i, 0, ZOOMS.size() - 1)
	camera.zoom = Vector2.ONE * ZOOMS[zoom_i]
	if zoom_i == ZOOMS.size() - 1:
		camera.position = Vector2(MW, MH) * CS / 2.0   # 전체 보기는 방 가운데
	_update_info()


func _process(delta: float) -> void:
	if camera == null:
		return
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A):
		v.x -= 1
	if Input.is_key_pressed(KEY_D):
		v.x += 1
	if Input.is_key_pressed(KEY_W):
		v.y -= 1
	if Input.is_key_pressed(KEY_S):
		v.y += 1
	if v != Vector2.ZERO:
		var lo := Vector2(-BORDER, -BORDER) * CS
		var hi := Vector2(MW + BORDER, MH + BORDER) * CS
		camera.position = (camera.position + v.limit_length(1.0) * PAN_SPEED * delta / camera.zoom.x).clamp(lo, hi)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(zoom_i - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom_i + 1)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_P:
				cycle_palette()
			KEY_R:
				regenerate(room_seed + (-1 if event.shift_pressed else 1))
			KEY_Z:
				set_zoom((zoom_i + 1) % ZOOMS.size())
			KEY_L:
				night.visible = not night.visible
				_update_info()


# ---------- 화면 위 글 ----------
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	info = Label.new()
	info.position = Vector2(6, 4)
	info.size = Vector2(628, 14)
	info.add_theme_font_size_override("font_size", 10)
	info.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	info.add_theme_constant_override("outline_size", 4)
	layer.add_child(info)


func _update_info() -> void:
	if info == null:
		return
	info.text = "방 %d · %s%s   R 다음 방 · P 색 · Z 확대 · L 어둠 · 방향키" % [room_seed, PALETTES[pal_i].name, " · 어둠" if night and night.visible else ""]
	info.add_theme_color_override("font_color", pcol(4))


## 검은 바탕 + 칸마다 기호: 빈 땅은 대부분 비우고 가끔 풀포기, 흙길은 디딤돌, 물은 물결과 물가 테두리
class GlyphGround extends Node2D:
	var room
	var tex: Texture2D

	func _draw() -> void:
		var B: int = room.BORDER
		draw_rect(Rect2(Vector2(-B, -B) * 32, Vector2(room.MW + B * 2, room.MH + B * 2) * 32), Color.BLACK)
		for y in range(-B, room.MH + B):
			for x in range(-B, room.MW + B):
				var p := Vector2i(x, y)
				var h: int = RoomDesign.cell_hash(x, y, room.room_seed)
				var src := Vector2i(-1, -1)
				if room.in_map(p) and room.at(p) == room.WATER:
					src = Vector2i(h % 3, 2)
				elif room.dirt.has(p):
					src = Vector2i(h % 3, 1)
				elif (room.in_map(p) and room.at(p) == room.FLOOR) or (not room.in_map(p) and not room.border_trees.has(p)):
					var k := h % 10
					src = Vector2i(0 if k < 5 else (1 if k < 8 else (2 if k < 9 else 3)), 0)
				elif room.in_map(p) and room.at(p) == room.ROCK:
					src = Vector2i(3, 0)
				if src.x >= 0:
					draw_texture_rect_region(tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(src) * 16, Vector2(16, 16)))
				if room.in_map(p) and room.at(p) == room.FLOOR and not room.dirt.has(p) and h % 23 == 0:
					draw_texture_rect_region(tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(3, 5) * 16, Vector2(16, 16)))   # 꽃
		# 물가: 물 칸이 땅과 맞닿은 변에 도트 한 줄(2번 색)
		var shore := RoomDesign.ix(2)
		for y in room.MH:
			for x in room.MW:
				var p := Vector2i(x, y)
				if room.at(p) != room.WATER:
					continue
				var o := Vector2(p) * 32
				if room.at(p + Vector2i.UP) != room.WATER:
					draw_rect(Rect2(o, Vector2(32, 2)), shore)
				if room.at(p + Vector2i.DOWN) != room.WATER:
					draw_rect(Rect2(o + Vector2(0, 30), Vector2(32, 2)), shore)
				if room.at(p + Vector2i.LEFT) != room.WATER:
					draw_rect(Rect2(o, Vector2(2, 32)), shore)
				if room.at(p + Vector2i.RIGHT) != room.WATER:
					draw_rect(Rect2(o + Vector2(30, 0), Vector2(2, 32)), shore)
