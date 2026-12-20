class_name PartyUI
extends Control
## 화면 가운데에 뜨는 창들(키보드로 다룬다. 떠 있는 동안 걷기·전투 조작은 멈춘다):
## - 창은 모두 상자 하나(PW×PH)를 가운데 세로 점선으로 두 칸 나눈다(왼쪽 목록 · 오른쪽 설명). 고르기·요괴 정보 창·얻은 장비 상자는 한 칸
## - bag 주머니 창(I · 오른쪽 아래 주머니 버튼): 왼쪽은 상인 창 같은 한 줄 목록('장비': 창을 열 때 파티가 낀 것이 먼저(오른쪽에 낀 동료 얼굴,
##   20칸에 안 센다), 그다음 파티 공용 주머니 20칸 · '소모품' 6개), 오른쪽은 고른 것의 설명 + 안 낀 장비면 'OO에게 끼면'(지금 그 칸에 낀 것 · 능력치가 어떻게 바뀌나),
##   Space면 동료 고르기 창(_who_dialog, 주머니 창 한가운데에 뜨고 뒤는 어둡게. 혼자여도, ↑↓ · Space · Esc): 안 낀 장비는 고른 동료가 끼고, 소모품은 고른 동료에게 쓰고,
##   낀 장비(Space·X, 커서는 낀 동료)는 같은 동료면 빼기 · 다른 동료면 옮겨 끼기. X 두 번 버리기(낀 장비는 빼고 나서), Q/E 비교할 동료 바꾸기.
##   C로 캐릭터 창. 끼고 빼도 줄은 그 자리(다시 열 때만 낀 것 먼저)
## - char 캐릭터 창(C, 또는 살펴보기에서 아군에 Space): 왼쪽은 캐릭터를 한 줄 목록으로(얼굴·Lv·체력·경험치·붙은 부적, 공격·방어·이동·기술,
##   장비 세 줄, 스킬 여섯 줄: 기본 공격·고유 기술·액티브 넷, 패시브 이름 세 줄로), 오른쪽은 고른 것(장비·스킬·패시브)의 설명.
##   장비 칸에 커서를 두면 오른쪽 아래에 '바꿀 장비'(주머니에서 그 칸에 낄 수 있는 것 + 낀 게 있으면 '빼기'). Space로 그 목록에 들어가(swap)
##   ↑↓로 고르고 Space 끼기(원래 것은 주머니로)·빼기, Esc·←로 장비 칸에 돌아온다. Q/E 동료 바꾸기. I로 주머니 창
## - train 기술창(K): 왼쪽은 조합표 격자(디아블로 2 스킬 탭처럼). 맨 위 고유 기술 한 줄, 그 아래 액티브 열두 칸
##   (칸 = 주재료 현철 · 선석 · 금단, 줄 = 부재료 부적 · 깃털 · 파초잎 · 독니, 머리에 재료 기호(mat_icons.png)와 가진 수, 맨 위 깨달음도 기호와 함께), 아래 패시브 열두 칸(3줄 × 4).
##   칸마다 기호 · 이름 · 강화 점, 지금 배울 수 있으면 금빛 테두리, 게임에 없는 칸은 점선 '준비 중'. 방향키는 그쪽 가장 가까운 칸으로.
##   오른쪽은 고른 칸의 종류 · 이름 · 드는 것(깨달음 1 + 재료, 모자란 것은 붉게) · 설명. 배운 기술은 강화 가지(디아블로 4처럼:
##   기본에서 위로 1 · 2 · 3강, 강마다 A · B, 고른 쪽 금빛 · 안 고른 쪽 지운 채). Space로 배운다(Skills.train). 강화는 Space로 가지에 들어가
##   ←→ A · B, Space로 올린다. 액티브는 수 제한 없이 배우고, 넷까지 켠다(배운 액티브 칸에서 Enter 켜기 · 끄기, 다른 칸의 Enter는 Space와 같다.
##   켤 칸이 남았으면 배울 때 바로 켠다).
##   전투에서는 켠 것만 스킬 칸 3~6에(켠 차례). 켠 칸에는 그 전투 키 번호(금빛), 꺼 둔 칸은 기호가 흐리다
## - 세 창(캐릭터 · 기술 · 주머니)은 Moonring처럼 화면 전체를 덮는 반투명 쪽(PANE_A, 뒤의 방이 비친다): 세로 줄 하나로 두 칸. 새로 열면 Moonring처럼 왼쪽 칸(책갈피와 함께)은
##   왼쪽에서, 오른쪽 칸은 오른쪽에서 스윽 들어와 가운데서 만나고(SLIDE_T), 닫으면 양쪽으로 갈라져 빠진다(그동안 그 창을 그대로 그리고 키는 이미 방으로).
##   셋 사이를 오갈 때는 미끄러지지 않는다.
##   쪽 왼쪽 끝 책갈피는 사람 기준(_strip): 위에서 동료마다 얼굴 + 이름, 고른 동료 밑에 그 동료의 쪽 능력(캐릭터 창) · 기술(기술창),
##   맨 아래 따로 파티 공용 주머니. 지금 것(동료 얼굴과 그 쪽, 또는 주머니)은 길게 쪽에 이어지고 다른 것은 짧고 어둡다.
##   책갈피에서 ↑↓는 줄을 따라(얼굴이면 그 동료로, 쪽이면 그 창으로), 누르거나 C·K·I 키로 오간다. Q/E는 어느 창에서나 동료 바꾸기.
##   Tab은 다음 창으로(능력 → 기술 → 주머니, 아래 키 칸에 'Tab 다음 창'). 전투 중에는 볼 수만 있다
## - pick 장비 고르기(붉은 궤짝 셋 중 하나): ←→·클릭으로 고른다. Space·Enter 가져가기(주머니에) · Esc 두고 가기
## - shop 떠돌이 상인: 위는 상인의 물건(사기), 아래는 주머니의 장비(팔기, 값의 25%)
## - foe 요괴 정보(살펴보기에서 요괴에 Space): 체력·공격·이동·사거리, 하는 짓, 상태
## - gain 획득 창(장비 · 소모품 · 엽전): 이미 받은 물건을 보여 준다. Space·Enter·Esc 계속, I 주머니에서 보기.
##   마우스로도 바로 누른다. 엽전만 받으면 아래에는 계속만 표시한다
## 글은 테마 기본 글꼴, 그림(장비·소모품 기호, 얼굴)은 팔레트 색 도트

const BOX_W := 728           # 가운데 상자 창(고르기 · 상인 · 요괴) 폭 · 높이 · 한 칸 폭
const BOX_H := 404
const BOX_HALF := 360
var PW := BOX_W              # 지금 창 전체 폭 · 높이 · 한 칸 폭(_layout: 세 창은 화면 전체)
var PH := BOX_H
var HALF := BOX_HALF
const SHOP_ROW := 24         # 목록 창(상인·주머니) 한 줄 높이(칸 22 + 틈 2)
var LIST_VIEW := BOX_H - 30 - 14   # 목록이 보이는 높이(위 제목 줄 30, 아래 세모 자리 14)
const TAB_W := 58            # 세 창 왼쪽 책갈피 자리 폭(쪽은 그 오른쪽부터)
const TOP := 8               # 세 창 맨 위 여백
const TAB_Y := 14            # 첫 책갈피 위 끝
const TAB_H := 58            # 쪽 책갈피(능력 · 기술 · 주머니) 높이(그림 9도트 × 2 + 이름 + 단축키)
const PANE_A := 0.8          # 세 창 쪽 바탕 불투명도(뒤의 방이 비친다)
const STRIP_A := 0.3         # 책갈피 자리 바탕 불투명도
const SLIDE_T := 0.22        # 세 창의 두 칸이 양쪽에서 들어오는(나가는) 시간
var slide := 0.0             # 세 창의 두 칸이 비껴 있는 정도(0 제자리 · 1 왼쪽 칸은 왼쪽 밖, 오른쪽 칸은 오른쪽 밖)
var _out_mode := ""          # 닫히며 빠지는 중인 창(그동안 그대로 그린다)
var _slide_tw: Tween
const TAB_GAP := 6.0              # 책갈피 사이(동료와 동료 사이)
const TABS := ["char", "train", "bag"]   # 세 창(Tab 차례)
const TAB_NAME := {"char": "능력", "train": "기술", "bag": "주머니"}
const PAGES := ["char", "train"]   # 동료마다 있는 쪽(책갈피에서 그 동료 얼굴 밑). 주머니는 파티 공용이라 따로 맨 아래
const FACE_H := 48           # 동료 책갈피 높이(얼굴 7도트 × 3 + 이름)
const TAB_KEY := {"char": "C", "train": "K", "bag": "I"}   # 쪽 책갈피 이름 밑에 적는 단축키(오른쪽 아래 버튼 키와 같다)
const TAB_KEY_S := 16.0      # 그 키 크기(가로 · 세로, 오른쪽 아래 버튼 키와 같은 모양 · 크기)
const SUB_GAP := 4.0         # 동료 얼굴과 그 쪽 책갈피 사이
const DROP_T := 2.0          # 버리기: 한 번 누르고 이 안에 한 번 더
const ACTIVE_N := 4          # 액티브 칸(기본 공격 · 고유 기술 다음 3~6번 · 스킬 칸은 모두 여섯)
const PASSIVE_COLS := 3      # 패시브 이름을 세 줄로 나눠 적는다
const ICON := {
	"w": ["......7", ".....5.", "....5..", "...7...", "..5....", ".5.....", "7......"],
	"h": ["...7...", "..777..", ".7.7.7.", "7777777", "7.....7", "7777777", "......."],
	"b": [".55.55.", "5544455", "5554555", ".55455.", ".55455.", ".55555.", "......."],
	"herb": ["...3...", "..333..", ".3.3.3.", "...3...", "..333..", "...5...", "...5..."],
	"charm": ["77777", "77m77", "7mmm7", "77m77", "7m7m7", "77777", "..7.."],
	"coin": ["..777..", ".77777.", "77...77", "77...77", "77...77", ".77777.", "..777.."],   # 엽전(가운데 네모 구멍)
}
const CHARM_MARK := {"geumgang": 6, "cheolgap": 2, "chukji": 3}
const NAMES := {"wukong": "손오공", "bajie": "저팔계", "wujing": "사오정", "sanzang": "삼장법사"}
## 요괴 기술(Fight의 ability): 이름과 살펴보기 창 설명
const ABILITY_NAME := {"roll": "구르기", "orb": "여우 구슬", "pounce": "덮치기", "stomp": "땅 구르기"}
const ABILITY_DESC := {
	"roll": "곧은 줄로 최대 5칸 굴러가 막은 아군을 친다(2칸 넘게 굴러갈 때).",
	"orb": "2칸 안에서 가장 다친 요괴를 체력 2 회복한다(자기는 못 고친다).",
	"pounce": "붙은 아군을 뛰어넘어 그 너머 칸에 내려서며 친다.",
	"stomp": "둘레 8칸의 아군을 모두 1칸 밀어낸다(피해는 없다).",
}
const FOE_DESC := {
	"grunt": ["다가와 붙으면 칼로 벤다."],
	"archer": ["3칸 안에서 활을 쏜다(나무·바위가 화살을 막는다).", "아군이 둘레 8칸에 붙으면 못 쏘고, 붙은 아군만 친다(공격 절반)."],
	"rock": ["무겁다: 밀리거나 끌리지 않는다. 끌어오기 · 자리 바꾸기 · 넘기기로 고를 수 없다.", "방어 1: 맞는 피해 -1(최소 1). 충돌 피해는 그대로 들어간다."],
	"fox": ["여우불: 2칸 떨어진 줄에서 쏜다. 맞은 아군은 화상 1, 그 칸은 불바닥(3턴).", "아군이 둘레 8칸에 붙으면 못 쏘고, 붙은 아군만 친다(공격 절반)."],
	"wolfkin": ["등을 노린다: 아군의 등 뒤(대각선 뒤까지)에서 치면 +1.", "빠르게 돌아 들어온다."],
	"bearkin": ["후려치기: 친 아군을 1칸 민다. 막히면 부딪혀 충돌 피해(손오공은 기절하지 않는다).", "깊은 물엔 빠지고 불바닥엔 화상, 낭떠러지면 체력 절반."],
}

var room                     # RoomDesign
var mode := ""               # "" 닫힘 · bag 주머니 · char 캐릭터 · train 기술 · pick · shop · foe · gain 얻은 장비
var mi := 0                  # 주머니·캐릭터 창: 보고 있는(낄) 동료
var shop_scroll := 0         # 상인 창 목록이 창보다 길면 위에서 이만큼(픽셀) 내려 보인다
var bag_scroll := 0          # 주머니 창 목록도 마찬가지
var focus := "eq"            # 캐릭터 창: stat 능력치 넷 · eq 장비 칸 · skill 스킬 칸 · pas 패시브
var idx := 0                 # 캐릭터 창: focus 안의 자리 · 주머니 창: 목록 줄(장비 다음 소모품) · 상인 창: 목록 줄
var on_tab := false          # 세 창: 커서가 왼쪽 책갈피에 있다(맨 왼쪽에서 ←. ↑↓로 동료 · 창을 바꾸고 →·Space로 돌아온다)
var tab_key := ""            # 책갈피 커서가 놓인 것: "" 지금 창의 책갈피 · "face:j" 동료 j 얼굴
var swap := -1               # 캐릭터 창: 장비 칸에서 Space로 들어간 '바꿀 장비' 목록의 자리(-1이면 목록 밖)
var pick_who := false        # 주머니 창: 동료 고르기 작은 창이 떠 있다(장비·소모품에 Space, 낀 장비는 Space·X. 혼자여도). 커서는 mi
var bag_order: Array = []    # 주머니 창 '장비' 줄 차례(장비 딕셔너리): 창을 열 때 낀 것 먼저 → 주머니 차례로 정하고, 끼고 빼도 그 자리 그대로
var msg := ""                # 창 아래 알림(못 한 까닭·한 일)
var drop_t := 0.0
var picks: Array = []        # 장비 고르기 차례: {title, sub, opts}
var _pick_cards: Array[Rect2] = []
var _pick_hover := -1        # 마우스를 올린 칸. 실제 선택(sel)은 클릭할 때 바뀐다
var gains: Array = []        # 얻은 것 상자(gain): 얻은 장비들(이미 주머니에 들어 있다) · 작은 함이면 {coin: 닢} 또는 {cons: 소모품} 하나
var gain_title := ""
var _reward_hot := KEY_NONE     # 마우스가 올라간 동작의 키. 키보드 입력과는 독립
var _reward_btns := {}         # 동작 키 → 마우스로 누를 수 있는 영역
var sel := 0
var stock: Array = []        # 상인 물건(상인방마다 하나, 사면 빠진다)
var foe = null               # 요괴 정보: Fight.Unit
var tr_sel := 0              # 기술창: 고른 칸(_tr_slots 차례: 고유 기술 · 조합표 열둘 · 패시브 열둘 · 조합표 밖 액티브)
var tr_up := false           # 기술창: 배운 기술의 다음 강화 A · B를 고르는 중(오른쪽 가지에서 ←→)
var tr_ab := 0               # 그때 고른 쪽: 0 A · 1 B
var foe_fight: Fight
var _tex := {}               # 얼굴 그림(팔레트 색으로 바꾼 것)


func _init(r) -> void:
	room = r


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _process(delta: float) -> void:
	if drop_t > 0.0:
		drop_t -= delta
		if drop_t <= 0.0 and msg.begins_with("한 번 더"):
			msg = ""
			queue_redraw()


func is_open() -> bool:
	return mode != ""


func _show(m: String) -> void:
	if mode in ["gain", "pick"]:
		_reward_hot = KEY_NONE
		_reward_btns.clear()
		_pick_hover = -1
		_pick_cards.clear()
		mouse_default_cursor_shape = Control.CURSOR_ARROW
	var from := -1.0   # 세 창을 새로 열면 두 칸이 화면 양쪽 밖에서(빠지던 중이면 그 자리에서) 제자리로
	if m in TABS and not full():
		from = slide if _out_mode != "" else 1.0
	mode = m
	if m != "":
		_out_mode = ""
	_layout()
	msg = ""
	drop_t = 0.0
	swap = -1
	pick_who = false
	visible = m != ""
	mouse_filter = Control.MOUSE_FILTER_STOP if visible else Control.MOUSE_FILTER_IGNORE
	if from >= 0.0:
		_slide(from, 0.0)
	queue_redraw()
	if room.is_inside_tree():
		room._refresh_ui()   # 창이 뜨면 파티 HUD·살펴보기 정보 칸이 숨는다


## 세 창(캐릭터 · 기술 · 주머니)인가: 화면 전체 · 두 칸이 양쪽에서 들어온다
func full() -> bool:
	return mode in TABS


## slide를 a에서 b로(SLIDE_T). closing이면 다 빠진 뒤 그리기를 멈춘다
func _slide(a: float, b: float, closing := false) -> void:
	if _slide_tw != null:
		_slide_tw.kill()
	slide = a
	if not is_inside_tree():
		_slide_at(b)
		if closing:
			_slide_out_done()
		return
	_slide_tw = create_tween()
	_slide_tw.tween_method(_slide_at, a, b, SLIDE_T).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN if closing else Tween.EASE_OUT)
	if closing:
		_slide_tw.tween_callback(_slide_out_done)


func _slide_at(f: float) -> void:
	slide = f
	queue_redraw()


## 왼쪽 칸(책갈피까지)이 왼쪽으로 비껴 있는 만큼(0 또는 음수). slide 1이면 화면 왼쪽 밖
func _left_dx() -> float:
	return 0.0 if not full() else -roundf(slide * (TAB_W + HALF + 1))


## 오른쪽 칸이 왼쪽 칸보다 더 오른쪽으로 벌어진 만큼(_origin은 왼쪽 칸을 따른다). slide 1이면 오른쪽 칸은 화면 오른쪽 밖
func _rshift() -> float:
	return 0.0 if not full() else roundf(slide * (_vs().x - TAB_W - HALF)) - _left_dx()


## 두 칸 창의 오른쪽 칸 자리(세 창이 들어오고 나가는 동안은 오른쪽 칸만 따로 움직인다)
func _right_rect(o: Vector2) -> Rect2:
	return Rect2(o + Vector2(PW - HALF + _rshift(), 0), Vector2(HALF, PH))


func _slide_out_done() -> void:
	_out_mode = ""
	visible = mode != ""
	queue_redraw()


func close() -> void:
	if mode == "pick" and not picks.is_empty():
		picks.pop_front()
		if not picks.is_empty():
			sel = 0
			_show("pick")
			return
	var out := mode if full() else ""
	_show("")
	if out != "":   # 세 창은 두 칸이 양쪽으로 갈라져 빠진다(그동안 그 창을 그대로 그린다. 키·마우스는 이미 방으로)
		_out_mode = out
		visible = true
		_slide(slide, 1.0, true)
	room.ui_closed()


func read_only() -> bool:
	return room.fight_view != null


# ---------- 여는 것 ----------
## 주머니 창(새 아이템 뱃지는 이 창을 열면 지운다)
## tab: 커서를 책갈피에 둔 채 연다(책갈피에서 창을 바꿀 때)
func open_bag(member := 0, tab := false) -> void:
	room.new_items = 0
	mi = clampi(member, 0, room.party.size() - 1)
	idx = 0
	bag_scroll = 0
	on_tab = tab
	tab_key = ""
	_sort_bag()
	_show("bag")


