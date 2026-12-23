class_name LookMode
extends Node2D
## 살펴보기(Tab): 손오공 대신 금빛 커서가 칸을 옮겨 다니고, 커서 아래 칸이 무엇인지 화면 아래 정보 칸에 보인다.
## - 방향키·WASD로 한 칸씩(누르고 있으면 이어서), 커서가 화면 가장자리로 가면 카메라가 따라간다
## - Shift + 방향키: 그쪽에서 가장 가까운 캐릭터로 건너뛴다(전투 중엔 살아 있는 유닛, 밖에서는 손오공과 사람). 누르고 있어도 한 번만
## - 전투 중에 요괴를 가리키면 그 요괴가 다음 차례에 닿는 곳(걸어서 칠 수 있는 칸)을 붉은 점선으로 두른다
## - Space / Enter: 커서 아래 캐릭터를 자세히(아군 → 캐릭터 창, 요괴 → 요괴 정보). Tab·Esc로 돌아간다
## 방(RoomDesign)에 붙는 월드 그림(커서·닿는 곳)이고, 정보 칸(Panel)은 화면 위 층에 따로 붙인다

const REPEAT_T := 0.22      # 누르고 있으면 이만큼 뒤부터
const REPEAT_EVERY := 0.07  # 이만큼마다 한 칸
var room                    # RoomDesign
var cell := Vector2i.ZERO
var threat := {}            # 커서 아래 요괴가 다음 차례에 닿는 칸
var panel: InfoPanel
var held := Vector2i.ZERO
var held_t := 0.0
var t := 0.0


func _init(r) -> void:
	room = r
	material = CanvasItemMaterial.new()   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다(어둠·빛과 상관없이 또렷하게)
	z_index = 20


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	panel = InfoPanel.new()
	panel.look = self
	layer.add_child(panel)
	cell = room.look_start()
	_moved()


func _process(delta: float) -> void:
	t += delta
	var d := Vector2i.ZERO
	for i in 4:
		if Input.is_action_pressed(room.DIR_ACTIONS[i]) or Input.is_key_pressed(room.DIR_KEYS[i]):
			d = room.DIRS[i]
	if d == Vector2i.ZERO or d != held:
		held = d
		held_t = 0.0
	elif d != Vector2i.ZERO and not Input.is_key_pressed(KEY_SHIFT):   # 건너뛰기는 누르고 있어도 한 번만
		held_t += delta
		if held_t >= REPEAT_T:
			held_t -= REPEAT_EVERY
			move(d)
	queue_redraw()


## 키 하나(방(RoomDesign)이 넘겨준다). 받았으면 true
func handle(e: InputEvent) -> bool:
	if not (e is InputEventKey and e.pressed):
		return e is InputEventKey   # 떼는 것도 삼킨다(걷기로 새지 않게)
	if e.echo:
		return true
	for i in 4:
		if e.is_action_pressed(room.DIR_ACTIONS[i]) or e.keycode == room.DIR_KEYS[i]:
			held = room.DIRS[i]
			held_t = 0.0
			if e.shift_pressed:
				jump(room.DIRS[i])
			else:
				move(room.DIRS[i])
			return true
	match e.keycode:
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			room.look_open(cell)
		KEY_TAB, KEY_ESCAPE:
			room.set_look(false)
	return true


func move(d: Vector2i) -> void:
	var n: Vector2i = cell + d
	if not room.look_ok(n):
		return
	cell = n
	_moved()


## Shift + 방향키: d쪽에서 가장 가까운 캐릭터 칸으로. 그쪽에 아무도 없으면 그대로
func jump(d: Vector2i) -> void:
	var n := pick_toward(cell, d, room.look_people())
	if n == cell:
		return
	cell = n
	_moved()


## from에서 d쪽으로 가장 가까운 칸(cells 중). 그쪽 90도 부채꼴 안을 먼저 보고(앞으로 간 만큼 + 옆으로 비낀 만큼 ×2가 작은 것,
## 같으면 실제로 가까운 것), 부채꼴에 없으면 그쪽 반쪽 전체에서 같은 식으로. 아무것도 없으면 from
static func pick_toward(from: Vector2i, d: Vector2i, cells: Array) -> Vector2i:
	var best := from
	var best_k := INF
	var best_r := 0
	for c in cells:
		var v: Vector2i = c - from
		var ahead := v.x * d.x + v.y * d.y
		if ahead <= 0:
			continue
		var side := absi(v.x * d.y - v.y * d.x)
		var k := float(ahead + side * 2) + (1000.0 if side > ahead else 0.0)
		var r := v.length_squared()
		if k < best_k or (k == best_k and r < best_r):
			best_k = k
			best_r = r
			best = c
	return best


