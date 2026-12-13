extends Node3D
## HD-2D 시안: 3D 블록 지형(높이 0~3층) 위에 2D 도트 캐릭터를 세우고 햇빛·그림자·심도 흐림·빛 번짐·옅은 안개를 얹는다.
## 판 규칙(칸, 이동 범위, 길, 높이 한 층까지 오르내리기)은 2D와 같은 board.gd를 쓴다. 조작도 2D와 같다.
## 마우스: 아군을 누르면 고르고, 범위 안 칸을 누르면 걸어간다. 고른 아군을 다시 누르면 확정, 오른쪽 클릭은 취소.
## 키보드: 방향키로 커서(고르면 그 아군이 한 칸씩), Enter로 고르기·확정, Esc로 취소(처음 칸으로).
## Q·E: 카메라가 판 둘레를 90도씩 돈다. 방향키는 늘 화면 기준(위 = 화면 위쪽)이다.

const Board = preload("res://scripts/board.gd")
const PX := 1.0 / 32.0            # 도트 1픽셀 = 1/32칸
const LEVEL := 0.75               # 한 층 = 3/4칸(벼랑이 땅의 층으로 보이게)
const WORLD := Vector2i(22, 17)   # 지형 전체(칸). 바닥 텍스처가 정확히 이 크기(704×544). 어느 쪽으로 돌려도 끝이 안 보이게 판 둘레 5칸
const OFF := Vector2i(5, 5)       # 판(12×7)이 지형 안에서 시작하는 칸
const TURN_TIME := 0.35
const STEP_TIME := 0.09
const KEY_STEP_TIME := 0.07
const KEY_DIRS := {"ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT, "ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN}
const CAM_DIST := 22.0
const CAM_PITCH := 40.0
const BEVEL_IN := 2 * PX          # 높은 칸 윗날을 비스듬히 깎는 폭(칸 안쪽으로)
const BEVEL_DOWN := 2 * PX        # 깎아 내려가는 깊이. 벽은 그 아래에서 시작한다
const PROP_LAYER := 2             # 캐릭터·나무·바위·그늘이 쓰는 그리기 층(바닥 표시 데칼은 1번 층 지형에만)
const OCCLUDED_ALPHA := 0.45      # 언덕·나무에 가린 캐릭터는 이만큼 흐리게 비친다
const CORNER_CUT := 5 * PX        # 높은 땅 바깥 모서리를 위에서 볼 때 비스듬히 잘라 내는 길이(두 변에서 이만큼씩). BEVEL_IN보다 짧으면 안 된다

var board = Board.new(12, 7)
var world_h := {}                  # 지형 칸 → 층
var selected = null
var origin := Vector2i.ZERO
var reach_cells := {}
var hover := Vector2i(3, 3)
var busy := false
var camera: Camera3D
var pivot: Node3D                  # 카메라가 도는 축(판 가운데)
var yaw_k := 0                     # 카메라 방향(0~3, 90도씩)
var yaw_target := 0.0
## 판 안 높낮이. 끄면 싸우는 판은 평평하고 높낮이는 판 둘레(층층 벼랑)에만 있다
@export var board_heights := false
var _mark_decal: Decal            # 바닥 표시: 판 전체를 덮는 데칼 하나
var _mark_img: Image              # 그 그림(칸마다 32픽셀)


class Unit3D extends Node3D:
	var team := "ally"
	var move := 3
	var hp := 1
	var max_hp := 1
	var cell := Vector2i.ZERO


func _ready() -> void:
	if not Engine.is_editor_hint():
		# HD-2D는 3D를 창 해상도 그대로 그린다(2D 장면은 640×360을 키우는 방식)
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	_build_heights()
	_build_terrain()
	_build_light_and_camera()
	_build_props()
	_spawn("res://art/wukong.png", Vector2i(3, 3), "ally", 30, 3)
	_spawn("res://art/fox.png", Vector2i(8, 2), "enemy", 6, 3)
	_spawn("res://art/fox.png", Vector2i(9, 4), "enemy", 6, 3)
	_spawn("res://art/bear.png", Vector2i(6, 1), "enemy", 9, 2)
	_redraw_marks()


# ---------- 지형 ----------
func _build_heights() -> void:
	for z in WORLD.y:
		for x in WORLD.x:
			world_h[Vector2i(x, z)] = clampi(ring(Vector2i(x, z)) - 1, 0, 3)   # 판 둘레 1칸은 평지, 멀수록 한 층씩
	# 판 안(board_heights일 때만): 뒤쪽 왼편은 두 층 언덕, 그 앞과 오른편 뒤는 한 층, 오른쪽 앞에 작은 둔덕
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
			var hgt: int = inner.get(p, 0) if board_heights else 0
			world_h[p + OFF] = hgt
			board.heights[p] = hgt
	board.blocked[Vector2i(1, 5)] = true
	board.blocked[Vector2i(7, 4)] = true


## 판에서 몇 칸 떨어진 둘레인가(판 안은 0)
func ring(p: Vector2i) -> int:
	var dx := maxi(OFF.x - p.x, p.x - (OFF.x + board.cols - 1))
	var dz := maxi(OFF.y - p.y, p.y - (OFF.y + board.rows - 1))
	return maxi(0, maxi(dx, dz))


func wh(p: Vector2i) -> int:
	return world_h.get(p, 0)


