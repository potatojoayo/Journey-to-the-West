class_name RoomNA
extends "res://scripts/room.gd"
## 같은 방(산기슭 숲)을 Ninja Adventure 팩(Pixel-boy·AAA, CC0) 그림으로 그린다. 방 짓기·걷기는 room.gd 그대로.
## - 팩은 16픽셀 타일·16픽셀 캐릭터라 두 배로 키워 그린다: 칸(32) = 팩 타일 하나. 화면에는 지금처럼 20×11칸
## - 풀밭: 민무늬 풀 타일에 드문드문 풀포기 타일
## - 흙길·물: 팩의 경계 타일은 타일 한가운데에서 갈리는 '듀얼 그리드' 꼴이다. 칸 데이터를 반 칸 어긋난 타일의 네 모서리로 보고 16모양 중 하나를 고른다
## - 흙길은 문과 문을 잇는 가장 짧은 길(+문 밖 숲길)을 잡음으로 넓힌다. 물 둘레 한 칸에는 깔지 않는다(흙·물 타일은 바깥이 풀로 칠해져 있어 한 타일에서 겹치면 서로 덮는다)
## 그림: godot/art/ninja/ (CREDITS.md)

const K := 2                  # 팩 픽셀 → 화면 픽셀
const PT := 16                # 팩 타일
const NA := "res://art/ninja/"
## 듀얼 그리드 모양 m(왼위 1 + 오른위 2 + 왼아래 4 + 오른아래 8이 켜짐) → 블록 안 타일 자리. 물·흙 블록이 같은 배치다
const SHAPES := {
	8: Vector2i(0, 0), 12: Vector2i(1, 0), 4: Vector2i(2, 0),
	10: Vector2i(0, 1), 15: Vector2i(1, 1), 5: Vector2i(2, 1),
	2: Vector2i(0, 2), 3: Vector2i(1, 2), 1: Vector2i(2, 2),
	7: Vector2i(5, 1), 11: Vector2i(6, 1), 13: Vector2i(5, 2), 14: Vector2i(6, 2),
	9: Vector2i(9, 0), 6: Vector2i(9, 1),
}
const WATER_BLOCK := Vector2i(0, 6)                        # TilesetWater: 풀밭 위 물
const DIRT_BLOCK := Vector2i(0, 7)                         # TilesetFloor: 풀밭 위 흙
const DIRT_BITS := [Vector2i(0, 4), Vector2i(1, 4)]        # 흙 블록 안: 나뭇가지·자갈 박힌 흙(가득 찬 흙 대신 가끔)
const GRASS := Vector2i(0, 12)                             # TilesetFloor 민무늬 풀
const GRASS_BITS := [Vector2i(1, 12), Vector2i(2, 12), Vector2i(3, 12), Vector2i(4, 12), Vector2i(2, 11), Vector2i(3, 11)]
const TREES := [Vector2i(0, 0), Vector2i(2, 0), Vector2i(6, 0), Vector2i(16, 0), Vector2i(18, 0)]   # TilesetNature 32×32
const BUSHES := [Vector2i(1, 10), Vector2i(2, 10), Vector2i(6, 10), Vector2i(10, 10)]              # 16×16
const ROCKS := [Vector2i(17, 13), Vector2i(18, 13), Vector2i(19, 13), Vector2i(17, 17), Vector2i(18, 17), Vector2i(19, 17)]   # 울퉁불퉁한 갈색·회색 돌
const FLOWERS := [Vector2i(2, 11), Vector2i(3, 10), Vector2i(7, 10), Vector2i(2, 11), Vector2i(3, 10), Vector2i(3, 11), Vector2i(6, 11)]   # 토끼풀·풀포기가 대부분, 꽃은 가끔
const FACE := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3}   # 걷기 그림의 열

const WALK_FPS := 8.0         # 자유 걷기 그림 넘김(장/초)

var dirt := {}                # 칸 → 흙길
var pond := {}                # 칸 → 물
var facing := 0
var anim_t := 0.0


