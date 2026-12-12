extends Node2D
## 전투 한 화면 첫 단계: 풀·흙 바닥(12×7칸), 손오공과 요괴 셋.
## 손오공을 누르면 이동 범위가 뜨고, 범위 안 칸을 누르면 한 칸씩 미끄러지듯 걸어간다. 오른쪽 클릭이나 Esc로 취소.

const Board = preload("res://scripts/board.gd")
const Unit = preload("res://scripts/unit.gd")
const Overlay = preload("res://scripts/overlay.gd")
const ORIGIN := Vector2(128, 68)   # 640×360 화면 가운데에 384×224 판
const STEP_TIME := 0.08

var board = Board.new(12, 7)
var units_root: Node2D
var overlay: Node2D
var selected = null
var reach_cells := {}
var hover := Vector2i(-1, -1)
var busy := false


func _ready() -> void:
	var ground := Sprite2D.new()
	ground.texture = load("res://art/ground.png")
	ground.centered = false
	ground.position = ORIGIN
	add_child(ground)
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := cell_at(get_global_mouse_position())
		if h != hover:
			hover = h
			overlay.queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(cell_at(get_global_mouse_position()))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_deselect()
	elif event.is_action_pressed("ui_cancel"):
		_deselect()


func _click(p: Vector2i) -> void:
	if busy:
		return
	var u = board.units.get(p)
	if u and u.team == "ally":
		selected = u
		reach_cells = board.reach(p, u.move)
	elif selected and reach_cells.has(p):
		_walk(selected, p)
		return
	else:
		_deselect()
		return
	overlay.queue_redraw()


func _deselect() -> void:
	selected = null
	reach_cells = {}
	overlay.queue_redraw()


func _walk(u, to: Vector2i) -> void:
	var path: Array[Vector2i] = board.path_to(u.cell, to, reach_cells)
	board.move_unit(u, to)
	reach_cells = {}
	busy = true
	overlay.queue_redraw()
	var t := create_tween()
	for c in path:
		t.tween_property(u, "position", cell_pos(c), STEP_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	busy = false
	selected = u
	overlay.queue_redraw()
