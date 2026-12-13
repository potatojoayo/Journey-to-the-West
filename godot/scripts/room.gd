extends Node2D
## 2D 방 하나: 프로토타입(M6)의 '산기슭 숲' 방을 위에서 비스듬히 내려다본 도트 그림으로 짓는다.
## - 방은 32×20칸(칸 32픽셀). 칸은 빈 땅·나무·물·바위 넷(프로토타입과 같다. 나무·바위는 막고 물은 걸어 들어간다)
## - 땅은 16픽셀 '듀얼 그리드' 자동 타일 세 겹: 밝은 풀밭(이어 붙는 무늬) → 짙은 풀 덩이 → 물(북쪽 물가 흙 둑, 물거품)
##   데이터는 16픽셀 칸마다 켜짐/꺼짐, 그림 타일은 반 칸 어긋나 네 모서리를 보고 16가지 모양 중 하나를 고른다
## - 방 둘레는 빽빽한 숲, 문(테두리 가운데)으로는 숲 사이 길이 난다
## - 나무·바위·손오공은 y로 앞뒤를 정한다. 방향키로 손오공이 한 칸씩 걷고 카메라가 따라간다
## 그림은 art/map_kit.py가 만든다(godot/art/map/)

const MW := 32
const MH := 20
const CS := 32            # 칸
const TS := 16            # 그림 타일
const BORDER := 6         # 방 둘레 숲 두께(칸)
enum { FLOOR, TREE, WATER, ROCK }
const D4 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]   # 프로토타입 순서: 0 오른쪽, 1 왼쪽, 2 아래, 3 위
const KEY_DIRS := {"ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT, "ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN}
const STEP_TIME := 0.11

@export var room_seed := 7
@export var doors: Array[int] = [0, 1, 2]   # 이 방의 문(프로토타입 순서)

var t := PackedByteArray()        # 칸 → FLOOR/TREE/WATER/ROCK
var rng := RandomNumberGenerator.new()
var dark := {}                    # 16픽셀 데이터 칸 → 짙은 풀
var water := {}                   # 16픽셀 데이터 칸 → 물
var border_trees: Array[Vector2i] = []
var player: Node2D
var player_cell := Vector2i.ZERO
var camera: Camera2D
var busy := false
var world: Node2D                 # y 정렬(나무·바위·손오공)


func _ready() -> void:
	rng.seed = room_seed
	_gen_room()
	_build_visual_data()
	_build_ground()
	_build_props()
	_spawn_player(door_in(doors[1] if doors.size() > 1 else doors[0]))