static func cell_hash(x: int, y: int, salt: int) -> int:
	var n := (x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


# ---------- 그림 데이터: 둘레 숲(room.gd 그대로), 물, 흙길 ----------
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


func _near_water(c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if pond.has(c + Vector2i(dx, dy)):
				return true
	return false


func _dirt_ok(c: Vector2i) -> bool:
	if _near_water(c):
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
				if strict and (at(n) != FLOOR or _near_water(n)):
					continue
				prev[n] = c
				q.append(n)
	return []


# ---------- 땅 ----------
func _build_ground() -> void:
	var lo := Vector2i(-BORDER, -BORDER)
	var hi := Vector2i(MW + BORDER, MH + BORDER)
	var floor_tex: Texture2D = load(NA + "TilesetFloor.png")
	var g := Grass.new()
	g.tex = floor_tex
	g.lo = lo
	g.hi = hi
	g.salt = room_seed
	add_child(g)
	for spec in [[dirt, floor_tex, DIRT_BLOCK, DIRT_BITS], [pond, load(NA + "TilesetWater.png"), WATER_BLOCK, []]]:
		var layer := NADual.new()
		layer.data = spec[0]
		layer.tex = spec[1]
		layer.block = spec[2]
		layer.bits = spec[3]
		layer.lo = lo
		layer.hi = hi
		layer.salt = room_seed
		add_child(layer)
	var fl := Flowers.new()
	fl.room = self
	fl.tex = load(NA + "TilesetNature.png")
	add_child(fl)


# ---------- 나무·덤불·바위 ----------
func _build_props() -> void:
	var shadows := Shadows.new()
	add_child(shadows)
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	var nat: Texture2D = load(NA + "TilesetNature.png")
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 7 + 1
	var cells: Array[Vector2i] = border_trees.duplicate()
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == TREE or at(Vector2i(x, y)) == ROCK:
				cells.append(Vector2i(x, y))
	for p in cells:
		var base := foot(p) + Vector2(pr.randi_range(-1, 1) * K, pr.randi_range(-1, 0) * K)
		var s := Sprite2D.new()
		s.texture = nat
		s.centered = false
		s.region_enabled = true
		s.scale = Vector2(K, K)
		if in_map(p) and at(p) == ROCK:
			s.region_rect = Rect2(ROCKS[pr.randi_range(0, ROCKS.size() - 1)] * PT, Vector2(PT, PT))
			s.offset = Vector2(-8, -14)
			shadows.add(base + Vector2(2, -3), Vector2(13, 4))
		elif in_map(p) and pr.randf() < 0.15:
			s.region_rect = Rect2(BUSHES[pr.randi_range(0, BUSHES.size() - 1)] * PT, Vector2(PT, PT))
			s.offset = Vector2(-8, -14)
			shadows.add(base + Vector2(2, -3), Vector2(13, 4))
		else:
			s.region_rect = Rect2(TREES[pr.randi_range(0, TREES.size() - 1)] * PT, Vector2(PT * 2, PT * 2))
			s.offset = Vector2(-16, -30)
			s.flip_h = pr.randf() < 0.5
			shadows.add(base + Vector2(4, -4), Vector2(26, 7))
		s.position = base
		world.add_child(s)


# ---------- 손오공: 팩의 원숭이(16×16, 열 = 아래·위·왼·오른, 행 = 걷기 네 장) ----------
func _spawn_player(at_cell: Vector2i) -> void:
	super(at_cell)
	var spr: Sprite2D = player.get_child(0)
	spr.texture = load(NA + "monkey_walk.png")
	spr.hframes = 4
	spr.vframes = 4
	spr.frame = FACE[Vector2i.DOWN]
	spr.scale = Vector2(K, K)
	spr.offset = Vector2(-8, -15)


func step(d: Vector2i) -> bool:
	if busy:
		return false
	var spr: Sprite2D = player.get_child(0)
	facing = FACE[d]
	spr.frame = facing
	if not super(d):
		return false
	spr.flip_h = false     # room.gd는 옆모습을 뒤집어 쓰지만 팩은 왼·오른 그림이 따로 있다
	var tw := create_tween()
	for f in [1, 2, 3, 0]:
		tw.tween_callback(func(): spr.frame = f * 4 + facing)
		tw.tween_interval(STEP_TIME / 4.0)
	return true


## 자유 걷기 그림: 그림은 4방향뿐이라 더 많이 가는 축 쪽을 본다. 대각선(두 축이 비슷)일 때 지금 보는 쪽이 가는 방향에 들어 있으면 그대로(↗로 걸을 때 오른쪽·위가 번갈아 깜빡이지 않게)
func _walk_anim(v: Vector2, delta: float) -> void:
	var spr: Sprite2D = player.get_child(0)
	spr.flip_h = false
	if v == Vector2.ZERO:
		anim_t = 0.0
		spr.frame = facing
		return
	facing = face_of(v)
	anim_t += delta
	spr.frame = (int(anim_t * WALK_FPS) + 1) % 4 * 4 + facing


func face_of(v: Vector2) -> int:
	var along := [v.y > 0.1, v.y < -0.1, v.x < -0.1, v.x > 0.1]   # 아래·위·왼·오른 쪽으로 가는가
	if absf(absf(v.x) - absf(v.y)) < 0.2 and along[facing]:
		return facing
	if absf(v.x) >= absf(v.y):
		return FACE[Vector2i.RIGHT] if v.x > 0 else FACE[Vector2i.LEFT]
	return FACE[Vector2i.DOWN] if v.y > 0 else FACE[Vector2i.UP]


## 풀밭: 칸마다 민무늬 풀, 열에 하나쯤 풀포기
class Grass extends Node2D:
	var tex: Texture2D
	var lo: Vector2i
	var hi: Vector2i
	var salt := 0

	func _draw() -> void:
		var S := 16 * 2
		for y in range(lo.y, hi.y):
			for x in range(lo.x, hi.x):
				var h: int = RoomNA.cell_hash(x, y, salt)
				var src: Vector2i = GRASS if h % 10 != 0 else GRASS_BITS[(h / 10) % GRASS_BITS.size()]
				draw_texture_rect_region(tex, Rect2(x * S, y * S, S, S), Rect2(src * 16, Vector2(16, 16)))


## 듀얼 그리드 한 겹(팩 타일): 그림 타일 (i, j)는 칸 (i, j)~(i+1, j+1) 네 가운데를 모서리로 갖는다(반 칸 어긋남)
class NADual extends Node2D:
	var tex: Texture2D
	var data: Dictionary
	var block: Vector2i
	var bits: Array = []      # 가득 찬 타일 대신 가끔 쓸 타일
	var lo: Vector2i
	var hi: Vector2i
	var salt := 0

	func on(i: int, j: int) -> int:
		return 1 if data.has(Vector2i(i, j)) else 0

	func shape(i: int, j: int) -> int:
		return on(i, j) + 2 * on(i + 1, j) + 4 * on(i, j + 1) + 8 * on(i + 1, j + 1)

	func _draw() -> void:
		var S := 16 * 2
		for j in range(lo.y - 1, hi.y):
			for i in range(lo.x - 1, hi.x):
				var m := shape(i, j)
				if m == 0:
					continue
				var src: Vector2i = SHAPES[m]
				if m == 15 and not bits.is_empty():
					var h: int = RoomNA.cell_hash(i, j, salt + 1)
					if h % 7 == 0:
						src = bits[(h / 7) % bits.size()]
				draw_texture_rect_region(tex, Rect2(i * S + S / 2, j * S + S / 2, S, S), Rect2((block + src) * 16, Vector2(16, 16)))


## 들꽃·풀포기: 흙길이 아닌 빈 땅에 드문드문
class Flowers extends Node2D:
	var room
	var tex: Texture2D

	func _draw() -> void:
		for y in range(-room.BORDER, room.MH + room.BORDER):
			for x in range(-room.BORDER, room.MW + room.BORDER):
				var p := Vector2i(x, y)
				var floor_ok: bool = (room.in_map(p) and room.at(p) == room.FLOOR) or (not room.in_map(p) and not room.border_trees.has(p))
				if not floor_ok or room.dirt.has(p) or room._near_water(p):
					continue
				var h: int = RoomNA.cell_hash(x, y, room.room_seed + 2)
				if h % 12 != 0:
					continue
				var src: Vector2i = FLOWERS[(h / 12) % FLOWERS.size()]
				draw_texture_rect_region(tex, Rect2(Vector2(x, y) * 32, Vector2(32, 32)), Rect2(src * 16, Vector2(16, 16)))
