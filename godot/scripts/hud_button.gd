class_name HudButton
extends Control
## 화면 오른쪽 아래 구석의 창 버튼(왼쪽 아래 파티 HUD와 짝). 오른쪽부터 [I 키][복주머니] 주머니 버튼 · 그 왼쪽 [C 키][사람] 캐릭터 버튼.
## 누르면 그 창(키와 같다, RoomDesign.open_window)
## - 그림은 HUD 그림(RoomDesign.HudArt "bag"·"char": 두 배 도트, 검은 테두리 + 부드러운 그늘, HUD_ALPHA 반투명)
## - 주머니: 새로 얻은 장비·소모품 수(room.new_items)는 주머니 오른쪽 위 붉은 둥근 칸에 크림 숫자. 늘면 주머니가 톡 튄다(POP). 주머니 창을 열면 0
## - 캐릭터: 남은 능력치 점(room.stat_pts(), 고비 레벨마다 하나)을 같은 뱃지로. 캐릭터 창에서 다 쓰면 없어진다
## - 키는 전투 키와 같은 모양(FightView.draw_key). 마우스를 올리면 키가 눌린 크림색이 되고 그림이 또렷해진다(손가락 커서)
## - 전투 중·창이 떠 있을 때·전체 지도를 펴면 파티 HUD와 함께 숨는다(room._refresh_hud)

const KEY_W := 16.0
const KEY_H := 16.0
const GAP := 5.0             # 키와 그림 사이
const BTN_GAP := 4.0         # 캐릭터 버튼과 주머니 버튼 사이(캐릭터 그림 자리에 뱃지 몫이 이미 있다)
const KEYS := {"bag": "I", "char": "C"}
const POP := 1.35            # 새 아이템이 늘면 이만큼 커졌다가
const POP_T := 0.3           # 이 시간에 제 크기로

var room                     # RoomDesign
var kind := "bag"            # bag 주머니 버튼 · char 캐릭터 버튼
var art                      # RoomDesign.HudArt(kind와 같은 그림)
var hot := false             # 마우스가 올라 있다
var shown_n := 0             # 마지막으로 그린 새 아이템 수(늘었는지 보려고)
var _tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	art = RoomDesign.HudArt.new()
	art.room = room
	art.kind = kind
	art.at = Vector2(KEY_W + GAP, 0)
	add_child(art)
	mouse_entered.connect(func(): hot = true; _look())
	mouse_exited.connect(func(): hot = false; _look())
	visibility_changed.connect(_on_visibility)
	refresh()


## 숨을 때(창이 뜨거나 전투) 마우스 올림은 거둔다: 다시 나타날 때 눌린 키로 남지 않게
func _on_visibility() -> void:
	if not visible:
		hot = false
		_look()


## 버튼 폭(화면 픽셀): 키 + 틈 + 그림 자리
static func width_of(k: String) -> float:
	return KEY_W + GAP + (RoomDesign.HudArt.BAG_W if k == "bag" else RoomDesign.HudArt.CHAR_W) * RoomDesign.MAP_SCALE


## 새 아이템 수가 바뀌었으면 그림을 다시 짓고 자리를 잡는다(늘었으면 톡 튄다). 캐릭터 버튼은 주머니 버튼 왼쪽
func refresh() -> void:
	if art == null:
		return
	var n: int = room.new_items if kind == "bag" else room.stat_pts()
	if n != shown_n or art.dots.is_empty():
		art.rebuild()
		if n > shown_n:
			pop()
		shown_n = n
	var k: int = RoomDesign.MAP_SCALE
	var m: int = RoomDesign.HUD_MARGIN
	var right: float = m + (0.0 if kind == "bag" else width_of("bag") + BTN_GAP)
	var h: float = RoomDesign.HudArt.BAG_H * k
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -right - width_of(kind)
	offset_right = -right
	offset_top = -m - h
	offset_bottom = -m
	_look()


## 주머니가 톡 튄다(주머니 가운데를 축으로). pivot_offset은 쓰지 않는다(두 배 그림의 자리까지 옮겨 버린다): 크기에 맞춰 자리를 같이 옮긴다
func pop() -> void:
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_pop_at, POP, 1.0, POP_T).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 그림을 k × f배로, 주머니 가운데(c)는 제자리에
func _pop_at(f: float) -> void:
	var k: float = RoomDesign.MAP_SCALE
	var pd: float = RoomDesign.HudArt.PAD
	var c := Vector2(pd + 4.5, pd + RoomDesign.HudArt.BAG_Y + 4.5)
	var rest: Vector2 = art.at - Vector2.ONE * pd * k
	art.scale = Vector2.ONE * k * f
	art.position = rest + c * k - c * k * f


func _look() -> void:
	var a: float = 1.0 if hot else RoomDesign.HUD_ALPHA
	self_modulate.a = a
	if art != null:
		art.modulate.a = a
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		room.open_window(kind)
		accept_event()


func _draw() -> void:
	var r := Rect2(0, size.y - KEY_H, KEY_W, KEY_H)
	FightView.draw_key(self, r, room.pcol(4) if hot else FightView.key_col(room), KEYS[kind], get_theme_default_font(), 9, room.pcol(0), hot)