func _build_terrain() -> void:
	_build_floors()
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := SurfaceTool.new()      # 벽: 층마다 한 토막, 변형 4가지, 위는 밝고 아래로 어둡게
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lip := SurfaceTool.new()       # 벽 위 처마: 윗면이 풀이면 풀, 흙이면 흙 턱
	lip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ao := SurfaceTool.new()        # 벽 밑 바닥 그늘
	ao.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ground = (load("res://art/ground_world.png") as Texture2D).get_image()
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 21
	for z in WORLD.y:
		for x in WORLD.x:
			var p := Vector2i(x, z)
			var y := wh(p) * LEVEL
			# 윗면: 낮은 이웃 쪽 윗날은 비스듬히 깎여 내려가고, 바깥 모서리는 위에서 볼 때 비스듬히 잘린다
			_emit_tris(top, _top_tris(p), 0.0, Color.WHITE, false)
			var cuts := _cut_corners(p)
			# 옆면: 이웃이 낮으면 그 높이까지(지형 끝은 아래로 한 층 더)
			for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var n: Vector2i = p + d
				var inside := _inside(n)
				var lo := _hy(n)
				if lo >= y:
					continue
				var a: Vector3
				var b: Vector3
				if d == Vector2i(0, 1):
					a = Vector3(x, 0, z + 1); b = Vector3(x + 1, 0, z + 1)
				elif d == Vector2i(0, -1):
					a = Vector3(x + 1, 0, z); b = Vector3(x, 0, z)
				elif d == Vector2i(1, 0):
					a = Vector3(x + 1, 0, z + 1); b = Vector3(x + 1, 0, z)
				else:
					a = Vector3(x, 0, z); b = Vector3(x, 0, z + 1)
				var nrm := Vector3(d.x, 0, d.y)
				# 1. 벽: 층마다 토막, 칸·층마다 변형을 섞고 위아래 빛깔을 준다
				# 4. 벽면을 잘게 나눠 바깥으로 울퉁불퉁 밀어낸다. 벽이 이어지는 쪽 끝은 그대로 이어지고, 모서리 쪽 끝은 0으로 모인다
				var ta := Vector2i(roundi(a.x - b.x), roundi(a.z - b.z))
				var cont_a := _wall_continues(p, d, ta)
				var cont_b := _wall_continues(p, d, -ta)
				# 잘린 모서리 쪽 끝은 그만큼 짧게(그 자리는 비스듬한 벽이 맡는다)
				var ulen := 1.0
				if cuts.has(_corner_at(p, a)):
					a = a.move_toward(b, CORNER_CUT)
					ulen -= CORNER_CUT
					cont_a = false
				if cuts.has(_corner_at(p, b)):
					b = b.move_toward(a, CORNER_CUT)
					ulen -= CORNER_CUT
					cont_b = false
				_wall_face(side, a, b, y, lo, nrm, cont_a, cont_b, Vector3i(x, z, (d.x + 2) * 5 + d.y + 2), ulen)
				# 2. 처마: 벽 위쪽 칸의 바닥빛을 보고 풀이면 풀, 아니면 흙 턱. 벽보다 살짝 바깥에
				_lip(lip, a, b, y, nrm, Vector2(x + 0.5 + d.x * 0.42, z + 0.5 + d.y * 0.42), ulen, x * 31 + z * 17 + d.x * 7 + d.y * 3)
				if not inside:
					continue
				# 3. 벽 밑 그늘(아래 칸 바닥 위, 벽에서 멀어질수록 옅게)과 부스러기
				_ao(ao, a, b, lo, y, nrm)
				if rnd.randf() < 0.35:
					for m in rnd.randi_range(1, 2):
						var s := _billboard("res://art/cliff_debris.png")
						s.region_enabled = true
						s.region_rect = Rect2(rnd.randi_range(0, 3) * 8, 0, 8, 8)
						s.offset = Vector2(0, 4)
						s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						s.position = a.lerp(b, rnd.randf_range(0.15, 0.85)) + nrm * rnd.randf_range(0.08, 0.2)
						s.position.y = lo
						add_child(s)
			# 6. 위에서 볼 때 잘라 낸 바깥 모서리: 비스듬한 벽(두 옆 높이가 다르면 낮은 쪽으로 떨어지는 작은 벽도)
			for c in cuts:
				_cut_corner_walls(side, lip, ao, p, c)
	side.generate_tangents()   # 5. 노멀맵에 필요
	var mesh := ArrayMesh.new()
	top.commit(mesh)
	side.commit(mesh)
	lip.commit(mesh)
	mesh.surface_set_material(0, _pixel_mat("res://art/ground_world.png", false))
	var wall := _pixel_mat("res://art/cliff_atlas.png", false)
	wall.vertex_color_use_as_albedo = true
	# 5. 노멀맵: 기둥 덩이마다 원통 명암이 햇빛 방향을 따른다
	wall.normal_enabled = true
	wall.normal_texture = load("res://art/cliff_atlas_normal.png")
	wall.normal_scale = 0.65
	mesh.surface_set_material(1, wall)
	var fringe := _pixel_mat("res://art/cliff_fringe.png", false)
	fringe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	fringe.alpha_scissor_threshold = 0.5
	mesh.surface_set_material(2, fringe)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	var ao_mesh := ao.commit()
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.vertex_color_use_as_albedo = true
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.cull_mode = BaseMaterial3D.CULL_DISABLED
	ao_mesh.surface_set_material(0, shade)
	var ami := MeshInstance3D.new()
	ami.mesh = ao_mesh
	ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ami.layers = PROP_LAYER   # 바닥 표시 데칼이 그늘 위에 덧칠하지 않게
	add_child(ami)


