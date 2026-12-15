class_name FightView
extends Node2D
## 전투 화면: 숨은 요괴가 나오면 방(RoomDesign) 그 자리에서 싸운다. 규칙 계산은 fight.gd(Fight), 여기는 보여 주기와 조작.
## - 요괴 그림: art/glyph/yokai_walk.png(요괴마다 64×96, 손오공과 같은 칸 배치 — 열 아래·위·왼·오른, 행 걷기 0~3·숨 내쉼·깜빡임).
##   칸칸이 뛰어 걷고(손오공처럼 0.12초 포물선), 서 있으면 숨쉬고 깜빡인다. 바라보는 쪽 그림을 쓴다(등 치기가 보인다).
##   머리 위에 체력 칸(6번, 잃은 칸은 1번), 기절하면 금빛 별(7번), 쉬고 난 뒤 아직 기절이면 빈 별
## - 바닥 표시(방 그림 위, 나무·손오공 아래): 이번 턴에 설 수 있는 칸은 모서리 점(2번, 시작 칸은 3번), 마우스를 올린 칸은 4번 모서리.
##   겨누면 맞을 요괴에 붉은 모서리(6번), 밀려날 길은 점선(4번), 멈출 칸은 네모, 부딪힐 자리에 금빛 불꽃(7번).
##   위에는 들어갈 피해 숫자(쓰러지면 X)와 기절할 요괴의 빈 별
## - 조작(손오공 차례): 방향키·WASD 한 칸씩(이번 턴 시작 칸에서 3걸음 안), 요괴 쪽으로 누르면 찌르기를 겨누고 한 번 더 누르면 찌른다.
##   1 또는 Q 여의봉 늘리기 겨눔(방향키로 방향, 같은 쪽 한 번 더나 Space로), Space 확정(겨누지 않았으면 대기 = 턴 끝),
##   Esc 겨눔 취소(겨누지 않았으면 시작 칸으로), F 두 번 도망(체력 -3).
##   마우스: 칸을 누르면 그리로 걷고, 붙은 요괴에 올리면 찌르기 미리보기 · 누르면 찌른다. 떨어진 요괴를 누르면 등 뒤 칸부터 다가가 겨눈다

const HOP_T := 0.12
const LAND_T := 0.05
const LIFT := 3.0
const SLIDE_T := 0.06          # 밀려 한 칸
const LUNGE := 6.0             # 칠 때 내미는 거리(픽셀)
const NO := Vector2i(-999, -999)
const DIRS := [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]   # 그림 열 순서
const STAR := ["..7..", ".777.", "77777", ".777.", "..7.."]
const STAR_HOLLOW := ["..7..", ".7.7.", "7...7", ".7.7.", "..7.."]
const SPARK := ["7...7", ".7.7.", "..4..", ".7.7.", "7...7"]
const BANG := ["7", "7", "7", ".", "7"]
const KILL := ["6...6", ".6.6.", "..6..", ".6.6.", "6...6"]
const HOLD_DELAY := 0.22      # 방향키를 이만큼 넘게 누르고 있어야 계속 걷는다(짧게 누르면 한 칸)
const UP := RoomDesign.STAND_UP * 2   # 캐릭터를 발 자리에서 올려 그린 만큼(픽셀): 머리 위 표시·여의봉·화살도 같이 올린다

var room                       # RoomDesign
var fight: Fight
var area := Rect2i()
var marks: Marks               # 바닥 표시
var top: Top                   # 위 표시(숫자·별·여의봉)
var arts := {}                 # 요괴 id → FoeArt
var busy := true               # 보여 주는 중(조작을 받지 않는다)
var walking := false           # 손오공이 고른 칸으로 걷는 중(조작은 막고, 바닥 표시·안내 글은 그대로)
var aim := ""                  # "" · poke · stretch
var aim_t := -1                # 찌르기 겨눈 요괴 id
var aim_dir := Vector2i.ZERO
var hover := NO
var preview := {}              # 미리보기(Fight.preview)
var flee_t := 0.0              # F를 한 번 누르고 남은 시간(다시 누르면 도망)
var hint: Label
var info: Label
var done := ""                 # won · lost · fled (끝나면 room.end_fight로 알린다)
var aim_from_mouse := true     # 찌르기 겨눔을 마우스로 했나(마우스가 떠나면 푼다)
var held: Array[Vector2i] = [] # 누르고 있는 방향(나중에 누른 것이 끝)
var held_t := 0.0              # 마지막으로 누른 방향을 누르고 있은 시간
var queued := Vector2i.ZERO    # 걷는 동안 새로 누른 방향(짧게 눌렀다 놓아도 다 걸은 뒤 한 칸 더)


func _init(r, f: Fight, a: Rect2i) -> void:
	room = r
	fight = f
	area = a