# ---------- 방 짓기(프로토타입 terrain('foot') + genRoom의 문 비우기) ----------
func in_map(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < MW and p.y < MH


func at(p: Vector2i) -> int:
	return t[p.y * MW + p.x] if in_map(p) else TREE


func _put(p: Vector2i, v: int) -> void:
	if in_map(p):
		t[p.y * MW + p.x] = v


func door_at(d: int) -> Vector2i:
	return [Vector2i(MW - 1, MH >> 1), Vector2i(0, MH >> 1), Vector2i(MW >> 1, MH - 1), Vector2i(MW >> 1, 0)][d]


func door_in(d: int) -> Vector2i:
	return door_at(d) - D4[d]


func walkable(p: Vector2i) -> bool:
	var v := at(p)
	return in_map(p) and (v == FLOOR or v == WATER)


func _walk_put(n: int, a: int, b: int, v: int, lo: int) -> void:
	for k in n:
		var p := Vector2i(rng.randi_range(lo, MW - 1 - lo), rng.randi_range(lo, MH - 1 - lo))
		for i in rng.randi_range(a, b):
			_put(p, v)
			var d: Vector2i = D4[rng.randi_range(0, 3)]
			p = Vector2i(clampi(p.x + d.x, 1, MW - 2), clampi(p.y + d.y, 1, MH - 2))


func _gen_room() -> void:
	for tries in 400:
		t.resize(MW * MH)
		t.fill(FLOOR)
		# 산기슭: 숲이 짙고 개울이 흐른다. 바위는 띄엄띄엄
		_walk_put(rng.randi_range(25, 30), 3, 8, TREE, 1)
		if rng.randf() < 0.75:
			var p := Vector2i(rng.randi_range(8, MW - 9), rng.randi_range(4, MH - 5))
			for i in rng.randi_range(14, 26):
				_put(p, WATER)
				var d: Vector2i = D4[rng.randi_range(0, 3)]
				if in_map(p + d):
					p += d
		for k in rng.randi_range(34, 42):
			_put(Vector2i(rng.randi_range(1, MW - 2), rng.randi_range(1, MH - 2)), ROCK)
		_walk_put(rng.randi_range(3, 4), 2, 4, ROCK, 2)
		# 문 안쪽은 3칸 깊이까지 3칸 너비로 비운다
		for d in doors:
			var p := door_in(d)
			for i in 3:
				var c: Vector2i = p - D4[d] * i
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						_put(c + Vector2i(dx, dy), FLOOR)
		if _doors_connected():
			return


func _doors_connected() -> bool:
	var start := door_in(doors[0])
	var seen := {start: true}
	var q: Array[Vector2i] = [start]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for d in D4:
			var n: Vector2i = c + d
			if not seen.has(n) and walkable(n):
				seen[n] = true
				q.append(n)
	for d in doors:
		if not seen.has(door_in(d)):
			return false
	return true


# ---------- 그림 데이터: 둘레 숲, 짙은 풀, 물 ----------
## 문 밖 숲길(문에서 바깥으로 둘레 두께만큼). 나무는 길 양옆 두 칸씩 비워 잎이 길을 덮지 않게(5칸 너비)
func _corridor(p: Vector2i, half := 2) -> bool:
	for d in doors:
		var a := door_at(d)
		var dir: Vector2i = D4[d]
		for i in range(1, BORDER + 1):
			var c: Vector2i = a + dir * i
			if (dir.x == 0 and p.y == c.y and absi(p.x - c.x) <= half) or (dir.y == 0 and p.x == c.x and absi(p.y - c.y) <= half):
				return true
	return false


func _is_tree_cell(p: Vector2i) -> bool:
	return at(p) == TREE if in_map(p) else border_trees.has(p)


func _build_visual_data() -> void:
	var vr := RandomNumberGenerator.new()
	vr.seed = room_seed * 31 + 5
	for y in range(-BORDER, MH + BORDER):
		for x in range(-BORDER, MW + BORDER):
			var p := Vector2i(x, y)
			if not in_map(p) and not _corridor(p) and vr.randf() < 0.82:
				border_trees.append(p)
	var nz := FastNoiseLite.new()
	nz.seed = room_seed
	nz.frequency = 0.09
	for j in range(-BORDER * 2, (MH + BORDER) * 2):
		for i in range(-BORDER * 2, (MW + BORDER) * 2):
			var c := Vector2i(floori(i / 2.0), floori(j / 2.0))
			if in_map(c) and at(c) == WATER:
				water[Vector2i(i, j)] = true
				continue
			var near := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if _is_tree_cell(c + Vector2i(dx, dy)):
						near += 1
			var v := (nz.get_noise_2d(i, j) + 1.0) * 0.5 + near * 0.07 + (0.25 if not in_map(c) and not _corridor(c, 1) else 0.0)   # 숲길은 밝은 풀
			if v > 0.66:
				dark[Vector2i(i, j)] = true


# ---------- 땅 ----------
func _build_ground() -> void:
	var lo := Vector2(-BORDER, -BORDER) * CS
	var size := Vector2(MW + BORDER * 2, MH + BORDER * 2) * CS
	var g := Sprite2D.new()
	g.texture = load("res://art/map/ground.png")
	g.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	g.centered = false
	g.region_enabled = true
	g.region_rect = Rect2(lo, size)   # 무늬가 세계 좌표에 붙도록 영역 시작을 세계 위치와 같게
	g.position = lo
	add_child(g)
	var sub_lo := Vector2i(-BORDER * 2, -BORDER * 2)
	var sub_hi := Vector2i((MW + BORDER) * 2, (MH + BORDER) * 2)
	for spec in [[dark, "res://art/map/dark.png"], [water, "res://art/map/water.png"]]:
		var layer := DualLayer.new()
		layer.data = spec[0]
		layer.atlas = load(spec[1])
		layer.lo = sub_lo
		layer.hi = sub_hi
		add_child(layer)
	var deco := Deco.new()
	deco.room = self
	deco.tex = load("res://art/map/deco.png")
	add_child(deco)


# ---------- 나무·바위·그늘 ----------
func foot(p: Vector2i) -> Vector2:
	return Vector2(p.x * CS + CS / 2.0, p.y * CS + CS - 3)


func _build_props() -> void:
	var shadows := Shadows.new()
	add_child(shadows)
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	var tree_tex: Texture2D = load("res://art/map/tree.png")
	var rock_tex: Texture2D = load("res://art/map/rock.png")
	var bush_tex: Texture2D = load("res://art/map/bush.png")
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 7 + 1
	var cells: Array[Vector2i] = border_trees.duplicate()
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == TREE or at(Vector2i(x, y)) == ROCK:
				cells.append(Vector2i(x, y))
	for p in cells:
		var jit := Vector2(pr.randi_range(-3, 3), pr.randi_range(-2, 1))
		var base := foot(p) + jit
		var s := Sprite2D.new()
		s.centered = false
		s.region_enabled = true
		if in_map(p) and at(p) == ROCK:
			s.texture = rock_tex
			s.region_rect = Rect2(pr.randi_range(0, 2) * 32, 0, 32, 32)
			s.offset = Vector2(-16, -29)
			shadows.add(base + Vector2(2, -2), Vector2(13, 5))
		elif in_map(p) and pr.randf() < 0.15:
			s.texture = bush_tex
			s.region_rect = Rect2(pr.randi_range(0, 1) * 32, 0, 32, 24)
			s.offset = Vector2(-16, -22)
			shadows.add(base + Vector2(2, -2), Vector2(14, 5))
		else:
			s.texture = tree_tex
			s.region_rect = Rect2(pr.randi_range(0, 2) * 64, 0, 64, 80)
			s.offset = Vector2(-32, -79)
			s.flip_h = pr.randf() < 0.5
			shadows.add(base + Vector2(5, -3), Vector2(24, 8))
		s.position = base
		world.add_child(s)


func _spawn_player(at_cell: Vector2i) -> void:
	player = Node2D.new()
	var spr := Sprite2D.new()
	spr.texture = load("res://art/wukong.png")
	spr.centered = false
	spr.offset = Vector2(-16, -31)
	player.add_child(spr)
	player_cell = at_cell
	player.position = foot(at_cell)
	world.add_child(player)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = -BORDER * CS
	camera.limit_top = -BORDER * CS
	camera.limit_right = (MW + BORDER) * CS
	camera.limit_bottom = (MH + BORDER) * CS
	player.add_child(camera)


# ---------- 조작 ----------
func _unhandled_input(event: InputEvent) -> void:
	for a in KEY_DIRS:
		if event.is_action_pressed(a, true):
			step(KEY_DIRS[a])
			get_viewport().set_input_as_handled()
			return


func step(d: Vector2i) -> bool:
	if busy:
		return false
	var to := player_cell + d
	if not walkable(to):
		return false
	busy = true
	player_cell = to
	if d.x != 0:
		(player.get_child(0) as Sprite2D).flip_h = d.x < 0
	var tw := create_tween()
	tw.tween_property(player, "position", foot(to), STEP_TIME)
	tw.finished.connect(func(): busy = false)
	return true


## 듀얼 그리드 한 겹: 데이터 칸(16픽셀) 네 모서리를 보고 그림 타일 16가지 중 하나. 같은 모양도 자리(x%4, y%4)마다 따로 그린 타일을 쓴다
class DualLayer extends Node2D:
	var atlas: Texture2D
	var data: Dictionary
	var lo: Vector2i
	var hi: Vector2i

	func on(i: int, j: int) -> int:
		return 1 if data.has(Vector2i(i, j)) else 0

	func shape(i: int, j: int) -> int:
		return on(i, j) + 2 * on(i + 1, j) + 4 * on(i, j + 1) + 8 * on(i + 1, j + 1)

	func _draw() -> void:
		for j in range(lo.y - 1, hi.y):
			for i in range(lo.x - 1, hi.x):
				var m := shape(i, j)
				if m == 0:
					continue
				var src := Rect2(m * 64 + posmod(i, 4) * 16, posmod(j, 4) * 16, 16, 16)
				draw_texture_rect_region(atlas, Rect2(i * 16 + 8, j * 16 + 8, 16, 16), src)


## 꽃·풀포기·자갈: 빈 땅에 드문드문(걸을 수 있는 땅 꾸밈)
class Deco extends Node2D:
	var room
	var tex: Texture2D

	func _draw() -> void:
		var r := RandomNumberGenerator.new()
		r.seed = room.room_seed * 13 + 3
		for y in range(-room.BORDER, room.MH + room.BORDER):
			for x in range(-room.BORDER, room.MW + room.BORDER):
				var p := Vector2i(x, y)
				var floor_ok: bool = (room.in_map(p) and room.at(p) == room.FLOOR) or (not room.in_map(p) and not room.border_trees.has(p))
				if not floor_ok or r.randf() > 0.32:
					continue
				var k := r.randi_range(0, 7)
				var off := Vector2(r.randi_range(2, 22), r.randi_range(2, 22))
				draw_texture_rect_region(tex, Rect2(Vector2(x, y) * 32 + off, Vector2(8, 8)), Rect2(k * 8, 0, 8, 8))


## 나무·바위 밑 그늘(납작한 타원, 겹치면 숲 바닥이 더 어두워진다)
class Shadows extends Node2D:
	var items: Array = []

	func add(c: Vector2, r: Vector2) -> void:
		items.append([c, r])
		queue_redraw()

	func _draw() -> void:
		for it in items:
			var c: Vector2 = it[0]
			var r: Vector2 = it[1]
			draw_set_transform(c, 0.0, Vector2(1.0, r.y / r.x))
			draw_circle(Vector2.ZERO, r.x, Color(0.06, 0.2, 0.08, 0.3))
		draw_set_transform(Vector2.ZERO)