var _noise: FastNoiseLite


## 이 칸(p)의 d쪽 벽이 ta 방향 이웃 칸에서도 같은 모양으로 이어지는가(그러면 끝을 모으지 않는다)
func _wall_continues(p: Vector2i, d: Vector2i, ta: Vector2i) -> bool:
	var q := p + ta
	if q.x < 0 or q.y < 0 or q.x >= WORLD.x or q.y >= WORLD.y:
		return true
	return wh(q) == wh(p) and _low_of(q, d) == _low_of(p, d)


## p의 d쪽 이웃 높이(지형 밖이면 한 층 아래)
func _low_of(p: Vector2i, d: Vector2i) -> float:
	return _hy(p + d)


## 칸 높이(월드 단위). 지형 밖은 한 층 아래
func _hy(p: Vector2i) -> float:
	if p.x < 0 or p.y < 0 or p.x >= WORLD.x or p.y >= WORLD.y:
		return -LEVEL
	return wh(p) * LEVEL


## 칸 p 윗날 깎기 비트: 낮은 이웃과 닿는 변(1 W, 2 E, 4 N, 8 S)과 꼭짓점(16 NW, 32 NE, 64 SW, 128 SE).
## 꼭짓점은 그 점에 닿는 칸 가운데 하나라도 낮으면 깎는다. 그래서 같은 높이 이웃끼리는 맞닿는 선이 늘 맞물린다
func _bevel_flags(p: Vector2i) -> int:
	var y := _hy(p) - 0.001
	var lw := _hy(p + Vector2i(-1, 0)) < y
	var le := _hy(p + Vector2i(1, 0)) < y
	var ln := _hy(p + Vector2i(0, -1)) < y
	var ls := _hy(p + Vector2i(0, 1)) < y
	var f := 0
	if lw: f |= 1
	if le: f |= 2
	if ln: f |= 4
	if ls: f |= 8
	if lw or ln or _hy(p + Vector2i(-1, -1)) < y: f |= 16
	if le or ln or _hy(p + Vector2i(1, -1)) < y: f |= 32
	if lw or ls or _hy(p + Vector2i(-1, 1)) < y: f |= 64
	if le or ls or _hy(p + Vector2i(1, 1)) < y: f |= 128
	return f


## 칸 안 좌표(0~1)에서 윗면이 깎여 내려간 정도(0~1, 1이면 BEVEL_DOWN만큼).
## 변은 띠로, 바깥 모서리는 두 띠 중 큰 쪽(빗각 주름), 안쪽 모서리는 작은 쪽으로 깎는다
func _top_drop(f: int, lx: float, lz: float) -> float:
	if f == 0:
		return 0.0
	var sw := clampf((BEVEL_IN - lx) / BEVEL_IN, 0.0, 1.0)
	var se := clampf((lx - 1.0 + BEVEL_IN) / BEVEL_IN, 0.0, 1.0)
	var sn := clampf((BEVEL_IN - lz) / BEVEL_IN, 0.0, 1.0)
	var ss := clampf((lz - 1.0 + BEVEL_IN) / BEVEL_IN, 0.0, 1.0)
	var d := 0.0
	if f & 1: d = maxf(d, sw)
	if f & 2: d = maxf(d, se)
	if f & 4: d = maxf(d, sn)
	if f & 8: d = maxf(d, ss)
	if f & 16: d = maxf(d, minf(sw, sn))
	if f & 32: d = maxf(d, minf(se, sn))
	if f & 64: d = maxf(d, minf(sw, ss))
	if f & 128: d = maxf(d, minf(se, ss))
	return d


func _inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < WORLD.x and p.y < WORLD.y


## 칸 q에서 위에서 볼 때 비스듬히 잘라 낼 바깥 모서리들(Vector2i(±1, ±1)): 두 옆 이웃이 모두 낮고 지형 안일 때
func _cut_corners(q: Vector2i) -> Array:
	var out := []
	var y := _hy(q) - 0.001
	for c in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		var n1: Vector2i = q + Vector2i(c.x, 0)
		var n2: Vector2i = q + Vector2i(0, c.y)
		if _inside(n1) and _inside(n2) and _hy(n1) < y and _hy(n2) < y:
			out.append(c)
	return out


## 칸 p의 꼭짓점 위치 a가 어느 모서리인가(Vector2i(±1, ±1))
func _corner_at(p: Vector2i, a: Vector3) -> Vector2i:
	return Vector2i(1 if a.x > p.x + 0.5 else -1, 1 if a.z > p.y + 0.5 else -1)


var _floors := {}       # 잘린 모서리 밑 바닥의 주인 칸 → [[잘린 칸, 모서리], ...]
var _tris_cache := {}   # 칸 → 윗면 삼각형(월드 좌표)
var _ground: Image


## 잘린 모서리 자리는 두 옆 이웃 가운데 높은 쪽 땅이 이어져 들어온다(그 칸 윗면의 일부로 친다)
func _build_floors() -> void:
	_floors.clear()
	_tris_cache.clear()
	for z in WORLD.y:
		for x in WORLD.x:
			var q := Vector2i(x, z)
			for c in _cut_corners(q):
				var n1: Vector2i = q + Vector2i(c.x, 0)
				var n2: Vector2i = q + Vector2i(0, c.y)
				var owner: Vector2i = n1 if _hy(n1) >= _hy(n2) else n2
				if not _floors.has(owner):
					_floors[owner] = []
				_floors[owner].append([q, c])