## 캐릭터 창(f: 처음 고른 곳 stat · eq · skill · pas. 비우면 남은 능력치 점이 있을 때 stat, 아니면 eq). tab: 커서를 책갈피에 둔 채
func open_char(member := 0, f := "", tab := false) -> void:
	mi = clampi(member, 0, room.party.size() - 1)
	focus = f if f != "" else ("stat" if int(room.party[mi].get("pts", 0)) > 0 else "eq")
	idx = 0
	on_tab = tab
	tab_key = ""
	_show("char")


## 커서가 왼쪽 책갈피에 있을 때(세 창 공통): ↑↓ 책갈피 줄을 따라(동료 얼굴이면 그 동료로, 쪽이면 그 창으로. 커서는 책갈피에 남는다) ·
## →·Space·Enter 쪽으로 · I·C·K·Tab·Q·E·Esc는 평소대로. 처리했으면 true
func _tab_key(e: InputEventKey, d: Vector2i) -> bool:
	if not on_tab:
		return false
	if d.y != 0:
		if not e.echo:
			var keys := _strip().map(func(it): return it.key)
			var i := keys.find(_tab_cur()) + d.y
			if i >= 0 and i < keys.size():
				_tab_go(keys[i])
		return true
	if d.x > 0 or (not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
		on_tab = false
		tab_key = ""
		msg = ""
		return true
	if d.x < 0 or e.keycode in [KEY_X, KEY_DELETE, KEY_BACKSPACE]:
		return true
	if not e.echo and e.keycode == KEY_TAB:   # 책갈피에서 Tab: 다음 창으로, 커서는 책갈피에
		_open_tab(_next_tab(), true)
		return true
	return false


## 책갈피 커서가 놓인 것(_strip의 key)
func _tab_cur() -> String:
	return tab_key if tab_key != "" else mode


## 책갈피 커서를 k로: 동료 얼굴이면 그 동료로(창은 그대로), 쪽이면 그 창을 연다. 커서는 책갈피에 남는다
func _tab_go(k: String) -> void:
	if k.begins_with("face:"):
		_set_member(int(k.substr(5)))
		on_tab = true
		tab_key = k
	else:
		_open_tab(k, true)


## 책갈피를 눌렀다: 동료 얼굴이면 그 동료(주머니 창이었으면 그 동료의 능력 쪽), 쪽이면 그 창
func _tab_click(k: String) -> void:
	if k.begins_with("face:"):
		var j := int(k.substr(5))
		if mode == "bag":
			open_char(j)
		else:
			_set_member(j)
	elif k != mode:
		_open_tab(k)


## 책갈피의 창을 연다(tab: 커서를 책갈피에 둔 채)
func _open_tab(kind: String, tab := false) -> void:
	match kind:
		"char":
			open_char(mi, "", tab)
		"train":
			open_train(mi, tab)
		"bag":
			open_bag(mi, tab)


## Tab으로 갈 다음 창(오른쪽, 끝이면 처음)
func _next_tab() -> String:
	return TABS[(TABS.find(mode) + 1) % TABS.size()]


## 이미 주머니에 들어간 물건을 보여 준다. 전투에서 여럿을 주웠으면 한 번에 모아서 표시한다
func open_gain(its: Array, title: String) -> void:
	if its.is_empty():
		return
	gains = its.duplicate()
	gain_title = title
	_show("gain")


## 키와 클릭은 같은 동작을 한다. 방향키나 마우스 위치에 따라 Space의 뜻이 바뀌지 않는다
func _gain_action(key: Key) -> void:
	match key:
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE:
			close()
		KEY_I:
			_gain_open_bag()


## 주머니 창을 열고 커서는 얻은 것(여럿이면 첫째)에: 장비면 오른쪽에 'OO에게 끼면' 비교, 소모품이면 그 줄. 엽전이면 맨 위
func _gain_open_bag() -> void:
	var first = null if gains.is_empty() else gains[0]
	open_bag(0)
	if first == null or first.has("coin"):
		return
	if first.has("cons"):
		idx = maxi(0, _bag_rows().find(["cons", first.cons]))
	else:
		idx = maxi(0, _order_at(first))


## 세 창은 책갈피를 누르면 그 창으로. 보상 창은 키와 글을 함께 누를 수 있다
func _gui_input(e: InputEvent) -> void:
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if full() and click:
		for it in _strip():
			if (it.r as Rect2).has_point(e.position):
				_tab_click(it.key)
				accept_event()
				return
		return
	if mode not in ["gain", "pick"]:
		return
	if not (e is InputEventMouseMotion or click):
		return
	var card := -1
	for i in _pick_cards.size():
		if _pick_cards[i].has_point(e.position):
			card = i
			break
	var hot := KEY_NONE
	for key in _reward_btns:
		if (_reward_btns[key] as Rect2).has_point(e.position):
			hot = key
			break
	if hot != _reward_hot or card != _pick_hover:
		_reward_hot = hot
		_pick_hover = card
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hot != KEY_NONE or card >= 0 else Control.CURSOR_ARROW
		queue_redraw()
	if click and (hot != KEY_NONE or card >= 0):
		accept_event()
		if card >= 0:
			sel = card
			msg = ""
		elif mode == "pick":
			_pick_action(hot)
		else:
			_gain_action(hot)
		queue_redraw()


## 장비 고르기 창(차례가 있으면 뒤에 선다): 하나를 골라 주머니에 가져간다(끼는 것은 주머니 창에서). 주머니에 자리가 있을 때만 연다
func open_pick(title: String, sub: String, opts: Array) -> void:
	if opts.is_empty():
		return
	picks.append({"title": title, "sub": sub, "opts": opts})
	if mode != "pick":
		sel = 0
		_show("pick")


func open_shop(st: Array) -> void:
	stock = st
	idx = 0
	shop_scroll = 0
	_show("shop")


func open_foe(u, f: Fight) -> void:
	foe = u
	foe_fight = f
	_show("foe")


# ---------- 키 ----------
## 받았으면 true(창이 떠 있으면 키는 모두 여기서 끝난다)
func handle(e: InputEvent) -> bool:
	if mode == "":
		return false
	if not (e is InputEventKey):
		return e is InputEventMouseButton
	if not e.pressed:
		return true
	var d := Vector2i.ZERO
	for i in 4:
		if e.is_action_pressed(room.DIR_ACTIONS[i], true) or e.keycode == room.DIR_KEYS[i]:
			d = room.DIRS[i]
	match mode:
		"bag":
			_bag_key(e, d)
		"char":
			_char_key(e, d)
		"pick":
			if d.x != 0:
				_pick_action(KEY_LEFT if d.x < 0 else KEY_RIGHT)
			elif not e.echo:
				_pick_action(e.keycode)
		"shop":
			_shop_key(e, d)
		"foe":
			if not e.echo and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB]:
				close()
		"gain":
			if not e.echo:
				_gain_action(e.keycode)
		"train":
			_train_key(e, d)
	queue_redraw()
	return true


func _char_key(e: InputEventKey, d: Vector2i) -> void:
	if swap >= 0:
		_swap_key(e, d)
		return
	if _tab_key(e, d):
		return
	if d != Vector2i.ZERO:
		_nav(d)
		if msg.begins_with("한 번 더") or not e.echo:
			msg = ""
		drop_t = 0.0
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_C:
			close()
		KEY_I:
			open_bag(mi)
		KEY_K:
			open_train(mi)
		KEY_TAB:   # Tab은 다음 창(기술)으로
			_open_tab(_next_tab())
		KEY_Q, KEY_E:
			_member(-1 if e.keycode == KEY_Q else 1)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_char_act()
		KEY_X, KEY_DELETE, KEY_BACKSPACE:
			msg = "스킬은 버릴 수 없다" if focus in ["skill", "pas"] else ("올린 능력치는 되돌리지 않는다" if focus == "stat" else "낀 장비는 빼서(Space → 빼기) 주머니 창에서 버린다")


func _member(step: int) -> void:
	_set_member(posmod(mi + step, room.party.size()))


## 보는 동료를 j로(창은 그대로. 책갈피 커서가 얼굴에 있었으면 그 동료 얼굴로)
func _set_member(j: int) -> void:
	mi = clampi(j, 0, room.party.size() - 1)
	msg = ""
	if tab_key.begins_with("face:"):
		tab_key = "face:%d" % mi


## 주머니 창 '장비' 맨 앞 낀 장비 줄: 파티가 낀 장비마다 ["worn", 동료 자리, 칸](동료 순서, 칸은 무기·머리·몸 순서)
func _worn_rows() -> Array:
	var out := []
	for j in room.party.size():
		for s in Items.SLOTS:
			if room.party[j].eq.get(s) != null:
				out.append(["worn", j, s])
	return out


## 주머니 창 '장비' 줄 차례를 다시 정한다(창을 열 때만): 파티가 낀 것(동료 · 칸 차례) 먼저, 그다음 주머니 차례
func _sort_bag() -> void:
	bag_order = []
	for r in _worn_rows():
		bag_order.append(room.party[r[1]].eq[r[2]])
	bag_order.append_array(room.bag)


## 장비 it이 지금 어디 있나: ["gear", 주머니 자리] · ["worn", 동료, 칸] · 없으면 []
func _where(it: Dictionary) -> Array:
	for i in room.bag.size():
		if is_same(room.bag[i], it):
			return ["gear", i]
	for j in room.party.size():
		for s in Items.SLOTS:
			if is_same(room.party[j].eq.get(s), it):
				return ["worn", j, s]
	return []


## bag_order에서 it의 줄 번호(없으면 -1)
func _order_at(it) -> int:
	for i in bag_order.size():
		if is_same(bag_order[i], it):
			return i
	return -1


## 주머니 창 목록: 장비 줄은 bag_order 차례(낀 것은 ["worn", 동료, 칸], 주머니 것은 ["gear", 주머니 자리]) · 소모품 [["cons", 이름] …].
## 버리거나 판 장비는 줄에서 빠지고, 차례에 없던 장비(창 밖에서 생긴 것)는 끝에 붙는다
func _bag_rows() -> Array:
	var keep := []
	for it in bag_order:
		if not _where(it).is_empty():
			keep.append(it)
	for r in _worn_rows():
		var it: Dictionary = room.party[r[1]].eq[r[2]]
		if keep.all(func(o): return not is_same(o, it)):
			keep.append(it)
	for it in room.bag:
		if keep.all(func(o): return not is_same(o, it)):
			keep.append(it)
	bag_order = keep
	var out := []
	for it in bag_order:
		out.append(_where(it))
	for k in _cons_list():
		out.append(["cons", k])
	return out


func _bag_key(e: InputEventKey, d: Vector2i) -> void:
	if pick_who:
		_who_key(e, d)
		return
	if _tab_key(e, d):
		return
	var n := _bag_rows().size()
	if d.x < 0:   # ←: 왼쪽 책갈피로
		on_tab = true
		msg = ""
		drop_t = 0.0
		return
	if d.y != 0:
		idx = clampi(idx + d.y, 0, maxi(0, n - 1))
		if msg.begins_with("한 번 더") or not e.echo:
			msg = ""
		drop_t = 0.0
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_I:
			close()
		KEY_C:
			open_char(mi)
		KEY_K:
			open_train(mi)
		KEY_TAB:   # Tab은 다음 창(캐릭터)으로
			_open_tab(_next_tab())
		KEY_Q, KEY_E:
			_member(-1 if e.keycode == KEY_Q else 1)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_bag_act()
		KEY_X, KEY_DELETE, KEY_BACKSPACE:
			_bag_drop()


func _nav(d: Vector2i) -> void:
	var pn: int = room.party[mi].get("pas", []).size()
	if d.x < 0 and (focus in ["eq", "skill"] or (focus == "stat" and idx == 0) or (focus == "pas" and idx % PASSIVE_COLS == 0)):
		on_tab = true   # 맨 왼쪽에서 ←: 왼쪽 책갈피로
		return
	match focus:
		"stat":   # 능력치 넷은 한 줄: ←→ · ↓ 장비
			if d.x != 0:
				idx = clampi(idx + d.x, 0, Items.STAT_KEYS.size() - 1)
			elif d.y > 0:
				focus = "eq"
				idx = 0
		"eq":
			if d.y < 0:
				if idx == 0:   # 맨 위 칸에서 ↑: 능력치 줄로
					focus = "stat"
					idx = 0
				else:
					idx -= 1
			elif d.y > 0:
				if idx < 2:
					idx += 1
				else:
					focus = "skill"
					idx = 0
		"skill":
			if d.y < 0:
				if idx > 0:
					idx -= 1
				else:
					focus = "eq"
					idx = 2
			elif d.y > 0:
				if idx < 1 + ACTIVE_N:
					idx += 1
				elif pn > 0:
					focus = "pas"
					idx = 0
		"pas":
			var col := idx % PASSIVE_COLS
			if d.x < 0 and col > 0:
				idx -= 1
			elif d.x > 0:
				if col < PASSIVE_COLS - 1 and idx + 1 < pn:
					idx += 1
			elif d.y < 0:
				if idx >= PASSIVE_COLS:
					idx -= PASSIVE_COLS
				else:
					focus = "skill"
					idx = 1 + ACTIVE_N
			elif d.y > 0 and idx + PASSIVE_COLS < pn:
				idx += PASSIVE_COLS


## 스킬 칸 여섯: 1 기본 공격 · 2 고유 기술 · 3~6 액티브(빈 칸은 null).
## 칸마다 {id, name, kind, lv(0이면 레벨 없음), cd(0이면 매 턴), desc, up: 고른 강화 글들("이름: 글")}
func _skills(m: Dictionary) -> Array:
	var st := Items.stats(m)
	var g := Items.fx(m)
	Skills.start(m)
	var out: Array = [
		{"id": "poke", "name": "찌르기", "kind": "기본 공격", "lv": 0, "cd": 0, "desc": "붙은 요괴 하나 %d 피해, 1칸 민다" % st.atk, "up": []},
		skill_row(m, Skills.SIG, g),
	]
	var acts: Array = Skills.on_list(m)   # 켠 액티브(전투 스킬 칸 3~6)
	for i in ACTIVE_N:
		out.append(skill_row(m, acts[i], g) if i < acts.size() else null)
	return out


## 배운 스킬 하나의 칸: 이름 · 종류 · 강화 레벨 · 쿨타임(장비·손에 익다 반영) · 설명 · 고른 강화
static func skill_row(m: Dictionary, id: String, g := {}) -> Dictionary:
	var d: Dictionary = Skills.DEFS[id]
	var ups := Skills.up_lines(m, id).map(func(l): return "%s: %s" % [l[0], l[1]])
	return {"id": id, "name": d.name, "kind": "고유 기술" if id == Skills.SIG else "액티브", "lv": Skills.level(m, id),
		"cd": Fight.skill_cd(id, Skills.ups(m, id), g), "desc": d.desc, "up": ups}


## 고른 패시브: [{name, desc, legend}]
static func passives(m: Dictionary) -> Array:
	return m.get("pas", []).map(func(id): return {"id": id, "name": Skills.PASSIVES[id].name, "desc": Skills.PASSIVES[id].desc, "legend": Skills.PASSIVES[id].has("legend")})


func _cons_list() -> Array:
	return Items.CONS_ORDER.filter(func(k): return int(room.items.get(k, 0)) > 0)


## 캐릭터 창 Space: 장비 칸이면 빼서 주머니로(끼는 건 주머니 창에서)
func _char_act() -> void:
	if focus in ["skill", "pas"]:
		msg = "스킬은 기술창(K)에서 배운다"
		return
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	if focus == "stat":
		_raise_stat()
		return
	var s: String = Items.SLOTS[idx]
	if _swap_list(room.party[mi], s).is_empty():
		msg = "주머니에 %s 칸에 낄 장비가 없다" % Items.SLOT_NAME[s]
		return
	swap = 0   # 오른쪽 아래 '바꿀 장비' 목록으로
	msg = ""


## 장비 칸 s의 '바꿀 장비': 주머니에서 그 칸에 m이 낄 수 있는 것(주머니 자리) + 낀 게 있으면 맨 끝에 빼기(-1)
func _swap_list(m: Dictionary, s: String) -> Array:
	var out := []
	for i in room.bag.size():
		if room.bag[i].s == s and Items.can_wear(m, room.bag[i]):
			out.append(i)
	if m.eq.get(s) != null:
		out.append(-1)
	return out


## '바꿀 장비' 목록 안: ↑↓ 고르기 · Space·Enter 끼기/빼기 · Esc·← 장비 칸으로 · C 닫기 · I·Tab 주머니 창
func _swap_key(e: InputEventKey, d: Vector2i) -> void:
	var n := _swap_list(room.party[mi], Items.SLOTS[idx]).size()
	if d.y != 0:
		swap = clampi(swap + d.y, 0, maxi(0, n - 1))
		if not e.echo:
			msg = ""
		return
	if e.echo:
		return
	if d.x < 0 or e.keycode == KEY_ESCAPE:
		swap = -1
		msg = ""
		return
	match e.keycode:
		KEY_C:
			close()
		KEY_I, KEY_TAB:
			open_bag(mi)
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_swap_do()
		KEY_X, KEY_DELETE, KEY_BACKSPACE:
			msg = "버리기는 주머니 창에서"


## 고른 것을 낀다(원래 것은 그 주머니 자리로) · 빼기면 주머니로. 장비 칸으로 돌아온다
func _swap_do() -> void:
	var m: Dictionary = room.party[mi]
	var s: String = Items.SLOTS[idx]
	var list := _swap_list(m, s)
	if swap >= list.size():
		swap = -1
		return
	var bi: int = list[swap]
	if bi < 0:
		var it = m.eq.get(s)
		if room.bag.size() >= Items.BAG_N:
			msg = "주머니가 가득 찼다(%d칸)" % Items.BAG_N
			return
		Items.wear(m, s, null)
		room.bag.append(it)
		msg = "%s을(를) 뺐다" % it.name
	else:
		var it: Dictionary = room.bag[bi]
		var old = Items.wear(m, s, it)
		if old != null:
			room.bag[bi] = old
		else:
			room.bag.remove_at(bi)
		msg = "%s을(를) 꼈다" % it.name
	swap = -1
	room._refresh_hud()


## 캐릭터 창 능력치 줄 Space: 능력치 점 하나로 +1. 되돌리지 않으니 두 번 눌러야(DROP_T 안에)
func _raise_stat() -> void:
	var m: Dictionary = room.party[mi]
	var k: String = Items.STAT_KEYS[idx]
	var nm: String = Items.STAT_NAME[k]
	if int(m.get("pts", 0)) <= 0:
		msg = "능력치 점이 없다 · Lv %d에 하나 얻는다" % next_stat_lv(m)
		return
	if drop_t <= 0.0:
		drop_t = DROP_T
		msg = "한 번 더 Space를 누르면 %s +1" % nm
		return
	drop_t = 0.0
	var before: int = Items.stats(m)[k]
	Items.raise(m, k)
	msg = "%s %d → %d" % [nm, before, Items.stats(m)[k]]
	room._refresh_hud()


## 다음 고비 레벨(능력치 점을 얻는 레벨)
static func next_stat_lv(m: Dictionary) -> int:
	return (int(m.lv) / RoomDesign.STAT_LV + 1) * RoomDesign.STAT_LV


