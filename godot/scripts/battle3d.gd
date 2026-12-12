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
var marks: MeshInstance3D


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
	marks = MeshInstance3D.new()
	marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(marks)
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
	# 판 안: 뒤쪽 왼편은 두 층 언덕, 그 앞과 오른편 뒤는 한 층, 오른쪽 앞에 작은 둔덕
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


## 판에서 몇 칸 떨어진 둘레인가(판 안은 0)
func ring(p: Vector2i) -> int:
	var dx := maxi(OFF.x - p.x, p.x - (OFF.x + board.cols - 1))
	var dz := maxi(OFF.y - p.y, p.y - (OFF.y + board.rows - 1))
	return maxi(0, maxi(dx, dz))


func wh(p: Vector2i) -> int:
	return world_h.get(p, 0)


func _build_terrain() -> void:
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := SurfaceTool.new()      # 벽: 층마다 한 토막, 변형 4가지, 위는 밝고 아래로 어둡게
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lip := SurfaceTool.new()       # 벽 위 처마: 윗면이 풀이면 풀, 흙이면 흙 턱
	lip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ao := SurfaceTool.new()        # 벽 밑 바닥 그늘
	ao.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ground: Image = (load("res://art/ground_world.png") as Texture2D).get_image()
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 21
	for z in WORLD.y:
		for x in WORLD.x:
			var p := Vector2i(x, z)
			var y := wh(p) * LEVEL
			var u0 := float(x) / WORLD.x
			var v0 := float(z) / WORLD.y
			var du := 1.0 / WORLD.x
			var dv := 1.0 / WORLD.y
			_quad(top, [Vector3(x, y, z), Vector3(x + 1, y, z), Vector3(x + 1, y, z + 1), Vector3(x, y, z + 1)],
				[Vector2(u0, v0), Vector2(u0 + du, v0), Vector2(u0 + du, v0 + dv), Vector2(u0, v0 + dv)], Vector3.UP)
			# 옆면: 이웃이 낮으면 그 높이까지(지형 끝은 아래로 한 층 더)
			for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var n: Vector2i = p + d
				var inside := n.x >= 0 and n.y >= 0 and n.x < WORLD.x and n.y < WORLD.y
				var lo := (wh(n) * LEVEL) if inside else -LEVEL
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
				var segs := ceili((y - lo) / LEVEL - 0.001)
				for k in segs:
					var y1 := y - k * LEVEL
					var y2 := maxf(lo, y - (k + 1) * LEVEL)
					var var_i := absi(x * 73856093 ^ z * 19349663 ^ k * 83492791 ^ (d.x + 2) * 2654435 ^ (d.y + 2) * 97531) % 4
					var ua := var_i / 4.0
					var ub := ua + 0.25
					var vb := (y1 - y2) / LEVEL
					var c1 := _wall_shade(y - y1)
					var c2 := _wall_shade(y - y2) * (0.82 if y2 <= lo + 0.001 else 1.0)
					_quad(side, [Vector3(a.x, y1, a.z), Vector3(b.x, y1, b.z), Vector3(b.x, y2, b.z), Vector3(a.x, y2, a.z)],
						[Vector2(ua, 0), Vector2(ub, 0), Vector2(ub, vb), Vector2(ua, vb)], nrm,
						[Color(c1, c1, c1), Color(c1, c1, c1), Color(c2, c2, c2), Color(c2, c2, c2)])
				# 2. 처마: 벽 위쪽 칸의 바닥빛을 보고 풀이면 풀, 아니면 흙 턱. 벽보다 살짝 바깥에
				var sx := clampi(int((x + 0.5 + d.x * 0.42) * 32), 0, ground.get_width() - 1)
				var sz := clampi(int((z + 0.5 + d.y * 0.42) * 32), 0, ground.get_height() - 1)
				var gc := ground.get_pixel(sx, sz)
				var grassy := gc.g > gc.r
				var fv := 0.0 if grassy else 0.5
				var fu := 0.5 * float((x * 31 + z * 17 + d.x * 7 + d.y * 3) & 1)
				var out := nrm * 0.012
				var lh := 8 * PX
				_quad(lip, [Vector3(a.x, y, a.z) + out, Vector3(b.x, y, b.z) + out, Vector3(b.x, y - lh, b.z) + out, Vector3(a.x, y - lh, a.z) + out],
					[Vector2(fu, fv), Vector2(fu + 0.5, fv), Vector2(fu + 0.5, fv + 0.5), Vector2(fu, fv + 0.5)], nrm)
				if not inside:
					continue
				# 3. 벽 밑 그늘(아래 칸 바닥 위, 벽에서 멀어질수록 옅게)과 부스러기
				var g0 := lo + 0.006
				var deep := nrm * 0.45
				var dark := Color(0.05, 0.04, 0.03, minf(0.45, 0.28 + 0.1 * (y - lo) / LEVEL))
				var clear := Color(0.05, 0.04, 0.03, 0.0)
				_quad(ao, [Vector3(a.x, g0, a.z), Vector3(b.x, g0, b.z), Vector3(b.x, g0, b.z) + deep, Vector3(a.x, g0, a.z) + deep],
					[Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], Vector3.UP, [dark, dark, clear, clear])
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
	var mesh := ArrayMesh.new()
	top.commit(mesh)
	side.commit(mesh)
	lip.commit(mesh)
	mesh.surface_set_material(0, _pixel_mat("res://art/ground_world.png", false))
	var wall := _pixel_mat("res://art/cliff_atlas.png", false)
	wall.vertex_color_use_as_albedo = true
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
	add_child(ami)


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
	# 보이는 그림: 언덕·나무 뒤에 서도 늘 보이고, 바닥 표시(이동 범위)보다 나중에 그려 덮이지 않는다(반투명 단계, 우선순위 높게)
	var spr := _billboard(path)
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spr.no_depth_test = true
	spr.render_priority = 10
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