## 칸 p 윗면 삼각형들(월드 좌표). 깎인 윗날, 잘린 바깥 모서리, 그리고 이웃의 잘린 모서리 밑 바닥(이 칸이 주인일 때)까지.
## 깎인 정도(_top_drop)는 조각마다 평면이라 높이를 꼭짓점에서만 재도 정확하다
func _top_tris(p: Vector2i) -> Array:
	if _tris_cache.has(p):
		return _tris_cache[p]
	var f := _bevel_flags(p)
	var cuts := _cut_corners(p)
	var tris := []   # 칸 안 좌표: Vector3(lx, 깎인 정도, lz) 셋
	var xs := [0.0, 1.0]
	var zs := [0.0, 1.0]
	if f != 0:
		xs += [BEVEL_IN, 1.0 - BEVEL_IN]
		zs += [BEVEL_IN, 1.0 - BEVEL_IN]
	for c in cuts:
		xs.append(CORNER_CUT if c.x < 0 else 1.0 - CORNER_CUT)
		zs.append(CORNER_CUT if c.y < 0 else 1.0 - CORNER_CUT)
	xs.sort()
	zs.sort()
	for j in zs.size() - 1:
		for i in xs.size() - 1:
			var x0: float = xs[i]
			var x1: float = xs[i + 1]
			var z0: float = zs[j]
			var z1: float = zs[j + 1]
			if x1 - x0 < 0.0001 or z1 - z0 < 0.0001:
				continue
			var mid := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
			var in_cut := false
			for c in cuts:
				var ci := (1.0 if c.x > 0 else 0.0) - mid.x
				var cj := (1.0 if c.y > 0 else 0.0) - mid.y
				if ci * c.x < CORNER_CUT and cj * c.y < CORNER_CUT:
					in_cut = true
			if in_cut:
				continue
			var q := [Vector3(x0, _top_drop(f, x0, z0), z0), Vector3(x1, _top_drop(f, x1, z0), z0), Vector3(x1, _top_drop(f, x1, z1), z1), Vector3(x0, _top_drop(f, x0, z1), z1)]
			# 칸 꼭짓점에 닿는 조각은 그 꼭짓점을 지나는 대각선으로 나눠 모서리 주름과 맞춘다
			if (x1 > 0.9999 and z0 < 0.0001) or (x0 < 0.0001 and z1 > 0.9999):
				tris.append([q[0], q[1], q[3]])
				tris.append([q[1], q[2], q[3]])
			else:
				tris.append([q[0], q[1], q[2]])
				tris.append([q[0], q[2], q[3]])
	# 잘린 모서리 자리(모서리에서 안쪽으로 i, j): 비스듬한 띠는 잘린 선에서 깎여 내려가고, 그 안쪽 세모는 판판하다
	for c in cuts:
		var k := CORNER_CUT
		var e := BEVEL_IN
		tris.append([_cl(c, k, 0, 1.0), _cl(c, k, e, 0.0), _cl(c, e, k, 0.0)])
		tris.append([_cl(c, k, 0, 1.0), _cl(c, e, k, 0.0), _cl(c, 0, k, 1.0)])
		tris.append([_cl(c, k, e, 0.0), _cl(c, k, k, 0.0), _cl(c, e, k, 0.0)])
	# 이웃의 잘린 모서리 밑 바닥: 이 칸 윗면이 이어진 것. 낮은 쪽으로 떨어지는 변은 깎는다
	for fc in _floors.get(p, []):
		var q: Vector2i = fc[0]
		var c: Vector2i = fc[1]
		var pw := Vector2(q.x + (1 if c.x > 0 else 0), q.y + (1 if c.y > 0 else 0))
		var h1 := _hy(q + Vector2i(c.x, 0))
		var h2 := _hy(q + Vector2i(0, c.y))
		var N := roundi(CORNER_CUT / PX)   # 1픽셀 간격: 깎인 띠 경계(BEVEL_IN)가 격자선에 온다
		var pts := {}
		for a in N + 1:
			for b in N + 1 - a:
				var ii := CORNER_CUT * a / N
				var jj := CORNER_CUT * b / N
				var lx := pw.x - c.x * ii - p.x
				var lz := pw.y - c.y * jj - p.y
				var dr := _top_drop(f, lx, lz)
				if h2 < h1 - 0.001:
					dr = maxf(dr, clampf(1.0 - jj / BEVEL_IN, 0.0, 1.0))
				elif h1 < h2 - 0.001:
					dr = maxf(dr, clampf(1.0 - ii / BEVEL_IN, 0.0, 1.0))
				pts[Vector2i(a, b)] = Vector3(lx, dr, lz)
		for a in N:
			for b in N - a:
				tris.append([pts[Vector2i(a, b)], pts[Vector2i(a + 1, b)], pts[Vector2i(a, b + 1)]])
				if a + b <= N - 2:
					tris.append([pts[Vector2i(a + 1, b)], pts[Vector2i(a + 1, b + 1)], pts[Vector2i(a, b + 1)]])
	var y := _hy(p)
	var out := []
	for t in tris:
		var wt := []
		for v in t:
			wt.append(Vector3(p.x + v.x, y - BEVEL_DOWN * v.y, p.y + v.z))
		out.append(wt)
	_tris_cache[p] = out
	return out


## 잘린 모서리 c의 안쪽 좌표(i, j)를 칸 안 좌표로: Vector3(lx, 깎인 정도, lz)
func _cl(c: Vector2i, i: float, j: float, drop: float) -> Vector3:
	return Vector3((1.0 if c.x > 0 else 0.0) - c.x * i, drop, (1.0 if c.y > 0 else 0.0) - c.y * j)


