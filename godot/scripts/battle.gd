extends Node2D
## 전투 한 화면 첫 단계: 화면 전체 풀·흙 바닥 위 12×7칸 판, 손오공과 요괴 셋.
## 마우스: 아군을 누르면 고르고 이동 범위가 뜬다. 범위 안 칸을 누르면 걸어가고(행동 전까지 몇 번이든 다시 옮긴다),
##   고른 아군을 다시 누르면 확정, 범위 밖을 누르면 그 자리에서 고르기를 끝낸다. 오른쪽 클릭은 취소(처음 칸으로 돌아간다).
## 키보드: 고른 아군이 없으면 방향키로 커서를 옮기고 Enter로 아군을 고른다.
##   고른 뒤에는 방향키로 한 칸씩 걸어 옮기고(이동 범위 안), Enter로 확정, Esc로 취소(처음 칸으로).

const Board = preload("res://scripts/board.gd")
const Unit = preload("res://scripts/unit.gd")
const Overlay = preload("res://scripts/overlay.gd")
const ORIGIN := Vector2(128, 68)   # 640×360 화면 가운데에 384×224 판
const STEP_TIME := 0.08
const KEY_STEP_TIME := 0.06
const KEY_DIRS := {"ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT, "ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN}

var board = Board.new(12, 7)
var units_root: Node2D
var overlay: Node2D
var selected = null
var origin := Vector2i.ZERO   # 고른 아군이 고를 때 서 있던 칸(취소하면 여기로)
var reach_cells := {}         # origin에서 걸어갈 수 있는 칸 → 거리
var hover := Vector2i(-1, -1) # 커서 칸(마우스나 방향키)
var busy := false


func _ready() -> void:
	# 바닥(Ground)은 장면 파일에 들어 있어 편집기에서도 보인다. 화면 전체(640×360)를 덮고, 판은 그 가운데(ORIGIN)에 놓인다
	overlay = Overlay.new()
	overlay.battle = self
	overlay.position = ORIGIN
	add_child(overlay)
	units_root = Node2D.new()
	units_root.y_sort_enabled = true
	units_root.position = ORIGIN
	add_child(units_root)
	_spawn("res://art/wukong.png", Vector2i(3, 3), "ally", 30, 3)
	_spawn("res://art/fox.png", Vector2i(8, 2), "enemy", 6, 3)
	_spawn("res://art/fox.png", Vector2i(9, 4), "enemy", 6, 3)
	_spawn("res://art/bear.png", Vector2i(6, 1), "enemy", 9, 2)
	hover = Vector2i(3, 3)   # 커서는 아군 위에서 시작


func _spawn(path: String, at: Vector2i, team: String, hp: int, mv: int) -> void:
	var u = Unit.new()
	u.setup(load(path), at, team, hp, mv)
	u.position = cell_pos(at)
	units_root.add_child(u)
	board.units[at] = u


## 칸의 발 위치(판 기준): 칸 아래쪽 가운데에서 4픽셀 위
func cell_pos(p: Vector2i) -> Vector2:
	return Vector2(p.x * Board.CELL + Board.CELL / 2.0, p.y * Board.CELL + Board.CELL - 4)


func cell_at(screen: Vector2) -> Vector2i:
	var local := screen - ORIGIN
	return Vector2i(floori(local.x / Board.CELL), floori(local.y / Board.CELL))


## 고른 아군이 설 수 있는 칸: 이동 범위 + 처음 칸
func move_area() -> Dictionary:
	var a: Dictionary = reach_cells.duplicate()
	if selected:
		a[origin] = 0
	return a


# ---------- 입력 ----------
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := cell_at(get_global_mouse_position())
		if h != hover and board.in_bounds(h):
			hover = h
			overlay.queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(cell_at(get_global_mouse_position()))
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


## 방향키: 고른 아군이 없으면 커서를 옮기고, 있으면 그 아군이 한 칸 걷는다(이동 범위 안에서만)
func press_dir(d: Vector2i) -> void:
	if busy:
		return
	if selected:
		var to: Vector2i = selected.cell + d
		if move_area().has(to) and not (board.units.has(to) and board.units[to] != selected):
			var step: Array[Vector2i] = [to]
			_walk(selected, step, KEY_STEP_TIME)
		return
	var h := hover + d
	if not board.in_bounds(hover):
		h = Vector2i(0, 0)
	if board.in_bounds(h):
		hover = h
		overlay.queue_redraw()


## Enter: 고른 아군이 없으면 커서 칸의 아군을 고르고, 있으면 지금 자리로 확정
func accept() -> void:
	if busy:
		return
	if selected:
		_deselect()
		return
	var u = board.units.get(hover)
	if u and u.team == "ally":
		_select(u)


## Esc·오른쪽 클릭: 고른 아군을 처음 칸으로 돌려보내고 고르기를 끝낸다
func cancel() -> void:
	if busy or not selected:
		return
	var u = selected
	if u.cell != origin:
		var path: Array[Vector2i] = board.path_within(u.cell, origin, move_area())
		if path.is_empty():
			board.move_unit(u, origin)
			u.position = cell_pos(origin)
		else:
			await _walk(u, path, KEY_STEP_TIME)
	_deselect()


func _click(p: Vector2i) -> void:
	if busy:
		return
	var u = board.units.get(p)
	if selected and u == selected:
		_deselect()   # 고른 아군을 다시 누르면 확정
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
	overlay.queue_redraw()


func _deselect() -> void:
	selected = null
	reach_cells = {}
	overlay.queue_redraw()


## path의 칸을 차례로 걸어간다(판은 바로 옮기고 그림은 미끄러지듯 따라간다). 고르기와 이동 범위는 그대로 둔다
func _walk(u, path: Array[Vector2i], step_time: float) -> void:
	if path.is_empty():
		return
	board.move_unit(u, path[-1])
	hover = path[-1]
	busy = true
	overlay.queue_redraw()
	var t := create_tween()
	for c in path:
		t.tween_property(u, "position", cell_pos(c), step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	busy = false
	overlay.queue_redraw()
