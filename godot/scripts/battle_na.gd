class_name BattleNA
extends "res://scripts/room_na.gd"
## 산기슭 숲 방에서 요괴 무리와 한 판 싸운다(프로토타입 m6-rooms.html 규칙을 줄여 옮김).
## - 탐험: 손오공이 자유롭게 걷다가 요괴 무리 가까이(4.5칸) 가면 싸움이 시작된다. 손오공 둘레 빈 칸에 저팔계·사오정·삼장이 나타나고
##   방의 칸 격자 위에서 싸운다(프로토타입도 방 전체가 싸움판이다)
## - 아군 차례: 동료를 골라 이번 턴 처음 칸에서 이동력 안으로 몇 번이든 옮긴 뒤 행동 하나(기본 공격·스킬·대기). 행동하면 더 못 움직인다.
##   모두 행동하면(또는 턴 끝) 요괴 차례
## - 요괴 차례: 요괴마다 차례로 출혈 → 기절이면 쉼 → 칠 수 있는 칸을 점수(피해 + 쓰러뜨리면 15 + 다친 정도 - 위험 - 거리)로 골라
##   걸어가 친다. 못 치면 칠 수 있는 칸 쪽으로 다가가고, 그런 턴마다 이동 +1(최대 2)
## - 규칙: 요괴 등 뒤(바라보는 반대쪽 90도)에서 치면 +1. 밀려서 나무·바위·방 끝·유닛에 부딪히면 둘 다 2 피해와 기절(손오공이 밀면
##   부딪힌 요괴도 1칸 밀린다). 출혈은 자기 차례 시작에 쌓인 만큼 피해 후 1 줄어든다. 기절은 다음 자기 차례를 쉬고, 쉰 뒤 한 번은 다시 기절하지 않는다.
##   원거리 요괴는 둘레 8칸에 아군이 있으면 못 쏘고 붙은 아군을 공격력 절반으로 친다. 나무·바위는 화살을 막고 유닛은 막지 않는다
## - 이기면(요괴 전멸) 동료가 사라지고 다시 자유 걷기. 지면(아군 전멸) 방을 처음부터
## 조작: 마우스(동료 누르기, 파란 칸으로 옮기기, 빨간 요괴 치기, 범위 밖 요괴를 누르면 칠 수 있는 칸으로 가서 친다), Q 스킬, Space 대기,
##   Enter 턴 끝, Tab 다음 동료, Esc·오른쪽 클릭 취소

const Board = preload("res://scripts/board.gd")
const Fighter = preload("res://scripts/fighter.gd")
const TRIGGER := 4.5          # 요괴와 이만큼(칸) 가까워지면 싸움
const BUMP := 2               # 충돌 피해
const DIRS := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
const HEROES := [
	{id = "wk", title = "손오공", tex = "monkey", atk_tex = "monkey_attack", hp = 30, atk = 2, move = 3, reach = 1, push_atk = 1,
		skill = {id = "wk_sig", name = "여의봉 늘리기", cd = 3, text = "일직선 4칸에서 처음 맞은 요괴에게 2 피해, 봉 끝(5칸)까지 밀어낸다"}},
	{id = "pg", title = "저팔계", tex = "pig", atk_tex = "pig_attack", hp = 28, atk = 5, move = 2, reach = 2, red = 1,
		skill = {id = "pg_push", name = "쇠스랑 밀기", cd = 3, text = "일직선 2칸 안 요괴 하나에 2 피해, 2칸 민다"}},
	{id = "sj", title = "사오정", tex = "kappa", hp = 30, atk = 2, move = 3, reach = 1, bleed_atk = 1,
		skill = {id = "sj_sweep", name = "휘둘러 베기", cd = 3, text = "앞쪽 가로 3칸과 양옆 5칸의 요괴에게 2 피해, 출혈 +1"}},
	{id = "sz", title = "삼장법사", tex = "monk", atk_tex = "monk_attack", hp = 20, atk = 2, move = 4, reach = 1,
		skill = {id = "sz_heal", name = "정화", cd = 3, text = "자신과 둘레 8칸 아군의 출혈을 풀고 체력 3 회복"}},
]
const FOES := {
	grunt = {title = "졸개", tex = "mushroom", hp = 3, atk = 2, move = 3, reach = 1},
	archer = {title = "활", tex = "snake", hp = 2, atk = 2, move = 2, reach = 3, ranged = true},
	fox = {title = "여우", tex = "racoon", hp = 2, atk = 2, move = 4, reach = 1},
	bear = {title = "곰 졸개", tex = "bear", hp = 7, atk = 3, move = 2, reach = 1},
}
const PACK := ["grunt", "grunt", "archer", "fox", "bear"]

var fast := false             # 시험: 움직임·알림 없이 바로
var auto := true              # 시험: false면 행동 뒤 끝 판정·차례 넘김을 하지 않는다(규칙만 따로 본다)
var in_battle := false
var won := false
var board
var heroes: Array = []
var foes: Array = []
var selected = null
var mode := ""                # "" 또는 "skill"
var hover := Vector2i(-1, -1)
var phase := ""               # "player" · "enemy" · ""
var turn := 0                 # busy(움직이는 중)는 room.gd 것을 쓴다
var marks: Node2D
var pops: Node2D
var hud_root: Control
var banner: Label
var hint: Label
var cards: Array = []
var buttons := {}