## 삼각형들을 낸다. 위에서 볼 때 앞면이 되게 돌려 세우고, marks가 참이면 색만(바닥 표시), 아니면 법선과 바닥 텍스처 좌표
func _emit_tris(st: SurfaceTool, tris: Array, lift: float, col: Color, marks: bool) -> void:
	for t in tris:
		var v0: Vector3 = t[0]
		var v1: Vector3 = t[1]
		var v2: Vector3 = t[2]
		var cr := (v1 - v0).cross(v2 - v0)
		if cr.length_squared() < 1e-12:
			continue
		if cr.y > 0:
			var tmp := v1
			v1 = v2
			v2 = tmp
			cr = -cr
		var n := -cr.normalized()
		for v in [v0, v1, v2]:
			if marks:
				st.set_color(col)
			else:
				st.set_normal(n)
				st.set_uv(Vector2(v.x / WORLD.x, v.z / WORLD.y))
			st.add_vertex(v + Vector3(0, lift, 0))


## 처마 한 토막(a~b, 칸 길이의 ulen만큼): 위쪽 땅 빛을 보고 풀이면 풀, 아니면 흙 턱
func _lip(st: SurfaceTool, a: Vector3, b: Vector3, y: float, nrm: Vector3, at: Vector2, ulen: float, h: int) -> void:
	var gc := _ground.get_pixel(clampi(int(at.x * 32), 0, _ground.get_width() - 1), clampi(int(at.y * 32), 0, _ground.get_height() - 1))
	var fv := 0.0 if gc.g > gc.r else 0.5
	var fu := 0.5 * float(h & 1)
	var out := nrm * 0.012
	var lh := 8 * PX
	var ly := y - BEVEL_DOWN   # 깎인 윗날 아래 끝(벽 머리)에서 늘어진다
	_quad(st, [Vector3(a.x, ly, a.z) + out, Vector3(b.x, ly, b.z) + out, Vector3(b.x, ly - lh, b.z) + out, Vector3(a.x, ly - lh, a.z) + out],
		[Vector2(fu, fv), Vector2(fu + 0.5 * ulen, fv), Vector2(fu + 0.5 * ulen, fv + 0.5), Vector2(fu, fv + 0.5)], nrm)


## 벽 밑 바닥 그늘: 벽에서 멀어질수록 옅게
func _ao(st: SurfaceTool, a: Vector3, b: Vector3, lo: float, y: float, nrm: Vector3) -> void:
	var g0 := lo + 0.006
	var deep := nrm * 0.45
	var dark := Color(0.05, 0.04, 0.03, minf(0.45, 0.28 + 0.1 * (y - lo) / LEVEL))
	var clear := Color(0.05, 0.04, 0.03, 0.0)
	_quad(st, [Vector3(a.x, g0, a.z), Vector3(b.x, g0, b.z), Vector3(b.x, g0, b.z) + deep, Vector3(a.x, g0, a.z) + deep],
		[Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], Vector3.UP, [dark, dark, clear, clear])


## 위에서 볼 때 잘라 낸 바깥 모서리 c의 벽: 비스듬한 벽 한 토막. 두 옆 높이가 다르면 잘린 자리 바닥이 낮은 쪽으로 떨어지는 작은 벽도
func _cut_corner_walls(side: SurfaceTool, lip: SurfaceTool, ao: SurfaceTool, q: Vector2i, c: Vector2i) -> void:
	var y := _hy(q)
	var pc := Vector3(q.x + (1 if c.x > 0 else 0), 0, q.y + (1 if c.y > 0 else 0))
	var a := pc - Vector3(c.x * CORNER_CUT, 0, 0)   # 앞뒤(0, c.y)쪽 변 위
	var b := pc - Vector3(0, 0, c.y * CORNER_CUT)   # 옆(c.x, 0)쪽 변 위
	var h1 := _hy(q + Vector2i(c.x, 0))
	var h2 := _hy(q + Vector2i(0, c.y))
	var floor_h := maxf(h1, h2)
	var nrm := Vector3(c.x, 0, c.y).normalized()
	var key := Vector3i(q.x, q.y, 30 + (c.x + 1) * 3 + (c.y + 1))
	var ulen := CORNER_CUT * sqrt(2.0)
	_wall_face(side, a, b, y, floor_h, nrm, false, false, key, ulen)
	_lip(lip, a, b, y, nrm, Vector2(pc.x - c.x * 0.3, pc.z - c.y * 0.3), ulen, q.x + q.y)
	_ao(ao, a, b, floor_h, y, nrm)
	if absf(h1 - h2) > 0.001:
		var lo := minf(h1, h2)
		var e: Vector3 = a if h2 < h1 else b
		var en := Vector3(0, 0, c.y) if h2 < h1 else Vector3(c.x, 0, 0)
		_wall_face(side, e, pc, floor_h, lo, en, false, false, key + Vector3i(0, 0, 20), CORNER_CUT)
		_lip(lip, e, pc, floor_h, en, Vector2(pc.x - c.x * 0.06, pc.z - c.y * 0.06), CORNER_CUT, q.x)
		_ao(ao, e, pc, lo, floor_h, en)


## 울퉁불퉁 밀어내는 양(0~1): 월드 위치로 정해 이웃 면과 꼭짓점이 맞는다
func _bump(pos: Vector3) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 3
		_noise.frequency = 1.7
	return clampf(_noise.get_noise_3d(pos.x, pos.y * 1.4, pos.z) * 0.6 + 0.55, 0.0, 1.0)


