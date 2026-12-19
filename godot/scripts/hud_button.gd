class_name HudButton
extends Control
## 화면 오른쪽 아래 구석의 버튼 줄(왼쪽 아래 파티 HUD와 짝). 오른쪽부터 주머니(밑에 I 키) 주머니 버튼 · 펼친 비급(밑에 K 키) 기술 버튼 · 머리와 어깨(밑에 C 키) 캐릭터 버튼 ·
## 칸 모서리(밑에 Tab 키) 살펴보기 버튼 · (앞에 안 연 궤짝·작은 함이 있을 때만) 그 왼쪽에 '열기'(밑에 Space 키) 열기 버튼. 그림은 art/glyph/hud_icons.png(9×9 칸 넷, HudArt.icon_rows) 그림 가운데끼리 PITCH만큼 고르게 띄운다. 누르면 키와 같다(RoomDesign.open_window: 창 · 살펴보기)
## - 그림은 HUD 그림(RoomDesign.HudArt "bag"·"char": 두 배 도트, 검은 테두리 + 부드러운 그늘, HUD_ALPHA 반투명)
## - 주머니: 새로 얻은 장비·소모품 수(room.new_items)는 주머니 오른쪽 위 붉은 둥근 칸에 크림 숫자. 늘면 주머니가 톡 튄다(POP). 주머니 창을 열면 0
## - 캐릭터: 남은 능력치 점(room.stat_pts(), 고비 레벨마다 하나)을 같은 뱃지로. 캐릭터 창에서 다 쓰면 없어진다
## - 기술: 지금 배울 수 있는 것의 수(Skills.ready_count, 기술 탭 뱃지와 같다)를 금빛 뱃지에 검은 숫자로. 늘면 톡 튄다
## - 키는 그림 밑 가운데, 전투 키와 같은 모양(FightView.draw_key). 그림의 그늘은 키 밑에도 고르게 깔고(HudArt.solid),
##   세 겹으로 그린다: 그늘(_shade, z -2) < 그림(z -1) < 키(z 0). 옆 버튼 그늘이 그림이나 키를 덮어 한쪽만 어두워지지 않게
## - 마우스를 올리면 키가 눌린 크림색이 되고 그림이 또렷해진다(손가락 커서)
## - 전투 중·창이 떠 있을 때·전체 지도를 펴면 파티 HUD와 함께 숨는다(room._refresh_hud)

const KEY_W := 16.0
const KEY_H := 16.0
const KEY_GAP := 4.0         # 그림 아래 끝과 키 사이(화면 픽셀, 도트 둘)
const ICON_W := 9            # 주머니·사람·칸 모서리 그림 폭(도트): 키를 이 가운데에
const PITCH := 34.0          # 이웃 버튼의 그림 가운데 사이(화면 픽셀)
const ORDER := ["bag", "train", "char", "look", "open"]   # 오른쪽부터
const KEYS := {"bag": "I", "train": "K", "char": "C", "look": "Tab", "open": "Space"}
const ART_W := {"bag": RoomDesign.HudArt.BAG_W, "train": RoomDesign.HudArt.BAG_W, "char": RoomDesign.HudArt.CHAR_W, "look": ICON_W, "open": ICON_W}   # 그림 자리(도트, 뱃지 몫까지)
const OPEN_TEXT := "열기"     # 열기 버튼: 그림 대신 키 위에 이 글
const HIT_TEXT := "치기"      # 앞에 떠도는 그림자가 있으면(Space로 찔러 쫓아낸다)
const POP := 1.35            # 새 아이템이 늘면 이만큼 커졌다가
const POP_T := 0.3           # 이 시간에 제 크기로

var room                     # RoomDesign
var kind := "bag"            # bag 주머니 버튼 · train 기술 버튼 · char 캐릭터 버튼 · look 살펴보기 버튼 · open 열기 버튼(그림 없이 글)
var art                      # RoomDesign.HudArt(kind와 같은 그림)
var hot := false             # 마우스가 올라 있다
var text := OPEN_TEXT        # open 버튼의 글(열기 · 치기)
var shown_n := 0             # 마지막으로 그린 새 아이템 수(늘었는지 보려고)
var _tw: Tween
var _shade: Control          # 그림의 그늘만(art.shade): 세 버튼 그림보다 아래에


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func(): hot = true; _look())
	mouse_exited.connect(func(): hot = false; _look())
	visibility_changed.connect(_on_visibility)
	if kind == "open":   # 그림 없이 글('열기')과 키만
		refresh()
		return
	art = RoomDesign.HudArt.new()
	art.room = room
	art.kind = kind
	var k: int = RoomDesign.MAP_SCALE
	art.at = Vector2(icon_x(kind), 0)
	var ky := roundi((RoomDesign.HudArt.BAG_H * k + KEY_GAP) / k)
	var kx: float = (_key_x(kind) - icon_x(kind)) / k
	art.solid = Rect2i(floori(kx), ky, ceili(kx + key_w(kind) / k) - floori(kx), ceili(KEY_H / k))   # 키 자리 그늘
	art.pop_c = Vector2(ICON_W / 2.0, RoomDesign.HudArt.BAG_Y + ICON_W / 2.0)
	art.z_index = -1   # 그림은 세 버튼의 키보다 아래
	art.draw_shade = false
	add_child(art)
	_shade = Control.new()
	_shade.z_index = -2   # 그늘은 세 버튼의 그림보다 아래
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_shade.scale = Vector2.ONE * k
	_shade.draw.connect(func(): if art.shade != null: _shade.draw_texture(art.shade, Vector2.ZERO))
	add_child(_shade)
	refresh()