func _ready() -> void:
	super()
	_place_pack()
	marks = Marks.new()
	marks.b = self
	add_child(marks)
	move_child(marks, world.get_index())
	pops = Node2D.new()
	pops.z_index = 20
	add_child(pops)
	_build_hud()
	_refresh()


# ---------- 요괴 무리 놓기 ----------
func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## start에서 걸어서(passable) maxd 걸음 안 칸 → 걸음 수
func bfs(start: Vector2i, maxd: int, passable: Callable) -> Dictionary:
	var dist := {start: 0}
	var q: Array[Vector2i] = [start]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if dist[c] >= maxd:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if dist.has(n) or not passable.call(n):
				continue
			dist[n] = dist[c] + 1
			q.append(n)
	return dist


## 손오공이 들어오는 문에서 9~15걸음 떨어지고 방 끝에서 4칸 넘게 안쪽인, 둘레 7×7에 빈 땅이 가장 넓은 곳 둘레(3칸 안)에
## 무리를 서로 붙지 않게 세운다
func _place_pack() -> void:
	var start := player_cell
	var dist := bfs(start, 99, func(c): return walkable(c))
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 5 + 3
	var center := Vector2i(-1, -1)
	var best := -1.0
	for c in dist:
		if at(c) != FLOOR or dist[c] < 9 or dist[c] > 15:
			continue
		if c.x < 4 or c.y < 4 or c.x > MW - 5 or c.y > MH - 5:   # 방 끝 숲에 갇히지 않게
			continue
		var open := 0
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				if at(c + Vector2i(dx, dy)) == FLOOR:
					open += 1
		var s := open + pr.randf() * 3.0
		if s > best:
			best = s
			center = c
	if center.x < 0:
		center = dist.keys()[-1]
	var spots: Array = []
	for c in dist:
		if at(c) == FLOOR and manhattan(c, center) <= 3 and manhattan(c, start) > 5:
			spots.append(c)
	spots.sort_custom(func(a, b): return manhattan(a, center) < manhattan(b, center))
	var taken := {}
	for kind in PACK:
		var pick = null
		for strict in [true, false]:
			for c in spots:
				if taken.has(c):
					continue
				var lonely := true
				for d in DIRS:
					if taken.has(c + d):
						lonely = false
				if lonely or not strict:
					pick = c
					break
			if pick != null:
				break
		if pick == null:
			break
		taken[pick] = true
		var e = _make(FOES[kind], "enemy", pick)
		e.face(start - pick)
		foes.append(e)


func _make(d: Dictionary, team: String, c: Vector2i):
	var f = Fighter.new()
	f.setup(d, team, c)
	f.position = foot(c)
	world.add_child(f)
	return f


# ---------- 탐험 → 싸움 ----------
func _physics_process(delta: float) -> void:
	if in_battle:
		return
	super(delta)
	if won or player == null:
		return
	for e in foes:
		if e.alive() and player.position.distance_to(e.position) < TRIGGER * CS:
			start_battle()
			return