const BUMP := 0.075    # 벽이 바깥으로 나오는 최대 양(아래 칸을 너무 가리지 않게)
const COLS_PER_CELL := 4
const ROWS_PER_LEVEL := 3


## ulen: 칸 길이에 견준 이 토막 길이(짧으면 무늬를 그만큼만 쓴다)
func _wall_face(st: SurfaceTool, a: Vector3, b: Vector3, y: float, lo: float, nrm: Vector3, cont_a: bool, cont_b: bool, key: Vector3i, ulen: float = 1.0) -> void:
	var top_y := y - BEVEL_DOWN    # 윗날이 깎인 만큼 벽은 그 아래에서 시작한다
	var bot_y := lo - BEVEL_DOWN   # 아래 칸 땅 밑으로 조금 더 내려 아래 칸 모서리가 깎여도 틈이 없게
	var segs := ceili((y - bot_y) / LEVEL - 0.001)
	for k in segs:
		var y1 := y - k * LEVEL                  # 무늬 기준(층 머리). 맨 위 토막은 깎인 만큼 무늬 위쪽이 잘린다(처마가 덮는다)
		var y2 := maxf(bot_y, y - (k + 1) * LEVEL)
		var ys := minf(y1, top_y)
		var var_i := absi(key.x * 73856093 ^ key.y * 19349663 ^ k * 83492791 ^ key.z * 2654435) % 4
		var ua := var_i / 4.0
		var rows := maxi(1, roundi(ROWS_PER_LEVEL * (ys - y2) / LEVEL))
		var grid := []
		for j in rows + 1:
			var row := []
			var yy := lerpf(ys, y2, float(j) / rows)
			for i in COLS_PER_CELL + 1:
				var s := float(i) / COLS_PER_CELL
				var base := a.lerp(b, s)
				base.y = yy
				var taper := 1.0
				if not cont_a:
					taper = minf(taper, smoothstep(0.0, 0.3, s))
				if not cont_b:
					taper = minf(taper, smoothstep(0.0, 0.3, 1.0 - s))
				var topfade := smoothstep(0.0, 0.22, top_y - yy)
				row.append(base + nrm * BUMP * _bump(base) * taper * topfade)
			grid.append(row)
		for j in rows:
			for i in COLS_PER_CELL:
				var v := [grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]]
				var su := [float(i) / COLS_PER_CELL, float(i + 1) / COLS_PER_CELL]
				var sv := [(y1 - v[0].y) / LEVEL, (y1 - v[2].y) / LEVEL]
				var uw := 0.25 * ulen
				var uv := [Vector2(ua + su[0] * uw, sv[0]), Vector2(ua + su[1] * uw, sv[0]), Vector2(ua + su[1] * uw, sv[1]), Vector2(ua + su[0] * uw, sv[1])]
				var cols := []
				for q in v:
					var c := _wall_shade(y - q.y) * (0.82 if q.y <= lo + 0.001 else 1.0)
					cols.append(Color(c, c, c))
				var e1: Vector3 = v[1] - v[0]
				var e2: Vector3 = v[3] - v[0]
				var fn: Vector3 = e1.cross(e2).normalized()
				if fn.dot(nrm) < 0:
					fn = -fn
				_quad(st, v, uv, fn, cols)


## 벽 빛깔: 윗날에서 몇 층 내려왔나에 따라 어둡게(위는 밝고 바닥 쪽은 축축하게)
func _wall_shade(depth: float) -> float:
	return clampf(1.0 - 0.16 * depth / LEVEL, 0.58, 1.0)


func _quad(st: SurfaceTool, v: Array, uv: Array, n: Vector3, cols: Array = []) -> void:
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		if not cols.is_empty():
			st.set_color(cols[i])
		st.set_uv(uv[i])
		st.add_vertex(v[i])


func _pixel_mat(path: String, repeat: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(path)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.texture_repeat = repeat
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	return m


# ---------- 빛·카메라·효과 ----------
func board_center() -> Vector3:
	return Vector3(OFF.x + board.cols / 2.0, 0.3, OFF.y + board.rows / 2.0)


func _build_light_and_camera() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.55, 0.62)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.82)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.95
	env.ssao_enabled = true
	env.ssao_radius = 0.8
	env.ssao_intensity = 1.4
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.8, 0.9)
	env.fog_density = 0.0025
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.22
	env.adjustment_contrast = 1.08
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	pivot = Node3D.new()
	pivot.position = board_center()
	add_child(pivot)
	camera = Camera3D.new()
	camera.fov = 22.0
	var pitch := deg_to_rad(CAM_PITCH)
	camera.position = Vector3(0, CAM_DIST * sin(pitch), CAM_DIST * cos(pitch))
	pivot.add_child(camera)
	camera.look_at(pivot.global_position)
	# 해는 카메라 축에 매달아 함께 돈다: 어느 쪽에서 봐도 왼쪽 위 앞에서 비춰 캐릭터가 어둡지 않고 그림자도 같은 쪽으로 진다
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)   # 왼쪽 위 앞에서 비춘다
	sun.light_color = Color(1.0, 0.92, 0.8)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.directional_shadow_max_distance = 45.0
	pivot.add_child(sun)

	# 심도: 판 가운데는 또렷하게, 화면 위(먼 곳)와 아래(가까운 곳)만 흐리게(미니어처처럼)
	var ca := CameraAttributesPractical.new()
	ca.dof_blur_far_enabled = true
	ca.dof_blur_far_distance = CAM_DIST + 3.0
	ca.dof_blur_far_transition = 5.0
	ca.dof_blur_near_enabled = true
	ca.dof_blur_near_distance = CAM_DIST - 5.0
	ca.dof_blur_near_transition = 3.0
	ca.dof_blur_amount = 0.18
	camera.attributes = ca