func _redraw_marks() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var area: Dictionary = move_area() if selected else {}
	var fill := Color(0.18, 0.5, 1.0, 0.4)
	var edge := Color(0.7, 0.88, 1.0, 0.95)
	for p in area:
		_cell_fill(st, p, fill)
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not area.has(p + d):
				_cell_edge(st, p, d, edge, 0.05)
	if selected:
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_cell_edge(st, selected.cell, d, Color(1.0, 0.84, 0.27, 1.0), 0.06)
	if board.in_bounds(hover):
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_cell_edge(st, hover, d, Color(1, 1, 1, 0.95), 0.04)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 1
	var mesh := st.commit()
	if mesh:
		mesh.surface_set_material(0, m)
	marks.mesh = mesh


func _cell_fill(st: SurfaceTool, p: Vector2i, col: Color) -> void:
	var w := p + OFF
	var y := wh(w) * LEVEL + 0.02
	for v in [Vector3(w.x, y, w.y), Vector3(w.x + 1, y, w.y), Vector3(w.x + 1, y, w.y + 1), Vector3(w.x, y, w.y), Vector3(w.x + 1, y, w.y + 1), Vector3(w.x, y, w.y + 1)]:
		st.set_color(col)
		st.add_vertex(v)


func _cell_edge(st: SurfaceTool, p: Vector2i, d: Vector2i, col: Color, t: float) -> void:
	var w := p + OFF
	var y := wh(w) * LEVEL + 0.03
	var x0 := float(w.x)
	var z0 := float(w.y)
	var r: Rect2
	if d == Vector2i.UP:
		r = Rect2(x0, z0, 1, t)
	elif d == Vector2i.DOWN:
		r = Rect2(x0, z0 + 1 - t, 1, t)
	elif d == Vector2i.LEFT:
		r = Rect2(x0, z0, t, 1)
	else:
		r = Rect2(x0 + 1 - t, z0, t, 1)
	var a := r.position
	var b := r.end
	for v in [Vector3(a.x, y, a.y), Vector3(b.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, b.y)]:
		st.set_color(col)
		st.add_vertex(v)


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