func _moved() -> void:
	threat = room.look_threat(cell)
	if panel != null:
		panel.info = room.look_info(cell)
		panel.queue_redraw()
	queue_redraw()


## 화면이 바뀌었다(전투가 끝났다 등): 같은 칸을 다시 본다
func refresh() -> void:
	_moved()


func _draw() -> void:
	var red: Color = room.pcol(6)
	for c in threat:   # 닿는 곳: 옅은 붉은 칸 + 바깥 경계 점선
		var o: Vector2 = Vector2(c) * room.CS
		draw_rect(Rect2(o, Vector2(room.CS, room.CS)), Color(red, 0.14))
		for k in 4:
			var n: Vector2i = c + room.D4[k]
			if threat.has(n):
				continue
			for i in range(0, room.CS, 4):
				var p: Vector2 = o + [Vector2(room.CS - 2, i), Vector2(0, i), Vector2(i, room.CS - 2), Vector2(i, 0)][k]
				draw_rect(Rect2(p, Vector2(2, 2)), red)
	# 커서: 금빛 네 귀퉁이(천천히 숨 쉬듯 조금 벌어졌다 좁혀진다)
	var gold: Color = room.pcol(7)
	var k := 2.0 if fmod(t, 1.0) < 0.5 else 0.0
	var r := Rect2(Vector2(cell) * room.CS + Vector2(1, 1) - Vector2(k, k), Vector2(30, 30) + Vector2(k, k) * 2)
	var L := 8.0
	for p in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		var sx: float = 1.0 if p.x == r.position.x else -1.0
		var sy: float = 1.0 if p.y == r.position.y else -1.0
		draw_rect(Rect2(p.x if sx > 0 else p.x - L, p.y if sy > 0 else p.y - 2, L, 2), gold)
		draw_rect(Rect2(p.x if sx > 0 else p.x - 2, p.y if sy > 0 else p.y - L, 2, L), gold)