func start_battle() -> void:
	in_battle = true
	moving = false
	board = Board.new(MW, MH)
	for y in MH:
		for x in MW:
			var v := at(Vector2i(x, y))
			if v == TREE or v == ROCK:
				board.blocked[Vector2i(x, y)] = true
	for e in foes:
		board.units[e.cell] = e
	# 손오공 칸, 그 둘레 가까운 빈 칸에 동료 셋
	var free_c := func(c): return walkable(c) and not board.units.has(c)
	var wk_cell: Vector2i = player_cell if free_c.call(player_cell) else _nearest_free(player_cell)
	var near := bfs(wk_cell, 10, free_c)
	var spots: Array = near.keys().filter(func(c): return c != wk_cell)
	var score := func(c):   # 손오공과 가깝게, 요괴와는 떨어지게(붙어서 시작하지 않게)
		var m := 99
		for e in foes:
			m = mini(m, manhattan(c, e.cell))
		return near[c] + (6 if m < 3 else 0) + (2 if m < 4 else 0)
	spots.sort_custom(func(a, b): return score.call(a) < score.call(b))
	var cells: Array = [wk_cell] + spots.slice(0, HEROES.size() - 1)
	var mid := Vector2.ZERO
	for e in foes:
		mid += Vector2(e.cell)
	mid /= maxf(1.0, foes.size())
	heroes.clear()
	for i in HEROES.size():
		var h = _make(HEROES[i], "ally", cells[i])
		h.face(Vector2i(mid.round()) - h.cell)
		heroes.append(h)
		board.units[h.cell] = h
	var wk = heroes[0]
	wk.position = player.position
	player.visible = false
	camera.reparent(self)
	_focus(foot(wk.cell))
	for e in foes:
		e.face(wk.cell - e.cell)
	if not fast:
		var tw := create_tween().set_parallel()
		tw.tween_property(wk, "position", foot(wk.cell), 0.15)
		for h in heroes.slice(1):
			h.modulate.a = 0.0
			h.position.y -= 10
			tw.tween_property(h, "modulate:a", 1.0, 0.3)
			tw.tween_property(h, "position:y", h.position.y + 10, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		await tw.finished
	else:
		wk.position = foot(wk.cell)
	_refresh()
	await _banner("요괴 무리다! 싸움 시작")
	await begin_player_phase()


func _nearest_free(c: Vector2i) -> Vector2i:
	var d := bfs(c, 30, func(n): return in_map(n) and not (board.blocked.has(n)))
	for n in d:
		if walkable(n) and not board.units.has(n):
			return n
	return c


# ---------- 차례 ----------
func begin_player_phase() -> void:
	phase = "player"
	turn += 1
	for h in heroes:
		if not h.alive():
			continue
		h.acted = false
		h.origin = h.cell
		h.cool = maxi(0, h.cool - 1)
		_tick_bleed(h)
		if not h.alive():
			continue
		if h.stun > 0:
			h.stun = 0
			h.stun_guard = true
			h.acted = true
			_pop(h, "기절", Color8(255, 226, 90))
		else:
			h.stun_guard = false
	if check_end():
		return
	await _banner("%d턴 · 아군 차례" % turn)
	selected = null
	_select_next()
	if selected == null:   # 모두 기절
		await enemy_phase()
		return
	_refresh()


func enemy_phase() -> void:
	phase = "enemy"
	selected = null
	mode = ""
	_refresh()
	await _banner("요괴 차례")
	for e in foes.duplicate():
		if not e.alive():
			continue
		await enemy_turn(e)
		if check_end():
			return
	await begin_player_phase()


func check_end() -> bool:
	if phase == "":
		return true
	if foes.all(func(f): return not f.alive()):
		phase = ""
		_victory()
		return true
	if heroes.all(func(h): return not h.alive()):
		phase = ""
		_defeat()
		return true
	return false


func _victory() -> void:
	selected = null
	mode = ""
	_refresh()
	await _banner("승리!")
	var lead = heroes[0] if heroes[0].alive() else heroes.filter(func(h): return h.alive())[0]
	player.position = foot(lead.cell)
	player_cell = lead.cell
	for h in heroes:
		h.queue_free()
	heroes.clear()
	for e in foes:
		if is_instance_valid(e):
			e.queue_free()
	player.visible = true
	camera.reparent(player)
	camera.position = Vector2.ZERO
	in_battle = false
	won = true
	_refresh()


func _defeat() -> void:
	_refresh()
	await _banner("모두 쓰러졌다… 처음부터")
	if not fast:
		get_tree().reload_current_scene()


# ---------- 아군 행동 ----------
func select(h) -> void:
	if phase != "player" or busy or h == null or h.acted or not h.alive():
		return
	selected = h
	mode = ""
	_focus(foot(h.cell))
	_refresh()


func _select_next(cycle := false) -> void:
	var order: Array = heroes.filter(func(h): return h.alive() and not h.acted)
	if order.is_empty():
		selected = null
		return
	var i := order.find(selected)
	selected = order[(i + 1) % order.size()] if cycle and i >= 0 else order[0]
	mode = ""
	_focus(foot(selected.cell))


## 고른 동료가 설 수 있는 칸: 이번 턴 처음 칸에서 이동력 안(다른 유닛 칸은 지나가지 못한다) + 처음 칸
func move_area(h) -> Dictionary:
	board.units.erase(h.cell)
	var a: Dictionary = board.reach(h.origin, h.move)
	board.units[h.cell] = h
	for c in a.keys():
		if board.units.has(c) and board.units[c] != h:
			a.erase(c)
	if not board.units.has(h.origin) or board.units[h.origin] == h:
		a[h.origin] = 0
	return a


## c에 선 h가 기본 공격으로 칠 수 있는 요괴(일직선 h.reach칸 안, 나무·바위가 가리지 않음. 유닛은 가리지 않는다)
func basic_targets(h, c = null) -> Array:
	var from: Vector2i = h.cell if c == null else c
	var out: Array = []
	for d in DIRS:
		for k in range(1, h.reach + 1):
			var p: Vector2i = from + d * k
			if not in_map(p) or board.blocked.has(p):
				break
			var u = board.units.get(p)
			if u != null and u.team == "enemy" and u.alive():
				out.append(u)
	return out


func walk_to(h, c: Vector2i) -> void:
	var path: Array[Vector2i] = board.path_within(h.cell, c, move_area(h))
	if path.is_empty():
		return
	busy = true
	await _walk_path(h, path)
	busy = false
	_refresh()


## 범위 밖 요괴를 누르면: 이동 범위 안에서 그 요괴를 칠 수 있는 칸(등 뒤를 먼저, 가까운 칸을 먼저)으로 가서 친다
func approach_and_attack(h, e) -> void:
	var area := move_area(h)
	var best = null
	var best_s := -INF
	for c in area:
		if not basic_targets(h, c).has(e):
			continue
		var s := (10.0 if is_back(c, e) else 0.0) - float(board.path_within(h.cell, c, area).size())
		if s > best_s:
			best_s = s
			best = c
	if best == null:
		return
	if best != h.cell:
		await walk_to(h, best)
	await basic_attack(h, e)


func basic_attack(h, e) -> void:
	busy = true
	var d := dir4(e.cell - h.cell)
	h.face(d)
	await _lunge(h, d)
	_fx(e)
	hurt(e, h.atk + (1 if is_back(h.cell, e) else 0), h)
	if e.alive() and h.bleed_atk > 0:
		add_bleed(e, h.bleed_atk)
	if e.alive() and h.push_atk > 0:
		await push(e, d, h.push_atk, h)
	await _done(h)


func wait_unit(h) -> void:
	if busy or h == null or phase != "player":
		return
	h.acted = true
	await _done(h)


func end_turn() -> void:
	if busy or phase != "player":
		return
	for h in heroes:
		h.acted = true
	selected = null
	await _done(null)


func _done(h) -> void:
	if h != null:
		h.acted = true
		h.face(h.facing)
	busy = false
	mode = ""
	if not auto:
		_refresh()
		return
	if check_end():
		return
	if selected == null or selected.acted:
		selected = null
		_select_next()
	_refresh()
	if selected == null:
		await enemy_phase()


func cancel() -> void:
	if busy or phase != "player":
		return
	if mode != "":
		mode = ""
	elif selected and selected.cell != selected.origin:
		var path: Array[Vector2i] = board.path_within(selected.cell, selected.origin, move_area(selected))
		busy = true
		if path.is_empty():
			board.move_unit(selected, selected.origin)
			selected.position = foot(selected.origin)
		else:
			await _walk_path(selected, path)
		busy = false
	else:
		selected = null
	_refresh()


# ---------- 스킬 ----------
## 고른 동료 스킬의 고를 거리: {at: 누를 칸, dir, area: 맞는 칸들, target}
func skill_options(h) -> Array:
	var out: Array = []
	match h.skill.id:
		"wk_sig":
			for d in DIRS:
				var line: Array = []
				for k in range(1, 5):
					var c: Vector2i = h.cell + d * k
					if not in_map(c) or board.blocked.has(c):
						break
					line.append(c)
					var u = board.units.get(c)
					if u != null and u.team == "enemy" and u.alive():
						out.append({at = h.cell + d, dir = d, area = line, target = u})
						break
		"pg_push":
			for d in DIRS:
				for k in range(1, 3):
					var c: Vector2i = h.cell + d * k
					if not in_map(c) or board.blocked.has(c):
						break
					var u = board.units.get(c)
					if u != null and u.team == "enemy" and u.alive():
						out.append({at = c, dir = d, area = [c], target = u})
						break
		"sj_sweep":
			for d in DIRS:
				var area := sweep_area(h.cell, d)
				if area.any(func(c): return board.units.has(c) and board.units[c].team == "enemy"):
					out.append({at = h.cell + d, dir = d, area = area})
		"sz_heal":
			var area: Array = [h.cell]
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx != 0 or dy != 0:
						area.append(h.cell + Vector2i(dx, dy))
			out.append({at = h.cell, area = area})
	return out


## 휘둘러 베기: 앞쪽 가로 3칸과 양옆
func sweep_area(c: Vector2i, d: Vector2i) -> Array:
	var p := Vector2i(-d.y, d.x)
	return [c + d, c + d + p, c + d - p, c + p, c - p].filter(func(x): return in_map(x))


func skill_mode() -> void:
	if busy or phase != "player" or selected == null or selected.acted:
		return
	if selected.cool > 0 or skill_options(selected).is_empty():
		return
	mode = "skill" if mode == "" else ""
	_refresh()


func option_at(c: Vector2i):
	if selected == null:
		return null
	var opts := skill_options(selected)
	for o in opts:
		if o.at == c:
			return o
	for o in opts:
		if o.area.has(c):
			return o
	return null


func cast(h, o: Dictionary) -> void:
	busy = true
	mode = ""
	h.cool = h.skill.cd
	_pop(h, h.skill.name, Color8(255, 236, 160))
	match h.skill.id:
		"wk_sig":
			h.face(o.dir)
			await _lunge(h, o.dir)
			var e = o.target
			var k := manhattan(e.cell, h.cell)
			_fx(e)
			hurt(e, 2 + (1 if is_back(h.cell, e) else 0), h)
			if e.alive():
				await push(e, o.dir, 5 - k, h)
		"pg_push":
			h.face(o.dir)
			await _lunge(h, o.dir)
			var e = o.target
			_fx(e)
			hurt(e, 2 + (1 if is_back(h.cell, e) else 0), h)
			if e.alive():
				await push(e, o.dir, 2, h)
		"sj_sweep":
			h.face(o.dir)
			await _lunge(h, o.dir)
			for c in o.area:
				var e = board.units.get(c)
				if e != null and e.team == "enemy" and e.alive():
					_fx(e)
					hurt(e, 2 + (1 if is_back(h.cell, e) else 0), h)
					if e.alive():
						add_bleed(e, h.bleed_atk)
		"sz_heal":
			for c in o.area:
				var a = board.units.get(c)
				if a != null and a.team == "ally" and a.alive():
					a.bleed = 0
					heal(a, 3)
	await _done(h)


# ---------- 피해·밀기·상태 ----------
func dir4(v: Vector2i) -> Vector2i:
	if absi(v.x) >= absi(v.y):
		return Vector2i(signi(v.x), 0)
	return Vector2i(0, signi(v.y))


## from에서 친 것이 요괴 e의 등 뒤인가(e가 바라보는 반대쪽 90도 쐐기)
func is_back(from: Vector2i, e) -> bool:
	if e.team != "enemy":
		return false
	var d: Vector2i = from - e.cell
	var f: Vector2i = e.facing
	var a := -(d.x * f.x + d.y * f.y)
	var c := absi(d.x * f.y - d.y * f.x)
	return a > 0 and a >= c


## 피해: 아군은 받는 피해 -red(최소 1, 출혈은 줄지 않는다). 쓰러지면 판에서 빠진다
func hurt(u, n: int, src) -> int:
	if not u.alive():
		return 0
	if u.team == "ally" and src != null:
		n = maxi(1, n - u.red)
	u.hp = maxi(0, u.hp - n)
	u.hit_flash()
	_pop(u, str(n), Color8(255, 255, 255) if u.team == "enemy" else Color8(255, 120, 100))
	if u.hp <= 0:
		_die(u)
	return n


func heal(u, n: int) -> void:
	var got := mini(n, u.max_hp - u.hp)
	u.hp += got
	_pop(u, "+%d" % got, Color8(140, 240, 120))


func add_bleed(u, n: int) -> void:
	if n > 0 and u.alive():
		u.bleed += n


func stun_unit(u) -> void:
	if u.alive() and not u.stun_guard:
		u.stun = 1


func _tick_bleed(u) -> void:
	if u.bleed > 0 and u.alive():
		hurt(u, u.bleed, null)
		u.bleed -= 1


func _die(u) -> void:
	if board.units.get(u.cell) == u:
		board.units.erase(u.cell)
	if fast:
		u.visible = false
		return
	var tw := create_tween()
	tw.tween_interval(0.15)
	tw.tween_property(u, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func(): u.visible = false)


## 밀기: n칸. 나무·바위·방 끝·유닛에 막히면 충돌(둘 다 2 피해와 기절). 손오공이 밀면 부딪힌 요괴도 1칸 밀리고(줄줄이),
## 손오공 자신에게 밀려 오면 그 앞에서 조용히 멈춘다. 밀린 요괴는 민 쪽을 본다
func push(e, dir: Vector2i, n: int, src) -> void:
	for i in n:
		if not e.alive():
			return
		var nx: Vector2i = e.cell + dir
		if not in_map(nx) or board.blocked.has(nx):
			await _bump(e, dir)
			collide(e, null)
			break
		var o = board.units.get(nx)
		if o != null:
			if src != null and src.id == "wk" and o == src:
				break
			await _bump(e, dir)
			collide(e, o)
			if src != null and src.id == "wk" and o.team == "enemy" and o.alive():
				await push(o, dir, 1, src)
			break
		board.move_unit(e, nx)
		await _glide(e, foot(nx), 0.07)
	if e.alive() and e.team == "enemy":
		e.face(-dir)


func collide(a, b) -> void:
	_pop(a, "쿵", Color8(255, 200, 120))
	hurt(a, BUMP, a)
	stun_unit(a)
	if b != null:
		hurt(b, BUMP, a)
		stun_unit(b)


# ---------- 요괴 ----------
func enemy_turn(e) -> void:
	_focus(foot(e.cell))
	_tick_bleed(e)
	if not e.alive():
		return
	if e.stun > 0:
		e.stun = 0
		e.stun_guard = true
		_pop(e, "기절해 쉰다", Color8(255, 226, 90))
		await _wait(0.35)
		return
	e.stun_guard = false
	var plan := plan_enemy(e)
	if not plan.path.is_empty():
		await _walk_path(e, plan.path)
	if plan.target != null:
		await enemy_strike(e, plan.target, plan.dmg)
		e.chase = 0
	else:
		e.chase = mini(e.chase + 1, 2)
		await _wait(0.1)


func _hero_near8(c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var u = board.units.get(c + Vector2i(dx, dy))
			if (dx != 0 or dy != 0) and u != null and u.team == "ally" and u.alive():
				return true
	return false


## 요괴 e가 c에 서서 아군 h를 치는 피해(못 치면 0)
func enemy_damage(e, c: Vector2i, h) -> int:
	var m := manhattan(c, h.cell)
	if e.ranged and _hero_near8(c):
		return e.atk / 2 if m == 1 else 0
	if m <= e.reach and (m == 1 or los(c, h.cell)):
		return e.atk
	return 0


func _risk(e, c: Vector2i) -> float:
	return 2.0 if e.ranged and _hero_near8(c) else 0.0


## 요괴 걸음: 아군 칸은 지나가지 못하고 요괴 칸은 지나가되 멈추지 못한다
func _enemy_pass(c: Vector2i) -> bool:
	if not in_map(c) or board.blocked.has(c):
		return false
	var u = board.units.get(c)
	return u == null or u.team == "enemy"


func plan_enemy(e) -> Dictionary:
	var mv: int = e.move + e.chase
	var prev := {e.cell: e.cell}
	var dist := {e.cell: 0}
	var q: Array[Vector2i] = [e.cell]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if dist[c] >= mv:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if dist.has(n) or not _enemy_pass(n):
				continue
			dist[n] = dist[c] + 1
			prev[n] = c
			q.append(n)
	var stops: Array = dist.keys().filter(func(c): return c == e.cell or not board.units.has(c))
	var alive_h: Array = heroes.filter(func(h): return h.alive())
	var best = null
	var best_s := -INF
	for c in stops:
		for h in alive_h:
			var dmg := enemy_damage(e, c, h)
			if dmg <= 0:
				continue
			var eff := maxi(1, dmg - h.red)
			var s: float = eff + (15.0 if eff >= h.hp else 0.0) + 2.0 * (1.0 - float(h.hp) / h.max_hp) - _risk(e, c) - 0.05 * dist[c]
			if s > best_s:
				best_s = s
				best = {c = c, h = h, dmg = dmg}
	if best != null and best_s >= 0.0:
		return {path = _trace(prev, e.cell, best.c), target = best.h, dmg = best.dmg}
	# 못 치면: 칠 수 있는 칸(어느 아군이든)까지 걸음 수가 가장 적은 칸으로 다가간다
	var goals: Array = []
	for y in MH:
		for x in MW:
			var c := Vector2i(x, y)
			if not _enemy_pass(c) or (board.units.has(c) and c != e.cell):
				continue
			for h in alive_h:
				if enemy_damage(e, c, h) > 0:
					goals.append(c)
					break
	var gd := _multi_bfs(goals, 40)
	var pick: Vector2i = e.cell
	var pick_s := INF
	for c in stops:
		var s: float = gd.get(c, 999) + 0.01 * dist[c] + _risk(e, c)
		if s < pick_s:
			pick_s = s
			pick = c
	return {path = _trace(prev, e.cell, pick), target = null, dmg = 0}


func _multi_bfs(starts: Array, maxd: int) -> Dictionary:
	var dist := {}
	var q: Array = []
	for s in starts:
		dist[s] = 0
		q.append(s)
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if dist[c] >= maxd:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if dist.has(n) or not _enemy_pass(n):
				continue
			dist[n] = dist[c] + 1
			q.append(n)
	return dist


func _trace(prev: Dictionary, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var c := to
	while c != from:
		out.push_front(c)
		c = prev[c]
	return out


func enemy_strike(e, h, dmg: int) -> void:
	var d := dir4(h.cell - e.cell)
	e.face(d)
	await _lunge(e, d)
	if manhattan(e.cell, h.cell) > 1:
		await _shot(e, h)
	_fx(h)
	hurt(h, dmg, e)


## 나무·바위가 화살을 막는가: 두 칸 가운데를 잇는 선을 칸마다 8번 짚어, 어느 짚은 자리의 칸(경계면 걸친 칸 모두)이 다 막힌 칸이면 막힌다
func los(a: Vector2i, b: Vector2i) -> bool:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y)) * 8
	for i in range(1, n):
		var t := float(i) / n
		var x := lerpf(a.x + 0.5, b.x + 0.5, t)
		var y := lerpf(a.y + 0.5, b.y + 0.5, t)
		var xs := [roundi(x) - 1, roundi(x)] if absf(x - roundf(x)) < 0.001 else [floori(x)]
		var ys := [roundi(y) - 1, roundi(y)] if absf(y - roundf(y)) < 0.001 else [floori(y)]
		var shut := true
		for cx in xs:
			for cy in ys:
				var c := Vector2i(cx, cy)
				if c == a or c == b or (in_map(c) and not board.blocked.has(c)):
					shut = false
		if shut:
			return false
	return true


# ---------- 움직임·알림 ----------
func _walk_path(u, path: Array[Vector2i]) -> void:
	if path.is_empty():
		return
	var from: Vector2i = u.cell
	board.move_unit(u, path[-1])
	if fast:
		u.face(path[-1] - (path[-2] if path.size() > 1 else from))
		u.position = foot(path[-1])
		return
	for i in path.size():
		var c: Vector2i = path[i]
		var prev_c: Vector2i = path[i - 1] if i > 0 else from
		u.face(c - prev_c)
		u.pose(1 + i % 2 * 2)
		var tw := create_tween()
		tw.tween_property(u, "position", foot(c), 0.12)
		await tw.finished
		if u.team == "enemy" or u == selected:
			_focus(u.position)
	u.pose(0)


func _glide(u, to: Vector2, t: float) -> void:
	if fast:
		u.position = to
		return
	var tw := create_tween()
	tw.tween_property(u, "position", to, t)
	await tw.finished


func _lunge(u, d: Vector2i) -> void:
	if fast:
		return
	u.attack_pose()
	var home: Vector2 = u.position
	var tw := create_tween()
	tw.tween_property(u, "position", home + Vector2(d) * 7, 0.07)
	tw.tween_property(u, "position", home, 0.09)
	await tw.finished
	u.pose(0)


func _bump(u, d: Vector2i) -> void:
	if fast:
		return
	var home: Vector2 = u.position
	var tw := create_tween()
	tw.tween_property(u, "position", home + Vector2(d) * 5, 0.04)
	tw.tween_property(u, "position", home, 0.06)
	await tw.finished


func _shot(e, h) -> void:
	if fast:
		return
	var dot := Polygon2D.new()
	dot.polygon = PackedVector2Array([Vector2(-2, -2), Vector2(2, -2), Vector2(2, 2), Vector2(-2, 2)])
	dot.color = Color8(190, 255, 120)
	dot.position = e.position + Vector2(0, -14)
	pops.add_child(dot)
	var tw := create_tween()
	tw.tween_property(dot, "position", h.position + Vector2(0, -14), 0.05 * manhattan(e.cell, h.cell) + 0.05)
	await tw.finished
	dot.queue_free()


func _fx(u) -> void:
	if fast:
		return
	var s := Sprite2D.new()
	s.texture = load(NA + "fx_cut.png")
	s.hframes = 4
	s.scale = Vector2(K, K)
	s.position = u.position + Vector2(0, -15)
	pops.add_child(s)
	var tw := create_tween()
	for f in 4:
		tw.tween_callback(func(): s.frame = f)
		tw.tween_interval(0.04)
	tw.tween_callback(s.queue_free)


func _pop(u, text: String, col: Color) -> void:
	if fast:
		return
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color8(20, 12, 20))
	l.add_theme_constant_override("outline_size", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(80, 14)
	l.position = u.position + Vector2(-40, -48)
	pops.add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 14, 0.7).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tw.tween_callback(l.queue_free)


