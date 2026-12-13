extends Node2D
## 2D 높이 시안(Sea of Stars식): 칸마다 높이가 있고, 높은 칸은 한 층에 24픽셀 위로 올려 그리며 그 앞(아래쪽)에 바위 기둥 벼랑을 그린다.
## 카메라는 돌지 않는다. 640×360을 정수 배율로 키우는 2D 그대로(도트 크기가 화면 어디서나 같다).
## 뒤쪽 줄부터 앞쪽 줄 순서로 그린다(줄마다 노드 하나, 유닛과 함께 y로 정렬). 높은 칸 뒤에 가려진 유닛은 흐린 윤곽으로 보인다.
## 판 규칙과 조작은 2D·HD-2D와 같다(board.gd: 칸, 높이 한 층까지 오르내리기, 이동 범위, 길).

const Board = preload("res://scripts/board.gd")
const Unit = preload("res://scripts/unit.gd")
const CS := 32                   # 칸
const LV := 24                   # 한 층 높이(픽셀). 벽 무늬 한 장(32×24)이 한 층
const WORLD := Vector2i(20, 13)  # 지형 전체(칸)
const OFF := Vector2i(4, 3)      # 판(12×7)이 지형 안에서 시작하는 칸
const SCREEN_BOARD := Vector2(128, 84)   # 판 왼쪽 위가 화면에 오는 곳
const BOARD_HEIGHTS := false     # 판 안 높낮이(꺼 두면 판은 평평하고 높낮이는 판 둘레에만 있다)
const STEP_TIME := 0.09
const KEY_STEP_TIME := 0.07
const KEY_DIRS := {"ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT, "ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN}

var board = Board.new(12, 7)
var world_h := {}
var selected = null
var origin := Vector2i.ZERO
var reach_cells := {}
var hover := Vector2i(3, 3)
var busy := false
var world: Node2D                 # 지형·유닛을 담고 y로 정렬한다(지형 칸 좌표 그대로의 픽셀)
var rows := []                    # 줄마다 그리는 노드
var ghosts := {}                  # 유닛 → 흐린 윤곽(높은 칸 뒤에 가려져도 보이게)
var ground_tex: Texture2D
var ground_img: Image
var wall_tex: CanvasTexture
var fringe_tex: Texture2D
var debris_tex: Texture2D
var tree_tex: Texture2D
var bush_tex: Texture2D
var rock_tex: Texture2D
var props := []                   # [지형 칸, 종류, 흔들림] 나무·바위·부스러기


class RowNode extends Node2D:
	var r := 0
	var view

	func _draw() -> void:
		view._draw_row(self, r)


func _ready() -> void:
	ground_tex = load("res://art/ground_world.png")
	ground_img = ground_tex.get_image()
	wall_tex = CanvasTexture.new()
	wall_tex.diffuse_texture = load("res://art/cliff_atlas.png")
	wall_tex.normal_texture = load("res://art/cliff_atlas_normal.png")
	wall_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fringe_tex = load("res://art/cliff_fringe.png")
	debris_tex = load("res://art/cliff_debris.png")
	tree_tex = load("res://art/tree.png")
	bush_tex = load("res://art/bush.png")
	rock_tex = load("res://art/rock.png")
	_build_heights()
	_build_props()
	_build_light()
	world = Node2D.new()
	world.y_sort_enabled = true
	world.position = SCREEN_BOARD - Vector2(OFF * CS)
	add_child(world)
	for r in WORLD.y:
		var row := RowNode.new()
		row.r = r
		row.view = self
		row.position = Vector2(0, r * CS)
		world.add_child(row)
		rows.append(row)
	_spawn("res://art/wukong.png", Vector2i(3, 3), "ally", 30, 3)
	_spawn("res://art/fox.png", Vector2i(8, 2), "enemy", 6, 3)
	_spawn("res://art/fox.png", Vector2i(9, 4), "enemy", 6, 3)
	_spawn("res://art/bear.png", Vector2i(6, 1), "enemy", 9, 2)
	_redraw_marks()