## 주머니 창 Space: 동료 고르기 창을 띄운다(안 낀 장비 → 낄 동료 · 소모품 → 쓸 동료 · 낀 장비 → 옮겨 낄 동료, 같은 동료면 빼기)
func _bag_act() -> void:
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var rows := _bag_rows()
	if idx >= rows.size():
		msg = "주머니가 비었다"
		return
	var m: Dictionary = room.party[mi]
	var row: Array = rows[idx]
	if row[0] == "worn":   # 낀 장비: 동료 고르기 창(커서는 낀 동료). 같은 동료면 빼기, 다른 동료면 옮겨 끼기
		mi = int(row[1])
		pick_who = true
		msg = ""
		return
	if row[0] == "gear":   # 바로 끼지 않고 동료 고르기 창에서 낄 동료를 고른다(혼자여도)
		var it: Dictionary = room.bag[row[1]]
		if not Items.can_wear(m, it):
			var j := _who_next(row, 0, 1)
			if j < 0:
				msg = "%s만 낄 수 있다" % Items.who(it).trim_suffix(" 전용")
				return
			mi = j
		pick_who = true
		msg = ""
		return
	# 소모품: 동료 고르기 창에서 쓸 동료를 고른다(혼자여도). 쓸 수 있는 동료가 없으면 까닭
	var k: String = row[1]
	if not _who_ok(row, m):
		var j := _who_next(row, 0, 1)
		if j < 0:
			msg = "모두 " + Items.cant_use(m, k)
			return
		mi = j
	pick_who = true
	msg = ""


## 동료 고르기 창(주머니 창): ↑↓ 그것을 낄(쓸) 수 있는 동료로만 옮긴다 · Space·Enter 끼기/쓰기/빼기 · Esc만 돌아간다(다른 키는 무시)
func _who_key(e: InputEventKey, d: Vector2i) -> void:
	var rows := _bag_rows()
	if idx >= rows.size():
		pick_who = false
		return
	var row: Array = rows[idx]
	var step := d.y
	if step != 0:
		var j := _who_next(row, mi + step, step)
		if j >= 0:
			mi = j
		return
	if e.echo:
		return
	if e.keycode == KEY_ESCAPE:
		pick_who = false
		msg = ""
		return
	if e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		if row[0] == "gear":
			_wear_pick()
		elif row[0] == "worn":
			_move_pick()
		else:
			_use_pick()


## 목록 줄 row(안 낀 장비 · 낀 장비 · 소모품)를 동료 m이 낄(쓸) 수 있나
func _who_ok(row: Array, m: Dictionary) -> bool:
	if row[0] == "gear":
		return Items.can_wear(m, room.bag[row[1]])
	if row[0] == "worn":
		return Items.can_wear(m, room.party[row[1]].eq[row[2]])
	if row[0] == "cons":
		return Items.cant_use(m, row[1]) == ""
	return false


## from부터 step 쪽으로 row를 낄(쓸) 수 있는 첫 동료(끝에서 멈춘다, 없으면 -1). from이 되면 from
func _who_next(row: Array, from: int, step: int) -> int:
	var j := from
	while j >= 0 and j < room.party.size():
		if _who_ok(row, room.party[j]):
			return j
		j += step
	return -1


## 고른 동료(mi)에게 커서의 소모품을 쓴다. 다 쓰면 그 줄이 빠지고 커서는 그 자리(넘치면 위로)
func _use_pick() -> void:
	var k: String = _bag_rows()[idx][1]
	var m: Dictionary = room.party[mi]
	var hp0 := int(m.hp)
	var why := Items.use(m, room.items, k)
	var who: String = NAMES.get(m.id, m.id)
	if why != "":
		msg = "%s: %s" % [who, why]
		return
	msg = "%s: %s · %s" % [who, Items.CONS[k].name, ("체력 +%d" % (int(m.hp) - hp0)) if k == "herb" else "다음 전투에 붙는다"]
	pick_who = false
	idx = clampi(idx, 0, maxi(0, _bag_rows().size() - 1))
	room._refresh_hud()


## 고른 동료(mi)에게 커서의 안 낀 장비를 낀다(원래 것은 그 주머니 자리로). 커서는 주머니의 같은 자리
func _wear_pick() -> void:
	var row: Array = _bag_rows()[idx]
	var m: Dictionary = room.party[mi]
	var it: Dictionary = room.bag[row[1]]
	var old = Items.wear(m, it.s, it)
	if old != null:
		room.bag[row[1]] = old
		if _order_at(old) < 0:   # 차례에 없던 것(창을 연 뒤 생긴 것)이면 끼운 것 바로 뒤에
			bag_order.insert(idx + 1, old)
	else:
		room.bag.remove_at(row[1])
	msg = "%s: %s을(를) 꼈다" % [NAMES.get(m.id, m.id), it.name]
	pick_who = false   # 줄은 그 자리 그대로(낀 것이 그 줄에 남고, 빠진 원래 것은 자기 줄에서 주머니 것으로). 창을 다시 열 때 다시 정렬
	room._refresh_hud()


## 낀 장비 줄에서 고른 동료(mi): 지금 낀 동료면 빼서 주머니로 · 다른 동료면 옮겨 낀다(그 동료가 그 칸에 낀 것은 주머니로). 줄은 그 자리
func _move_pick() -> void:
	var row: Array = _bag_rows()[idx]
	var wi: int = row[1]
	var s: String = row[2]
	var wm: Dictionary = room.party[wi]
	var it: Dictionary = wm.eq[s]
	var m: Dictionary = room.party[mi]
	var old = null if mi == wi else m.eq.get(s)
	if (mi == wi or old != null) and room.bag.size() >= Items.BAG_N:
		msg = "주머니가 가득 찼다(%d칸)" % Items.BAG_N
		return
	Items.wear(wm, s, null)
	if mi == wi:
		room.bag.append(it)
		msg = "%s: %s을(를) 뺐다" % [NAMES.get(wm.id, wm.id), it.name]
	else:
		Items.wear(m, s, it)
		if old != null:   # 원래 낀 것은 주머니로(제 줄에 그대로 남는다)
			room.bag.append(old)
		msg = "%s → %s: %s을(를) 옮겨 꼈다" % [NAMES.get(wm.id, wm.id), NAMES.get(m.id, m.id), it.name]
	pick_who = false
	room._refresh_hud()


## 주머니 창 X: 두 번 누르면 버린다(장비 하나 · 소모품 하나). 낀 장비면 동료 고르기 창(커서는 낀 동료: Space면 빼기)
func _bag_drop() -> void:
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var rows := _bag_rows()
	if idx >= rows.size():
		msg = "주머니가 비었다"
		return
	var row: Array = rows[idx]
	if row[0] == "worn":
		mi = int(row[1])
		pick_who = true
		msg = ""
		drop_t = 0.0
		return
	var name: String = room.bag[row[1]].name if row[0] == "gear" else Items.CONS[row[1]].name
	if drop_t <= 0.0:
		drop_t = DROP_T
		msg = "한 번 더 X를 누르면 %s을(를) 버린다" % name
		return
	drop_t = 0.0
	if row[0] == "gear":
		room.bag.remove_at(row[1])
	else:
		var k: String = row[1]
		room.items[k] = int(room.items[k]) - 1
		if room.items[k] <= 0:
			room.items.erase(k)
	msg = "%s을(를) 버렸다" % name
	idx = clampi(idx, 0, maxi(0, _bag_rows().size() - 1))
	room._refresh_hud()


func _pick_action(key: Key) -> void:
	var pk: Dictionary = picks[0]
	match key:
		KEY_LEFT, KEY_RIGHT:
			sel = clampi(sel + (-1 if key == KEY_LEFT else 1), 0, pk.opts.size() - 1)
			msg = ""
		KEY_ESCAPE:
			room.show_toast("두고 갔다")
			close()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:   # 가져가기(주머니에). 바로 끼지는 않는다
			if room.bag.size() >= Items.BAG_N:
				msg = "주머니가 가득 찼다(%d칸)" % Items.BAG_N
				return
			room.bag.append(pk.opts[sel])
			var item_name: String = pk.opts[sel].name
			room.show_toast("%s%s 주머니에 넣었다" % [item_name, Bubbles.josa(item_name, "을", "를")])
			close()


func _wearer(it: Dictionary):
	for m in room.party:
		if Items.can_wear(m, it):
			return m
	return null


func _shop_rows() -> Array:
	var out := []
	for i in stock.size():
		out.append(["buy", i])
	for i in room.bag.size():
		out.append(["sell", i])
	return out


func _shop_key(e: InputEventKey, d: Vector2i) -> void:
	var rows := _shop_rows()
	if d.y != 0:
		idx = clampi(idx + d.y, 0, maxi(0, rows.size() - 1))
		msg = ""
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_TAB:
			close()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if idx >= rows.size():
				return
			var row: Array = rows[idx]
			if row[0] == "buy":
				var it: Dictionary = stock[row[1]]
				var pr := Items.price(it)
				if room.coins < pr:
					msg = "엽전이 모자란다(%d닢)" % pr
				elif room.bag.size() >= Items.BAG_N:
					msg = "주머니가 가득 찼다"
				else:   # 산 장비는 바로 끼지 않고 주머니에(끼는 건 주머니 창에서)
					room.coins -= pr
					stock.remove_at(row[1])
					room.bag.append(it)
					msg = "%s을(를) 사서 주머니에 넣었다" % it.name
			else:
				var it: Dictionary = room.bag[row[1]]
				room.bag.remove_at(row[1])
				room.coins += Items.sell_price(it)
				msg = "%s을(를) 팔았다(엽전 +%d)" % [it.name, Items.sell_price(it)]
			idx = clampi(idx, 0, maxi(0, _shop_rows().size() - 1))
			room._refresh_hud()


# ---------- 그리기 도우미(살펴보기 정보 칸도 쓴다) ----------
static func bold_font(font: Font) -> Font:
	return UiFont.bold(font)   # 픽셀 글꼴은 굵히지 않는다(강조는 색으로)


static func text(ci: CanvasItem, font: Font, at: Vector2, t: String, size: int, col: Color, align := 0) -> void:
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(font, (at - Vector2(tw * align / 2.0, 0)).round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func bar(ci: CanvasItem, r: Rect2, frac: float, col: Color, back: Color) -> void:
	ci.draw_rect(r, back)
	var w := roundf(r.size.x * clampf(frac, 0.0, 1.0))
	if w > 0.0:
		ci.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)