## 필드와 전투에서 같은 위치를 유지한다. 설명이 길면 위로 늘어난다.
class InfoPanel extends Control:
	const WIDTH := 408
	const ROW := 14
	const KEYS := [["방향키", "이동"], ["Shift + 방향키", "인물 선택"], ["Tab", "닫기"]]
	const TILES := {
		"풀밭": [".......", "...3...", ".3.3..3", "..32.3.", "3.2322.", ".2121.2", "......."],
		"들꽃": ["....4..", "...474.", ".3..4..", "..3.2.3", "3.2223.", ".2121..", "......."],
		"나무": ["...3...", "..333..", ".33222.", "..232..", ".33322.", "3222221", "...5..."],
		"대나무": [".3..2.3", "..3.23.", "3.2.3..", ".33.2.3", "..2.23.", "..2.3..", "..1.2.."],
		"돌계단": ["..444..", "..111..", ".22222.", ".11111.", "2222222", "1111111", "......."],
		"흙길": ["...55..", "....55.", "...55..", "..55..5", ".55....", ".555.5.", ".5555.."],
		"물": [".......", "...4...", "..424.2", "22...2.", "...2...", ".22.222", "......."],
		"바위": [".......", "..444..", ".42222.", ".22112.", "2211112", "1111111", "......."],
		"낭떠러지": ["5555...", "115..7.", "151..7.", "11..777", "11...7.", "1......", "1......"],
		"석등": ["...4...", ".44444.", "2222222", ".27772.", ".22222.", "...2...", ".22222."],
		"굴 입구": ["..555..", ".55551.", "5511151", "51...11", "51...11", "51...11", "1.....1"],
		"떠도는 그림자": [".......", "..111..", ".11111.", "1611161", "1161611", ".11111.", "......."],
	}
	const ALIAS := {"긴풀":"풀밭", "갈대":"풀밭", "깊은 물":"물", "절벽":"바위", "흑풍동":"굴 입구"}
	const MAP_ICONS := {"어둠":"exploring", "작은 함":"treasure", "빈 함":"treasure", "붉은 궤짝":"treasure", "빈 궤짝":"treasure", "불바닥":"rest"}
	var look
	var info := {}
	var bottom_rect := Rect2()
	var above := false

	# 넓게 보기나 방 끝에서도 커서가 안내에 가리지 않도록 필요한 동안만 위에 놓는다.
	func _process(_delta: float) -> void:
		if bottom_rect.size == Vector2.ZERO:
			return
		var trs: Transform2D = look.get_global_transform_with_canvas()
		var cursor: Rect2 = trs * Rect2(Vector2(look.cell) * RoomDesign.CS, Vector2.ONE * RoomDesign.CS)
		var overlap := bottom_rect.grow(4).intersects(cursor)
		if overlap != above:
			above = overlap
			queue_redraw()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _picture(center: Vector2, accent: Color) -> void:
		var room = look.room
		var square := Rect2(center - Vector2(18, 18), Vector2(36, 36))
		draw_rect(square, room.pcol(0))
		PartyUI.draw_bracket(self, square, accent)
		if info.has("hp"):
			var tex: Texture2D = room.ui.foe_portrait(info.foe_art, info.get("elite", false)) if info.has("foe_art") else room.ui._portrait("wukong")
			draw_texture_rect(tex, square.grow(-2), false)
			return
		var rows: Array
		if info.has("mat"):
			rows = PartyUI.mat_rows(info.mat)
		elif info.has("equip"):
			rows = PartyUI.icon_rows(info.equip)
		else:
			var tile: String = "굴 입구" if info.has("cave") else ALIAS.get(info.title, info.title)
			rows = TILES.get(tile, RoomDesign.RoomMap.ICON[MAP_ICONS.get(tile, "event")])
		if rows.is_empty():
			rows = RoomDesign.RoomMap.ICON.event
		PartyUI.icon(self, (center - Vector2(rows[0].length(), rows.size()) * 1.5).round(), rows, 3, room)

	func _draw() -> void:
		if info.is_empty():
			return
		var room = look.room
		var vs := get_viewport_rect().size
		var font := get_theme_default_font()
		var cream: Color = room.pcol(4)
		var gold: Color = room.pcol(7)
		var dim := FightView.head_col(room)
		var base: Color = room.pcol(0).lerp(room.pcol(1), 0.25)
		var edge: Color = base.lerp(room.pcol(2), 0.65)
		PartyUI.text(self, font, Vector2(vs.x / 2, 22), "살펴보기", 12, gold, 1)
		var cw := PartyUI.caps_width(self, KEYS)
		var margin := maxf(cw + 16, room.HUD_MARGIN + room.party_hud.size_d.x * room.MAP_SCALE + 10)
		var w := minf(WIDTH, vs.x - 2 * margin)
		var body := []
		var slots: Array = info.get("line_slots", [])
		var lines: Array = info.get("lines", [])
		for i in lines.size():
			var col: Color = room.pcol(slots[i]) if i < slots.size() else dim
			for line in PartyUI.wrap_text(font, lines[i], 10, w - 70):
				body.append([line, col])
		var hp: Array = info.get("hp", [])
		var count := body.size() + int(not hp.is_empty())
		var h := maxf(54, 31 + ROW * count)
		bottom_rect = Rect2(roundf((vs.x - w) / 2), vs.y - h - 8, w, h)
		var panel := bottom_rect
		if above:
			panel.position.y = 32
		draw_rect(Rect2(panel.position + Vector2(2, 3), panel.size), Color(Color.BLACK, 0.5))
		FightView.draw_box(self, panel, base, edge, 1)
		var center := panel.get_center().round()
		_picture(Vector2(panel.position.x + 27, center.y), gold)
		var pos := Vector2(panel.position.x + 57, center.y + 4 - count * ROW / 2.0)
		var title: String = info.title
		var tint: Color = room.pcol(info.get("slot", 4))
		PartyUI.text(self, font, pos, title, 12, tint.lerp(cream, 0.23))
		if info.has("sub"):
			var sep := pos + Vector2(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 9, 0)
			draw_rect(Rect2(sep - Vector2(0, 8), Vector2(1, 9)), edge)
			PartyUI.text(self, font, sep + Vector2(9, 0), info.sub, 9, dim)
		if info.get("open", false):
			var label := "Space / Enter"
			var key_w := PartyUI._cap_w(font, label)
			var cap := Rect2(panel.end.x - 40 - key_w, pos.y - 12, key_w, PartyUI.KeyCapsH)
			FightView.draw_key(self, cap, FightView.key_col(room), label, font, 9, room.pcol(0))
			PartyUI.text(self, font, Vector2(cap.end.x + 6, pos.y), "상세", 9, cream)
		if not hp.is_empty():
			pos.y += ROW
			PartyUI.bar(self, Rect2(pos.x, pos.y - 6, 54, 5), float(hp[0]) / maxf(1, hp[1]), room.pcol(6), FightView.slot_col(room))
			PartyUI.text(self, font, pos + Vector2(61, 0), "%d/%d" % hp, 10, cream)
			PartyUI.text(self, font, pos + Vector2(118, 0), info.stats, 10, cream)
		for line in body:
			pos.y += ROW
			PartyUI.text(self, font, pos, line[0], 10, line[1])
		PartyUI.draw_caps(self, Vector2(vs.x - cw - 10, vs.y - 49), KEYS, room)