func _wait(t: float) -> void:
	if fast:
		return
	await get_tree().create_timer(t).timeout


func _focus(p: Vector2) -> void:
	if camera != null and camera.get_parent() == self:
		camera.position = p


func _banner(text: String) -> void:
	banner.text = text
	banner.visible = true
	if not fast:
		await get_tree().create_timer(0.9).timeout
	banner.visible = false


# ---------- 입력 ----------
func _unhandled_input(event: InputEvent) -> void:
	if not in_battle:
		super(event)
		return
	if event is InputEventMouseMotion:
		var c := _mouse_cell()
		if c != hover:
			hover = c
			_refresh()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			click(_mouse_cell())
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				cancel()
			KEY_Q:
				skill_mode()
			KEY_SPACE:
				wait_unit(selected)
			KEY_ENTER, KEY_KP_ENTER:
				end_turn()
			KEY_TAB:
				if phase == "player" and not busy:
					_select_next(true)
					_refresh()
			_:
				return
		get_viewport().set_input_as_handled()


func _mouse_cell() -> Vector2i:
	var p := get_global_mouse_position()
	return Vector2i(floori(p.x / CS), floori(p.y / CS))


func click(c: Vector2i) -> void:
	if busy or phase != "player":
		return
	var u = board.units.get(c)
	if mode == "skill":
		var o = option_at(c)
		if o != null:
			await cast(selected, o)
		else:
			mode = ""
			_refresh()
		return
	if u != null and u.team == "ally":
		if u != selected:
			select(u)
		return
	if selected == null or selected.acted:
		return
	if u != null and u.team == "enemy":
		if basic_targets(selected).has(u):
			await basic_attack(selected, u)
		else:
			await approach_and_attack(selected, u)
		return
	if move_area(selected).has(c):
		await walk_to(selected, c)