# ---------- 높이: 판 안은 HD-2D와 같고, 판 뒤는 높아지고 판 앞은 낮아진다(앞 벼랑이 판을 가리지 않게) ----------
func _build_heights() -> void:
	# 판 둘레: 뒤는 판 바로 뒤가 한 층 벽이고 멀수록 높다, 앞은 한 층·두 층 낭떠러지, 옆은 한 칸 평지 뒤에 언덕
	for z in WORLD.y:
		for x in WORLD.x:
			var dx := maxi(OFF.x - x, x - (OFF.x + board.cols - 1))
			var side := 0 if dx <= 1 else (1 if dx == 2 else 2)
			var hgt := side
			if z < OFF.y:
				hgt = maxi(OFF.y - z, side)
			elif z >= OFF.y + board.rows:
				hgt = -1 if z == OFF.y + board.rows else -2
			world_h[Vector2i(x, z)] = hgt
	if not BOARD_HEIGHTS:
		for z in board.rows:
			for x in board.cols:
				world_h[Vector2i(x, z) + OFF] = 0
		board.blocked[Vector2i(1, 5)] = true
		board.blocked[Vector2i(7, 4)] = true
		return
	var inner := {}
	for x in 5:
		inner[Vector2i(x, 0)] = 2
	for x in range(5, 12):
		inner[Vector2i(x, 0)] = 1
	for x in 3:
		inner[Vector2i(x, 1)] = 2
	for x in range(3, 8):
		inner[Vector2i(x, 1)] = 1
	for p in [Vector2i(9, 5), Vector2i(10, 5), Vector2i(11, 5), Vector2i(10, 6), Vector2i(11, 6)]:
		inner[p] = 1
	for z in board.rows:
		for x in board.cols:
			var p := Vector2i(x, z)
			var hgt: int = inner.get(p, 0)
			world_h[p + OFF] = hgt
			board.heights[p] = hgt
	board.blocked[Vector2i(1, 5)] = true
	board.blocked[Vector2i(7, 4)] = true


func wh(p: Vector2i) -> int:
	if p.x < 0 or p.y < 0 or p.x >= WORLD.x or p.y >= WORLD.y:
		return -3
	return world_h.get(p, 0)


func _build_props() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	for z in WORLD.y:
		for x in WORLD.x:
			var p := Vector2i(x, z)
			var on_board: bool = x >= OFF.x and z >= OFF.y and x < OFF.x + board.cols and z < OFF.y + board.rows
			if on_board:
				continue
			var front: bool = z >= OFF.y + board.rows
			var side_near: bool = not front and z >= OFF.y and (x == OFF.x - 1 or x == OFF.x + board.cols)
			var jit := Vector2(rnd.randf_range(-6, 6), rnd.randf_range(-3, 3))
			if side_near:
				if rnd.randf() < 0.5:
					props.append([p, "bush", jit])   # 판 바로 옆 평지: 판을 가리지 않는 낮은 덤불
				continue
			if front:
				if rnd.randf() < 0.18:
					props.append([p, "bush", jit])
				continue
			if rnd.randf() < 0.65:
				props.append([p, "tree", jit])
	for bp in board.blocked:
		props.append([bp + OFF, "rock", Vector2.ZERO])


# ---------- 빛: 어둡게 깔고 왼쪽 위 햇빛으로 밝힌다(벽은 노멀맵으로 덩이마다 명암), 빛 번짐 ----------
func _build_light() -> void:
	var cm := CanvasModulate.new()
	cm.color = Color(0.9, 0.91, 0.95)
	add_child(cm)
	var sun := DirectionalLight2D.new()
	sun.color = Color(1.0, 0.9, 0.74)
	sun.energy = 0.3
	sun.height = 0.6
	sun.rotation_degrees = -35.0   # 왼쪽 위에서
	add_child(sun)
	if not Engine.is_editor_hint() and OS.get_environment("HDR2D") == "1":
		get_viewport().use_hdr_2d = true
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 0.92
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


# ---------- 줄 그리기 ----------
## 지형 칸 p의 윗면 왼쪽 위(줄 노드 안 좌표: 줄 r의 y = 0)
func _top_at(p: Vector2i, r: int) -> Vector2:
	return Vector2(p.x * CS, (p.y - r) * CS - wh(p) * LV)