# ---------- 나무·바위·캐릭터(빌보드) ----------
func _billboard(path: String) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = load(path)
	s.pixel_size = PX
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.offset = Vector2(0, s.texture.get_height() / 2.0 - 1)   # 그림 아래쪽(발)이 노드 위치에 오게
	s.layers = PROP_LAYER   # 바닥 표시 데칼은 지형에만 칠한다
	return s


func foot(p_world: Vector2i) -> Vector3:
	return Vector3(p_world.x + 0.5, wh(p_world) * LEVEL, p_world.y + 0.5)


func _build_props() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	for z in WORLD.y:
		for x in WORLD.x:
			var p := Vector2i(x, z)
			var r := ring(p)
			if r <= 1:
				continue   # 판과 바로 붙은 둘레에는 나무를 두지 않는다(돌려 봐도 판을 가리지 않게)
			if (r >= 3 and rnd.randf() < 0.7) or (r == 2 and rnd.randf() < 0.15):
				var t := _billboard("res://art/tree.png")
				t.position = foot(p) + Vector3(rnd.randf_range(-0.2, 0.2), 0, rnd.randf_range(-0.2, 0.2))
				t.scale = Vector3.ONE * rnd.randf_range(1.1, 1.5)
				add_child(t)
	for bp in board.blocked:
		var r := _billboard("res://art/rock.png")
		r.position = foot(bp + OFF)
		add_child(r)


func _spawn(path: String, at: Vector2i, team: String, hp: int, mv: int) -> void:
	var u := Unit3D.new()
	u.team = team
	u.hp = hp
	u.max_hp = hp
	u.move = mv
	u.cell = at
	# 보이는 그림은 두 장. 둘 다 반투명 단계에서 우선순위를 높여 바닥 표시(이동 범위)보다 나중에 그린다(표시에 덮이지 않게)
	# 1) 흐린 그림: 깊이를 보지 않아 언덕·나무 뒤에서도 보인다
	var ghost := _billboard(path)
	ghost.name = "Ghost"
	ghost.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	ghost.no_depth_test = true
	ghost.shaded = false
	ghost.modulate = Color(1, 1, 1, OCCLUDED_ALPHA)
	ghost.render_priority = 10
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	u.add_child(ghost)
	# 2) 본 그림: 깊이를 보므로 언덕·나무에 가린 부분만 사라지고 그 자리에 흐린 그림이 드러난다
	var spr := _billboard(path)
	spr.name = "Body"
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spr.render_priority = 11
	spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	u.add_child(spr)
	# 그림자만 드리우는 같은 그림(보이지는 않는다)
	var sh := _billboard(path)
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	u.add_child(sh)
	u.position = foot(at + OFF)
	add_child(u)
	board.units[at] = u


# ---------- 바닥 표시: 이동 범위, 고른 아군, 커서 ----------
func move_area() -> Dictionary:
	var a: Dictionary = reach_cells.duplicate()
	if selected:
		a[origin] = 0
	return a


## 바닥 표시(이동 범위·고른 아군·커서)는 판 전체를 위에서 아래로 비추는 데칼 하나다. 페인트처럼 지형 윗면에 칠해져
## 깎인 윗날을 그대로 따라 내려가고, 잘린 모서리에는 칠할 땅이 없어 비어 보인다(떠 있는 판이 없다). 세로 면(벽)은 normal_fade로 거른다.
## 그림은 칸마다 32픽셀(판 둘레 한 칸 여백 포함)이라 선이 도트로 또렷하고, 한 장이라 칸 사이 이음매가 없다.
## 2D 장면과 같은 모양: 범위 바깥 테두리는 실선, 범위 안 칸 사이는 옅은 점선, 커서는 흰 끊은 선
const MARK_CP := 32