## 글을 폭 w 안에 낱말(띄어쓰기) 단위로 나눈다
static func wrap_text(font: Font, t: String, size: int, w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var cur := ""
	for word in t.split(" "):
		var tryt := word if cur == "" else cur + " " + word
		if cur != "" and font.get_string_size(tryt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w:
			out.append(cur)
			cur = word
		else:
			cur = tryt
	if cur != "":
		out.append(cur)
	return out


static func caps_width(ci: CanvasItem, caps: Array) -> float:
	var font: Font = ThemeDB.fallback_font
	var x := 0.0
	for p in caps:
		x += _slot_w(font, p) + 6
	return x - 6


## 키 하나의 자리 폭: 키와 아래 글 중 넓은 쪽(글이 키보다 넓어도 옆 글과 붙지 않게)
static func _slot_w(font: Font, p: Array) -> int:
	var lw := int(font.get_string_size(String(p[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 4
	return maxi(_cap_w(font, p[0]), lw)


static func _cap_w(font: Font, k: String) -> int:
	var w := maxi(18, int(font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 12)
	return w + w % 2


## 키 줄(전투 키와 같은 밝은 회색 키보드 키 + 아래에 하는 일): [키, 하는 일]. 키마다 자리(_slot_w) 가운데에 키와 글
static func draw_caps(ci: CanvasItem, at: Vector2, caps: Array, rm) -> void:
	var font: Font = ThemeDB.fallback_font
	var x := at.x
	for p in caps:
		var w := _cap_w(font, p[0])
		var sw := _slot_w(font, p)
		var r := Rect2(x + (sw - w) / 2, at.y, w, KeyCapsH)
		FightView.draw_key(ci, r, FightView.key_col(rm), p[0], font, 9, rm.pcol(0))
		text(ci, font, Vector2(r.get_center().x, r.end.y + 13), p[1], 9, rm.pcol(4), 1)
		x += sw + 6

const KeyCapsH := 16


## 도트 기호(글자 = 팔레트 번호, m = mark 색)
static func icon(ci: CanvasItem, at: Vector2, rows: Array, s: float, rm, mark := 7, dim := false) -> void:
	for j in rows.size():
		var row: String = rows[j]
		for k in row.length():
			var ch := row[k]
			if ch == ".":
				continue
			var c: Color = rm.pcol(mark if ch == "m" else int(ch))
			if dim:
				c = c.darkened(0.65)
			ci.draw_rect(Rect2(at + Vector2(k, j) * s, Vector2(s, s)), c)


func _bracket(r: Rect2, col: Color) -> void:
	var L := 7.0
	for p in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		var sx: bool = p.x == r.position.x
		var sy: bool = p.y == r.position.y
		draw_rect(Rect2(p.x if sx else p.x - L, p.y if sy else p.y - 2, L, 2), col)
		draw_rect(Rect2(p.x if sx else p.x - 2, p.y if sy else p.y - L, 2, L), col)


func _box(r: Rect2) -> void:
	FightView.draw_box(self, r, Color(room.pcol(0), 0.94), FightView.line_col(room))


func _rule(x0: float, x1: float, y: float) -> void:
	draw_rect(Rect2(x0, y, x1 - x0, 1), FightView.line_col(room, true))


func _rar_col(it: Dictionary) -> Color:
	return room.pcol(rar_slot(it.rar))


func _item_icon(at: Vector2, k: String, s: float, dim := false, rar := "", ring_s := 1.0) -> void:
	item_icon(self, at, k, s, room, dim, rar, ring_s)


## 희귀도 색(희귀 금빛 7 · 일반 크림 4): 이름 글자·테두리·띠 막대
static func rar_slot(rar: String) -> int:
	return 7 if rar == "r" else 4


## 흐린 효과 줄(지금 낀 장비 · 견주는 쪽) 색: 등급 색을 어둡게
func line_dim(rar: String) -> Color:
	return room.pcol(rar_slot(rar)).darkened(0.55)


## 희귀도 테두리 도트: 그림(up배로 키운 것) 둘레 8방향 한 도트 검은 띠(0), 그 바깥 4방향 한 도트 희귀도 색(-1, 그릴 때 정한다).
## 모서리는 저절로 깎여 그림 모양을 따라 둥글게 감싼다. {Vector2i(키운 격자 자리): 0 또는 -1}, 그림·배율마다 한 번 셈
static var _rings := {}
static func ring_of(k: String, up := 1) -> Dictionary:
	var key := "%s/%d" % [k, up]
	if _rings.has(key):
		return _rings[key]
	var fill := {}
	var rows: Array = icon_rows(k)
	for j in rows.size():
		for i in (rows[j] as String).length():
			if rows[j][i] != ".":
				for v in up:
					for u in up:
						fill[Vector2i(i * up + u, j * up + v)] = true
	var band := {}
	for p in fill:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var q: Vector2i = p + Vector2i(dx, dy)
				if not fill.has(q):
					band[q] = 0
	var out := {}
	for p in band:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if not fill.has(q) and not band.has(q):
				out[q] = -1
	out.merge(band, true)
	_rings[key] = out
	return out


## 아이템 아이콘(k: 장비 칸 w·h·b 또는 소모품 이름. 부적은 부적 그림에 그 부적 빛깔 표시). 말풍선도 쓴다.
## rar(장비 희귀도 m·r)를 주면 둘레에 희귀도 테두리. ring_s: 테두리 도트 크기(1이면 한 픽셀씩 얇게 — 줄이 빽빽한 목록 · s면 그림 도트만큼 굵게)
static func item_icon(ci: CanvasItem, at: Vector2, k: String, s: float, rm, dim := false, rar := "", ring_s := 1.0) -> void:
	var rows := icon_rows(k)
	if not rows.is_empty():
		if rar != "":
			var up := maxi(1, roundi(s / ring_s))
			var rc: Color = rm.pcol(rar_slot(rar))
			var ring := ring_of(k, up)
			for p in ring:
				var c: Color = rc if ring[p] < 0 else rm.pcol(0)
				if dim:
					c = c.darkened(0.65)
				ci.draw_rect(Rect2(at + Vector2(p) * (s / up), Vector2(s / up, s / up)), c)
		icon(ci, at, rows, s, rm, 7, dim)
	else:   # 부적
		icon(ci, at + Vector2(s, 0), ICON.charm, s, rm, CHARM_MARK.get(k, 7), dim)


## 얼굴 그림: 손오공은 서 있는 그림(아래 보기), 그 밖은 HUD 얼굴 도트
func _portrait(id: String) -> Texture2D:
	if _tex.has(id):
		return _tex[id]
	var tex: Texture2D = null
	if id == "wukong":
		tex = paletted(load(RoomDesign.GL + "wukong_walk.png"), Rect2i(0, 0, 16, 16), room)
	_tex[id] = tex
	return tex


## 회색 도트 그림(8단계 = 팔레트 번호)을 팔레트 색 그림으로
static func paletted(src: Texture2D, region: Rect2i, rm) -> ImageTexture:
	var img := src.get_image().get_region(region)
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(x, y, rm.pcol(clampi(roundi(c.r * 7.0), 0, 7)))
	return ImageTexture.create_from_image(img)


# ---------- 그리기 ----------
func _draw() -> void:
	var real := mode
	if mode == "" and _out_mode != "":
		mode = _out_mode   # 닫히며 빠지는 동안은 그 창을 그대로
	if mode != "":
		_layout()
		_draw_mode()
	mode = real


## 창 크기: 세 창은 화면 전체(왼쪽 책갈피 자리 TAB_W 오른쪽, 위 여백 TOP 밑), 그 밖(고르기 · 상인 · 요괴 · 얻은 것)은 가운데 상자
func _layout() -> void:
	if full():
		var vs := _vs()
		PW = int(vs.x) - TAB_W
		PH = int(vs.y) - TOP
		HALF = int(PW / 2.0)
	else:
		PW = BOX_W
		PH = BOX_H
		HALF = BOX_HALF
	LIST_VIEW = PH - 30 - 14


func _draw_mode() -> void:
	if not full():   # 세 창은 화면을 다 덮는다(_one_box)
		draw_rect(Rect2(Vector2.ZERO, _vs()), Color(room.pcol(0), 0.45 if mode in ["gain", "pick"] else 0.72))
	match mode:
		"bag":
			_draw_bag()
			_tabs()
			if pick_who:   # 동료 고르기 창은 맨 위, 한가운데
				_who_dialog()
		"char":
			_draw_char()
			_tabs()
		"pick":
			_draw_pick()
		"shop":
			_draw_shop()
		"foe":
			_draw_foe()
		"gain":
			_draw_gain()
		"train":
			_draw_train()
			_tabs()


## 화면 크기(창은 화면 층에 붙어 있어 화면 전체를 쓴다)
func _vs() -> Vector2:
	return get_viewport_rect().size


func _origin() -> Vector2:
	_layout()
	if full():
		return Vector2(TAB_W + _left_dx(), TOP)
	return ((_vs() - Vector2(PW, PH)) / 2.0).round() + Vector2(0, 4)


const SPLIT_DASH := 4.0      # 가운데 점선: 4픽셀 긋고 4픽셀 띄운다


## 창 하나(PW×PH)를 두 칸으로: 바깥 테두리 하나 + 가운데 세로 점선(어두운 회색, 위아래 8픽셀 띄움).
## 세 창은 화면 전체: 왼쪽 책갈피 자리(옅게) · 반투명 쪽(PANE_A) 두 칸(들어오고 나가는 동안은 따로, 칸마다 맞닿는 쪽에 세로 줄 · 제자리면 한 줄로 겹친다) ·
## 글 줄 안의 키 안내: 글 밑줄 y에 맞춘 키(전투 키와 같은 모양) + 오른쪽에 하는 일. 다음 x를 돌려준다
func _key_hint(x: float, y: float, k: String, does: String) -> float:
	var font := get_theme_default_font()
	var w := float(_cap_w(font, k))
	FightView.draw_key(self, Rect2(x, y - 11, w, 15), FightView.key_col(room), k, font, 9, room.pcol(0))
	text(self, font, Vector2(x + w + 4, y), does, 10, room.pcol(4))
	return x + w + 4 + font.get_string_size(does, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x


## 쪽 왼쪽 끝 줄(지금 것 책갈피 자리는 비워 이어지게)
func _one_box() -> void:
	var o := _origin()
	if full():
		var vs := _vs()
		var edge: Color = FightView.line_col(room)
		var rx := o.x + HALF + _rshift()
		draw_rect(Rect2(o.x - TAB_W, 0, TAB_W, vs.y), Color(room.pcol(0), STRIP_A))
		draw_rect(Rect2(o.x, 0, HALF, vs.y), Color(room.pcol(0), PANE_A))
		draw_rect(Rect2(rx, 0, PW - HALF, vs.y), Color(room.pcol(0), PANE_A))
		if rx > o.x + HALF:   # 벌어져 있으면 왼쪽 칸 오른쪽 끝 줄도
			draw_rect(Rect2(o.x + HALF - 1, 0, 1, vs.y), edge)
		draw_rect(Rect2(rx, 0, 1, vs.y), edge)
		var y0 := 0.0   # 지금 것 책갈피(동료 얼굴 · 쪽) 자리마다 비워 쪽에 이어지게
		for it in _strip():
			if it.on:
				draw_rect(Rect2(o.x, y0, 1, it.r.position.y - y0), edge)
				y0 = it.r.end.y
		draw_rect(Rect2(o.x, y0, 1, vs.y - y0), edge)
		return
	_box(Rect2(o, Vector2(PW, PH)))
	var y := o.y + 8
	while y < o.y + PH - 8:
		draw_rect(Rect2(o.x + PW / 2, y, 1, minf(SPLIT_DASH, o.y + PH - 8 - y)), FightView.line_col(room, true))
		y += SPLIT_DASH * 2


## 왼쪽 책갈피 줄(위에서): 동료마다 얼굴, 고른 동료(mi) 밑에 그 동료의 쪽 능력 · 기술(조금 짧게, 들여서), 맨 아래 따로 파티 공용 주머니.
## 모두 쪽 왼쪽 끝에 붙어 왼쪽으로 튀어나온다. 지금 것(on)은 길게: 능력 · 기술 창이면 그 동료 얼굴과 그 쪽, 주머니 창이면 주머니.
## [{key: "face:j" · "char" · "train" · "bag", r: Rect2, on}]
func _strip() -> Array:
	var px := _origin().x
	var out := []
	var y := float(TAB_Y)
	for j in room.party.size():
		var on_f: bool = j == mi and mode in PAGES
		var w := TAB_W - 4 - (0 if on_f else 6)
		out.append({"key": "face:%d" % j, "r": Rect2(px - w, y, w, FACE_H), "on": on_f})
		y += FACE_H + SUB_GAP
		if j == mi:
			for pg in PAGES:
				var on_p: bool = mode == pg
				var sw := TAB_W - 12 - (0 if on_p else 6)
				out.append({"key": pg, "r": Rect2(px - sw, y, sw, TAB_H), "on": on_p})
				y += TAB_H + SUB_GAP
		y += TAB_GAP - SUB_GAP
	var bw := TAB_W - 4 - (0 if mode == "bag" else 6)
	out.append({"key": "bag", "r": Rect2(px - bw, _vs().y - 14 - TAB_H, bw, TAB_H), "on": mode == "bag"})
	return out


## 책갈피 줄 그리기(_strip): 동료 얼굴(HUD 얼굴 3배) + 이름 · 쪽은 오른쪽 아래 버튼과 같은 그림(2배) + 이름 + 그 밑에 단축키(C · K · I).
## 왼쪽 귀퉁이는 한 도트 깎는다. 바탕은 모두 쪽과 같은 색. 지금 것은 길게 · 밝은 테두리(오른쪽은 열려 쪽에 이어진다) · 크림 이름,
## 다른 것은 짧고 흐린 테두리 · 흐린 그림과 이름. 커서가 책갈피에 있으면 그것에 꺾쇠. 뱃지: 남은 능력치 점은 능력에 붉게,
## 배울 수 있는 수는 기술에 금빛(버튼과 같다). 접힌 동료 얼굴에는 그 동료 것(점이 있으면 붉게, 아니면 배울 수)
func _tabs() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var dim: Color = room.pcol(4).darkened(0.4)
	var on_a := 1.0 - (1.0 - PANE_A) / (1.0 - STRIP_A)   # 책갈피 자리 바탕 위에 겹쳐 쪽과 같은 짙기
	var cur := _tab_cur()
	for it in _strip():
		var k: String = it.key
		var r: Rect2 = it.r
		var on: bool = it.on
		var bg := Color(room.pcol(0), on_a)   # 바탕은 모두 쪽과 같다(고른 것은 길이 · 테두리 · 글로 가른다)
		if on_tab and k == cur:
			bg = FightView.sel_col(room)
		var x := r.position.x
		var y := r.position.y
		draw_rect(Rect2(x + 1, y, r.size.x - 1, r.size.y), bg)
		draw_rect(Rect2(x, y + 1, 1, r.size.y - 2), bg)
		var ec: Color = FightView.line_col(room, not on)
		draw_rect(Rect2(x + 1, y, r.size.x - 1 + (1 if on else 0), 1), ec)
		draw_rect(Rect2(x + 1, r.end.y - 1, r.size.x - 1 + (1 if on else 0), 1), ec)
		draw_rect(Rect2(x, y + 1, 1, r.size.y - 2), ec)
		var cx := r.get_center().x
		var bn := 0
		var red := false
		if k.begins_with("face:"):
			var j := int(k.substr(5))
			var pm: Dictionary = room.party[j]
			var face: Array = room.party_hud.FACES.get(pm.id, room.party_hud.FACES.wukong)
			icon(self, Vector2(roundf(cx - face.size() * 1.5), y + 6), face, 3, room, 7, not on and j != mi)
			var nm: String = NAMES.get(pm.id, pm.id)
			text(self, bold if on else font, Vector2(cx, y + 41), nm, 10, room.pcol(7) if on else (room.pcol(4) if j == mi else dim), 1)
			if j != mi:   # 접힌 동료: 그 동료의 남은 능력치 점(붉게) · 배울 수(금빛)
				bn = int(pm.get("pts", 0))
				red = bn > 0
				if bn == 0:
					bn = Skills.ready_count(pm, room.mats)
		else:
			var rows: Array = RoomDesign.HudArt.icon_rows(k)
			icon(self, Vector2(roundf(cx - rows.size()), y + 4), rows, 2, room, 7, not on)
			text(self, bold if on else font, Vector2(cx, y + 33), TAB_NAME[k], 10, room.pcol(7) if on else dim, 1)
			var kc: Color = FightView.key_col(room)
			FightView.draw_key(self, Rect2(roundf(cx - TAB_KEY_S / 2.0), y + 37, TAB_KEY_S, TAB_KEY_S), kc if on else kc.darkened(0.25), TAB_KEY[k], font, 9, room.pcol(0))
			if k == "char":
				bn = int(room.party[mi].get("pts", 0))
				red = true
			elif k == "train":
				bn = Skills.ready_count(room.party[mi], room.mats)
		if bn > 0:
			var br := Rect2(r.end.x - 14, y + 3, 11, 11)
			FightView.fill_round(self, br, room.pcol(6) if red else room.pcol(7), 1.0)
			text(self, bold, Vector2(br.get_center().x, y + 12), str(mini(bn, 9)), 9, room.pcol(4) if red else room.pcol(0), 1)
		if on_tab and k == cur:
			_bracket(r, FightView.cursor_col(room))


## 두 묶음 목록(위 n1줄 · 아래 묶음 제목 · n2줄, 줄 높이 SHOP_ROW)의 자리(목록 안 y, 맨 위 0). 상인 창·주머니 창.
## 위 묶음이 비면 맨 위 한 줄은 빈 글 자리, 아래 묶음이 비면 제목 밑 한 줄. {ys: 줄마다 y, head: 아래 제목 y, end: 마지막 줄 아래 끝(줄 틈은 빼고)}
func _two_list(n1: int, n2: int) -> Dictionary:
	var lay := _group_list([n1, n2])
	lay["head"] = lay.heads[0]
	return lay


## 여러 묶음 목록(묶음마다 n줄, 둘째 묶음부터 제목 줄)의 자리. 첫 묶음이 비면 맨 위 한 줄은 빈 글 자리, 다음 묶음이 비면 제목 밑 한 줄.
## {ys: 줄마다 y, heads: 둘째 묶음부터 제목 y, firsts: 묶음마다 첫 줄 번호, end: 마지막 줄 아래 끝(줄 틈은 빼고)}
func _group_list(ns: Array) -> Dictionary:
	var ys := []
	var heads := []
	var firsts := []
	var vy := 0
	for g in ns.size():
		if g > 0:
			heads.append(vy)
			vy += 24
		firsts.append(ys.size())
		if int(ns[g]) == 0:
			vy += 24 if g == 0 else 22
		for i in int(ns[g]):
			ys.append(vy)
			vy += SHOP_ROW
	return {"ys": ys, "heads": heads, "firsts": firsts, "end": vy - (SHOP_ROW - 22)}


## 목록 스크롤: 고른 줄 i가 보이게(묶음 첫 줄이면 그 제목까지), 끝을 넘지 않게. n1은 예전 꼴(묶음 둘)과 맞추려고 남긴다
func _fit_scroll(sc: int, lay: Dictionary, i: int, _n1 := -1) -> int:
	var ys: Array = lay.ys
	if i < ys.size():
		var g: int = (lay.firsts as Array).rfind(i)
		var want_top: int = lay.heads[g - 1] if g > 0 else ys[i]
		if want_top < sc:
			sc = want_top
		elif ys[i] + 22 > sc + LIST_VIEW:
			sc = ys[i] + 22 - LIST_VIEW
	return clampi(sc, 0, maxi(0, int(lay.end) - LIST_VIEW))


## 목록 위·아래 가운데 작은 세모(가려진 줄이 있으면)
func _scroll_marks(cx: float, top: float, sc: int, end_y: int) -> void:
	if sc > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 5, top - 2), Vector2(cx + 5, top - 2), Vector2(cx, top - 7)]), FightView.cursor_col(room))
	if end_y - sc > LIST_VIEW:
		var by := top + LIST_VIEW + 2
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 5, by), Vector2(cx + 5, by), Vector2(cx, by + 5)]), FightView.cursor_col(room))


## 캐릭터 창: 왼쪽 캐릭터 한 줄 목록 · 오른쪽 고른 것의 설명
func _draw_char() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var m: Dictionary = room.party[mi]
	var L := Rect2(o, Vector2(HALF, PH))
	var R := _right_rect(o)
	_one_box()
	var dim: Color = room.pcol(4).darkened(0.4)
	var lx := L.position.x + 12
	var ly := L.position.y
	# 동료 이름(보고 있는 동료는 금빛) · Q/E
	var nx := lx
	for i in room.party.size():
		var nm: String = NAMES.get(room.party[i].id, room.party[i].id)
		text(self, bold if i == mi else font, Vector2(nx, ly + 18), nm, 11, room.pcol(7) if i == mi else dim)
		nx += font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14
	if room.party.size() > 1:
		draw_caps(self, Vector2(L.end.x - 58, ly + 5), [["Q", ""], ["E", ""]], room)
	_rule(L.position.x + 6, L.end.x - 6, ly + 28)
	# 얼굴 · 이름 · Lv · 체력 · 경험치 · 붙은 부적(이름 줄 오른쪽)
	var st := Items.stats(m)
	var pr := Rect2(lx, ly + 36, 48, 48)
	FightView.frame_round(self, pr, FightView.line_col(room, true), 1.0)
	var tex := _portrait(m.id)
	if tex != null:
		draw_texture_rect(tex, pr, false)
	else:
		icon(self, pr.position + Vector2(4, 4), room.party_hud.FACES.get(m.id, room.party_hud.FACES.wukong), 6, room)
	var hx := lx + 60
	text(self, bold, Vector2(hx, ly + 50), NAMES.get(m.id, m.id), 15, room.pcol(4))
	text(self, bold, Vector2(hx + bold.get_string_size(NAMES.get(m.id, m.id), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 10, ly + 50), "Lv %d" % m.lv, 11, room.pcol(7))
	text(self, font, Vector2(hx, ly + 67), "체력", 9, dim)
	bar(self, Rect2(hx + 34, ly + 61, 120, 5), float(m.hp) / st.max, room.pcol(6), FightView.slot_col(room))
	text(self, bold, Vector2(hx + 162, ly + 67), "%d/%d" % [m.hp, st.max], 9, room.pcol(4))
	text(self, font, Vector2(hx, ly + 81), "경험치", 9, dim)
	bar(self, Rect2(hx + 34, ly + 77, 120, 3), float(m.xp) / RoomDesign.xp_need(m.lv), room.pcol(3), FightView.slot_col(room))
	text(self, bold, Vector2(hx + 162, ly + 81), "%d/%d" % [m.xp, RoomDesign.xp_need(m.lv)], 9, room.pcol(4))
	var bx := L.end.x - 12   # 붙은 부적: 이름 줄 오른쪽 끝부터 왼쪽으로(다음 전투 하나 동안)
	for b in m.buffs:
		var nm: String = Items.CONS[b].name if Items.CONS.has(b) else String(b)
		bx -= font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		text(self, font, Vector2(bx, ly + 48), nm, 9, room.pcol(4))
		_item_icon(Vector2(bx - 14, ly + 38), b, 2)
		bx -= 24
	# 능력치(장비 몫은 초록 +n)
	var base: Dictionary = Items.CHARS.get(m.id, Items.CHARS.wukong)
	var y := ly + 104
	for i in Items.STAT_KEYS.size():
		var k: String = Items.STAT_KEYS[i]
		var x := lx + i * 86
		if focus == "stat" and idx == i:
			var cr := Rect2(x - 6, y - 14, 82, 20)
			FightView.fill_round(self, cr, FightView.sel_col(room))
			if not on_tab:
				_bracket(cr, FightView.cursor_col(room))
		text(self, font, Vector2(x, y), Items.STAT_NAME[k], 9, dim)
		text(self, bold, Vector2(x + 28, y + 1), str(st[k]), 13, room.pcol(4))
		var plus := int(st[k]) - int(base[k]) - Items.up_of(m, k)   # 장비 몫
		if plus > 0:
			text(self, bold, Vector2(x + 42, y), "+%d" % plus, 9, room.pcol(3))
	if int(m.get("pts", 0)) > 0:   # 남은 능력치 점: Lv 오른쪽에 금빛
		var lvx := hx + bold.get_string_size(NAMES.get(m.id, m.id), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 10 + bold.get_string_size("Lv %d" % m.lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 10
		text(self, bold, Vector2(lvx, ly + 50), "능력치 점 %d" % int(m.pts), 10, room.pcol(7))
	_rule(L.position.x + 6, L.end.x - 6, ly + 113)
	# 장비 세 줄: 칸 · 이름(효과는 오른쪽 설명 칸)
	text(self, bold, Vector2(lx - 2, ly + 130), "장비", 11, FightView.head_col(room))
	for k in 3:
		var s: String = Items.SLOTS[k]
		var it = m.eq.get(s)
		var ry := ly + 136 + k * 18
		var row := Rect2(L.position.x + 6, ry - 1, HALF - 12, 18)
		if focus == "eq" and idx == k:
			FightView.fill_round(self, row, FightView.sel_col(room))
			if not on_tab and swap < 0:   # '바꿀 장비' 목록 안이면 꺾쇠는 그쪽에
				_bracket(row, FightView.cursor_col(room))
		_item_icon(Vector2(lx + 1, ry + 1), s, 2, it == null, "" if it == null else it.rar)
		text(self, font, Vector2(lx + 24, ry + 12), Items.SLOT_NAME[s], 9, dim)
		if it == null:
			text(self, font, Vector2(lx + 52, ry + 12), "비어 있음", 10, dim)
		else:
			text(self, bold, Vector2(lx + 52, ry + 12), it.name, 10, _rar_col(it))
	_rule(L.position.x + 6, L.end.x - 6, ly + 196)
	# 스킬 여섯 줄: 번호 · 이름 · 강화 레벨(점 셋) · 쿨타임
	var sk := _skills(m)
	text(self, bold, Vector2(lx - 2, ly + 212), "스킬", 11, FightView.head_col(room))
	text(self, font, Vector2(L.end.x - 12, ly + 212), "액티브 %d/%d" % [sk.slice(2).filter(func(v): return v != null).size(), ACTIVE_N], 9, dim, 2)
	for i in sk.size():
		var v = sk[i]
		var sy := ly + 218 + i * 17
		if focus == "skill" and idx == i:
			FightView.fill_round(self, Rect2(L.position.x + 6, sy - 1, HALF - 12, 17), FightView.sel_col(room))
			if not on_tab:
				_bracket(Rect2(L.position.x + 6, sy - 1, HALF - 12, 17), FightView.cursor_col(room))
		text(self, bold, Vector2(lx, sy + 12), str(i + 1), 10, room.pcol(7) if v != null else dim)
		if v == null:
			text(self, font, Vector2(lx + 14, sy + 12), "빈 칸", 10, dim)
			continue
		text(self, bold, Vector2(lx + 14, sy + 12), v.name, 10, room.pcol(4))
		if int(v.lv) > 0:
			for k in 3:
				var dot := Rect2(lx + 200 + k * 8, sy + 6, 5, 5)
				if k < int(v.lv):
					draw_rect(dot, room.pcol(7))
				else:
					FightView.frame_round(self, dot, dim.darkened(0.3), 1.0)
		text(self, font, Vector2(L.end.x - 12, sy + 12), String(v.kind) if int(v.cd) == 0 else "쿨 %d" % int(v.cd), 9, dim, 2)
	_rule(L.position.x + 6, L.end.x - 6, ly + 326)
	# 패시브: 제목 옆부터 이름을 세 줄로(효과는 오른쪽 설명 칸)
	var ps: Array = passives(m)
	text(self, bold, Vector2(lx - 2, ly + 342), "패시브", 11, FightView.head_col(room))
	if ps.is_empty():
		text(self, font, Vector2(lx + 50, ly + 342), "아직 없음 · 기술창(K)에서 익힌다", 9, dim)
	var pw := (HALF - 12 - 50 - 12) / float(PASSIVE_COLS)
	for i in ps.size():
		var px := lx + 50 + (i % PASSIVE_COLS) * pw
		var py := ly + 342 + (i / PASSIVE_COLS) * 14
		if focus == "pas" and idx == i:
			FightView.fill_round(self, Rect2(px - 5, py - 11, pw - 2, 15), FightView.sel_col(room), 1.0)
			if not on_tab:
				_bracket(Rect2(px - 5, py - 11, pw - 2, 15), FightView.cursor_col(room))
		text(self, bold if ps[i].get("legend", false) else font, Vector2(px, py), ps[i].name, 10, room.pcol(7) if ps[i].get("legend", false) else room.pcol(4))
	# 오른쪽: 고른 것의 설명(위부터)
	var rx := R.position.x + 12
	var cy := R.position.y + 6
	var cw := HALF - 24
	var act := []
	match focus:
		"stat":
			var k: String = Items.STAT_KEYS[idx]
			var nm: String = Items.STAT_NAME[k]
			text(self, bold, Vector2(rx, cy + 14), "%s %d" % [nm, st[k]], 14, room.pcol(4))
			var g := Items.fx(m)
			var parts := ["바탕 %d" % int(base[k])]
			if int(g.get(k, 0)) != 0:
				parts.append("장비 %+d" % int(g.get(k, 0)))
			if Items.up_of(m, k) > 0:
				parts.append("능력치 점 +%d" % Items.up_of(m, k))
			text(self, font, Vector2(rx, cy + 32), "능력치 · " + " · ".join(parts), 9, dim)
			var yy := cy + 52
			for w in wrap_text(font, Items.STAT_DESC[k], 11, cw):
				text(self, bold, Vector2(rx, yy), w, 11, room.pcol(4))
				yy += 15
			_rule(rx - 6, R.end.x - 6, yy - 4)
			yy += 14
			var pts := int(m.get("pts", 0))
			if pts > 0:
				text(self, bold, Vector2(rx, yy), "능력치 점 %d · 하나로 %s +1" % [pts, nm], 11, room.pcol(7))
				text(self, font, Vector2(rx, yy + 16), "공격·방어·이동·기술 중 하나를 고른다 · 되돌리지 않는다", 9, dim)
				if not read_only():
					act = ["Space", "올리기"]
			else:
				for w in wrap_text(font, "Lv %d·%d·%d…마다 능력치 점 1을 얻어 공격·방어·이동·기술 중 하나를 +1 한다 · 다음은 Lv %d" % [RoomDesign.STAT_LV, RoomDesign.STAT_LV * 2, RoomDesign.STAT_LV * 3, next_stat_lv(m)], 9, cw):
					text(self, font, Vector2(rx, yy), w, 9, dim)
					yy += 13
		"eq":   # 위: 낀 것(목록 안이면 고른 주머니 장비)의 설명 · 아래: '바꿀 장비' 목록
			var s: String = Items.SLOTS[idx]
			var it = m.eq.get(s)
			var list := _swap_list(m, s)
			var pick = null
			if swap >= 0 and swap < list.size() and int(list[swap]) >= 0:
				pick = room.bag[list[swap]]
			var bot := cy + 24.0
			if pick != null:
				bot = _card(pick, Vector2(rx, cy), cw, font, bold)
			elif it == null:
				text(self, bold, Vector2(rx, cy + 14), "%s 칸 · 비어 있음" % Items.SLOT_NAME[s], 13, dim)
			else:
				bot = _card(it, Vector2(rx, cy), cw, font, bold)
			_swap_pane(m, s, list, bot, R, font, bold)
			if not read_only() and not list.is_empty():
				act = ["Space", "바꾸기" if swap < 0 else ("빼기" if int(list[swap]) < 0 else "끼기")]
		"skill":
			var v = sk[idx]
			if v == null:
				text(self, bold, Vector2(rx, cy + 14), "%d번 · 빈 액티브 칸" % (idx + 1), 13, dim)
				var yy := cy + 36
				for w in wrap_text(font, "기술창(K)에서 새 액티브를 배우면 들어간다. 액티브 칸 %d개가 다 차면 하나를 빼고 배운다(뺀 스킬의 강화도 사라진다)" % ACTIVE_N, 10, cw):
					text(self, font, Vector2(rx, yy), w, 10, dim)
					yy += 14
			else:
				_skill_card(v, Vector2(rx, cy), cw, font, bold)
		"pas":
			if idx < ps.size():
				text(self, bold, Vector2(rx, cy + 14), ps[idx].name, 14, room.pcol(7) if ps[idx].get("legend", false) else room.pcol(4))
				text(self, font, Vector2(rx, cy + 32), "패시브 · 전설" if ps[idx].get("legend", false) else "패시브", 9, dim)
				var yy := cy + 52
				for w in wrap_text(font, ps[idx].desc, 11, cw):
					text(self, bold, Vector2(rx, yy), w, 11, room.pcol(4))
					yy += 15
	_foot(R, font, bold, act)


## 캐릭터 창 오른쪽 아래 '바꿀 장비': 줄마다 그림 · 이름 · 바꾸면 달라지는 능력치(늘면 초록, 줄면 붉게), 맨 끝 '빼기'.
## 목록 안(swap)이면 고른 줄에 커서. 키 칸 위까지, 넘치면 고른 줄을 따라 내려간다
func _swap_pane(m: Dictionary, s: String, list: Array, bot: float, R: Rect2, font: Font, bold: Font) -> void:
	var dim: Color = room.pcol(4).darkened(0.4)
	var rx := R.position.x + 12
	var y := bot + 4
	_rule(R.position.x + 6, R.end.x - 6, y)
	text(self, bold, Vector2(rx - 2, y + 18), "바꿀 장비", 11, FightView.head_col(room))
	var nb := list.filter(func(v): return int(v) >= 0).size()
	text(self, font, Vector2(R.end.x - 12, y + 18), "주머니에서 %d" % nb, 9, dim, 2)
	var top := y + 26
	if list.is_empty():
		text(self, font, Vector2(rx, top + 15), "주머니에 %s 칸에 낄 장비가 없다" % Items.SLOT_NAME[s], 10, dim)
		return
	var vis := maxi(1, int((R.end.y - 66 - top) / SHOP_ROW))
	var first := clampi(swap - vis + 1, 0, maxi(0, list.size() - vis)) if swap >= 0 else 0
	for j in range(first, mini(list.size(), first + vis)):
		var ry := top + (j - first) * SHOP_ROW
		var r := Rect2(R.position.x + 6, ry, HALF - 12, 22)
		if j == swap:
			FightView.fill_round(self, r, FightView.sel_col(room))
			_bracket(r, FightView.cursor_col(room))
		var bi: int = list[j]
		var it = m.eq.get(s) if bi < 0 else room.bag[bi]
		if bi < 0:
			_item_icon(Vector2(rx, ry + 4), s, 2, true)
			text(self, font, Vector2(rx + 20, ry + 15), "빼기 · 주머니로", 10, room.pcol(4))
		else:
			_item_icon(Vector2(rx, ry + 4), s, 2, false, it.rar)
			text(self, bold if it.rar == "r" else font, Vector2(rx + 20, ry + 15), it.name, 10, _rar_col(it))
		var parts := _diff_parts(m, s, null if bi < 0 else it)   # 오른쪽 끝부터 왼쪽으로
		var x := R.end.x - 12
		if parts.is_empty():
			text(self, font, Vector2(x, ry + 15), "능력치 그대로", 9, dim, 2)
		for k in range(parts.size() - 1, -1, -1):
			text(self, bold, Vector2(x, ry + 15), parts[k][0], 9, parts[k][1], 2)
			x -= bold.get_string_size(parts[k][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 8
	if first > 0:
		var cx := R.get_center().x
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 5, top - 2), Vector2(cx + 5, top - 2), Vector2(cx, top - 7)]), FightView.cursor_col(room))
	if first + vis < list.size():
		var cx := R.get_center().x
		var by := top + vis * SHOP_ROW
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 5, by), Vector2(cx + 5, by), Vector2(cx, by + 5)]), FightView.cursor_col(room))