func _draw_row(ci: CanvasItem, r: int) -> void:
	var rnd := RandomNumberGenerator.new()
	for x in WORLD.x:
		var p := Vector2i(x, r)
		var h := wh(p)
		var tl := _top_at(p, r)
		# 윗면: 바닥 그림의 같은 칸
		ci.draw_texture_rect_region(ground_tex, Rect2(tl, Vector2(CS, CS)), Rect2(x * CS, r * CS, CS, CS))
		# 뒤(북쪽) 이웃이 낮으면 윗날에 밝은 테
		if wh(p + Vector2i.UP) < h:
			ci.draw_rect(Rect2(tl, Vector2(CS, 1)), Color(1, 0.95, 0.8, 0.35))
		# 앞(남쪽) 벽: 앞 이웃이 낮으면 그 높이까지, 층마다 바위 기둥 한 장
		var hs := wh(p + Vector2i.DOWN)
		if hs < h:
			var top_y := tl.y + CS
			for k in h - hs:
				var var_i := absi(x * 73856093 ^ r * 19349663 ^ k * 83492791) % 4
				var shade := clampf(1.0 - 0.15 * k, 0.6, 1.0) * (0.85 if k == h - hs - 1 else 1.0)
				ci.draw_texture_rect_region(wall_tex, Rect2(tl.x, top_y + k * LV, CS, LV), Rect2(var_i * 32, 0, 32, 24), Color(shade, shade, shade))
			# 처마: 윗면이 풀이면 풀, 흙이면 흙 턱
			var gc := ground_img.get_pixel(clampi(x * CS + 16, 0, ground_img.get_width() - 1), clampi(r * CS + 28, 0, ground_img.get_height() - 1))
			var fv := 0 if gc.g > gc.r else 8
			ci.draw_texture_rect_region(fringe_tex, Rect2(tl.x, top_y - 1, CS, 8), Rect2(((x + r) & 1) * 32, fv, 32, 8))
			# 옆 이웃이 더 낮으면 벽 옆 모서리에 짙은 선
			var wall_h := float((h - hs) * LV)
			if wh(p + Vector2i.LEFT) < h:
				ci.draw_rect(Rect2(tl.x, top_y, 1, wall_h), Color(0.18, 0.1, 0.05, 0.8))
			if wh(p + Vector2i.RIGHT) < h:
				ci.draw_rect(Rect2(tl.x + CS - 1, top_y, 1, wall_h), Color(0.18, 0.1, 0.05, 0.8))
		# 벽 밑 그늘: 뒤 이웃이 높으면 이 칸 윗면 위쪽을 어둡게(벽 바로 밑)
		if wh(p + Vector2i.UP) > h:
			for j in 7:
				ci.draw_rect(Rect2(tl.x, tl.y + j, CS, 1), Color(0.06, 0.04, 0.02, 0.32 * (1.0 - j / 7.0)))
			rnd.seed = hash(p)
			if rnd.randf() < 0.4:
				ci.draw_texture_rect_region(debris_tex, Rect2(tl.x + rnd.randi_range(2, 22), tl.y + rnd.randi_range(0, 2), 8, 8), Rect2(rnd.randi_range(0, 3) * 8, 0, 8, 8))
		# 바닥 표시(이 줄의 판 칸)
		var bp := p - OFF
		if board.in_bounds(bp):
			_draw_marks_cell(ci, bp, tl)
	# 이 줄의 나무·바위(칸 아래쪽에 발을 둔다)
	for pr in props:
		var q: Vector2i = pr[0]
		if q.y != r:
			continue
		var tl2 := _top_at(q, r)
		var off: Vector2 = pr[2]
		var foot: Vector2 = tl2 + Vector2(CS / 2.0, CS - 4) + off
		var tex: Texture2D = tree_tex if pr[1] == "tree" else (bush_tex if pr[1] == "bush" else rock_tex)
		var sc := 1.25 if pr[1] == "tree" else 1.0
		var sz := tex.get_size() * sc
		ci.draw_set_transform(foot + Vector2(0, 1), 0.0, Vector2(1.0, 0.3))
		ci.draw_circle(Vector2.ZERO, sz.x * 0.4, Color(0.06, 0.12, 0.04, 0.35))
		ci.draw_set_transform(Vector2.ZERO)
		ci.draw_texture_rect(tex, Rect2(foot - Vector2(sz.x / 2.0, sz.y - 2), sz), false)


func move_area() -> Dictionary:
	var a: Dictionary = reach_cells.duplicate()
	if selected:
		a[origin] = 0
	return a


func _draw_marks_cell(ci: CanvasItem, p: Vector2i, tl: Vector2) -> void:
	var area: Dictionary = move_area() if selected else {}
	if area.has(p):
		ci.draw_rect(Rect2(tl, Vector2(CS, CS)), Color(0.27, 0.59, 1.0, 0.3))
		var edge := Color(0.67, 0.86, 1.0, 1.0)
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if area.has(p + d) and board.h(p + d) == board.h(p):
				continue
			var r := _edge_rect(tl, d)
			ci.draw_rect(r, edge)
	if selected and selected.cell == p:
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			ci.draw_rect(_edge_rect(tl, d), Color8(255, 214, 70))
	if p == hover:
		var white := Color(1, 1, 1, 0.9)
		for i in range(0, CS, 4):
			ci.draw_rect(Rect2(tl.x + i, tl.y, 2, 1), white)
			ci.draw_rect(Rect2(tl.x + i, tl.y + CS - 1, 2, 1), white)
			ci.draw_rect(Rect2(tl.x, tl.y + i, 1, 2), white)
			ci.draw_rect(Rect2(tl.x + CS - 1, tl.y + i, 1, 2), white)