func _ready() -> void:
	marks = Marks.new()
	marks.view = self
	room.add_child(marks)
	room.move_child(marks, room.world.get_index())   # 방 그림 위, 나무·손오공 아래
	top = Top.new()
	top.view = self
	top.z_index = 5
	room.add_child(top)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	hint = _label(layer, -54, -38)
	info = _label(layer, -72, -56)
	for l in [hint, info]:
		l.offset_left = room.toast.offset_left   # 파티 HUD 오른쪽 남은 폭 가운데(알림 글과 같이)
	_intro()


func _label(layer: CanvasLayer, t0: int, t1: int) -> Label:
	var l := Label.new()
	l.anchor_right = 1.0
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.offset_top = t0
	l.offset_bottom = t1
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(l)
	return l


func _exit_tree() -> void:
	for n in [marks, top]:
		if is_instance_valid(n):
			n.queue_free()
	for a in arts.values():
		if is_instance_valid(a):
			a.queue_free()


# ---------- 시작 ----------
## "!" → 요괴가 하나둘 떨어져 나타난다 → 손오공 차례
func _intro() -> void:
	busy = true
	room.show_toast("요괴 %d마리가 나타났다!" % fight.foes().size())
	top.bang = 0.6
	await _wait(0.45)
	for u in fight.foes():
		var a := FoeArt.new()
		a.view = self
		a.art = u.art
		a.max_hp = u.max_hp
		a.hp = u.hp
		a.elite = u.elite
		a.cell = u.cell
		a.facing = DIRS.find(u.face)
		a.position = room.foot(u.cell)
		a.drop = 1.0
		arts[u.id] = a
		room.world.add_child(a)
		var tw := create_tween()
		tw.tween_property(a, "drop", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await _wait(0.22)
	await _wait(0.2)
	_player_turn()


# ---------- 차례 ----------
func _player_turn() -> void:
	aim = ""
	aim_t = -1
	preview = {}
	var h := fight.hero()
	if h.acted:   # 기절해서 이번 턴을 쉰다
		room.show_toast("손오공이 기절해 이번 턴을 쉰다")
		_refresh()
		await _wait(0.7)
		_foe_turn()
		return
	busy = false
	_refresh()


func _foe_turn() -> void:
	busy = true
	aim = ""
	preview = {}
	_refresh()
	await _wait(0.25)
	fight.end_player_turn()
	await _play(fight.events.duplicate())
	if await _check_over():
		return
	_player_turn()


## 아군 행동 하나를 보여 주고, 끝났으면 마무리, 아니면 요괴 차례
func _after_act() -> void:
	busy = true
	aim = ""
	preview = {}
	_refresh()
	await _play(fight.events.duplicate())
	if await _check_over():
		return
	_foe_turn()


func _check_over() -> bool:
	if fight.phase == "won":
		await _wait(0.35)
		_finish("won")
		return true
	if fight.phase == "lost":
		await _wait(0.6)
		_finish("lost")
		return true
	return false


func _finish(how: String) -> void:
	done = how
	busy = true
	room.end_fight(how)


func flee() -> void:
	busy = true
	for a in arts.values():
		if is_instance_valid(a):
			a.vanish()
	await _wait(0.35)
	_finish("fled")


# ---------- 일 보여 주기 ----------
func _play(evs: Array) -> void:
	for ev in evs:
		var u: Fight.Unit = fight.by_id(ev.u)
		match String(ev.e):
			"move":
				await _walk_foe(u, ev.path)
			"strike":
				await _strike(u, ev)
			"slide":
				await _slide(u, ev.from, ev.to)
			"bump":
				top.sparks.append({"p": _mid(ev.at, ev.u), "t": 0.35})
				_shake(u)
				if ev.o >= 0:
					_shake(fight.by_id(ev.o))
				await _wait(0.12)
			"stun":
				if arts.has(u.id):
					arts[u.id].stun = 2
				await _wait(0.05)
			"dmg":
				top.float_num(_head(u), str(ev.n), 6)
				if arts.has(u.id):
					arts[u.id].hp = maxi(0, arts[u.id].hp - int(ev.n))
					arts[u.id].flash = 0.24
				else:
					room.party[0]["hp"] = maxi(0, int(room.party[0]["hp"]) - int(ev.n))
					room._refresh_hud()
					top.hero_flash = 0.24
				await _wait(0.12)
			"die":
				if arts.has(u.id):
					var a: FoeArt = arts[u.id]
					arts.erase(u.id)
					await a.die()
			"skip":
				if arts.has(u.id):
					arts[u.id].wobble = 0.3
				await _wait(0.3)
			"wake":
				if arts.has(u.id):
					arts[u.id].stun = 0
				await _wait(0.1)
	if top.staff_on:
		await top.staff_in()
	_sync()


## 화면을 계산 결과에 맞춘다(체력·기절·자리·방향)
func _sync() -> void:
	for u in fight.units:
		if u.ally or not arts.has(u.id):
			continue
		var a: FoeArt = arts[u.id]
		a.hp = u.hp
		a.stun = 2 if u.stun > 0 else (1 if u.hold > 0 else 0)
		a.cell = u.cell
		a.position = room.foot(u.cell)
		a.facing = DIRS.find(u.face)
	room.party[0]["hp"] = fight.hero().hp
	room._refresh_hud()


func _head(u: Fight.Unit) -> Vector2:
	var p: Vector2 = arts[u.id].position if arts.has(u.id) else room.player.position
	return p + Vector2(0, -36 - UP)


func _mid(at: Vector2i, uid: int) -> Vector2:
	var u: Fight.Unit = fight.by_id(uid)
	return (room.foot(u.cell) + room.foot(at)) / 2.0 + Vector2(0, -12 - UP)


func _shake(u: Fight.Unit) -> void:
	if u != null and arts.has(u.id):
		arts[u.id].wobble = 0.2


func _walk_foe(u: Fight.Unit, path: Array) -> void:
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	for i in range(1, path.size()):
		var d: Vector2i = path[i] - path[i - 1]
		a.facing = DIRS.find(d)
		await a.hop(room.foot(path[i - 1]), room.foot(path[i]))
		a.cell = path[i]
	await _wait(0.05)


func _strike(u: Fight.Unit, ev: Dictionary) -> void:
	var d: Vector2i = ev.dir
	if u.ally:
		if d != Vector2i.ZERO:
			room.facing = DIRS.find(d)
			room._show_frame()
		if ev.kind == "stretch":
			var from: Vector2 = room.player.position + Vector2(0, -14 - UP) + Vector2(d) * 6
			var to: Vector2 = from + Vector2(d) * 32.0 * maxf(0.5, float(ev.len))
			if ev.t >= 0:
				to = room.foot(ev.at) + Vector2(0, -14 - UP) - Vector2(d) * 10
			await top.staff_out(from, to)
		else:
			await _lunge(room.wk_sprite, d)
		return
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	if d != Vector2i.ZERO:
		a.facing = DIRS.find(d)
	if ev.kind == "shoot":
		var t: Fight.Unit = fight.by_id(ev.t)
		await top.arrow(a.position + Vector2(0, -16 - UP), room.foot(t.cell) + Vector2(0, -16 - UP))
	else:
		await _lunge(a.sprite, d)


func _lunge(s: Node2D, d: Vector2i) -> void:
	var tw := create_tween()
	tw.tween_property(s, "position", Vector2(d) * LUNGE, 0.06)
	tw.tween_property(s, "position", Vector2.ZERO, 0.09)
	await tw.finished


func _slide(u: Fight.Unit, from: Vector2i, to: Vector2i) -> void:
	var n := Fight.man(from, to)
	if u.ally:
		var tw := create_tween()
		tw.tween_property(room.player, "position", room.foot(to), SLIDE_T * n)
		await tw.finished
		room.place_player(to)
		return
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	var tw2 := create_tween()
	tw2.tween_property(a, "position", room.foot(to), SLIDE_T * n)
	if top.staff_on:
		top.staff_follow(room.foot(to) + Vector2(0, -14 - UP) - Vector2(to - from).normalized() * 10, SLIDE_T * n)
	await tw2.finished
	a.cell = to


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


# ---------- 손오공 걷기 ----------
func _hero_walk(path: Array) -> void:
	for c in path:
		var d: Vector2i = c - room.player_cell
		room._start_hop(d)
		while room.hop_t >= 0.0 or room.land_t > 0.0:
			await get_tree().process_frame


func physics(delta: float) -> void:
	room.tick(Vector2i.ZERO, delta)
	if flee_t > 0.0:
		flee_t -= delta
	# 방향키를 누르고 있으면 다 걸은 뒤 그쪽으로 한 칸씩 계속 걷는다(첫 칸은 키를 누를 때 handle이). 걷기만 한다:
	# 요괴·이동 범위 끝에 막히면 선다(찌르기를 겨누려면 다시 누른다). 걷는 동안 새로 누른 방향은 다 걸은 뒤 한 칸
	for i in 4:
		var d: Vector2i = DIRS[i]
		var on: bool = Input.is_action_pressed(room.DIR_ACTIONS[i]) or Input.is_key_pressed(room.DIR_KEYS[i])
		if on and not held.has(d):   # 키 입력(handle)이 받지 못한 새 누름: 걷는 중이면 다 걸은 뒤 한 칸
			held.append(d)
			held_t = 0.0
			if walking:
				queued = d
		elif not on and held.has(d):
			held.erase(d)
	held_t = held_t + delta if not held.is_empty() else 0.0
	if busy or aim != "" or done != "":
		return
	var nxt := queued
	queued = Vector2i.ZERO
	if nxt == Vector2i.ZERO and not held.is_empty() and held_t >= HOLD_DELAY:
		nxt = held.back()
	if nxt != Vector2i.ZERO:
		_walk_on(nxt)


## 누르고 있는 방향으로 한 칸 더(이번 턴 이동 범위 안의 빈 칸일 때만)
func _walk_on(d: Vector2i) -> void:
	var h := fight.hero()
	var to := h.cell + d
	if fight.unit_at(to) == null and fight.reach(h).has(to):
		_move_hero(to)


# ---------- 조작 ----------
## 방(RoomDesign._unhandled_input)이 넘겨준다. 받았으면 true
func handle(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		_set_hover(_mouse_cell())
		return false
	if busy or done != "":
		return false
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(_mouse_cell())
			return true
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_cancel()
			return true
		return false
	if not (event is InputEventKey and event.pressed and not event.echo):
		return false
	var d := _key_dir(event)
	if d != Vector2i.ZERO:
		if not held.has(d):   # 이 누름은 여기서 한 칸 걸었다: physics가 새 누름으로 다시 세지 않게
			held.append(d)
			held_t = 0.0
		_press_dir(d)
		return true
	match event.keycode:
		KEY_1, KEY_Q:
			_toggle_stretch()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_confirm()
		KEY_ESCAPE, KEY_BACKSPACE:
			_cancel()
		KEY_F:
			if flee_t > 0.0:
				flee()
			else:
				flee_t = 2.0
				room.show_toast("한 번 더 F를 누르면 도망친다(체력 -3)")
		_:
			return false
	return true


func _key_dir(event: InputEventKey) -> Vector2i:
	for i in 4:
		if event.is_action_pressed(room.DIR_ACTIONS[i]) or event.keycode == room.DIR_KEYS[i]:
			return DIRS[i]
	return Vector2i.ZERO


func _mouse_cell() -> Vector2i:
	var p: Vector2 = room.get_global_mouse_position()
	return Vector2i(floori(p.x / room.CS), floori(p.y / room.CS))


func _set_hover(c: Vector2i) -> void:
	if c == hover:
		return
	hover = c
	if not busy and done == "":
		if aim == "stretch":
			var d := _dir_to(c)
			if d != Vector2i.ZERO and d != aim_dir:
				aim_dir = d
				preview = fight.preview("stretch", d)
		elif aim == "" or aim == "poke":
			var o := fight.unit_at(c)
			var h := fight.hero()
			if o != null and not o.ally and Fight.man(o.cell, h.cell) == 1:
				aim = "poke"
				aim_t = o.id
				preview = fight.preview("poke", o.id)
			elif aim == "poke" and aim_from_mouse:
				aim = ""
				aim_t = -1
				preview = {}
	_refresh()



## 손오공에서 c쪽(같은 줄이면 그 방향, 아니면 가로·세로 중 큰 쪽)
func _dir_to(c: Vector2i) -> Vector2i:
	return Fight.away(fight.hero().cell, c)


func _press_dir(d: Vector2i) -> void:
	var h := fight.hero()
	aim_from_mouse = false
	if aim == "stretch":
		if aim_dir == d:
			_confirm()
		else:
			aim_dir = d
			preview = fight.preview("stretch", d)
			room.facing = DIRS.find(d)
			room._show_frame()
			_refresh()
		return
	var to := h.cell + d
	var o := fight.unit_at(to)
	if o != null and not o.ally:
		if aim == "poke" and aim_t == o.id:
			_confirm()
		else:
			aim = "poke"
			aim_t = o.id
			preview = fight.preview("poke", o.id)
			room.facing = DIRS.find(d)
			room._show_frame()
			_refresh()
		return
	aim = ""
	preview = {}
	if fight.reach(h).has(to):
		_move_hero(to)
	else:
		room.facing = DIRS.find(d)
		room._show_frame()
		_refresh()


func _move_hero(to: Vector2i) -> void:
	var h := fight.hero()
	var path := fight.path_to(h, to)
	if path.is_empty():
		return
	busy = true
	walking = true
	fight.move_to(h, to)
	_refresh()
	await _hero_walk(path)
	walking = false
	busy = false
	_refresh()


func _click(c: Vector2i) -> void:
	var h := fight.hero()
	aim_from_mouse = true
	if aim == "stretch":
		var d := _dir_to(c)
		if d != Vector2i.ZERO:
			aim_dir = d
			_confirm()
		return
	var o := fight.unit_at(c)
	if o != null and not o.ally:
		if Fight.man(o.cell, h.cell) == 1:
			aim = "poke"
			aim_t = o.id
			_confirm()
			return
		# 떨어진 요괴: 등 뒤 칸부터, 그다음 가까운 붙은 칸으로 다가가 겨눈다
		var r := fight.reach(h)
		var best := NO
		var bs := 1e9
		for d in Fight.D4:
			var n: Vector2i = o.cell + d
			if not r.has(n):
				continue
			var sc: float = r[n] - (10.0 if Fight.back_of(o.cell, o.face, n) else 0.0)
			if sc < bs:
				bs = sc
				best = n
		if best != NO:
			await _move_hero(best)
			aim = "poke"
			aim_t = o.id
			preview = fight.preview("poke", o.id)
			room.facing = DIRS.find(o.cell - h.cell)
			room._show_frame()
			_refresh()
		return
	if c == h.cell:
		return
	if fight.reach(h).has(c):
		aim = ""
		preview = {}
		_move_hero(c)


func _toggle_stretch() -> void:
	var h := fight.hero()
	if aim == "stretch":
		_cancel()
		return
	if not fight.stretch_ready(h):
		room.show_toast("여의봉 늘리기: %d턴 뒤에 다시 쓴다" % h.cool)
		return
	aim = "stretch"
	aim_dir = DIRS[room.facing]
	for d in DIRS:   # 맞힐 요괴가 있는 쪽을 먼저
		if fight.stretch_target(h, d) != null and fight.stretch_target(h, aim_dir) == null:
			aim_dir = d
	preview = fight.preview("stretch", aim_dir)
	_refresh()


func _confirm() -> void:
	var h := fight.hero()
	if aim == "stretch":
		if fight.stretch(h, aim_dir):
			_after_act()
		return
	if aim == "poke":
		var t := fight.by_id(aim_t)
		if t != null and fight.poke(h, t):
			_after_act()
		return
	if fight.wait(h):
		room.show_toast("대기")
		_after_act()


func _cancel() -> void:
	if aim != "":
		aim = ""
		aim_t = -1
		preview = {}
		_refresh()
		return
	var h := fight.hero()
	if h.cell != h.origin:
		_move_hero(h.origin)


# ---------- 표시 ----------
func _refresh() -> void:
	marks.queue_redraw()
	top.queue_redraw()
	var h := fight.hero()
	var t := "%d턴" % fight.turn
	if busy and not walking:
		hint.text = t + " · 요괴 차례" if fight.phase == "foe" or (busy and done == "" and h.acted) else t
	else:
		var sk := "1 여의봉 늘리기" + ("" if fight.stretch_ready(h) else "(%d턴 뒤)" % h.cool)
		if aim == "stretch":
			hint.text = "%s · 여의봉 늘리기: 방향키로 방향, Space 확정, Esc 취소" % t
		elif aim == "poke":
			hint.text = "%s · 찌르기: 한 번 더 누르거나 Space, Esc 취소" % t
		else:
			hint.text = "%s · 이동 %d/%d · 요괴 쪽으로 누르면 찌르기 · %s · Space 대기 · F 도망" % [t, fight.reach(h).get(h.cell, 0), h.move, sk]
	hint.add_theme_color_override("font_color", room.pcol(4))
	var o := fight.unit_at(hover)
	if o != null and not o.ally:
		var st := " · 기절" if o.stun > 0 else (" · 기절(곧 깨어남)" if o.hold > 0 else "")
		info.text = "%s  체력 %d/%d · 공격 %d · 이동 %d%s%s" % [o.name, o.hp, o.max_hp, o.atk, o.move + o.chase, " · 사거리 %d" % o.reach_l if o.reach_l > 1 else "", st]
	else:
		info.text = ""
	info.add_theme_color_override("font_color", room.pcol(4))


## 3×5 도트 글자(HUD 글꼴)를 dot 픽셀 크기로, 둘레 0번 테두리
static func pix_text(ci: CanvasItem, at: Vector2, t: String, slot: int, dot := 2.0) -> void:
	var font: Dictionary = RoomDesign.HudArt.FONT
	var w := t.length() * 4 - 1
	var o := at - Vector2(w * dot / 2.0, 5 * dot)
	for pass_i in 2:
		var x := 0
		for ch in t:
			var g: Array = font.get(ch, [])
			for j in g.size():
				for k in (g[j] as String).length():
					if g[j][k] == "1":
						var p := o + Vector2(x + k, j) * dot
						if pass_i == 0:
							ci.draw_rect(Rect2(p - Vector2(dot, dot), Vector2(dot * 3, dot * 3)), RoomDesign.ix(0))
						else:
							ci.draw_rect(Rect2(p, Vector2(dot, dot)), RoomDesign.ix(slot))
			x += 4


static func pix_pattern(ci: CanvasItem, at: Vector2, rows: Array, dot := 2.0, outline := true) -> void:
	var h := rows.size()
	var w := (rows[0] as String).length()
	var o := at - Vector2(w, h) * dot / 2.0
	for pass_i in (2 if outline else 1):
		for j in h:
			for k in w:
				var ch: String = rows[j][k]
				if ch == ".":
					continue
				var p := o + Vector2(k, j) * dot
				if outline and pass_i == 0:
					ci.draw_rect(Rect2(p - Vector2(dot, dot), Vector2(dot * 3, dot * 3)), RoomDesign.ix(0))
				elif not outline or pass_i == 1:
					ci.draw_rect(Rect2(p, Vector2(dot, dot)), RoomDesign.ix(int(ch)))


## 바닥 표시: 이동 범위 · 겨눔 · 밀려날 길
class Marks extends Node2D:
	var view

	## 칸 네 귀퉁이에 ㄱ자(길이 len픽셀, 칸 안쪽(격자선 사이 30픽셀)에서 inset픽셀 안. 네 변 똑같이)
	func _corners(c: Vector2i, slot: int, len := 6.0, inset := 0.0) -> void:
		var col := RoomDesign.ix(slot)
		var x0 := c.x * 32 + 2 + inset
		var y0 := c.y * 32 + 2 + inset
		var x1 := c.x * 32 + 30 - inset
		var y1 := c.y * 32 + 30 - inset
		for p in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x0, y1), Vector2(x1, y1)]:
			var hx: float = p.x if p.x == x0 else p.x - len + 2
			var vy: float = p.y if p.y == y0 else p.y - len + 2
			draw_rect(Rect2(hx, p.y, len, 2), col)
			draw_rect(Rect2(p.x, vy, 2, len), col)

	func _draw() -> void:
		var v = view
		if v == null or v.done != "":
			return
		var f: Fight = v.fight
		var h := f.hero()
		if not v.busy or v.walking:   # 걷는 동안에도 이번 턴 이동 범위(시작 칸 기준이라 그대로)를 깔아 둔다
			# 이번 턴에 설 수 있는 칸: 칸을 짙은 1번으로 깔고 둘레(바깥과 맞닿은 변)에 2번 선, 시작 칸은 3번 귀퉁이
			var r := f.reach(h)
			for c in r:
				draw_rect(Rect2(Vector2(c) * 32, Vector2(32, 32)), RoomDesign.ix(1, 0.55))
			# 칸 경계선은 모두 같은 격자선 위에: 경계 바로 오른쪽·아래 2픽셀(1도트). 바깥과 맞닿은 경계는 이어진 선,
			# 안쪽 칸끼리 맞닿은 경계는 점선(1도트 칠하고 1도트 비움, 격자 교차점에서 시작해 옆 칸으로 끊김 없이 이어진다)
			for c in r:
				var o := Vector2(c) * 32
				for side in 4:
					var n: Vector2i = c + [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT][side]
					var inner := r.has(n)
					if inner and (side == 0 or side == 2):
						continue   # 안쪽 경계는 위·왼쪽 칸이 그린다(한 번만)
					var horiz := side < 2
					var at := o + Vector2(0, 32 if side == 1 else 0) if horiz else o + Vector2(32 if side == 3 else 0, 0)
					if not inner:
						draw_rect(Rect2(at, Vector2(34, 2) if horiz else Vector2(2, 34)), RoomDesign.ix(2))
					else:
						for k in range(0, 32, 4):
							draw_rect(Rect2(at + (Vector2(k, 0) if horiz else Vector2(0, k)), Vector2(2, 2)), RoomDesign.ix(2))
			if h.origin != h.cell:
				_corners(h.origin, 3, 6.0, 2.0)
			if r.has(v.hover) and v.hover != h.cell and v.aim == "" and not v.walking:
				_corners(v.hover, 4, 8.0, 0.0)
		if v.aim == "stretch":
			var line: Array = f.stretch_line(h.cell, v.aim_dir)
			for c in line:
				for k in range(4, 30, 4):
					var p := Vector2(c) * 32 + (Vector2(k, 16) if v.aim_dir.y == 0 else Vector2(16, k))
					draw_rect(Rect2(p, Vector2(2, 2)), RoomDesign.ix(7))
			var t := f.stretch_target(h, v.aim_dir)
			if t != null:
				_corners(t.cell, 6, 8.0, 0.0)
		elif v.aim == "poke":
			var t := f.by_id(v.aim_t)
			if t != null:
				_corners(t.cell, 6, 8.0, 0.0)
		for id in v.preview:
			var u := f.by_id(id)
			var p: Dictionary = v.preview[id]
			if u == null or p.cell == u.cell:
				continue
			var a := Vector2(u.cell) * 32 + Vector2(16, 16)
			var b := Vector2(p.cell) * 32 + Vector2(16, 16)
			var n := int(a.distance_to(b) / 6.0)
			for k in range(1, n):
				draw_rect(Rect2((a.lerp(b, float(k) / n) / 2.0).floor() * 2.0, Vector2(2, 2)), RoomDesign.ix(4))
			var q := Vector2(p.cell) * 32
			for e in [Rect2(8, 8, 18, 2), Rect2(8, 24, 18, 2), Rect2(8, 8, 2, 18), Rect2(24, 8, 2, 18)]:   # 멈출 칸 네모(도트 격자에 맞춰)
				draw_rect(Rect2(q + e.position, e.size), RoomDesign.ix(4))