# ---------- 화면 위 글 ----------
func _label(parent: Control, pos: Vector2, size_: Vector2, fs: int, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size_
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_outline_color", Color8(16, 10, 18))
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_root = Control.new()
	hud_root.size = Vector2(640, 360)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud_root)
	banner = _label(hud_root, Vector2(0, 36), Vector2(640, 24), 16, HORIZONTAL_ALIGNMENT_CENTER)
	banner.visible = false
	hint = _label(hud_root, Vector2(8, 294), Vector2(460, 14), 10)
	for i in HEROES.size():
		var bg := ColorRect.new()
		bg.position = Vector2(6 + i * 116, 310)
		bg.size = Vector2(112, 46)
		bg.color = Color(0.07, 0.05, 0.09, 0.85)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		bg.gui_input.connect(_card_input.bind(i))
		hud_root.add_child(bg)
		cards.append([bg, _label(bg, Vector2(4, 2), Vector2(106, 42), 10)])
	# 단추: 오른쪽 아래 두 줄(스킬·대기 / 턴 끝)
	for spec in [["skill", "스킬 Q", Rect2(474, 310, 78, 22)], ["wait", "대기 Space", Rect2(556, 310, 78, 22)], ["end", "턴 끝 Enter", Rect2(474, 334, 160, 22)]]:
		var bt := Button.new()
		bt.text = spec[1]
		bt.position = spec[2].position
		bt.size = spec[2].size
		bt.add_theme_font_size_override("font_size", 10)
		bt.focus_mode = Control.FOCUS_NONE
		hud_root.add_child(bt)
		buttons[spec[0]] = bt
	buttons.skill.pressed.connect(skill_mode)
	buttons.wait.pressed.connect(func(): wait_unit(selected))
	buttons.end.pressed.connect(end_turn)


