class_name LookMode
extends Node2D
## 살펴보기(Tab): 손오공 대신 금빛 커서가 칸을 옮겨 다니고, 커서 아래 칸이 무엇인지 화면 아래 정보 칸에 보인다.
## - 방향키·WASD로 한 칸씩(누르고 있으면 이어서), 커서가 화면 가장자리로 가면 카메라가 따라간다
## - 전투 중에 요괴를 가리키면 그 요괴가 다음 차례에 닿는 곳(걸어서 칠 수 있는 칸)을 붉은 점선으로 두른다
## - Space: 커서 아래 캐릭터를 자세히(아군 → 파티 창, 요괴 → 요괴 정보). Tab·Esc로 돌아간다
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
	elif d != Vector2i.ZERO:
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


## 화면 아래 정보 칸 + 위 가운데 '살펴보기' + 오른쪽 아래 키 칸
class InfoPanel extends Control:
	const W_FIELD := 380
	const H := 58
	var look
	var info := {}

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var room = look.room
		var vs := get_viewport_rect().size
		var font := get_theme_default_font()
		var bold := PartyUI.bold_font(font)
		PartyUI.text(self, bold, Vector2(vs.x / 2, 22), "살펴보기", 12, room.pcol(7), 1)
		var caps := [["방향키", "옮기기"]]
		if info.get("open", false):
			caps.append(["Space", "자세히"])
		caps.append(["Tab", "돌아가기"])
		var cw := PartyUI.caps_width(self, caps)
		PartyUI.draw_caps(self, Vector2(vs.x - 6 - cw, vs.y - H - 4 + 8), caps, room)
		var fighting: bool = room.fight_view != null
		var w := mini(W_FIELD, int(vs.x - cw - 24)) if not fighting else int(vs.x - cw - 24)
		var x := (vs.x - w) / 2.0 if not fighting else 6.0
		if not fighting:
			x = maxf(x, room.HUD_MARGIN + room.party_hud.size_d.x * room.MAP_SCALE + 8)
			x = minf(x, vs.x - cw - 18 - w)
		var r := Rect2(x, vs.y - H - 4, w, H)
		FightView.draw_box(self, r, Color(room.pcol(0), 0.9), FightView.line_col(room))
		if info.is_empty():
			return
		var tx := r.position.x + 10
		var ty := r.position.y + 17
		PartyUI.text(self, bold, Vector2(tx, ty), String(info.title), 12, room.pcol(int(info.get("slot", 4))))
		var tw := bold.get_string_size(String(info.title), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		if info.has("sub"):
			PartyUI.text(self, font, Vector2(tx + tw + 8, ty), String(info.sub), 9, room.pcol(4).darkened(0.35))
		var y := ty + 15
		if info.has("hp"):
			var hp: Array = info.hp
			PartyUI.text(self, font, Vector2(tx, y), "체력", 9, room.pcol(4).darkened(0.35))
			PartyUI.bar(self, Rect2(tx + 26, y - 6, 44, 4), float(hp[0]) / maxf(1.0, hp[1]), room.pcol(6), FightView.slot_col(room))
			PartyUI.text(self, bold, Vector2(tx + 76, y), "%d/%d" % hp, 9, room.pcol(4))
			PartyUI.text(self, font, Vector2(tx + 118, y), String(info.get("stats", "")), 9, room.pcol(4))
			y += 13
		for l in info.get("lines", []):
			PartyUI.text(self, font, Vector2(tx, y), String(l), 9, room.pcol(4).darkened(0.1 if not info.has("hp") else 0.35))
			y += 13