## 위 표시: "!" · 피해 숫자 · 불꽃 · 여의봉 · 화살 · 미리보기 숫자
class Top extends Node2D:
	var view
	var bang := 0.0
	var nums: Array = []          # {p, s, slot, t}
	var sparks: Array = []        # {p, t}
	var staff_end := Vector2.ZERO
	var staff_from := Vector2.ZERO
	var staff_on := false
	var arrow_p := Vector2.ZERO
	var arrow_on := false
	var hero_flash := 0.0

	func float_num(p: Vector2, s: String, slot: int) -> void:
		nums.append({"p": p, "s": s, "slot": slot, "t": 0.0})

	## 여의봉이 손오공 손에서 to까지 늘어난다(밀리는 요괴를 따라 더 늘어나고, staff_in으로 줄어든다)
	func staff_out(from: Vector2, to: Vector2) -> void:
		staff_from = from
		staff_end = from
		staff_on = true
		var tw := create_tween()
		tw.tween_property(self, "staff_end", to, 0.07)
		await tw.finished

	func staff_follow(to: Vector2, t: float) -> void:
		var tw := create_tween()
		tw.tween_property(self, "staff_end", to, t)

	func staff_in() -> void:
		await get_tree().create_timer(0.08).timeout
		var tw := create_tween()
		tw.tween_property(self, "staff_end", staff_from, 0.1)
		await tw.finished
		staff_on = false

	func arrow(from: Vector2, to: Vector2) -> void:
		arrow_on = true
		arrow_p = from
		var tw := create_tween()
		tw.tween_property(self, "arrow_p", to, from.distance_to(to) / 520.0)
		await tw.finished
		arrow_on = false

	func _process(delta: float) -> void:
		bang = maxf(0.0, bang - delta)
		hero_flash = maxf(0.0, hero_flash - delta)
		for n in nums:
			n.t += delta
		nums = nums.filter(func(n): return n.t < 0.8)
		for s in sparks:
			s.t -= delta
		sparks = sparks.filter(func(s): return s.t > 0.0)
		if view != null and is_instance_valid(view.room.wk_sprite):
			view.room.wk_sprite.visible = int(hero_flash * 25) % 2 == 0
		queue_redraw()

	func _draw() -> void:
		var v = view
		if v == null:
			return
		var room = v.room
		var hp: Vector2 = room.player.position
		if bang > 0.0:
			FightView.pix_pattern(self, hp + Vector2(0, -44 - FightView.UP), FightView.BANG, 2.0)
		var h: Fight.Unit = v.fight.hero()
		if h.stun > 0 and v.done == "":
			FightView.pix_pattern(self, hp + Vector2(0, -40 - FightView.UP), FightView.STAR, 2.0)
		if staff_on:
			var d := (staff_end - staff_from)
			var n := int(d.length() / 2.0)
			var u := d.normalized()
			var side := Vector2(-u.y, u.x)
			for k in n + 1:
				var p := (staff_from + u * k * 2.0).round()
				draw_rect(Rect2(p - side * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
				draw_rect(Rect2(p, Vector2(2, 2)), RoomDesign.ix(5))
			draw_rect(Rect2(staff_end.round() - Vector2(1, 1), Vector2(4, 4)), RoomDesign.ix(7))
		if arrow_on:
			draw_rect(Rect2(arrow_p.round() - Vector2(2, 2), Vector2(4, 4)), RoomDesign.ix(0))
			draw_rect(Rect2(arrow_p.round() - Vector2(1, 1), Vector2(2, 2)), RoomDesign.ix(4))
		for s in sparks:
			FightView.pix_pattern(self, s.p, FightView.SPARK, 2.0)
		for n in nums:
			var k: float = n.t / 0.8
			FightView.pix_text(self, n.p + Vector2(0, -10.0 * minf(1.0, k * 2.0)).round(), n.s, n.slot, 2.0)
		# 미리보기: 들어갈 피해(쓰러지면 X), 기절할 요괴는 빈 별
		for id in v.preview:
			var u: Fight.Unit = v.fight.by_id(id)
			var p: Dictionary = v.preview[id]
			if u == null:
				continue
			var at: Vector2 = room.foot(p.cell) + Vector2(0, -40 - FightView.UP)
			var dmg: int = u.hp - int(p.hp)
			if int(p.hp) <= 0:
				FightView.pix_pattern(self, at, FightView.KILL, 2.0)
			elif dmg > 0:
				FightView.pix_text(self, at, str(dmg), 7, 2.0)
			if p.stun and int(p.hp) > 0:
				FightView.pix_pattern(self, at + Vector2(14, 0), FightView.STAR_HOLLOW, 2.0)


## 요괴 그림 하나: 칸칸이 뛰기, 숨쉬기·깜빡임, 체력 칸, 기절 별
class FoeArt extends Node2D:
	const TEX := "res://art/glyph/yokai_walk.png"
	var view
	var sprite: Sprite2D
	var art := 0
	var facing := 0
	var cell := Vector2i.ZERO
	var hp := 1
	var max_hp := 1
	var elite := false
	var stun := 0              # 2 기절 · 1 쉬고 난 뒤 아직 기절 · 0
	var lift := 0.0
	var drop := 0.0            # 나타날 때 위에서 떨어지는 몫(1 → 0)
	var row := 0
	var idle_t := 0.0
	var flash := 0.0
	var wobble := 0.0
	var hop_n := 0
	var gone := false

	func _ready() -> void:
		idle_t = randf() * 3.0
		var sh := RoomDesign.FootShadow.new()
		sh.position.y = -FightView.UP
		add_child(sh)
		sprite = Sprite2D.new()
		sprite.texture = load(TEX)
		sprite.centered = false
		sprite.region_enabled = true
		sprite.scale = Vector2(2, 2)
		sprite.offset = Vector2(-8, -15 - RoomDesign.STAND_UP)
		add_child(sprite)
		_frame()

	func hop(from: Vector2, to: Vector2) -> void:
		hop_n += 1
		row = 1 if hop_n % 2 == 1 else 3
		var t := 0.0
		while t < FightView.HOP_T:
			await get_tree().process_frame
			t += get_process_delta_time()
			var k := minf(1.0, t / FightView.HOP_T)
			position = from.lerp(to, k).round()
			lift = FightView.LIFT * 4.0 * k * (1.0 - k)
		position = to
		lift = 0.0
		row = 0
		idle_t = 0.0
		await get_tree().create_timer(FightView.LAND_T).timeout

	func die() -> void:
		gone = true
		for i in 4:
			visible = false
			await get_tree().create_timer(0.06).timeout
			visible = true
			await get_tree().create_timer(0.06).timeout
		queue_free()

	func vanish() -> void:
		gone = true
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.3)

	func _process(delta: float) -> void:
		idle_t += delta
		flash = maxf(0.0, flash - delta)
		wobble = maxf(0.0, wobble - delta)
		if lift == 0.0 and row in [0, 4, 5]:
			if stun > 0:
				row = 0
			elif fmod(idle_t, 3.7) < 0.12 and idle_t > 1.0:
				row = 5
			else:
				row = 4 if int(idle_t / 0.6) % 2 == 1 else 0
		_frame()
		queue_redraw()

	func _frame() -> void:
		if sprite == null:
			return
		sprite.region_rect = Rect2(art * 64 + facing * 16, row * 16, 16, 16)
		var wob := (1.0 if int(wobble * 40) % 2 == 0 else -1.0) * 2.0 if wobble > 0.0 else 0.0
		sprite.position.x = wob if sprite.position.y == 0.0 else sprite.position.x
		sprite.offset.y = -15 - RoomDesign.STAND_UP - roundi(lift) - roundi(drop * 30.0)
		sprite.visible = int(flash * 25) % 2 == 0
		modulate.a = minf(modulate.a, 1.0) if gone else (1.0 - drop * 0.6)

	func _draw() -> void:
		if gone or drop > 0.5:
			return
		# 체력 칸: 칸마다 2도트, 사이 1도트(6번 남은 칸 · 1번 잃은 칸), 둘레 0번
		var w := max_hp * 3 - 1
		var x0 := -w
		var y := -38 - FightView.UP - roundi(lift) * 2
		draw_rect(Rect2(x0 - 2, y - 2, w * 2 + 4, 6), RoomDesign.ix(0))
		for i in max_hp:
			draw_rect(Rect2(x0 + i * 6, y, 4, 2), RoomDesign.ix(6 if i < hp else 1))
		if elite:
			draw_rect(Rect2(x0 - 6, y, 2, 2), RoomDesign.ix(7))
		if stun > 0:
			FightView.pix_pattern(self, Vector2(0, y - 10), FightView.STAR if stun == 2 else FightView.STAR_HOLLOW, 2.0)