## 숨을 때(창이 뜨거나 전투) 마우스 올림은 거둔다: 다시 나타날 때 눌린 키로 남지 않게
func _on_visibility() -> void:
	if not visible:
		hot = false
		_look()


## 키 폭(화면 픽셀): 한 글자 KEY_W, 긴 이름(Tab)은 글 + 좌우 4
static func key_w(k: String) -> float:
	var t: String = KEYS[k]
	if t.length() == 1:
		return KEY_W
	var w := int(ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 8
	return float(w + w % 2)


## 그림 왼쪽 끝(버튼 안, 화면 픽셀): 키가 그림보다 넓으면 그만큼 안으로
static func icon_x(k: String) -> float:
	return maxf(0.0, (key_w(k) - ICON_W * RoomDesign.MAP_SCALE) / 2.0)


## 키 왼쪽 끝(버튼 안): 그림 가운데 밑
static func _key_x(k: String) -> float:
	return icon_x(k) + (ICON_W * RoomDesign.MAP_SCALE - key_w(k)) / 2.0


## 버튼 폭(화면 픽셀): 그림 자리와 키 중 넓은 쪽(키는 그림 밑 가운데)
static func width_of(k: String) -> float:
	return maxf(icon_x(k) + ART_W[k] * RoomDesign.MAP_SCALE, key_w(k))


## 버튼 높이(화면 픽셀): 그림 + 틈 + 키
static func height() -> float:
	return RoomDesign.HudArt.BAG_H * RoomDesign.MAP_SCALE + KEY_GAP + KEY_H


## 새 아이템 수가 바뀌었으면 그림을 다시 짓고 자리를 잡는다(늘었으면 톡 튄다). 캐릭터 버튼은 주머니 버튼 왼쪽
func refresh() -> void:
	if art == null and kind != "open":
		return
	var n: int = badge_n(room, kind)
	if art != null and (n != shown_n or art.dots.is_empty()):
		art.rebuild()
		if n > shown_n:
			pop()
		shown_n = n
		_shade.position = Vector2(art.offset_left, art.offset_top)
		_shade.queue_redraw()
	var k: int = RoomDesign.MAP_SCALE
	var m: int = RoomDesign.HUD_MARGIN
	var c: float = m + width_of("bag") - ICON_W * k / 2.0 + ORDER.find(kind) * PITCH   # 그림 가운데(화면 오른쪽 끝에서)
	var h := height()
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -c - ICON_W * k / 2.0 - icon_x(kind)
	offset_right = offset_left + width_of(kind)
	offset_top = -m - h
	offset_bottom = -m
	_look()


## 뱃지 수: 주머니 = 새 아이템 · 캐릭터 = 남은 능력치 점 · 기술 = 지금 배울 수 있는 것(손오공)
static func badge_n(rm, k: String) -> int:
	match k:
		"bag":
			return rm.new_items
		"char":
			return rm.stat_pts()
		"train":
			return 0 if rm.party.is_empty() else Skills.ready_count(rm.party[0], rm.mats)   # 파티가 서기 전(시작)에는 0
	return 0


## 주머니가 톡 튄다(주머니 가운데를 축으로, 그늘과 키는 제자리: HudArt.pop)
func pop() -> void:
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_method(_pop_at, POP, 1.0, POP_T).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _pop_at(f: float) -> void:
	art.pop = f
	art.queue_redraw()


func _look() -> void:
	var a: float = 1.0 if hot else RoomDesign.HUD_ALPHA
	self_modulate.a = a
	if art != null:
		art.modulate.a = a
		_shade.modulate.a = a
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		room.open_window(kind)
		accept_event()


func _draw() -> void:
	var r := Rect2(_key_x(kind), size.y - KEY_H, key_w(kind), KEY_H)
	if kind == "open":   # 그림 자리(키 위 가운데)에 '열기'
		var f := get_theme_default_font()
		var tw := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var cx := r.get_center().x
		draw_string(f, Vector2(cx - tw / 2.0 + 1, r.position.y - KEY_GAP - 3 + 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0, 0, 0, 0.8))
		draw_string(f, Vector2(cx - tw / 2.0, r.position.y - KEY_GAP - 3), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, room.pcol(4))
	FightView.draw_key(self, r, room.pcol(4) if hot else FightView.key_col(room), KEYS[kind], get_theme_default_font(), 9, room.pcol(0), hot)