## m의 칸 s에 it(null이면 빼기)을 끼면 달라지는 능력치: [["공격 +1", 색] …](늘면 초록 3 · 줄면 붉게 6)
func _diff_parts(m: Dictionary, s: String, it) -> Array:
	var after: Dictionary = m.duplicate(true)
	after.eq[s] = it
	var s0 := Items.stats(m)
	var s1 := Items.stats(after)
	var out := []
	for nk in [["max", "체력"], ["atk", "공격"], ["def", "방어"], ["move", "이동"], ["tech", "기술"]]:
		var dl := int(s1[nk[0]]) - int(s0[nk[0]])
		if dl != 0:
			out.append(["%s %+d" % [nk[1], dl], room.pcol(3) if dl > 0 else room.pcol(6)])
	return out


const WHO_ROW := 30.0         # 동료 고르기 창 한 줄 높이
const WHO_W := 320.0          # 동료 고르기 창 폭(주머니 창 한가운데)


## 동료 고르기 창(주머니 창 한가운데 뜨는 작은 창, 뒤 주머니 창은 어둡게): 위에 그것(그림 · 이름 · 할 일),
## 동료마다 한 줄(얼굴 · 이름 · 오른쪽에 그 동료에게 어떻게 되나), 알림, 맨 아래 키(↑↓ 동료 · Space 끼기/쓰기/빼기 · Esc).
## 못 하는 동료는 흐리게(까닭은 붉게). 커서는 mi 줄(밝은 바탕 · 꺾쇠)
func _who_dialog() -> void:
	var rows := _bag_rows()
	if idx >= rows.size():
		return
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var row: Array = rows[idx]
	var dim: Color = room.pcol(4).darkened(0.4)
	var o := _origin()
	draw_rect(Rect2(o, Vector2(PW, PH)), Color(room.pcol(0), 0.6))   # 뒤 주머니 창은 어둡게
	var n: int = room.party.size()
	var w := WHO_W
	var h: float = 44.0 + n * WHO_ROW + (16.0 if msg != "" else 0.0) + 46.0
	var r := Rect2((o + (Vector2(PW, PH) - Vector2(w, h)) / 2.0).round(), Vector2(w, h))
	_box(r)
	# 위: 그것의 그림 · 이름(희귀도 빛깔) · 오른쪽에 할 일
	var it = null
	var nm0 := ""
	var col0: Color = room.pcol(4)
	var what := "쓸 동료"
	if row[0] == "cons":
		_item_icon(r.position + Vector2(12, 12), row[1], 2)
		nm0 = Items.CONS[row[1]].name
	else:
		it = room.bag[row[1]] if row[0] == "gear" else room.party[row[1]].eq[row[2]]
		_item_icon(r.position + Vector2(12, 12), it.s, 2, false, it.rar)
		nm0 = it.name
		col0 = _rar_col(it)
		what = "낄 동료" if row[0] == "gear" else "옮겨 낄 동료 · 낀 동료면 빼기"
	text(self, bold, Vector2(r.position.x + 34, r.position.y + 24), nm0, 12, col0)
	text(self, font, Vector2(r.end.x - 12, r.position.y + 24), what, 9, FightView.head_col(room), 2)
	_rule(r.position.x + 6, r.end.x - 6, r.position.y + 36)
	for i in n:
		var pm: Dictionary = room.party[i]
		var ok := _who_ok(row, pm)
		var y: float = r.position.y + 42 + i * WHO_ROW
		var rr := Rect2(r.position.x + 6, y, w - 12, WHO_ROW - 2)
		if i == mi:
			FightView.fill_round(self, rr, FightView.sel_col(room))
			_bracket(rr, FightView.cursor_col(room))
		var box := Rect2(rr.position.x + 6, y + 2, 24, 24)
		FightView.frame_round(self, box, FightView.line_col(room, true), 1.0)
		icon(self, box.position + Vector2(1.5, 1.5), room.party_hud.FACES.get(pm.id, room.party_hud.FACES.wukong), 3, room, 7, not ok)
		var nm: String = NAMES.get(pm.id, pm.id)
		text(self, bold if i == mi else font, Vector2(box.end.x + 8, y + 18), nm, 11, room.pcol(4) if ok else dim.darkened(0.3))
		# 오른쪽: 그 동료에게 어떻게 되나
		var t := ""
		var col: Color = dim
		if row[0] == "cons":
			var why := Items.cant_use(pm, row[1])
			if why != "":
				t = why
				col = room.pcol(6).darkened(0.25)
			elif row[1] == "herb":
				t = "체력 %d → %d / %d" % [int(pm.hp), mini(Items.max_hp(pm), int(pm.hp) + Items.HERB), Items.max_hp(pm)]
				col = room.pcol(4)
			else:
				t = "다음 전투에 붙는다"
				col = room.pcol(4)
		elif not ok:
			t = Items.who(it)
			col = room.pcol(6).darkened(0.25)
		elif row[0] == "worn" and i == int(row[1]):
			t = "끼고 있다 · 빼기"
			col = room.pcol(7)
		else:
			var cur = pm.eq.get(it.s)
			t = "지금: %s" % (cur.name if cur != null else "없음")
		text(self, font, Vector2(rr.end.x - 8, y + 18), t, 9, col, 2)
	var by: float = r.position.y + 42 + n * WHO_ROW + 4
	if msg != "":
		text(self, bold, Vector2(r.position.x + 12, by + 10), msg, 10, room.pcol(7))
	var pa := "쓰기"
	if row[0] != "cons":
		pa = "빼기" if row[0] == "worn" and int(row[1]) == mi else "끼기"
	var caps := [["↑↓", "동료"], ["Space", pa], ["Esc", "돌아가기"]]
	draw_caps(self, Vector2(r.position.x + (w - caps_width(self, caps)) / 2.0, r.end.y - 38), caps, room)


## 두 칸 창 오른쪽 아래: 알림(msg) · 전투 중이면 '볼 수만 있다' · 키 칸(방향키 · act · X 버리기(x_act) · Esc).
## 주머니 창에서 동료 고르기 창이 떠 있으면 비운다(알림 · 키는 그 창 안에)
func _foot(R: Rect2, font: Font, bold: Font, act: Array, drop := false, x_act := ["X", "버리기"]) -> void:
	if on_tab:   # 책갈피: Space는 쪽으로 돌아간다
		act = ["Space", "목록"]
		drop = false
	if mode == "bag" and pick_who:   # 동료 고르기 창(_who_dialog)이 알림 · 키를 맡는다
		return
	var rx := R.position.x + 12
	var dim: Color = room.pcol(4).darkened(0.4)
	if msg != "":
		text(self, bold, Vector2(rx, R.end.y - 52), msg, 10, room.pcol(7))
	var caps := [["방향키", "고르기"]]
	if read_only():
		text(self, font, Vector2(rx, R.end.y - 52 + (14 if msg != "" else 0)), "전투 중에는 볼 수만 있다", 9, dim)
	else:
		if not act.is_empty():
			caps.append(act)
		if drop:
			caps.append(x_act)
	caps.append(["Tab", TAB_NAME[_next_tab()] if TABS.has(mode) else "캐릭터"])   # 다음 창으로 바꾼다
	caps.append(["Esc", "돌아가기" if swap >= 0 else "닫기"])
	draw_caps(self, Vector2(rx, R.end.y - 38), caps, room)