func _redraw_marks() -> void:
	var img := Image.create((board.cols + 2) * MARK_CP, (board.rows + 2) * MARK_CP, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var area: Dictionary = move_area() if selected else {}
	var fill := Color(0.3, 0.6, 1.0, 0.5)
	for p in area:
		img.fill_rect(Rect2i(_mark_px(p), Vector2i(MARK_CP, MARK_CP)), fill)
	# 범위 안 칸 사이: 1픽셀 점(2픽셀마다), 칠한 파랑 위에 흰빛을 얹는다
	var dot := Color(1, 1, 1, 0.45)
	for p in area:
		var o := _mark_px(p)
		if area.has(p + Vector2i.RIGHT):
			for k in range(1, MARK_CP, 2):
				_mark_blend(img, Vector2i(o.x + MARK_CP, o.y + k), dot)
		if area.has(p + Vector2i.DOWN):
			for k in range(1, MARK_CP, 2):
				_mark_blend(img, Vector2i(o.x + k, o.y + MARK_CP), dot)
	var dirs := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	for p in area:
		for d in dirs:
			if not area.has(p + d):
				_mark_edge(img, p, d, Color(0.82, 0.94, 1.0, 0.95), false)
	if selected:
		for d in dirs:
			_mark_edge(img, selected.cell, d, Color(1.0, 0.8, 0.2, 1.0), false)
	if board.in_bounds(hover):
		for d in dirs:
			_mark_edge(img, hover, d, Color(1, 1, 1, 0.95), true)   # 고른 칸과 겹치면 흰·노랑이 번갈아 보인다
	_mark_img = img
	if _mark_decal == null:
		RenderingServer.decals_set_filter(RenderingServer.DECAL_FILTER_NEAREST)   # 도트 그대로(거르면 경계가 번진다)
		_mark_decal = Decal.new()
		_mark_decal.upper_fade = 0.0
		_mark_decal.lower_fade = 0.0
		_mark_decal.normal_fade = 0.52       # 세로 면(벽·처마)은 칠하지 않는다
		_mark_decal.cull_mask = 1            # 지형만(캐릭터·나무·바위·그늘은 PROP_LAYER)
		_mark_decal.albedo_mix = 1.0         # 섞는 정도는 그림의 알파로
		_mark_decal.emission_energy = 0.3    # 그늘에서도 표시가 보이게 살짝 스스로 빛난다
		var top := LEVEL * 3 + 0.1
		var bot := -BEVEL_DOWN - 0.04
		_mark_decal.size = Vector3(board.cols + 2, top - bot, board.rows + 2)
		_mark_decal.position = Vector3(OFF.x + board.cols / 2.0, (top + bot) * 0.5, OFF.y + board.rows / 2.0)
		add_child(_mark_decal)
	var tex := ImageTexture.create_from_image(img)
	_mark_decal.texture_albedo = tex
	_mark_decal.texture_emission = tex


## 판 칸 p의 왼쪽 위 픽셀(그림 둘레 한 칸 여백만큼 밀린다)
func _mark_px(p: Vector2i) -> Vector2i:
	return (p + Vector2i.ONE) * MARK_CP


func _mark_blend(img: Image, at: Vector2i, col: Color) -> void:
	img.set_pixelv(at, img.get_pixelv(at).blend(col))


## 칸 p의 d쪽 변 선: 칸 경계 한가운데 2픽셀 굵기, 양 끝을 1픽셀씩 늘려 꺾이는 곳(안쪽·바깥 모서리)이 빈틈없이 이어진다.
## dashed면 2픽셀 칠하고 2픽셀 비운다(커서)
func _mark_edge(img: Image, p: Vector2i, d: Vector2i, col: Color, dashed: bool) -> void:
	var o := _mark_px(p)
	var horiz := d.y != 0
	var start: Vector2i
	if d == Vector2i.UP:
		start = Vector2i(o.x - 1, o.y - 1)
	elif d == Vector2i.DOWN:
		start = Vector2i(o.x - 1, o.y + MARK_CP - 1)
	elif d == Vector2i.LEFT:
		start = Vector2i(o.x - 1, o.y - 1)
	else:
		start = Vector2i(o.x + MARK_CP - 1, o.y - 1)
	var n := MARK_CP + 2
	var k := 0
	while k < n:
		var run := mini(2, n - k) if dashed else n
		var r := Rect2i(start + (Vector2i(k, 0) if horiz else Vector2i(0, k)), Vector2i(run, 2) if horiz else Vector2i(2, run))
		img.fill_rect(r, col)
		k += run + (2 if dashed else 0)


# ---------- 입력(2D 장면과 같은 조작) ----------
## 화면 좌표 → 판 칸(칸 윗면과 만나는 가장 가까운 곳). 없으면 (-1,-1)
func pick(screen: Vector2) -> Vector2i:
	var o := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	var best := Vector2i(-1, -1)
	var best_t := INF
	for z in board.rows:
		for x in board.cols:
			var p := Vector2i(x, z)
			var w := p + OFF
			var y := wh(w) * LEVEL
			if absf(dir.y) < 0.0001:
				continue
			var t := (y - o.y) / dir.y
			if t <= 0 or t >= best_t:
				continue
			var hit := o + dir * t
			if hit.x >= w.x and hit.x < w.x + 1 and hit.z >= w.y and hit.z < w.y + 1:
				best = p
				best_t = t
	return best


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := pick(event.position)
		if h != hover and board.in_bounds(h):
			hover = h
			_redraw_marks()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(pick(event.position))
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_Q, KEY_E]:
		turn(1 if event.physical_keycode == KEY_Q else -1)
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


## Q(+1)·E(-1): 카메라가 판 가운데를 축으로 90도 돈다
func turn(step: int) -> void:
	yaw_k = posmod(yaw_k + step, 4)
	yaw_target += step * PI / 2.0
	var t := create_tween()
	t.tween_property(pivot, "rotation:y", yaw_target, TURN_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## 화면 기준 방향(→·↑…)을 판 방향으로: 카메라가 돈 만큼 같이 돌린다
func view_dir(d: Vector2i) -> Vector2i:
	var th := yaw_k * PI / 2.0
	var v := Vector2(cos(th), -sin(th)) * d.x + Vector2(sin(th), cos(th)) * d.y
	return Vector2i(roundi(v.x), roundi(v.y))


func press_dir(d: Vector2i) -> void:
	if busy:
		return
	d = view_dir(d)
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
			u.position = foot(origin + OFF)
		else:
			await _walk(u, path, KEY_STEP_TIME)
	_deselect()


func _click(p: Vector2i) -> void:
	if busy or not board.in_bounds(p):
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
		t.tween_property(u, "position", foot(c + OFF), step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	busy = false
	_redraw_marks()