func _card_input(ev: InputEvent, i: int) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and i < heroes.size():
		select(heroes[i])


func _refresh() -> void:
	if marks:
		marks.queue_redraw()
	if hud_root == null:
		return
	hud_root.visible = in_battle
	if not in_battle:
		return
	for i in cards.size():
		var bg: ColorRect = cards[i][0]
		var l: Label = cards[i][1]
		if i >= heroes.size():
			bg.visible = false
			continue
		var h = heroes[i]
		bg.visible = true
		bg.color = Color(0.22, 0.17, 0.05, 0.92) if h == selected else Color(0.07, 0.05, 0.09, 0.85)
		var st := "쓰러짐" if not h.alive() else ("기절" if h.stun > 0 else ("행동 끝" if h.acted else "행동 전"))
		if h.bleed > 0 and h.alive():
			st += " · 출혈 %d" % h.bleed
		var sk: String = h.skill.name + (" · %d턴 뒤" % h.cool if h.cool > 0 else " · 준비")
		l.text = "%s  %d/%d\n%s\n%s" % [h.title, h.hp, h.max_hp, sk, st]
		l.modulate = Color(1, 1, 1, 0.45) if not h.alive() or (h.acted and h != selected) else Color(1, 1, 1)
	var my := phase == "player" and not busy
	buttons.skill.disabled = not my or selected == null or selected.acted or selected.cool > 0 or skill_options(selected).is_empty()
	buttons.wait.disabled = not my or selected == null or selected.acted
	buttons.end.disabled = not my
	var t := ""
	if phase == "enemy":
		t = "요괴 차례"
	elif phase == "player" and selected != null:
		if mode == "skill":
			t = "%s: %s. 누를 칸을 고른다(Esc 취소)" % [selected.skill.name, selected.skill.text]
		else:
			t = "%s: 파란 칸으로 옮기고 빨간 요괴를 친다" % selected.title
	hint.text = t