## 주머니 창: 왼쪽 한 줄 목록(장비(낀 것 먼저) · 소모품, 묶음마다 제목, 상인 창처럼 스크롤) ·
## 오른쪽 설명과 'OO에게 끼면' · Space면 한가운데에 동료 고르기 창(_draw에서 맨 위에)
func _draw_bag() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var L := Rect2(o, Vector2(HALF, PH))
	var R := _right_rect(o)
	var dim: Color = room.pcol(4).darkened(0.4)
	var m: Dictionary = room.party[mi]
	_one_box()
	var lx := L.position.x + 12
	var rows := _bag_rows()
	var worn := _worn_rows()
	var ks := _cons_list()
	# 묶음: [제목, 오른쪽 수, 비었을 때 글]. 첫 묶음 제목은 목록 위, 나머지는 목록 안
	# '장비'는 파티가 낀 것이 먼저(오른쪽에 낀 동료 얼굴, 20칸에 안 센다), 그다음 주머니의 것
	var groups := []
	var ns := []
	var bag_n := "%d/%d" % [room.bag.size(), Items.BAG_N]
	groups.append(["장비", ("낀 것 %d · " % worn.size() if not worn.is_empty() else "") + bag_n, "비었다 · 요괴·궤짝·상인에게서 장비를 얻는다"])
	ns.append(worn.size() + room.bag.size())
	groups.append(["소모품", "%d/%d" % [Items.count(room.items), Items.ITEM_N], "작은 함에서 약초와 부적이 나온다"])
	ns.append(ks.size())
	text(self, bold, Vector2(lx - 2, o.y + 18), groups[0][0], 11, FightView.head_col(room))
	text(self, font, Vector2(L.end.x - 12, o.y + 18), groups[0][1], 9, dim, 2)
	var top := o.y + 30
	var lay := _group_list(ns)
	var ys: Array = lay.ys
	bag_scroll = _fit_scroll(bag_scroll, lay, idx)
	var shown := func(at: int, h: int) -> bool: return at >= bag_scroll and at + h <= bag_scroll + LIST_VIEW
	if int(ns[0]) == 0 and bag_scroll == 0:
		text(self, font, Vector2(lx, top + 15), groups[0][2], 10, dim)
	for g in range(1, groups.size()):
		var hy: int = lay.heads[g - 1]
		if not shown.call(hy, 22):
			continue
		var y: float = top + hy - bag_scroll
		_rule(L.position.x + 6, L.end.x - 6, y + 4)
		text(self, bold, Vector2(lx - 2, y + 18), groups[g][0], 11, FightView.head_col(room))
		text(self, font, Vector2(L.end.x - 12, y + 18), groups[g][1], 9, dim, 2)
		if int(ns[g]) == 0:
			text(self, font, Vector2(lx, y + 38), groups[g][2], 10, dim)
	for i in rows.size():
		if not shown.call(ys[i], 22):
			continue
		var row: Array = rows[i]
		var y: float = top + ys[i] - bag_scroll
		var r := Rect2(L.position.x + 6, y, HALF - 12, 22)
		if i == idx:
			FightView.fill_round(self, r, FightView.sel_col(room))
			if not on_tab and not pick_who:   # 동료를 고르는 동안 꺾쇠는 동료 고르기 창에
				_bracket(r, FightView.cursor_col(room))
		match row[0]:
			"worn":   # 오른쪽: 칸 이름 · 낀 동료 얼굴
				var wm: Dictionary = room.party[row[1]]
				var it: Dictionary = wm.eq[row[2]]
				_item_icon(Vector2(lx, y + 4), it.s, 2, false, it.rar)
				text(self, bold if it.rar == "r" else font, Vector2(lx + 20, y + 15), it.name, 10, _rar_col(it))
				icon(self, Vector2(L.end.x - 12 - 14, y + 4), room.party_hud.FACES.get(wm.id, room.party_hud.FACES.wukong), 2, room)
				text(self, font, Vector2(L.end.x - 12 - 20, y + 15), Items.SLOT_NAME[it.s], 9, dim, 2)
			"gear":
				var it: Dictionary = room.bag[row[1]]
				_item_icon(Vector2(lx, y + 4), it.s, 2, false, it.rar)
				text(self, bold if it.rar == "r" else font, Vector2(lx + 20, y + 15), it.name, 10, _rar_col(it))
				var ok := Items.can_wear(m, it)   # 오른쪽: 칸 이름(보고 있는 동료가 못 끼면 붉게 'OO 전용')
				text(self, font, Vector2(L.end.x - 12, y + 15), Items.SLOT_NAME[it.s] if ok else Items.who(it), 9, dim if ok else room.pcol(6).darkened(0.2), 2)
			_:
				var k: String = row[1]
				_item_icon(Vector2(lx, y + 4), k, 2)
				text(self, font, Vector2(lx + 20, y + 15), Items.CONS[k].name, 10, room.pcol(4))
				text(self, bold, Vector2(L.end.x - 12, y + 15), "×%d" % int(room.items[k]), 10, room.pcol(4), 2)
	_scroll_marks(L.get_center().x, top, bag_scroll, int(lay.end))
	# 오른쪽: 고른 것의 설명 · 맨 아래는 알림·키 칸(동료 고르기 창은 그 위에 뜬다)
	var rx := R.position.x + 12
	var cw := HALF - 24
	var face_top := R.end.y - 66
	if idx >= rows.size():
		text(self, bold, Vector2(rx, R.position.y + 20), "주머니가 비었다", 13, dim)
		_foot(R, font, bold, [])
		return
	var row: Array = rows[idx]
	if row[0] == "cons":
		var k: String = row[1]
		text(self, bold, Vector2(rx, R.position.y + 20), Items.CONS[k].name, 14, room.pcol(4))
		text(self, font, Vector2(rx, R.position.y + 38), "소모품 · 필드에서만 쓴다", 9, dim)
		var yy := R.position.y + 58
		for w in wrap_text(font, Items.CONS[k].desc, 11, cw):
			text(self, bold, Vector2(rx, yy), w, 11, room.pcol(4))
			yy += 15
		# 'OO에게 쓰면': 약초는 체력이 어떻게, 부적은 붙나(이미 붙어 있으면 붉게)
		_rule(R.position.x + 6, R.end.x - 6, yy + 4)
		yy += 24
		text(self, bold, Vector2(rx - 2, yy), "%s에게 쓰면" % NAMES.get(m.id, m.id), 11, FightView.head_col(room))
		var why := Items.cant_use(m, k)
		var hp := int(m.hp)
		var after := ("체력 %d → %d / %d" % [hp, mini(Items.max_hp(m), hp + Items.HERB), Items.max_hp(m)]) if k == "herb" else "다음 전투 하나 동안 붙는다"
		text(self, bold, Vector2(rx, yy + 20), why if why != "" else after, 10, room.pcol(6).darkened(0.1) if why != "" else room.pcol(4))
		_foot(R, font, bold, ["Space", "쓰기"], true)
		return
	if row[0] == "worn":
		var wm: Dictionary = room.party[row[1]]
		var it: Dictionary = wm.eq[row[2]]
		var wb := _card(it, Vector2(rx, R.position.y + 6), cw, font, bold)
		_rule(R.position.x + 6, R.end.x - 6, wb + 2)
		text(self, bold, Vector2(rx - 2, wb + 20), "%s이(가) 끼고 있다" % NAMES.get(wm.id, wm.id), 11, FightView.head_col(room))
		text(self, font, Vector2(rx, wb + 38), "Space: 다른 동료를 고르면 옮겨 끼고, 같은 동료를 고르면 빼서 주머니로", 9, dim)
		_foot(R, font, bold, ["Space", "바꾸기"], true, ["X", "빼기"])
		return
	var it: Dictionary = room.bag[row[1]]
	var bot := _card(it, Vector2(rx, R.position.y + 6), cw, font, bold)
	_rule(R.position.x + 6, R.end.x - 6, bot + 2)
	# 'OO에게 끼면': 지금 그 칸에 낀 것(효과 줄) · 능력치가 어떻게(늘면 초록, 줄면 붉게). 키 칸에 닿기 전까지만
	var limit := face_top - 8
	var y := bot + 20
	text(self, bold, Vector2(rx - 2, y), "%s에게 끼면" % NAMES.get(m.id, m.id), 11, FightView.head_col(room))
	if room.party.size() > 1 and not pick_who:
		draw_caps(self, Vector2(R.end.x - 58, y - 13), [["Q", ""], ["E", ""]], room)
	y += 20
	if not Items.can_wear(m, it):
		text(self, font, Vector2(rx, y), "%s만 낄 수 있다" % Items.who(it).trim_suffix(" 전용"), 10, room.pcol(6))
		_foot(R, font, bold, [], true)
		return
	var cur = m.eq.get(it.s)
	text(self, font, Vector2(rx, y), "착용 중인 %s: %s" % [Items.SLOT_NAME[it.s], cur.name if cur != null else "없음"], 9, dim)
	y += 13
	if cur != null:
		var ls := Items.lines_of(cur)
		var rs := Items.line_rars(cur)
		for j in ls.size():
			for w in wrap_text(font, ls[j], 9, cw - 8):
				if y <= limit:
					text(self, font, Vector2(rx + 8, y), w, 9, line_dim(rs[j]))
				y += 12
	y += 8
	var after: Dictionary = m.duplicate(true)
	after.eq[it.s] = it
	var s0 := Items.stats(m)
	var s1 := Items.stats(after)
	var any := false
	for nk in [["max", "체력"], ["atk", "공격"], ["def", "방어"], ["move", "이동"], ["tech", "기술"]]:
		var a := int(s0[nk[0]])
		var b := int(s1[nk[0]])
		if a == b:
			continue
		any = true
		if y <= limit:
			text(self, font, Vector2(rx, y), nk[1], 10, dim)
			text(self, bold, Vector2(rx + 34, y), str(a), 11, room.pcol(4))
			text(self, font, Vector2(rx + 52, y), "→", 10, dim)
			text(self, bold, Vector2(rx + 68, y), str(b), 11, room.pcol(3) if b > a else room.pcol(6))
		y += 16
	if not any and y <= limit:
		text(self, font, Vector2(rx, y), "능력치는 그대로 · 효과가 바뀐다", 9, dim)
	_foot(R, font, bold, ["Space", "끼기"], true)

## 스킬 설명(이름 · 종류·레벨·쿨타임 · 하는 일 · 고른 강화). 쓴 아래 끝 y
func _skill_card(v: Dictionary, at: Vector2, w: float, font: Font, bold: Font) -> float:
	var dim: Color = room.pcol(4).darkened(0.4)
	text(self, bold, at + Vector2(0, 14), v.name, 14, room.pcol(4))
	var sub := [String(v.kind)]
	if int(v.lv) > 0:
		sub.append("Lv %d/3" % int(v.lv))
	sub.append("매 턴" if int(v.cd) == 0 else "쿨타임 %d턴" % int(v.cd))
	text(self, font, at + Vector2(0, 32), " · ".join(sub), 9, dim)
	var y := at.y + 52
	for l in wrap_text(font, v.desc, 11, w):
		text(self, bold, Vector2(at.x, y), l, 11, room.pcol(4))
		y += 15
	var ups: Array = v.get("up", [])
	if not ups.is_empty():
		y += 4
		text(self, font, Vector2(at.x, y), "고른 강화", 9, FightView.head_col(room))
		y += 13
		for u in ups:
			for l in wrap_text(font, u, 9, w - 8):
				text(self, font, Vector2(at.x + 8, y), l, 9, dim)
				y += 12
	return y