func _edge_rect(tl: Vector2, d: Vector2i) -> Rect2:
	if d == Vector2i.UP:
		return Rect2(tl, Vector2(CS, 1))
	if d == Vector2i.DOWN:
		return Rect2(tl + Vector2(0, CS - 1), Vector2(CS, 1))
	if d == Vector2i.LEFT:
		return Rect2(tl, Vector2(1, CS))
	return Rect2(tl + Vector2(CS - 1, 0), Vector2(1, CS))


func _redraw_marks() -> void:
	for row in rows:
		row.queue_redraw()


# ---------- 유닛 ----------
func foot(p: Vector2i) -> Vector2:
	var w := p + OFF
	return Vector2(w.x * CS + CS / 2.0, w.y * CS + CS - 4)


func _spawn(path: String, at: Vector2i, team: String, hp: int, mv: int) -> void:
	var u = Unit.new()
	u.setup(load(path), at, team, hp, mv)
	u.position = foot(at)
	u.lift = board.h(at) * LV
	world.add_child(u)
	board.units[at] = u
	var g := Sprite2D.new()   # 흐린 윤곽: 지형보다 위에 같은 그림을 옅게(가려지지 않은 곳은 같은 색이라 티가 안 난다)
	g.texture = u.sprite.texture
	g.centered = false
	g.modulate = Color(1, 1, 1, 0.38)
	g.z_index = 50
	add_child(g)
	ghosts[u] = g


func _process(_dt: float) -> void:
	for u in ghosts:
		ghosts[u].global_position = u.sprite.global_position + u.sprite.offset


# ---------- 입력(2D와 같은 조작) ----------
## 화면 좌표 → 판 칸: 앞줄부터 보며 높이만큼 올라간 윗면에 들어 있는 칸
func pick(screen: Vector2) -> Vector2i:
	var wp := screen - world.position
	for z in range(board.rows - 1, -1, -1):
		for x in board.cols:
			var p := Vector2i(x, z)
			var w := p + OFF
			var tl := Vector2(w.x * CS, w.y * CS - wh(w) * LV)
			if Rect2(tl, Vector2(CS, CS)).has_point(wp):
				return p
	return Vector2i(-1, -1)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := pick(get_global_mouse_position())
		if h != hover and board.in_bounds(h):
			hover = h
			_redraw_marks()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(pick(get_global_mouse_position()))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
	elif event is InputEventKey or event is InputEventJoypadButton:
		for a in KEY_DIRS:
			if event.is_action_pressed(a, true):
				press_dir(KEY_DIRS[a])
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("ui_accept"):
			accept()
		elif event.is_action_pressed("ui_cancel"):
			cancel()


func press_dir(d: Vector2i) -> void:
	if busy:
		return
	if selected:
		var to: Vector2i = selected.cell + d
		if move_area().has(to) and board.can_step(selected.cell, to) and not (board.units.has(to) and board.units[to] != selected):
			var step: Array[Vector2i] = [to]
			_walk(selected, step, KEY_STEP_TIME)
		return
	var h := hover + d
	if board.in_bounds(h):
		hover = h
		_redraw_marks()


func accept() -> void:
	if busy:
		return
	if selected:
		_deselect()
		return
	var u = board.units.get(hover)
	if u and u.team == "ally":
		_select(u)


func cancel() -> void:
	if busy or not selected:
		return
	var u = selected
	if u.cell != origin:
		var path: Array[Vector2i] = board.path_within(u.cell, origin, move_area())
		if path.is_empty():
			board.move_unit(u, origin)
			u.position = foot(origin)
			u.lift = board.h(origin) * LV
		else:
			await _walk(u, path, KEY_STEP_TIME)
	_deselect()


func _click(p: Vector2i) -> void:
	if busy:
		return
	if not board.in_bounds(p):
		_deselect()
		return
	var u = board.units.get(p)
	if selected and u == selected:
		_deselect()
	elif u and u.team == "ally":
		_select(u)
	elif selected and move_area().has(p):
		var path: Array[Vector2i] = board.path_within(selected.cell, p, move_area())
		if not path.is_empty():
			_walk(selected, path, STEP_TIME)
	else:
		_deselect()


func _select(u) -> void:
	selected = u
	origin = u.cell
	reach_cells = board.reach(u.cell, u.move)
	hover = u.cell
	_redraw_marks()


func _deselect() -> void:
	selected = null
	reach_cells = {}
	_redraw_marks()


func _walk(u, path: Array[Vector2i], step_time: float) -> void:
	if path.is_empty():
		return
	board.move_unit(u, path[-1])
	hover = path[-1]
	busy = true
	_redraw_marks()
	var t := create_tween()
	for c in path:
		t.tween_property(u, "position", foot(c), step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.parallel().tween_property(u, "lift", float(board.h(c) * LV), step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	busy = false
	_redraw_marks()