## 바닥 표시: 이동 범위(파랑, 칸 사이 점선), 칠 수 있는 요괴(빨강), 스킬 고를 칸(주황), 고른 동료 발밑 고리, 커서
class Marks extends Node2D:
	var b

	func _cell_fill(c: Vector2i, col: Color) -> void:
		draw_rect(Rect2(Vector2(c) * 32, Vector2(32, 32)), col)

	func _outline(c: Vector2i, col: Color) -> void:
		var o := Vector2(c) * 32
		draw_rect(Rect2(o, Vector2(32, 1)), col)
		draw_rect(Rect2(o + Vector2(0, 31), Vector2(32, 1)), col)
		draw_rect(Rect2(o, Vector2(1, 32)), col)
		draw_rect(Rect2(o + Vector2(31, 0), Vector2(1, 32)), col)

	func _draw() -> void:
		if not b.in_battle or b.board == null:
			return
		var s = b.selected
		if s != null and not s.acted and b.phase == "player":
			if b.mode == "":
				var area: Dictionary = b.move_area(s)
				var edge := Color(0.67, 0.86, 1.0, 1.0)
				for p in area:
					_cell_fill(p, Color(0.27, 0.59, 1.0, 0.3))
				for p in area:
					var o := Vector2(p) * 32
					if area.has(p + Vector2i.RIGHT):
						for i in range(1, 32, 2):
							draw_rect(Rect2(o + Vector2(32, i), Vector2(1, 1)), Color(1, 1, 1, 0.32))
					if area.has(p + Vector2i.DOWN):
						for i in range(1, 32, 2):
							draw_rect(Rect2(o + Vector2(i, 32), Vector2(1, 1)), Color(1, 1, 1, 0.32))
					if not area.has(p + Vector2i.UP):
						draw_rect(Rect2(o, Vector2(32, 1)), edge)
					if not area.has(p + Vector2i.DOWN):
						draw_rect(Rect2(o + Vector2(0, 31), Vector2(32, 1)), edge)
					if not area.has(p + Vector2i.LEFT):
						draw_rect(Rect2(o, Vector2(1, 32)), edge)
					if not area.has(p + Vector2i.RIGHT):
						draw_rect(Rect2(o + Vector2(31, 0), Vector2(1, 32)), edge)
				for e in b.basic_targets(s):
					_cell_fill(e.cell, Color(1.0, 0.25, 0.2, 0.42))
					_outline(e.cell, Color8(255, 130, 110))
			else:
				var hov = b.option_at(b.hover)
				for o in b.skill_options(s):
					_cell_fill(o.at, Color(1.0, 0.6, 0.15, 0.35))
					_outline(o.at, Color8(255, 190, 90))
				if hov != null:
					for c in hov.area:
						_cell_fill(c, Color(1.0, 0.55, 0.1, 0.45))
		if s != null:
			var c := Vector2(s.cell) * 32 + Vector2(16, 27)
			draw_set_transform(c, 0.0, Vector2(1.0, 0.4))
			draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 32, Color8(255, 214, 70), 2.0)
			draw_set_transform(Vector2.ZERO)
		if b.phase == "player" and b.in_map(b.hover):
			var o := Vector2(b.hover) * 32
			for i in range(0, 32, 4):
				draw_rect(Rect2(o + Vector2(i, 0), Vector2(2, 1)), Color(1, 1, 1, 0.9))
				draw_rect(Rect2(o + Vector2(i, 31), Vector2(2, 1)), Color(1, 1, 1, 0.9))
				draw_rect(Rect2(o + Vector2(0, i), Vector2(1, 2)), Color(1, 1, 1, 0.9))
				draw_rect(Rect2(o + Vector2(31, i), Vector2(1, 2)), Color(1, 1, 1, 0.9))