## 장비 설명(이름 · 등급·칸·누가 · 줄들). 쓴 아래 끝 y
func _card(it: Dictionary, at: Vector2, w: float, font: Font, bold: Font) -> float:
	var dim: Color = room.pcol(4).darkened(0.4)
	var y := at.y + 14
	for l in wrap_text(bold, it.name, 14, w):
		text(self, bold, Vector2(at.x, y), l, 14, _rar_col(it))
		y += 18
	text(self, font, Vector2(at.x, y), "%s · %s · %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s], Items.who(it)], 9, room.pcol(7) if it.rar == "r" else dim)
	y += 20
	var ls := Items.lines_of(it)
	var rs := Items.line_rars(it)
	for j in ls.size():   # 줄 글 색은 그 줄의 등급(희귀 전용 줄은 금빛)
		for w2 in wrap_text(font, ls[j], 11, w):
			text(self, bold, Vector2(at.x, y), w2, 11, room.pcol(rar_slot(rs[j])))
			y += 15
	return y


## 획득 창. 위에는 출처와 보유량, 가운데는 얻은 물건, 아래는 바로 누르는 키를 둔다
const GAIN_W := 336.0
const REWARD_TOP := 32.0
const REWARD_FOOT := 40.0
const GAIN_NAME_X := 78.0

func _draw_gain() -> void:
	var font := get_theme_default_font()
	var capacity := "장비 %d/%d" % [room.bag.size(), Items.BAG_N]
	if gains.size() > 1:
		_gain_list(capacity)
		return

	var item: Dictionary = gains[0]
	var coin := item.has("coin")
	var gold: bool = coin or item.get("rar") == "r"
	var accent_slot := 7 if gold else 2
	var title := ""
	var sub := ""
	var key := ""
	var lines := []
	var colors := []
	if coin:
		capacity = "보유 %d닢" % room.coins
		key = "coin"
		title = "엽전 +%d닢" % item.coin
		sub = "떠돌이 상인에게서 장비를 산다"
	elif item.has("cons"):
		capacity = "소모품 %d/%d" % [Items.count(room.items), Items.ITEM_N]
		key = item.cons
		title = Items.CONS[key].name
		sub = "소모품 · 필드에서 사용"
		lines = [Items.CONS[key].desc]
		colors = ["m"]
	else:
		key = item.s
		title = item.name
		sub = "%s %s · %s" % [Items.RAR_NAME[item.rar], Items.SLOT_NAME[key], Items.who(item)]
		lines = Items.lines_of(item)
		colors = Items.line_rars(item)

	# 갈무리9는 10px와 20px 두 크기를 쓴다. 이름과 효과가 길면 낱말 단위로 줄을 늘린다
	var names := wrap_text(font, title, 20, GAIN_W - GAIN_NAME_X - 14)
	var extra := (names.size() - 1) * 24
	var body_h := 68.0 + extra
	var effects: Array[PackedStringArray] = []
	for line in lines:
		var wrapped := wrap_text(font, line, 10, GAIN_W - 46)
		effects.append(wrapped)
		body_h += wrapped.size() * 15
	if not effects.is_empty():
		body_h += 8

	var body := _reward_panel(GAIN_W, body_h, capacity, accent_slot, coin)
	_reward_icon(body + Vector2(40, 34 + extra / 2.0), key, item.get("rar", ""), room.pcol(accent_slot))
	var y := body.y + 30
	for line in names:
		text(self, font, Vector2(body.x + GAIN_NAME_X, y), line, 20, room.pcol(7 if gold else 4))
		y += 24
	text(self, font, Vector2(body.x + GAIN_NAME_X, y - 5), sub, 10, FightView.head_col(room))
	_reward_effects(Vector2(body.x + 30, y + 23), effects, colors)


## 효과 한 개당 그 등급 색으로 점 하나. 둘째 줄부터는 첫 글자에 맞춘다
func _reward_effects(at: Vector2, effects: Array, colors: Array) -> void:
	var font := get_theme_default_font()
	var y := at.y
	for i in effects.size():
		var color: Color = room.pcol(rar_slot(colors[i]))
		draw_rect(Rect2(at.x - 12, y - 6, 4, 4), color)
		for line in effects[i]:
			text(self, font, Vector2(at.x, y), line, 10, color)
			y += 15


## 전투에서 여러 개를 받으면 주머니 한도(20개)까지 한 화면에 보이게 한다
func _gain_list(capacity: String) -> void:
	var font := get_theme_default_font()
	var n := gains.size()
	var row_h := minf(30, floorf((_vs().y - REWARD_TOP - REWARD_FOOT - 18) / n))
	var body := _reward_panel(GAIN_W, n * row_h + 8, capacity, 2)
	for i in n:
		var it: Dictionary = gains[i]
		var cy := body.y + 4 + floorf((i + 0.5) * row_h)
		_item_icon(Vector2(body.x + 18, cy - 7), it.s, 2, false, it.rar)
		text(self, font, Vector2(body.x + 46, cy + 4), it.name, 10, _rar_col(it))
		var kind := "%s %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s]]
		text(self, font, Vector2(body.x + GAIN_W - 16, cy + 4), kind, 10, FightView.head_col(room), 2)


## 획득 창과 궤짝 창은 모서리, 보유량, 아래 단축키 줄을 함께 쓴다
func _reward_panel(w: float, body_h: float, capacity: String, accent_slot: int, coin := false) -> Vector2:
	var font := get_theme_default_font()
	var accent: Color = room.pcol(accent_slot)
	var size_px := Vector2(w, REWARD_TOP + body_h + REWARD_FOOT)
	var box := Rect2(((_vs() - size_px) / 2).round(), size_px)
	var o := box.position
	var base: Color = room.pcol(0).lerp(room.pcol(1), 0.2)
	var edge: Color = base.lerp(accent, 0.53)
	draw_rect(Rect2(o + Vector2(3, 4), size_px), Color(Color.BLACK, 0.45))
	FightView.draw_box(self, box, base, edge, 1)
	_bracket(box, accent)
	if mode == "pick":
		var pk: Dictionary = picks[0]
		icon(self, o + Vector2(15, 9), RoomDesign.RoomMap.ICON.treasure, 2, room)
		text(self, font, o + Vector2(37, 20), pk.title, 10, room.pcol(4))
		var split := 51 + font.get_string_size(pk.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_rect(Rect2(o.x + split, o.y + 12, 1, 10), edge)
		text(self, font, o + Vector2(split + 14, 20), pk.sub if msg == "" else msg, 10, FightView.head_col(room) if msg == "" else room.pcol(7))
	else:
		icon(self, o + Vector2(15, 12), ["..m..", ".mmm.", "mm4mm", ".mmm.", "..m.."], 2, room, accent_slot)
		text(self, font, o + Vector2(32, 20), gain_title, 10, room.pcol(4))
	if not coin:
		var tw := font.get_string_size(capacity, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		icon(self, o + Vector2(w - 30 - tw, 12), RoomDesign.HudArt.icon_rows("bag"), 1, room)
	text(self, font, o + Vector2(w - 16, 20), capacity, 10, FightView.head_col(room), 2)
	draw_rect(Rect2(o.x + 14, o.y + REWARD_TOP, w - 28, 1), Color(edge, 0.55))

	var foot := Rect2(o.x + 2, box.end.y - REWARD_FOOT, w - 4, REWARD_FOOT - 2)
	draw_rect(foot, base.lerp(room.pcol(1), 0.52))
	_reward_btns.clear()
	if mode == "pick":
		_pick_controls(foot)
	elif coin:
		_reward_button(foot, KEY_SPACE, "Space", "계속")
	else:
		var half := foot.size.x / 2
		_reward_button(Rect2(foot.position, Vector2(half, foot.size.y)), KEY_I, "I", "주머니 열기")
		_reward_button(Rect2(foot.position + Vector2(half, 0), Vector2(half, foot.size.y)), KEY_SPACE, "Space", "계속")
		draw_rect(Rect2(foot.get_center().x, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
	return o + Vector2(0, REWARD_TOP)


## 장비와 소모품은 주머니의 그림을 그대로 키운다. 빛과 반짝임은 아이콘 바깥에만 더한다
func _reward_icon(center: Vector2, key: String, rar: String, accent: Color) -> void:
	for w in [50, 40, 30]:
		draw_rect(Rect2(center - Vector2(w / 2, w / 2), Vector2(w, w)), Color(accent, 0.06))
	_item_icon(center - Vector2(17, 17), key, 5, false, rar)
	for p in [center + Vector2(-19, -17), center + Vector2(20, 18)]:
		draw_rect(Rect2(p.x - 3, p.y - 1, 6, 2), accent)
		draw_rect(Rect2(p.x - 1, p.y - 3, 2, 6), accent)


## 동작마다 단축키와 글을 한 영역에 그린다. 마우스는 그 영역 전체에서 반응한다
func _reward_button(r: Rect2, key: Key, cap: String, label: String, enabled := true) -> void:
	if enabled:
		_reward_btns[key] = r
	var hot := enabled and _reward_hot == key
	var primary := key == KEY_SPACE
	var font := get_theme_default_font()
	var w := _cap_w(font, cap)
	var label_w := 0.0 if label.is_empty() else 8 + font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var x := roundf(r.get_center().x - (w + label_w) / 2)
	var y := r.get_center().y
	if hot:
		draw_rect(r.grow(-2), Color(room.pcol(2), 0.43))
	var face: Color = room.pcol(4) if primary or hot else FightView.head_col(room)
	if not enabled:
		face = FightView.line_col(room, true)
	FightView.draw_key(self, Rect2(x, y - 8, w, 16), face, cap, font, 9, room.pcol(0), hot)
	text(self, font, Vector2(x + w + 8, y + 4), label, 10, face)


## 궤짝의 세 장비는 이름과 효과를 먼저 줄바꿈해 가장 긴 칸에 맞춘다.
## 커서를 옮겨도 이름, 등급, 효과, 지금 낀 장비의 위치가 변하지 않는다.
const PICK_W := 230.0
const PICK_GAP := 8.0

func _draw_pick() -> void:
	var font := get_theme_default_font()
	var opts: Array = picks[0].opts
	var cards_w := opts.size() * PICK_W + (opts.size() - 1) * PICK_GAP
	var width := maxf(GAIN_W, cards_w + 28)
	var names: Array[PackedStringArray] = []
	var effects := []
	var name_n := 1
	var line_n := 1
	for it in opts:
		var title := wrap_text(font, it.name, 20, PICK_W - 24)
		names.append(title)
		name_n = maxi(name_n, title.size())
		var lines := []
		var total := 0
		for line in Items.lines_of(it):
			var wrapped := wrap_text(font, line, 10, PICK_W - 38)
			# 긴 효과의 괄호 설명은 따로 시작해서 '+1)'만 다음 줄로 떨어지지 않게 한다
			var paren: int = line.find("(")
			if wrapped.size() > 1 and paren > 0:
				wrapped = wrap_text(font, line.left(paren), 10, PICK_W - 38)
				wrapped.append_array(wrap_text(font, line.substr(paren), 10, PICK_W - 38))
			lines.append(wrapped)
			total += wrapped.size()
		effects.append(lines)
		line_n = maxi(line_n, total)

	var sub_y := 108 + (name_n - 1) * 24
	var effect_y := sub_y + 26
	var height := effect_y + line_n * 15 + 32
	var capacity := "장비 %d/%d" % [room.bag.size(), Items.BAG_N]
	var body := _reward_panel(width, height + 24, capacity, 7 if opts[0].rar == "r" else 2)
	_pick_cards.clear()
	for i in opts.size():
		var r := Rect2(body + Vector2((width - cards_w) / 2 + i * (PICK_W + PICK_GAP), 12), Vector2(PICK_W, height))
		_pick_cards.append(r)
		var it: Dictionary = opts[i]
		var cx := r.get_center().x
		if i == sel:
			FightView.draw_box(self, r, Color(room.pcol(2), 0.20), room.pcol(2), 1)
			_bracket(r, room.pcol(4))
		elif i == _pick_hover:
			FightView.draw_box(self, r, Color(room.pcol(2), 0.10), room.pcol(2), 1)
		elif i > 0 and i - 1 != sel:
			draw_rect(Rect2(r.position.x - PICK_GAP / 2, r.position.y + 10, 1, height - 20), room.pcol(1))

		var accent: Color = room.pcol(7 if it.rar == "r" else 2)
		_reward_icon(Vector2(cx, r.position.y + 37), it.s, it.rar, accent)
		var y := r.position.y + 88 + (name_n - names[i].size()) * 12
		for title in names[i]:
			text(self, font, Vector2(cx, y), title, 20, _rar_col(it), 1)
			y += 24
		var sub := "%s %s · %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s], Items.who(it)]
		text(self, font, Vector2(cx, r.position.y + sub_y), sub, 10, FightView.head_col(room), 1)

		_reward_effects(r.position + Vector2(24, effect_y), effects[i], Items.line_rars(it))

		var wearer = _wearer(it)
		var current = wearer.eq.get(it.s) if wearer != null else null
		var hint: Color = FightView.head_col(room)
		draw_rect(Rect2(r.position.x + 14, r.end.y - 32, PICK_W - 28, 1), Color(hint, 0.23))
		text(self, font, Vector2(r.position.x + 14, r.end.y - 12), "착용 중", 10, hint)
		text(self, font, Vector2(r.end.x - 14, r.end.y - 12), current.name if current != null else "없음", 10, hint, 2)


## 카드를 눌러도 바로 가져가지 않는다. 아래 두 동작만 선택을 끝낸다
func _pick_controls(foot: Rect2) -> void:
	var many: bool = picks[0].opts.size() > 1
	var w := floorf(foot.size.x / (3 if many else 2))
	_reward_button(Rect2(foot.position, Vector2(w, foot.size.y)), KEY_ESCAPE, "Esc", "두고 가기")
	_reward_button(Rect2(foot.end.x - w, foot.position.y, w, foot.size.y), KEY_SPACE, "Space", "가져가기")
	draw_rect(Rect2(foot.position.x + w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
	if many:
		var c := foot.get_center()
		draw_rect(Rect2(foot.end.x - w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
		_reward_button(Rect2(c.x - 58, foot.position.y, 36, foot.size.y), KEY_LEFT, "←", "", sel > 0)
		_reward_button(Rect2(c.x + 22, foot.position.y, 36, foot.size.y), KEY_RIGHT, "→", "", sel < picks[0].opts.size() - 1)
		text(self, get_theme_default_font(), c + Vector2(0, 4), "고르기", 10, FightView.head_col(room), 1)


# ---------- 기술창 ----------
const TR_HEAD := 66.0        # 왼쪽 줄 머리(부재료 기호 · 이름과 가진 수) 폭
const TR_SIG_Y := 28.0       # 고유 기술 줄 위 끝(창 위에서)
const TR_GRID_Y := 80.0      # 조합표 첫 줄 위 끝(그 위 8픽셀에 주재료 머리)
const TR_CELL_H := 40.0      # 조합표 칸 높이(기호 위 · 이름 아래)
const TR_GAP := 4.0
const TR_PAS_Y := 282.0      # 패시브 첫 줄 위 끝
const TR_PAS_H := 22.0
const TR_OFF_Y := 366.0      # 조합표 밖에서 전에 배운 액티브 줄(있을 때만)


## 재료 · 깨달음 기호(7×7 도트): art/glyph/mat_icons.png(Aseprite로 고친다). 주재료 셋 · 부재료 넷 · 깨달음 차례(MAT_ICON_ORDER)로 가로로 7칸씩:
## 현철 쇳덩이 · 선석 옥 · 금단 알약 · 부적 · 깃털 · 파초잎 · 독니(끝에 독 한 방울) · 깨달음(금빛 반짝임). 회색 8단 = 팔레트 번호, 투명 = 빈 도트
const MAT_ICONS_PNG := "res://art/glyph/mat_icons.png"
const MAT_ICON_ORDER := ["iron", "stone", "pill", "seal", "feather", "leaf", "fang", "wis"]   # Skills.MAINS + SUBS + 깨달음
const MAT_ICON_W := 18.0     # 재료 머리: 기호(7도트 × 2) + 틈 4
static var _mat_icons := {}


## 재료 · 깨달음("wis") 기호 줄(icon 꼴: 글자 = 팔레트 번호, '.' 빈 도트). 없는 것이면 빈 배열
## 아이템 칸 그림(ICON) 또는 'mat:재료' 그림(mat_icons.png). 없으면 빈 배열(부적)
static func icon_rows(k: String) -> Array:
	if k.begins_with("mat:"):
		return mat_rows(k.substr(4))
	return ICON.get(k, [])


static func mat_rows(k: String) -> Array:
	if _mat_icons.is_empty():
		var img: Image = (load(MAT_ICONS_PNG) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		var n := img.get_height()
		var order: Array = MAT_ICON_ORDER
		for i in order.size():
			var rows := []
			for y in n:
				var r := ""
				for x in n:
					var c := img.get_pixel(i * n + x, y)
					r += "." if c.a < 0.5 else str(int(round(c.r * 7.0)))
				rows.append(r)
			_mat_icons[order[i]] = rows
	return _mat_icons.get(k, [])


## 기술창 재료 머리 하나: 기호(두 배, 글 줄 가운데 높이) + '현철 2'(at = 기호 왼쪽 · 글 밑줄). 없으면(0) 기호도 글도 흐리게
func _mat_head(mat: String, n: int, at: Vector2, f: Font, dim: Color) -> void:
	icon(self, at + Vector2(0, -11), mat_rows(mat), 2, room, 7, n == 0)
	text(self, f, at + Vector2(MAT_ICON_W, 0), "%s %d" % [Skills.MAT_NAME[mat], n], 10, room.pcol(4) if n > 0 else dim)


## 기술창(K · 왼쪽 책갈피): 깨달음과 재료로 배우고 강화한다. 처음 고른 칸은 지금 배울 수 있는 첫 칸(없으면 고유 기술)
func open_train(member := 0, tab := false) -> void:
	mi = clampi(member, 0, room.party.size() - 1)
	Skills.start(room.party[mi])
	var slots := _tr_slots()
	tr_sel = 0
	for i in slots.size():
		if String(Skills.check(room.party[mi], room.mats, slots[i].o).state) == "ok":
			tr_sel = i
			break
	tr_up = false
	tr_ab = 0
	on_tab = tab
	tab_key = ""
	_show("train")


## 기술창 칸들(왼쪽 반, 화면 자리와 함께): [{o: {t, id}, r: Rect2, kind: sig · act · pas · off}]
## 고유 기술 한 줄(넓게) · 조합표(줄 = 부재료, 칸 = 주재료) · 패시브 3줄 × 4칸 · 조합표 밖에서 전에 배운 액티브(맨 아래 한 줄)
func _tr_slots() -> Array:
	var m: Dictionary = room.party[mi]
	var o := _origin()
	var lx := o.x + 12
	var x0 := lx + TR_HEAD
	var gw := HALF - 24 - TR_HEAD
	var cw := (gw - TR_GAP * 2) / 3.0
	var out := [{"o": {"t": "up", "id": Skills.SIG}, "r": Rect2(x0, o.y + TR_SIG_Y, gw, 24), "kind": "sig"}]
	for j in Skills.SUBS.size():
		for k in Skills.MAINS.size():
			var id: String = Skills.GRID[Skills.SUBS[j]][k]
			out.append({"o": {"t": "up" if Skills.has(m, id) else "new", "id": id}, "kind": "act",
				"r": Rect2(x0 + k * (cw + TR_GAP), o.y + TR_GRID_Y + j * (TR_CELL_H + TR_GAP), cw, TR_CELL_H)})
	var pw := (HALF - 24 - TR_GAP * 3) / 4.0
	for i in Skills.PAS_COST.size():
		out.append({"o": {"t": "pas", "id": Skills.PAS_COST[i][0]}, "kind": "pas",
			"r": Rect2(lx + (i % 4) * (pw + TR_GAP), o.y + TR_PAS_Y + (i / 4) * (TR_PAS_H + TR_GAP), pw, TR_PAS_H)})
	var offs := (m.get("acts", []) as Array).filter(func(id): return Skills.main_of(id) == "")
	for i in offs.size():
		out.append({"o": {"t": "up", "id": offs[i]}, "kind": "off", "r": Rect2(lx + i * (pw + TR_GAP), o.y + TR_OFF_Y, pw, TR_PAS_H)})
	return out


## 방향 d로 가장 가까운 칸(없으면 -1): 가는 쪽 거리 + 옆으로 어긋난 거리 ×2. 옆으로 갈 때는 위아래가 겹치는 칸만
static func tr_move(slots: Array, from: int, d: Vector2i) -> int:
	var a: Rect2 = slots[from].r
	var c := a.get_center()
	var best := -1
	var best_s := INF
	for i in slots.size():
		var b: Rect2 = slots[i].r
		if i == from or (d.x != 0 and (b.position.y >= a.end.y or b.end.y <= a.position.y)):
			continue
		var v := b.get_center() - c
		var along := v.x * d.x + v.y * d.y
		if along <= 1.0:
			continue
		var sc := along + absf(v.y if d.x != 0 else v.x) * 2.0
		if sc < best_s:
			best_s = sc
			best = i
	return best


func _train_key(e: InputEventKey, d: Vector2i) -> void:
	var m: Dictionary = room.party[mi]
	if tr_up:   # 강화 가지: ←→ A · B, Space 올리기, Esc 돌아가기
		if d.x != 0:
			tr_ab = 0 if d.x < 0 else 1
		elif d.y == 0 and not e.echo:
			match e.keycode:
				KEY_ESCAPE, KEY_BACKSPACE:
					tr_up = false
					msg = ""
				KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
					_train_take("AB"[tr_ab])
		return
	if _tab_key(e, d):
		return
	var slots := _tr_slots()
	tr_sel = clampi(tr_sel, 0, slots.size() - 1)
	if d != Vector2i.ZERO:
		var n := tr_move(slots, tr_sel, d)
		if n >= 0:
			tr_sel = n
		elif d.x < 0:   # 맨 왼쪽에서 ←: 왼쪽 책갈피로
			on_tab = true
		if not e.echo:
			msg = ""
		return
	if e.echo:
		return
	match e.keycode:
		KEY_ESCAPE, KEY_K:
			close()
		KEY_C:
			open_char(mi)
		KEY_I:
			open_bag(mi)
		KEY_TAB:
			_open_tab(_next_tab())
		KEY_Q, KEY_E:
			_member(-1 if e.keycode == KEY_Q else 1)
		KEY_SPACE:
			_train_ok()
		KEY_ENTER, KEY_KP_ENTER:   # 배운 액티브 칸이면 켜기 · 끄기, 아니면 Space와 같다
			if tr_toggles(m, slots[tr_sel].o):
				_train_toggle()
			else:
				_train_ok()


## 기술창 칸이 켜고 끌 수 있는 것(배운 액티브: 조합표 칸 · 조합표 밖 칸)인가
static func tr_toggles(m: Dictionary, o: Dictionary) -> bool:
	return String(o.t) == "up" and String(o.id) != Skills.SIG and (m.get("acts", []) as Array).has(o.id)


## Enter: 고른 배운 액티브를 켜고 끈다(넷까지, 전투에서는 켠 것만 스킬 칸 3~6에)
func _train_toggle() -> void:
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	if not tr_toggles(m, o):
		msg = "켜고 끄는 것은 배운 액티브만"
		return
	var nm: String = Skills.DEFS[o.id].name
	match Skills.toggle(m, o.id):
		"on":
			msg = "%s%s 켰다 · 전투 %d번 키" % [nm, Bubbles.josa(nm, "을", "를"), 3 + Skills.on_list(m).find(o.id)]
		"off":
			msg = "%s%s 껐다 · 전투에서 못 쓴다" % [nm, Bubbles.josa(nm, "을", "를")]
		"full":
			msg = "켠 액티브가 다 찼다(%d/%d) · 먼저 하나를 끈다" % [Skills.ACTIVE_SLOTS, Skills.ACTIVE_SLOTS]
	room._refresh_hud()


## Space: 고른 칸을 배운다(못 하면 까닭을 알림 칸에). 배운 기술이면 강화 가지로
func _train_ok() -> void:
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	var c := Skills.check(m, room.mats, o)
	if String(c.state) != "ok":
		msg = c.why
		return
	msg = ""
	match String(o.t):
		"new":
			_train_take("")
		"up":
			tr_up = true
			tr_ab = 0
		"pas":
			_train_take("")


func _train_take(pick: String) -> void:
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	if not Skills.train(m, room.mats, o, pick):
		return
	tr_up = false
	tr_ab = 0
	match String(o.t):
		"new":
			var nm: String = Skills.DEFS[o.id].name
			var on := Skills.is_on(m, o.id)
			msg = "%s%s 배웠다" % [nm, Bubbles.josa(nm, "을", "를")] + (" · 전투 %d번 키" % (3 + Skills.on_list(m).find(o.id)) if on else " · 켤 칸이 다 차 꺼 두었다(Enter)")
		"up":
			var l: Array = Skills.up_lines(m, o.id).back()
			msg = "%s %d강: %s" % [Skills.DEFS[o.id].name, Skills.level(m, o.id), l[0]]
		"pas":
			var pn: String = Skills.PASSIVES[o.id].name
			msg = "패시브 %s%s 익혔다" % [pn, Bubbles.josa(pn, "을", "를")]
	room._refresh_hud()


## 칸의 이름(게임에 없는 칸은 조합표 이름 그대로)
static func tr_name(o: Dictionary) -> String:
	var id: String = o.id
	if String(o.t) == "pas":
		return Skills.PASSIVES[id].name if Skills.PASSIVES.has(id) else id
	return Skills.DEFS[id].name if Skills.DEFS.has(id) else id


## 기술창: 왼쪽 조합표 격자(머리에 가진 재료) · 오른쪽 고른 칸(배운 기술이면 강화 가지)
func _draw_train() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var R := _right_rect(o)
	var dim: Color = room.pcol(4).darkened(0.4)
	var m: Dictionary = room.party[mi]
	_one_box()
	var lx := o.x + 12
	var rx := o.x + HALF - 12
	var slots := _tr_slots()
	tr_sel = clampi(tr_sel, 0, slots.size() - 1)
	var wis := int(m.get("wis", 0))
	# 머리줄: 누구의 기술인가(얼굴 · 이름 · Lv) · 깨달음(기호, 없으면 흐리게)
	icon(self, Vector2(lx, o.y + 7), room.party_hud.FACES.get(m.id, room.party_hud.FACES.wukong), 2, room)
	var hx := lx + 18
	var nm: String = NAMES.get(m.id, m.id)
	text(self, bold, Vector2(hx, o.y + 18), nm, 11, room.pcol(4))
	hx += bold.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 6
	text(self, font, Vector2(hx, o.y + 18), "Lv %d" % int(m.lv), 10, dim)
	hx += font.get_string_size("Lv %d" % int(m.lv), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 12
	icon(self, Vector2(hx, o.y + 7), mat_rows("wis"), 2, room, 7, wis == 0)
	text(self, bold, Vector2(hx + MAT_ICON_W, o.y + 18), "깨달음 %d" % wis, 11, room.pcol(7) if wis > 0 else dim)
	text(self, font, Vector2(rx, o.y + 18), "켠 액티브 %d/%d" % [Skills.on_list(m).size(), Skills.ACTIVE_SLOTS], 9, dim, 2)
	text(self, font, Vector2(lx, o.y + TR_SIG_Y + 16), "고유", 10, dim)
	var x0 := lx + TR_HEAD
	var cw := (HALF - 24 - TR_HEAD - TR_GAP * 2) / 3.0
	for k in Skills.MAINS.size():   # 칸 머리: 주재료 기호 · 이름과 가진 수(가운데)
		var mat: String = Skills.MAINS[k]
		var n := int(room.mats.get(mat, 0))
		var f := bold if n > 0 else font
		var label := "%s %d" % [Skills.MAT_NAME[mat], n]
		var tw := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		_mat_head(mat, n, Vector2(roundf(x0 + k * (cw + TR_GAP) + cw / 2 - (MAT_ICON_W + tw) / 2), o.y + TR_GRID_Y - 8), f, dim)
	for j in Skills.SUBS.size():   # 줄 머리: 부재료 기호 · 이름과 가진 수
		var mat: String = Skills.SUBS[j]
		var n := int(room.mats.get(mat, 0))
		_mat_head(mat, n, Vector2(lx, o.y + TR_GRID_Y + j * (TR_CELL_H + TR_GAP) + TR_CELL_H / 2 + 4), bold if n > 0 else font, dim)
	_rule(o.x + 6, o.x + HALF - 6, o.y + TR_PAS_Y - 26)
	text(self, bold, Vector2(lx, o.y + TR_PAS_Y - 8), "패시브", 11, FightView.head_col(room))
	text(self, font, Vector2(rx, o.y + TR_PAS_Y - 8), "익힌 것 %d" % m.pas.size(), 9, dim, 2)
	for i in slots.size():
		_tr_cell(m, slots[i], i == tr_sel, font, bold, dim)
	_tr_detail(m, slots[tr_sel].o, R, font, bold, dim)


## 점선 테두리(게임에 아직 없는 칸)
func _dash_rect(r: Rect2, col: Color) -> void:
	var x := r.position.x
	while x < r.end.x:
		var w := minf(3.0, r.end.x - x)
		draw_rect(Rect2(x, r.position.y, w, 1), col)
		draw_rect(Rect2(x, r.end.y - 1, w, 1), col)
		x += 6.0
	var y := r.position.y
	while y < r.end.y:
		var h := minf(3.0, r.end.y - y)
		draw_rect(Rect2(r.position.x, y, 1, h), col)
		draw_rect(Rect2(r.end.x - 1, y, 1, h), col)
		y += 6.0


## 강화 점 셋(채운 만큼 올렸다). at = 첫 점 왼쪽 위
func _tr_pips(at: Vector2, lv: int, dim: Color) -> void:
	for k in 3:
		var dot := Rect2(at.x + k * 7, at.y, 4, 4)
		if k < lv:
			draw_rect(dot, room.pcol(7))
		else:
			FightView.frame_round(self, dot, dim.darkened(0.2), 1.0)


## 격자 한 칸: 테두리(배울 수 있으면 금빛 · 배운 것은 밝게 · 준비 중은 점선) · 기호 · 이름 · 강화 점
func _tr_cell(m: Dictionary, s: Dictionary, sel: bool, font: Font, bold: Font, dim: Color) -> void:
	var o: Dictionary = s.o
	var r: Rect2 = s.r
	var id: String = o.id
	var t: String = o.t
	var st: String = Skills.check(m, room.mats, o).state
	var owned := t == "up" or (t == "pas" and Skills.has_pas(m, id))
	if sel:
		FightView.fill_round(self, r, FightView.sel_col(room))
	if st == "soon":
		_dash_rect(r, dim.darkened(0.35))
	else:
		FightView.frame_round(self, r, room.pcol(7) if st == "ok" else FightView.line_col(room, not owned), 1.0)
	if sel and not on_tab:
		_bracket(r, FightView.cursor_col(room))
	var nm := tr_name(o)
	var ncol: Color = room.pcol(7) if st == "ok" else (dim.darkened(0.35) if st == "soon" else (room.pcol(4) if owned else dim))
	var rows: Array = FightView.skill_rows(id) if t != "pas" and Skills.DEFS.has(id) else []
	var toggles := tr_toggles(m, o)
	var key := 3 + Skills.on_list(m).find(id) if toggles and Skills.is_on(m, id) else 0   # 켠 액티브: 전투 키 번호
	var lit := (owned and (not toggles or key > 0)) or st == "ok"   # 꺼 둔 액티브는 기호가 흐리다
	match String(s.kind):
		"sig":
			if not rows.is_empty():
				icon(self, r.position + Vector2(5, (r.size.y - rows.size() * 3) / 2.0), rows, 3, room, 7, not lit)
			text(self, bold, Vector2(r.position.x + 34, r.position.y + 16), nm, 10, ncol)
			_tr_pips(Vector2(r.end.x - 28, r.position.y + 10), Skills.level(m, id), dim)
		"act":
			var cx := r.get_center().x
			if not rows.is_empty():
				icon(self, Vector2(cx - String(rows[0]).length() * 1.5, r.position.y + 3), rows, 3, room, 7, not lit)
			elif st == "soon":
				text(self, font, Vector2(cx, r.position.y + 18), "준비 중", 9, dim.darkened(0.35), 1)
			var ny := 35.0 if not rows.is_empty() or st == "soon" else 24.0   # 기호가 없으면 이름을 가운데에
			text(self, bold if lit else font, Vector2(cx, r.position.y + ny), nm, 9, ncol, 1)
			if owned:
				_tr_pips(Vector2(r.end.x - 23, r.position.y + 4), Skills.level(m, id), dim)
			if key > 0:
				_tr_key(Vector2(r.position.x + 4, r.position.y + 4), key)
		_:   # 패시브 · 조합표 밖 액티브: 이름만(익혔으면 왼쪽에 금빛 점, 켠 액티브는 키 번호)
			if owned and t == "pas":
				draw_rect(Rect2(r.position.x + 5, r.get_center().y - 2, 4, 4), room.pcol(7))
			if key > 0:
				_tr_key(Vector2(r.position.x + 4, r.get_center().y - 6), key)
			text(self, bold if lit else font, Vector2(r.get_center().x + (3 if owned and t == "pas" else 0), r.position.y + 15), nm, 9, ncol, 1)


## 오른쪽: 고른 칸의 종류 · 이름 · 드는 것(모자란 것은 붉게) · 못 하는 까닭 · 설명, 배운 기술이면 강화 가지 · 키
func _tr_detail(m: Dictionary, o: Dictionary, R: Rect2, font: Font, bold: Font, dim: Color) -> void:
	var rx := R.position.x + 12
	var cw := HALF - 24
	var y := R.position.y + 18
	var id: String = o.id
	var t: String = o.t
	var c := Skills.check(m, room.mats, o)
	var st: String = c.state
	var lv := Skills.level(m, id)
	var tag := ""
	match t:
		"new":
			for row in Skills.grid_list():
				if row[0] == id:
					tag = "액티브 · %s + %s" % [Skills.MAT_NAME[row[1]], Skills.MAT_NAME[row[2]]]
			if Skills.DEFS.has(id):
				tag += " · 쿨타임 %d턴" % Fight.skill_cd(id, "")
		"up":
			var mat := Skills.main_of(id)
			tag = "고유 기술 · 강화는 현철" if id == Skills.SIG else ("액티브 · 강화는 %s" % Skills.MAT_NAME[mat] if mat != "" else "조합표 밖 액티브 · 강화할 수 없다")
		"pas":
			var legend: bool = Skills.PASSIVES.has(id) and Skills.PASSIVES[id].get("legend", false)
			tag = ("전설 패시브" if legend else "패시브") + " · " + " + ".join(Skills.cost_of(m, o).map(func(k): return Skills.MAT_NAME[k]))
	if st == "soon":
		tag += " · 준비 중"
	text(self, font, Vector2(rx, y), tag, 9, dim)
	y += 18
	text(self, bold, Vector2(rx, y), tr_name(o), 14, room.pcol(7) if st == "ok" else room.pcol(4))
	y += 20
	var toggles := tr_toggles(m, o)
	if toggles:   # 배운 액티브: 켰나(전투 키 번호) · 꺼 뒀나
		var on := Skills.is_on(m, id)
		var st_t := "켜 둠 · 전투 %d번 키" % (3 + Skills.on_list(m).find(id)) if on else "꺼 둠 · 전투에서 못 쓴다"
		var sf := bold if on else font
		text(self, sf, Vector2(rx, y), st_t, 10, room.pcol(7) if on else dim)
		_key_hint(rx + sf.get_string_size(st_t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10, y, "Enter", "끄기" if on else "켜기")   # 켜고 끄는 키
		y += 17
	if st != "done" and not Skills.cost_of(m, o).is_empty():   # 드는 것: 깨달음 1 + 재료(저마다 기호 + 이름 수, 모자란 것은 붉게)
		var need := Skills.tally(Skills.cost_of(m, o))
		var x := rx
		var parts := [["wis", "깨달음 1", int(m.get("wis", 0)) >= 1]]
		for k in Skills.MAINS + Skills.SUBS:
			if need.has(k):
				parts.append([k, "%s %d" % [Skills.MAT_NAME[k], need[k]], int(room.mats.get(k, 0)) >= int(need[k])])
		if t == "up":
			text(self, font, Vector2(x, y), "다음 강화", 10, dim)
			x += font.get_string_size("다음 강화", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 8
		for i in parts.size():
			var col: Color = room.pcol(4) if parts[i][2] else room.pcol(6)
			if i > 0:
				text(self, bold, Vector2(x, y), "+", 10, col)
				x += bold.get_string_size("+", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 5
			icon(self, Vector2(x, y - 11), mat_rows(String(parts[i][0])), 2, room)
			x += MAT_ICON_W
			text(self, bold, Vector2(x, y), String(parts[i][1]), 10, col)
			x += bold.get_string_size(String(parts[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 8
		y += 15
	if st == "done" and t != "up":
		text(self, font, Vector2(rx, y), "익혔다" if t == "pas" else "배웠다", 10, dim)
		y += 15
	if st not in ["ok", "done"]:
		for w in wrap_text(font, c.why, 9, cw):
			text(self, font, Vector2(rx, y), w, 9, room.pcol(6).lightened(0.1) if st != "soon" else dim)
			y += 12
	y += 8
	var limit := R.end.y - 62
	var lines := []
	if t == "up" and Skills.DEFS.has(id) and Skills.main_of(id) != "":
		y = _tr_ladder(m, id, Vector2(rx, y), cw, font, bold, dim) + 12
		var u: Array = Skills.DEFS[id].up
		if tr_up:   # 고르는 쪽 하나를 크게
			text(self, font, Vector2(rx, y), String(Skills.DEFS[id].q[lv]), 9, dim)
			y += 16
			text(self, bold, Vector2(rx, y), "%s  %s" % ["AB"[tr_ab], u[lv][tr_ab * 2]], 11, room.pcol(7))
			y += 16
			lines = Array(wrap_text(font, u[lv][tr_ab * 2 + 1], 10, cw))
		elif lv < 3:   # 다음 강화 두 갈래를 나란히 읽게
			text(self, font, Vector2(rx, y), "%d강 · %s" % [lv + 1, Skills.DEFS[id].q[lv]], 9, dim)
			y += 14
			for k in 2:
				for w in wrap_text(font, "%s %s: %s" % ["AB"[k], u[lv][k * 2], u[lv][k * 2 + 1]], 9, cw):
					if y > limit:
						break
					text(self, font, Vector2(rx, y), w, 9, room.pcol(4))
					y += 12
				y += 3
		else:
			lines = Array(wrap_text(font, Skills.DEFS[id].desc, 10, cw))
	elif t == "pas":
		lines = Array(wrap_text(font, Skills.PASSIVES[id].desc if Skills.PASSIVES.has(id) else "개편안 2의 패시브로, 아직 게임에 넣지 않았다.", 10, cw))
	elif Skills.DEFS.has(id):
		lines = Array(wrap_text(font, Skills.DEFS[id].desc, 10, cw))
	else:
		lines = Array(wrap_text(font, "개편안 2의 기술로, 아직 게임에 넣지 않았다.", 10, cw))
	for w in lines:
		if y > limit:
			break
		text(self, font, Vector2(rx, y), w, 10, room.pcol(4) if st != "soon" else dim)
		y += 14
	if tr_up:
		if msg != "":
			text(self, bold, Vector2(rx, R.end.y - 52), msg, 10, room.pcol(7))
		draw_caps(self, Vector2(rx, R.end.y - 38), [["←→", "A·B"], ["Space", "강화"], ["Esc", "돌아가기"]], room)
		return
	var act := []
	if st == "ok":
		act = ["Space", {"new": "배우기", "up": "강화 고르기", "pas": "익히기"}[t]]
	_foot(R, font, bold, act, toggles, ["Enter", "끄기" if Skills.is_on(m, id) else "켜기"])


## 강화 가지(디아블로 4처럼): 아래 '기본'에서 위로 1 · 2 · 3강, 강마다 A · B. 고른 쪽은 금빛 칸, 안 고른 쪽은 지운 채,
## 다음 강은 밝은 테두리(고르는 중이면 그 쪽에 커서), 그 위는 흐리게. 고른 것끼리 금빛 줄로 잇는다. 돌려주는 값: 가지 아래 끝 y
func _tr_ladder(m: Dictionary, id: String, at: Vector2, cw: float, font: Font, bold: Font, dim: Color) -> float:
	var lv := Skills.level(m, id)
	var picked := Skills.ups(m, id)
	var head := 30.0
	var nw := (cw - head - 6) / 2.0
	var nh := 20.0
	var step := 25.0
	var base_y := at.y + step * 3
	var br := Rect2(at.x + head, base_y, cw - head, nh)
	text(self, font, Vector2(at.x, base_y + 14), "기본", 9, dim)
	FightView.frame_round(self, br, FightView.line_col(room), 1.0)
	text(self, bold, br.position + Vector2(7, 14), "%s · 쿨타임 %d턴" % [Skills.DEFS[id].name, Fight.skill_cd(id, Skills.ups(m, id))], 9, room.pcol(4))
	var prev := Vector2(br.get_center().x, br.position.y)
	for k in 3:
		var y := base_y - step * (k + 1)
		text(self, font, Vector2(at.x, y + 14), "%d강" % (k + 1), 9, room.pcol(4) if k <= lv else dim)
		var u: Array = Skills.DEFS[id].up[k]
		for side in 2:
			var nr := Rect2(at.x + head + side * (nw + 6), y, nw, nh)
			var label := "%s  %s" % ["AB"[side], u[side * 2]]
			var chosen := k < lv and picked[k] == "AB"[side]
			if chosen:
				FightView.draw_box(self, nr, Color(room.pcol(1), 0.9), room.pcol(7), 1.0)
				text(self, bold, nr.position + Vector2(7, 14), label, 9, room.pcol(7))
				draw_line(prev, Vector2(nr.get_center().x, nr.end.y), room.pcol(7).darkened(0.3), 1.0)
				prev = Vector2(nr.get_center().x, nr.position.y)
			elif k < lv:   # 안 고른 쪽: 지운 채
				var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
				text(self, font, nr.position + Vector2(7, 14), label, 9, dim.darkened(0.3))
				draw_rect(Rect2(nr.position.x + 6, nr.position.y + 10, tw + 2, 1), dim.darkened(0.3))
			elif k == lv:   # 다음 강: 밝게(고르는 중이면 고른 쪽에 커서)
				var on := tr_up and tr_ab == side
				if on:
					FightView.fill_round(self, nr, FightView.sel_col(room))
				FightView.frame_round(self, nr, room.pcol(7) if on else FightView.line_col(room), 1.0)
				if on:
					_bracket(nr, FightView.cursor_col(room))
				text(self, bold if on else font, nr.position + Vector2(7, 14), label, 9, room.pcol(7) if on else room.pcol(4))
			else:
				FightView.frame_round(self, nr, FightView.line_col(room, true), 1.0)
				text(self, font, nr.position + Vector2(7, 14), label, 9, dim)
	return base_y + nh


## 켠 액티브 칸의 전투 키 번호: 금빛 작은 칸에 검은 숫자(피해 숫자와 같은 3×5 도트)
func _tr_key(at: Vector2, n: int) -> void:
	draw_rect(Rect2(at, Vector2(8, 12)), room.pcol(7))
	var g: Array = RoomDesign.HudArt.FONT.get(str(n), [])
	for j in g.size():
		for k in (g[j] as String).length():
			if g[j][k] == "1":
				draw_rect(Rect2(at + Vector2(1 + k * 2, 1 + j * 2), Vector2(2, 2)), room.pcol(0))


func _draw_shop() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var o := _origin()
	var L := Rect2(o, Vector2(HALF, PH))
	var R := _right_rect(o)
	var dim: Color = room.pcol(4).darkened(0.4)
	text(self, bold, Vector2(_vs().x / 2, o.y - 8), "떠돌이 상인", 12, room.pcol(7), 1)
	_one_box()
	var lx := L.position.x + 12
	text(self, bold, Vector2(lx - 2, o.y + 18), "사기", 11, FightView.head_col(room))
	text(self, bold, Vector2(L.end.x - 12, o.y + 18), "엽전 %d" % room.coins, 11, room.pcol(7), 2)
	# 목록: 사기 줄 · (팔기 제목) · 팔기 줄. 창보다 길면 고른 줄이 보이게 위아래로 민다(shop_scroll)
	var rows := _shop_rows()
	var top := o.y + 30
	var lay := _two_list(stock.size(), room.bag.size())   # 다 팔렸으면 맨 위 한 줄은 '다 팔렸다', 팔 장비가 없으면 제목 밑 한 줄
	var ys: Array = lay.ys
	var head_y: int = lay.head
	shop_scroll = _fit_scroll(shop_scroll, lay, idx, stock.size())
	var shown := func(at: int, h: int) -> bool: return at >= shop_scroll and at + h <= shop_scroll + LIST_VIEW
	if head_y >= 0 and shown.call(head_y, 22):
		var y := top + head_y - shop_scroll
		_rule(L.position.x + 6, L.end.x - 6, y + 4)
		text(self, bold, Vector2(lx - 2, y + 18), "팔기 · 장비 %d/%d" % [room.bag.size(), Items.BAG_N], 11, FightView.head_col(room))
		if room.bag.is_empty():
			text(self, font, Vector2(lx, y + 38), "팔 장비가 없다", 10, dim)
	var cur_it = null
	for i in rows.size():
		if not shown.call(ys[i], 22):
			if i == idx:
				cur_it = stock[rows[i][1]] if rows[i][0] == "buy" else room.bag[rows[i][1]]
			continue
		var row: Array = rows[i]
		var y: float = top + ys[i] - shop_scroll
		var it: Dictionary = stock[row[1]] if row[0] == "buy" else room.bag[row[1]]
		var r := Rect2(L.position.x + 6, y, HALF - 12, 22)
		if i == idx:
			FightView.fill_round(self, r, FightView.sel_col(room))
			_bracket(r, FightView.cursor_col(room))
			cur_it = it
		_item_icon(Vector2(lx, y + 4), it.s, 2, false, it.rar)
		text(self, bold if it.rar == "r" else font, Vector2(lx + 20, y + 15), it.name, 10, _rar_col(it))
		var pr := Items.price(it) if row[0] == "buy" else Items.sell_price(it)
		text(self, bold, Vector2(L.end.x - 12, y + 15), "%s%d" % ["" if row[0] == "buy" else "+", pr], 10, room.pcol(6) if row[0] == "buy" and room.coins < pr else room.pcol(7), 2)
	_scroll_marks(L.get_center().x, top, shop_scroll, int(lay.end))   # 가려진 줄이 있으면 위·아래에 작은 세모
	if stock.is_empty() and shop_scroll == 0:
		text(self, font, Vector2(lx, top + 15), "다 팔렸다", 10, dim)
	var rx := R.position.x + 12
	if cur_it != null:
		var bot := _card(cur_it, Vector2(rx, R.position.y + 6), HALF - 24, font, bold)
		var m = _wearer(cur_it)
		var eq = m.eq.get(cur_it.s) if m != null else null
		text(self, font, Vector2(rx, bot + 14), "착용 중인 %s: %s" % [Items.SLOT_NAME[cur_it.s], eq.name if eq != null else "없음"], 9, dim)
		if eq != null:
			var cy2 := bot + 27
			var ls := Items.lines_of(eq)
			var rs := Items.line_rars(eq)
			for j in ls.size():
				for w in wrap_text(font, ls[j], 9, HALF - 32):
					text(self, font, Vector2(rx + 8, cy2), w, 9, line_dim(rs[j]))
					cy2 += 12
	if msg != "":
		text(self, bold, Vector2(rx, R.end.y - 52), msg, 10, room.pcol(7))
	var selling := idx >= stock.size()
	draw_caps(self, Vector2(rx, R.end.y - 38), [["방향키", "고르기"], ["Space", "팔기" if selling else "사기"], ["Esc", "닫기"]], room)


func _draw_foe() -> void:
	if foe == null:
		return
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var u = foe
	var w := 380.0
	var h := 230.0 + (40.0 if u.ability != "" else 0.0)
	var o := ((_vs() - Vector2(w, h)) / 2.0).round()
	var dim: Color = room.pcol(4).darkened(0.4)
	_box(Rect2(o, Vector2(w, h)))
	var pr := Rect2(o + Vector2(14, 14), Vector2(64, 64))
	FightView.frame_round(self, pr, FightView.line_col(room, true), 1.0)
	var key := "foe%d" % u.art
	if not _tex.has(key):
		_tex[key] = paletted(load(FightView.FoeArt.TEX), Rect2i(u.art * 64, 0, 16, 16), room)
	draw_texture_rect(_tex[key], pr, false)
	var x := o.x + 92
	text(self, bold, Vector2(x, o.y + 32), u.name, 15, room.pcol(6) if u.elite else room.pcol(4))
	text(self, font, Vector2(x, o.y + 52), "체력", 9, dim)
	bar(self, Rect2(x + 30, o.y + 46, 100, 5), float(u.hp) / u.max_hp, room.pcol(6), FightView.slot_col(room))
	text(self, bold, Vector2(x + 138, o.y + 52), "%d/%d" % [u.hp, u.max_hp], 9, room.pcol(4))
	var mv: int = foe_fight.move_of(u)
	text(self, bold, Vector2(x, o.y + 72), "공격 %d%s · 이동 %d · %s" % [u.atk, " · 방어 %d" % u.def if u.def > 0 else "", mv, "사거리 %d" % u.reach_l if u.reach_l > 1 else "근접"], 10, room.pcol(4))
	var y := o.y + 100
	_rule(o.x + 6, o.x + w - 6, y - 8)
	for l in FOE_DESC.get(u.kind, []):
		for wl in wrap_text(font, l, 10, w - 28):
			text(self, font, Vector2(o.x + 14, y + 6), wl, 10, room.pcol(4))
			y += 15
	if u.ability != "":   # 기술: 이름 · 쓸 수 있는 때(금빛), 설명
		var cd: String = "다음 차례에 쓸 수 있다" if foe_fight.ability_ready(u) else "%d차례 쉰 뒤에 쓸 수 있다" % u.ab_cd
		text(self, bold, Vector2(o.x + 14, y + 8), "기술 %s · %s" % [ABILITY_NAME.get(u.ability, ""), cd], 10, room.pcol(7))
		y += 15
		for wl in wrap_text(font, String(ABILITY_DESC.get(u.ability, "")), 10, w - 28):
			text(self, font, Vector2(o.x + 14, y + 6), wl, 10, room.pcol(4))
			y += 15
	var st := []
	if u.stun > 0:
		st.append("기절: 다음 차례를 쉰다")
	elif u.hold > 0:
		st.append("기절: 다음 차례가 시작될 때 깨어난다")
	if foe_fight.in_deep(u):
		st.append("깊은 물: 행동 못 하고 한 칸만 옮긴다")
	elif u.wet > 0:
		st.append("젖음 %d: 이동 -1" % u.wet)
	if u.chase > 0:
		st.append("추격 %d: 이동 +%d · 맞으면 풀린다" % [u.chase, u.chase])
	for s in st:
		text(self, bold, Vector2(o.x + 14, y + 8), s, 10, room.pcol(3))
		y += 15
	draw_caps(self, Vector2(o.x + w - 14 - caps_width(self, [["Esc", "닫기"]]), o.y + h - 38), [["Esc", "닫기"]], room)
