class_name PartyUI
extends Control
## 화면 가운데에 뜨는 창들(키보드로 다룬다. 떠 있는 동안 걷기·전투 조작은 멈춘다). 상태창 세 쪽(능력 · 기술 · 주머니)은 status_view.gd가 그리고
## (art/status-review 시안), 키와 마우스 입력 · 데이터 바꾸기는 모두 이곳에서 한다.
## - 세 쪽 공통: 테두리 두 칸(왼쪽 목록 · 오른쪽 설명), 위 머리줄(쪽 이름 · 쪽마다 한 줄 · 오른쪽 Q 동료 E), 아래 키 줄(왼쪽 칸은 Esc 닫기 · Tab 다음 쪽 ·
##   방향키 고르기, 오른쪽 칸은 고른 것에 하는 일 · Space가 맨 끝). 키와 글은 마우스로도 누르고, 목록 줄 · 칸도 눌러 고른다.
##   새로 열면 왼쪽 칸(책갈피와 함께)은 왼쪽에서, 오른쪽 칸은 오른쪽에서 스윽 들어와 가운데서 만나고(SLIDE_T), 닫으면 양쪽으로 갈라져 빠진다
##   (그동안 그 창을 그대로 그리고 키는 이미 방으로). 셋 사이를 오갈 때는 미끄러지지 않는다. 전투 중에는 소모품만 쓸 수 있다
## - char 능력(C, 또는 살펴보기에서 아군에 Space): 왼쪽은 얼굴 · 이름 · Lv · 체력 · 경험치, 공격 · 방어 · 이동 · 기술 네 칸, 착용 장비 세 줄,
##   전투 기술 여섯 칸(키 1·2 / 3·4 / 5·6, 둘씩 나란히), 패시브. 오른쪽은 고른 것: 능력치면 오르는 모습(3 → 4)과 기본 · 올린 능력치 · 장비 효과,
##   현재 전투의 소모품 효과. 장비 칸이면 그 장비와 '바꿀 장비'(Space로 들어가 ↑↓ · Space 끼기 · 빼기, Esc·←로 돌아온다)
## - train 기술(K): 왼쪽은 조합표(고유 기술 한 줄, 칸 = 주재료 현철 · 선석 · 금단, 줄 = 부재료 부적 · 깃털 · 파초잎 · 독니, 머리에 재료 기호와 가진 수),
##   아래 패시브 열두 칸(3줄 × 4, 가운데 기술 기호와 이름, 양쪽 위에 재료와 상태). 배운 칸은 밝은 바탕, 지금 배울 수 있으면 청록 '배우기' · '익히기',
##   연마(강화)할 수 있으면 금빛 '연마', 모자라면 '재료 부족' · '깨달음 부족', 켠 액티브는 전투 키 번호.
##   오른쪽은 고른 기술의 머리(경지 · 꺼짐) · 지금 효과와 범위 그림 · 이룬 경지 · 다음 경지 두 갈래와 드는 것(재료 기호와 함께) · 전투 단축키 3~6.
##   Space와 Enter 모두 목록에서는 상세를 열고 상세에서는 선택을 확정한다.
##   배운 액티브의 상세에서 장착 버튼을 누르면 위치를 고르는 창이 열린다.
## - bag 주머니(I): 왼쪽은 착용 중(낀 동료 얼굴) · 보관 장비(20칸) · 소모품 세 묶음. 오른쪽은 고른 것: 보관 장비면 끼면 바뀌는 능력치 ·
##   얻는 효과 · 잃는 효과. 낄 수 있는 동료가 한 명이면 Space로 바로 끼고, 여럿이면 · 소모품 · 낀 장비는 동료 고르기 창(_who_dialog)을 거친다.
##   X 두 번 버리기(낀 장비는 빼고 나서). 낀 것은 늘 맨 위, 끼고 빼면 커서가 그 장비를 따라간다
## - 맨 위 책갈피에는 현재 동료 하나만 표시하고 아래에 능력 · 기술, 맨 아래에 공용 주머니를 둔다.
##   ↑↓로 책갈피 이동, 얼굴에서 ←→로 동료 바꾸기. Q/E는 어느 쪽에서나 동료를 바꾼다.
##   Tab은 다음 창으로(능력 → 기술 → 주머니)
## - pick 장비 고르기(붉은 궤짝 셋 중 하나): ←→·클릭으로 고른다. Space·Enter 가져가기(주머니에) · Esc 두고 가기
## - shop 떠돌이 상인: 위는 상인의 물건(사기), 아래는 주머니의 장비(팔기, 값의 25%)
## - foe 요괴 정보(살펴보기에서 요괴에 Space): 체력·공격·이동·사거리, 하는 짓, 상태
## - result 승리 결과창. Space·Enter·Esc 닫기, K 기술, I 주머니. 장비가 많으면 좌우로 페이지 이동.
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
const FOOT_FROM_BOTTOM := 52.0   # 화면 아래부터 세 창의 버튼 줄 위 끝까지
const TAB_Y := 14            # 첫 책갈피 위 끝
const TAB_H := 58            # 쪽 책갈피(능력 · 기술 · 주머니) 높이(그림 9도트 × 2 + 이름 + 단축키)
const SLIDE_T := 0.22        # 세 창의 두 칸이 양쪽에서 들어오는(나가는) 시간
var slide := 0.0             # 세 창의 두 칸이 비껴 있는 정도(0 제자리 · 1 왼쪽 칸은 왼쪽 밖, 오른쪽 칸은 오른쪽 밖)
var _out_mode := ""          # 닫히며 빠지는 중인 창(그동안 그대로 그린다)
var _slide_tw: Tween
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
const EQ_ROWS := 3   # 무기·머리·갑옷 | 장갑·신발·장신구
const ICON := {
	"w": ["......7", ".....5.", "....5..", "...7...", "..5....", ".5.....", "7......"],
	"h": ["...7...", "..777..", ".7.7.7.", "7777777", "7.....7", "7777777", "......."],
	"b": [".55.55.", "5544455", "5554555", ".55455.", ".55455.", ".55555.", "......."],
	"g": ["..5.5..", ".57575.", ".55555.", "7.5555.", "55555..", ".7777..", ".5555.."],
	"s": [".444...", ".225...", ".252...", ".2254..", ".22224.", "5777775", "55..555"],
	"a": ["7.....7", ".7...7.", "..7.7..", "...7...", "..242..", "..222..", "...7..."],
	"peach": ["....33.","..335..",".77666.","7746666","7666665",".66665.","..655.."],
	"antidote": ["..555..","...4...","..222..",".24332.",".33332.",".23222.","..222.."],
	"diamond": ["..777..","...5...","..777..",".74777.",".77775.",".77555.","..555.."],
	"stride": ["..33333",".33433.","..333..",".33333.","..33...","3333...","33....."],
	"flame_seal": [".77777.",".74547.",".74647.",".76667.",".76767.",".77777.","..6.6.."],
	"frost_seal": [".22222.",".22422.",".24242.",".24442.",".24242.",".22422.","..2.2.."],
	"blink": [".....7.","...7777","..227..","...2...",".422...","444....",".4....."],
	"might": ["..666..",".64666.","6446665","6467665","6667655",".66555.","..555.."],
	"reset": ["..222..",".24442.","24...42","24.2242","22..24.",".2.....","..222.."],
	"revive": ["...7...",".7.7.7.","..666..","7644467","..666..",".7.7.7.","...7..."],
	"herb": ["...3...", "..333..", ".3.3.3.", "...3...", "..333..", "...5...", "...5..."],
	"charm": ["77777", "77m77", "7mmm7", "77m77", "7m7m7", "77777", "..7.."],
	"coin": ["..777..", ".77777.", "77...77", "77...77", "77...77", ".77777.", "..777.."],   # 엽전(가운데 네모 구멍)
}
const CHARM_MARK := {"geumgang": 6, "cheolgap": 2, "chukji": 3}
const NAMES := {"wukong": "손오공", "bajie": "저팔계", "wujing": "사오정", "sanzang": "삼장법사"}
## 요괴 기술(Fight의 ability): 이름과 살펴보기 창 설명
const ABILITY_NAME := {"moon":"달 넘어 물기", "venom":"독니 일섬", "ignite":"가사 태우기", "wind":"검은 바람", "roll": "구르기", "orb": "여우 구슬", "pounce": "덮치기", "stomp": "땅 구르기"}
const ABILITY_DESC := {
	"moon":"직선 2~3칸 너머 빈칸으로 뛰어 피해 3과 출혈 1을 준다.",
	"venom":"직선 2~5칸의 첫 상대에게 피해 2와 독 2. 다음 차례에 이동력 -1.",
	"ignite":"직선 4칸 안의 상대를 치고 십자로 3턴간 불을 놓는다. 불이 붙은 칸의 오공과 분신은 즉시 화상 +1.",
	"wind":"앞 3줄을 2칸 민다. 길이 3칸·피해 2. 체력 8 이하가 되면 즉시 준비. 이후 길이 5칸·피해 4, 한 차례만 쉰다.",
	"roll": "곧은 줄로 최대 5칸 굴러가 막은 아군을 친다(2칸 넘게 굴러갈 때).",
	"orb": "2칸 안에서 가장 다친 요괴를 체력 2 회복한다(자기는 못 고친다).",
	"pounce": "붙은 아군을 뛰어넘어 그 너머 칸에 내려서며 친다.",
	"stomp": "둘레 8칸의 아군을 모두 1칸 밀어낸다(피해는 없다).",
}
const FOE_DESC := {
	"wolf_lord":["바위를 등지면 뛰어넘을 수 없다."],
	"white_snake":["붙으면 물어서 피해 1, 독 +1. 석순은 사격을 막는다.","수영 · 물 위에서 이동 +1. 깊은 물에서도 행동한다."],
	"elder":["탐욕의 불길 · 불바닥에서 차례를 시작하면 체력 2 회복.","불바닥 화상에 면역이다. 기술로 직접 불을 붙일 수 있다."],
	"black_bear":["방어 1. 충돌 피해는 그대로 받는다. 곰도 바람에 밀린다."],
	"viper":["물리면 독 1. 매 차례 독만큼 피해를 받고 독이 1 줄어든다."],
	"ember":["쓰러진 자리에 3턴 동안 불이 남는다."],
	"grunt": ["다가와 붙으면 칼로 벤다."],
	"archer": ["3칸 안에서 활을 쏜다(나무·바위가 화살을 막는다).", "아군이 둘레 8칸에 붙으면 못 쏘고, 붙은 아군만 친다(공격 절반)."],
	"rock": ["방어 1: 맞는 피해 -1(최소 1). 충돌 피해는 그대로 들어간다."],
	"fox": ["여우불: 2칸 떨어진 줄에서 쏜다. 맞은 아군은 화상 1, 그 칸은 불바닥(3턴).", "아군이 둘레 8칸에 붙으면 못 쏘고, 붙은 아군만 친다(공격 절반)."],
	"wolfkin": ["등을 노린다: 아군의 등 뒤(대각선 뒤까지)에서 치면 +1.", "빠르게 돌아 들어온다."],
	"bearkin": ["후려치기: 친 아군을 1칸 민다. 막히면 부딪혀 충돌 피해(손오공은 기절하지 않는다).", "깊은 물엔 빠지고 불바닥엔 화상, 낭떠러지면 체력 절반."],
}

var room                     # RoomDesign
var mode := ""               # "" 닫힘 · bag 주머니 · char 캐릭터 · train 기술 · pick · shop · foe · gain 얻은 장비
var mi := 0                  # 주머니·캐릭터 창: 보고 있는(낄) 동료
var shop_scroll := 0         # 상인 창 목록이 창보다 길면 위에서 이만큼(픽셀) 내려 보인다
var _bag_new: Array = []     # 상태창을 닫을 때까지 표시할 새 물건
var bag_scroll := 0          # 주머니 창 목록도 마찬가지
var focus := "eq"            # 캐릭터 창: stat 능력치 넷 · eq 장비 칸 · skill 스킬 칸 · pas 패시브
var idx := 0                 # 캐릭터 창: focus 안의 자리 · 주머니 창: 목록 줄(장비 다음 소모품) · 상인 창: 목록 줄
var on_tab := false          # 세 창: 커서가 왼쪽 책갈피에 있다(맨 왼쪽에서 ←. ↑↓로 이동, 얼굴에서 ←→로 동료 전환, Space로 돌아온다)
var tab_key := ""            # "" 현재 쪽 · "face" 맨 위 동료
var _face_hover := false
var swap := -1               # 캐릭터 창: 장비 칸에서 Space로 들어간 '바꿀 장비' 목록의 자리(-1이면 목록 밖)
var pick_who := false        # 주머니 창: 동료 고르기 작은 창이 떠 있다(장비·소모품에 Space, 낀 장비는 Space·X. 혼자여도). 커서는 mi
var status_view := preload("res://scripts/status_view.gd").new()
var msg := ""                # 창 아래 알림(못 한 까닭·한 일)
var stat_confirm := false
var drop_t := 0.0
var picks: Array = []        # 장비 고르기 차례: {title, sub, opts, source(필드·굴·제련)}
var _pick_cards: Array[Rect2] = []
var _pick_hover := -1        # 마우스를 올린 칸. 실제 선택(sel)은 클릭할 때 바뀐다
var result := {}            # 승리 시 받은 보상과 성장 내역
var result_page := 0
var result_skill := -1       # 재료 획득창에서 -1은 닫기, 그 외에는 기술의 전체 목록 번호
var _xp_tw: Tween
var _xp_lv := 1
var _xp_value := 0.0
var gains: Array = []        # 얻은 것 상자(gain): 얻은 장비들(이미 주머니에 들어 있다) · 작은 함이면 {coin: 닢} 또는 {cons: 소모품} 하나
var gain_title := ""
var _reward_hot := KEY_NONE     # 마우스가 올라간 동작의 키. 키보드 입력과는 독립
var _reward_btns := {}         # 동작 키 → 마우스로 누를 수 있는 영역
var sel := 0
var _return_to_pick := false
var stock: Array = []        # 상인 물건(상인방마다 하나, 사면 빠진다)
var foe = null               # 요괴 정보: Fight.Unit
var tr_sel := 0              # 기술창: 고른 칸(_tr_slots 차례: 고유 기술 · 조합표 열둘 · 패시브 열둘 · 조합표 밖 액티브)
var tr_slot := -1            # 장착 창의 위치(0~3). 닫혀 있으면 -1
var tr_up := false           # 기술창: 오른쪽 상세에 초점(연마할 때 방향키로 A · B 선택)
var tr_ab := 0               # 상세 선택: -1 장착·배우기, 0~5 소성 A·B → 대성 A·B → 극의 A·B
var foe_fight: Fight
var reveal_left := 0.0
var _tex := {}               # 얼굴 그림(팔레트 색으로 바꾼 것)


func _init(r) -> void:
	room = r


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## 상자와 화로의 빛이 먼저 보이도록 창만 잠시 늦춰 그린다. 필드 입력은 이미 막혀 있다.
func reveal_reward() -> void:
	reveal_left = 0.38
	modulate.a = 0.0


func _process(delta: float) -> void:
	if reveal_left > 0.0:
		reveal_left = maxf(0.0, reveal_left - delta)
		modulate.a = 1.0 - smoothstep(0.0, 0.16, reveal_left)
	if drop_t > 0.0:
		drop_t -= delta
		if drop_t <= 0.0 and msg.begins_with("한 번 더"):
			msg = ""
			queue_redraw()


func is_open() -> bool:
	return mode != ""


func _show(m: String) -> void:
	if _xp_tw != null:
		_xp_tw.kill()
		_xp_tw = null
	stat_confirm = false
	reveal_left = 0.0
	modulate.a = 1.0
	tr_slot = -1
	_face_hover = false
	if mode in ["gain", "pick", "result"] or full():
		status_view.targets.clear()
		_reward_hot = KEY_NONE
		_reward_btns.clear()
		_pick_hover = -1
		_pick_cards.clear()
		mouse_default_cursor_shape = Control.CURSOR_ARROW
	var from := -1.0   # 세 창을 새로 열면 두 칸이 화면 양쪽 밖에서(빠지던 중이면 그 자리에서) 제자리로
	if m in TABS and not full():
		_bag_new.clear()
		from = slide if _out_mode != "" else 1.0
	if m == "bag" and not room.unseen_items.is_empty():
		_bag_new.append_array(room.unseen_items)
		room.unseen_items.clear()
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
	if _return_to_pick and full():
		_return_to_pick = false
		_show("pick")
		return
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
	mi = clampi(member, 0, room.party.size() - 1)
	idx = 0
	bag_scroll = 0
	on_tab = tab
	tab_key = ""
	_show("bag")
	if read_only() and not tab:
		var rows := _bag_rows()
		var first := rows.find_custom(func(row): return row[0] == "cons")
		if first >= 0:
			idx = first
			for i in range(first, rows.size()):
				if room.fight_view.item_reason(rows[i][1]) == "":
					idx = i
					break


## 캐릭터 창(f: 처음 고른 곳 stat · eq · skill · pas. 비우면 공격부터). tab: 커서를 책갈피에 둔 채
func open_char(member := 0, f := "", tab := false) -> void:
	mi = clampi(member, 0, room.party.size() - 1)
	focus = f if f != "" else "stat"
	idx = 0
	on_tab = tab
	tab_key = ""
	_show("char")


## 마우스가 얼굴 위에 있을 때도 좌우 키로 바로 바꿀 수 있다.
func face_switch_active() -> bool:
	return room.party.size() > 1 and (_face_hover or (on_tab and tab_key == "face"))


func _tab_key(e: InputEventKey, d: Vector2i) -> bool:
	if d.x != 0 and face_switch_active():
		if not e.echo:
			_member(d.x)
		return true
	if e.keycode not in [KEY_Q, KEY_E]:
		_face_hover = false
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
		if d.x > 0 and _tab_cur() == "char":
			focus = "stat"
			idx = 0   # 공격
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


## 얼굴을 고르면 현재 쪽을 유지한다. 나머지 책갈피는 해당 쪽을 연다.
func _tab_go(k: String) -> void:
	tr_slot = -1
	if k == "face":
		on_tab = true
		tab_key = k
		msg = ""
		drop_t = 0.0
	else:
		_open_tab(k, true)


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
	if reveal_left > 0.0:
		return
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if full() and (click or e is InputEventMouseMotion):
		if not stat_confirm and not pick_who and not tr_up and swap < 0:
			var strip := _strip()
			var face: Rect2 = strip[0].r
			var over := face.has_point(e.position)
			if over != _face_hover:
				_face_hover = over
				queue_redraw()
			if over:
				_reward_hot = KEY_NONE
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				if click:
					_tab_go("face")
					var dx: float = e.position.x - face.get_center().x
					if room.party.size() > 1 and absf(dx) >= 12 and e.position.y < face.position.y + 30:
						_member(-1 if dx < 0 else 1)
					accept_event()
					queue_redraw()
				return
			if click:
				for it in strip:
					if (it.r as Rect2).has_point(e.position):
						if it.key != mode:
							_open_tab(it.key)
						else:
							on_tab = false
							tab_key = ""
						accept_event()
						queue_redraw()
						return
		var hit := status_view.point(self, e.position, click)
		if click and hit:
			accept_event()
		return
	if mode not in ["gain", "pick", "result"]:
		return
	if not (e is InputEventMouseMotion or click):
		return
	var card := -1
	for i in _pick_cards.size():
		if _pick_cards[i].has_point(e.position):
			card = _pick_start + i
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
		elif mode == "result":
			_result_action(hot)
		elif mode == "pick":
			_pick_action(hot)
		else:
			_gain_action(hot)
		queue_redraw()


## 장비 고르기 창(차례가 있으면 뒤에 선다): 하나를 골라 주머니에 가져간다(끼는 것은 주머니 창에서). 주머니에 자리가 있을 때만 연다
func open_pick(title: String, sub: String, opts: Array, source := "field") -> void:
	if opts.is_empty():
		return
	picks.append({"title": title, "sub": sub, "opts": opts, "source":source})
	if mode != "pick":
		sel = 0
		_show("pick")


func open_forge() -> bool:
	var rare: Array = room.forge_options()
	var levels: Array = room.forge_options(true)
	if rare.is_empty() and levels.is_empty():
		return false
	open_pick("제련 화로", "", rare if not rare.is_empty() else levels, "forge")
	var pk: Dictionary = picks.back()
	pk.modes = [rare, levels]
	_forge_mode(pk, rare.is_empty())
	return true


func _forge_mode(pk: Dictionary, leveling: bool) -> void:
	var slot: String = pk.opts[sel].s
	pk.leveling = leveling
	pk.opts = pk.modes[int(leveling)]
	pk.sub = "레벨 상승 · 결과 미리보기" if leveling else "희귀 제련 · 일반 장비만"
	pk.sub += " · 1회"
	sel = maxi(0, pk.opts.find_custom(func(it): return it.s == slot))
	_pick_cards.clear()
	_pick_hover = -1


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
	if reveal_left > 0.0 and not e.echo:
		reveal_left = 0.0
		modulate.a = 1.0
		if e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			return true   # 보이지 않는 카드가 바로 선택되지 않게 한다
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
			if d.y != 0 and not e.echo:
				_pick_action(KEY_UP if d.y < 0 else KEY_DOWN)
			elif d.x != 0:
				_pick_action(KEY_LEFT if d.x < 0 else KEY_RIGHT)
			elif not e.echo:
				_pick_action(e.keycode)
		"shop":
			_shop_key(e, d)
		"foe":
			if not e.echo and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB]:
				close()
		"result":
			if result.has("pickup") and not result.options.is_empty() and d != Vector2i.ZERO:
				_move_result_skill(d)
			elif not e.echo:
				_result_action(e.keycode)
		"gain":
			if not e.echo:
				_gain_action(e.keycode)
		"train":
			_train_key(e, d)
	queue_redraw()
	return true


func _char_key(e: InputEventKey, d: Vector2i) -> void:
	if stat_confirm:
		if not e.echo and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_set_stat_confirm(false)
			if e.keycode != KEY_ESCAPE:
				_raise_stat()
		return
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


## 보는 동료를 j로 바꾸고 현재 쪽과 책갈피 위치는 유지한다.
func _set_member(j: int) -> void:
	mi = clampi(j, 0, room.party.size() - 1)
	drop_t = 0.0
	if mode == "char" and focus == "pas":
		var n: int = room.party[mi].get("pas", []).size()
		if n == 0:
			focus = "skill"
			idx = 0
		else:
			idx = mini(idx, n - 1)
	msg = ""


## 주머니 창 '장비' 맨 앞 낀 장비 줄: 파티가 낀 장비마다 ["worn", 동료 자리, 칸](동료 순서, 칸은 Items.SLOTS 순서)
func _worn_rows() -> Array:
	var out := []
	for j in room.party.size():
		for s in Items.SLOTS:
			if room.party[j].eq.get(s) != null:
				out.append(["worn", j, s])
	return out


## 같은 이름의 장비도 서로 다르므로 위치가 바뀌면 같은 객체를 따라간다.
func _order_at(it) -> int:
	var worn := _worn_rows()
	for i in worn.size():
		var row: Array = worn[i]
		if is_same(room.party[row[1]].eq[row[2]], it):
			return i
	for i in room.bag.size():
		if is_same(room.bag[i], it):
			return worn.size() + i
	return -1


## 같은 이름·효과의 장비라도 방금 얻은 실물만 표시한다. 소모품은 종류별로 한 줄이다.
func bag_row_new(row: Array) -> bool:
	match row[0]:
		"gear":
			var it: Dictionary = room.bag[row[1]]
			return _bag_new.any(func(fresh): return is_same(fresh, it))
		"cons":
			return _bag_new.has(row[1])
	return false


## 주머니를 열기 전에 장비를 팔거나 캐릭터 창에서 바로 장착할 수도 있다.
func _seen_gear(it: Dictionary) -> void:
	for entries in [room.unseen_items, _bag_new]:
		var i: int = entries.find_custom(func(fresh): return is_same(fresh, it))
		if i >= 0:
			entries.remove_at(i)


func _bag_rows() -> Array:
	var out := _worn_rows()
	for i in room.bag.size():
		out.append(["gear", i])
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
	if d.x < 0 and ((focus == "eq" and idx < EQ_ROWS) or (focus == "skill" and idx % 2 == 0) or (focus == "stat" and idx == 0) or (focus == "pas" and idx % PASSIVE_COLS == 0)):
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
			var col := idx / EQ_ROWS
			if d.x != 0:
				idx = idx % EQ_ROWS + (EQ_ROWS if d.x > 0 else 0)
			elif d.y < 0 and idx % EQ_ROWS == 0:
				focus = "stat"
				idx = col * 2
			elif d.y > 0 and idx % EQ_ROWS == EQ_ROWS - 1:
				focus = "skill"
				idx = col
			else:
				idx += d.y
		"skill":   # 전투 키 1·2 / 3·4 / 5·6
			if d.x != 0:
				idx = idx - idx % 2 + (1 if d.x > 0 else 0)
			elif d.y < 0:
				if idx >= 2:
					idx -= 2
				else:
					focus = "eq"
					idx = (idx + 1) * EQ_ROWS - 1
			elif d.y > 0:
				if idx < ACTIVE_N:
					idx += 2
				elif pn > 0:
					focus = "pas"
					idx = mini(idx % 2, pn - 1)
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
					idx = ACTIVE_N + mini(idx, 1)
			elif d.y > 0 and idx + PASSIVE_COLS < pn:
				idx += PASSIVE_COLS


## 스킬 칸 여섯: 1 기본 공격 · 2 고유 기술 · 3~6 액티브(빈 칸은 null).
## 칸마다 {id, name, kind, lv(0이면 레벨 없음), cd(0이면 매 턴), desc, up: 고른 강화 글들("이름: 글")}
func _skills(m: Dictionary) -> Array:
	var st := Items.stats(m)
	var g := Items.fx(m)
	Skills.start(m)
	var out: Array = [
		{"id": "poke", "name": "찌르기", "kind": "기본 공격", "lv": 0, "cd": 0, "desc": "붙은 요괴 하나에게 %d 피해를 주고 %d칸 민다." % [st.atk, 2 if Skills.has_pas(m, "hardpoke") else 1], "up": []},
		skill_row(m, Skills.SIG, g),
	]
	var acts: Array = Skills.bindings(m)   # 켠 액티브(전투 스킬 칸 3~6)
	for i in ACTIVE_N:
		out.append(skill_row(m, acts[i], g) if i < acts.size() and acts[i] != "" else null)
	return out


## 배운 스킬 하나의 칸: 이름 · 종류 · 강화 레벨 · 쿨타임(장비·손에 익다 반영) · 설명 · 고른 강화
static func skill_row(m: Dictionary, id: String, g := {}) -> Dictionary:
	var d: Dictionary = Skills.DEFS[id]
	var ups := Skills.up_lines(m, id).map(func(l): return "%s: %s" % [l[0], l[1]])
	return {"id": id, "name": d.name, "kind": "고유 기술" if id == Skills.SIG else "액티브", "lv": Skills.level(m, id),
		"cd": Fight.skill_cd(id, Skills.ups(m, id), g), "desc": d.desc, "up": ups}


## 고른 패시브: [{id, name, desc}]
static func passives(m: Dictionary) -> Array:
	return m.get("pas", []).map(func(id): return {"id": id, "name": Skills.PASSIVES[id].name, "desc": Skills.PASSIVES[id].desc})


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
		var m: Dictionary = room.party[mi]
		if int(m.get("pts", 0)) <= 0:
			msg = "분배할 점수가 없다. Lv %d에 1점을 얻는다." % next_stat_lv(m)
			return
		_set_stat_confirm(true)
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
		_seen_gear(it)
		var old = Items.wear(m, s, it)
		if old != null:
			room.bag[bi] = old
		else:
			room.bag.remove_at(bi)
		msg = "%s을(를) 꼈다" % it.name
	swap = -1
	room._refresh_hud()


func _set_stat_confirm(active: bool) -> void:
	stat_confirm = active
	msg = ""
	_face_hover = false
	_reward_hot = KEY_NONE
	_reward_btns.clear()
	status_view.targets.clear()
	mouse_default_cursor_shape = Control.CURSOR_ARROW


func _raise_stat() -> void:
	var m: Dictionary = room.party[mi]
	var k: String = Items.STAT_KEYS[idx]
	var nm: String = Items.STAT_NAME[k]
	var before: int = Items.stats(m)[k]
	if read_only() or not Items.raise(m, k):
		return
	msg = "%s %d → %d" % [nm, before, Items.stats(m)[k]]
	room._refresh_hud()


## 다음 고비 레벨(능력치 점을 얻는 레벨)
static func next_stat_lv(m: Dictionary) -> int:
	return (int(m.lv) / RoomDesign.STAT_LV + 1) * RoomDesign.STAT_LV


## 장비를 낄 수 있는 동료가 한 명이면 바로 낀다. 소모품과 이미 낀 장비는 대상 확인을 거친다.
func _only_wearer(row: Array) -> int:
	var first := _who_next(row, 0, 1)
	return first if first >= 0 and _who_next(row, first + 1, 1) < 0 else -1



func _bag_act() -> void:
	drop_t = 0.0
	var rows := _bag_rows()
	if idx >= rows.size():
		msg = "주머니가 비었다"
		return
	var m: Dictionary = room.party[mi]
	var row: Array = rows[idx]
	if read_only():
		if row[0] != "cons":
			msg = "전투 중에는 장비를 바꿀 수 없다"
			return
		var view: FightView = room.fight_view
		msg = view.item_reason(row[1])
		if msg == "":
			close()
			view.start_item(row[1])
		return
	if row[0] == "worn":   # 낀 장비: 동료 고르기 창(커서는 낀 동료). 같은 동료면 빼기, 다른 동료면 옮겨 끼기
		mi = int(row[1])
		pick_who = true
		msg = ""
		return
	if row[0] == "gear":
		var only := _only_wearer(row)
		if only >= 0:
			mi = only
			_wear_pick()
			return
		var it: Dictionary = room.bag[row[1]]
		if not Items.can_wear(m, it):
			var j := _who_next(row, 0, 1)
			if j < 0:
				msg = Items.requirement(m, it)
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
	msg = "%s: %s · %s" % [who, Items.CONS[k].name, "체력 +%d" % (int(m.hp) - hp0)]
	pick_who = false
	idx = clampi(idx, 0, maxi(0, _bag_rows().size() - 1))
	room._refresh_hud()


## 고른 동료(mi)에게 커서의 안 낀 장비를 낀다(원래 것은 그 주머니 자리로). 커서는 낀 장비를 따라간다
func _wear_pick() -> void:
	var row: Array = _bag_rows()[idx]
	var m: Dictionary = room.party[mi]
	var it: Dictionary = room.bag[row[1]]
	_seen_gear(it)
	var old = Items.wear(m, it.s, it)
	if old != null:
		room.bag[row[1]] = old
	else:
		room.bag.remove_at(row[1])
	msg = "%s: %s을(를) 꼈다" % [NAMES.get(m.id, m.id), it.name]
	pick_who = false
	idx = _order_at(it)
	room._refresh_hud()


## 낀 장비 줄에서 고른 동료(mi): 지금 낀 동료면 빼서 주머니로 · 다른 동료면 옮겨 낀다(그 동료가 그 칸에 낀 것은 주머니로). 커서는 장비를 따라간다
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
		if old != null:   # 원래 낀 것은 주머니로
			room.bag.append(old)
		msg = "%s → %s: %s을(를) 옮겨 꼈다" % [NAMES.get(wm.id, wm.id), NAMES.get(m.id, m.id), it.name]
	pick_who = false
	idx = _order_at(it)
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


func _equipped_for(it: Dictionary):
	var wearer = _wearer(it)
	return wearer.eq.get(it.s) if wearer != null else null


func _pick_open_bag(it: Dictionary) -> void:
	_return_to_pick = true
	open_bag()
	var current = _equipped_for(it)
	if current == null:
		for stored in room.bag:
			if stored.s == it.s:
				current = stored
				break
	if current != null:
		idx = maxi(0, _order_at(current))


func _pick_action(key: Key) -> void:
	var pk: Dictionary = picks[0]
	match key:
		KEY_I:
			if pk.source != "forge":
				_pick_open_bag(pk.opts[sel])
		KEY_UP, KEY_DOWN:
			if pk.has("modes") and not pk.modes[int(not pk.leveling)].is_empty():
				_forge_mode(pk, not pk.leveling)
		KEY_LEFT, KEY_RIGHT:
			sel = clampi(sel + (-1 if key == KEY_LEFT else 1), 0, pk.opts.size() - 1)
			msg = ""
		KEY_ESCAPE:
			room.bubbles.mutter("이건 두고 가자." if pk.source == "field" else "나중에 다시 오지 뭐.")
			close()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			if pk.source == "forge":
				var slot: String = pk.opts[sel].s
				if room.claim_lair_prize(slot, pk.get("leveling", false)):
					close()
					open_gain([room.party[0].eq[slot]], "제련 완료 · 착용 중")
					room.interaction_light.burst(room.Lair.GIFT, true)
				return
			if room.bag.size() >= Items.BAG_N:
				msg = "주머니가 가득 찼다(%d칸)" % Items.BAG_N
				return
			if pk.source == "lair":
				if not room.claim_lair_chest(sel):
					return
			else:
				room.store_gear(pk.opts[sel])
			var item_name: String = pk.opts[sel].name
			room.bubbles.mutter("%s, 잘 쓰마!" % item_name)
			close()


func _gear_sub(it: Dictionary) -> String:
	return "Lv.%d · %s %s · %s" % [Items.level_of(it), Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s], Items.who(it)]


func _gear_text(it: Dictionary, font: Font, at: Vector2, content: String, size: int, color: Color, centered := false) -> void:
	var level := "Lv.%d" % Items.level_of(it)
	if centered:
		at.x -= font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	text(self, font, at, level, size, room.pcol(6) if Items.level_of(it) > room.party[0].lv else color)
	at.x += font.get_string_size(level, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	text(self, font, at, content.trim_prefix(level), size, color)


func _wearer(it: Dictionary):
	for m in room.party:
		if it.ch == "" or it.ch == m.id:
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
					room.store_gear(it)
					msg = "%s을(를) 사서 주머니에 넣었다" % it.name
			else:
				var it: Dictionary = room.bag[row[1]]
				_seen_gear(it)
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
	draw_bracket(self, r, col)


static func draw_bracket(ci: CanvasItem, r: Rect2, col: Color) -> void:
	var L := 7.0
	for p in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		var sx: bool = p.x == r.position.x
		var sy: bool = p.y == r.position.y
		ci.draw_rect(Rect2(p.x if sx else p.x - L, p.y if sy else p.y - 2, L, 2), col)
		ci.draw_rect(Rect2(p.x if sx else p.x - 2, p.y if sy else p.y - L, 2, L), col)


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
	return 3 if rar == "u" else (7 if rar == "r" else 4)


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
	if full():
		status_view.draw(self)
		_tabs()
		if stat_confirm:
			status_view.stat_dialog()
		if mode == "train" and tr_slot >= 0:
			status_view.binding_dialog()
		if pick_who:
			_who_dialog()
		return
	else:
		draw_rect(Rect2(Vector2.ZERO, _vs()), Color(room.pcol(0), 0.45 if mode in ["gain", "pick", "result"] else 0.72))
	match mode:
		"pick":
			_draw_pick()
		"shop":
			_draw_shop()
		"foe":
			_draw_foe()
		"result":
			_draw_result()
		"gain":
			_draw_gain()


## 화면 크기(창은 화면 층에 붙어 있어 화면 전체를 쓴다)
func _vs() -> Vector2:
	return get_viewport_rect().size


func _origin() -> Vector2:
	_layout()
	if full():
		return Vector2(TAB_W + _left_dx(), TOP)
	return ((_vs() - Vector2(PW, PH)) / 2.0).round() + Vector2(0, 4)


const SPLIT_DASH := 4.0


func _one_box() -> void:
	var o := _origin()
	_box(Rect2(o, Vector2(PW, PH)))
	var y := o.y + 8
	while y < o.y + PH - 8:
		draw_rect(Rect2(o.x + PW / 2, y, 1, minf(SPLIT_DASH, o.y + PH - 8 - y)), FightView.line_col(room, true))
		y += SPLIT_DASH * 2


## 동료 수와 관계없이 책갈피 위치는 고정한다.
func _strip() -> Array:
	var px := _origin().x
	var w := TAB_W - 4
	var out := [{"key": "face", "r": Rect2(px - w, TAB_Y, w, FACE_H), "on": mode in PAGES}]
	var y := TAB_Y + FACE_H + SUB_GAP
	for pg in PAGES:
		var on_p: bool = mode == pg
		var sw := TAB_W - 12 - (0 if on_p else 6)
		out.append({"key": pg, "r": Rect2(px - sw, y, sw, TAB_H), "on": on_p})
		y += TAB_H + SUB_GAP
	var bw := TAB_W - 4 - (0 if mode == "bag" else 6)
	out.append({"key": "bag", "r": Rect2(px - bw, _vs().y - 14 - TAB_H, bw, TAB_H), "on": mode == "bag"})
	return out


## 책갈피 줄 그리기(_strip): 동료 얼굴(HUD 얼굴 3배) + 이름 · 쪽은 오른쪽 아래 버튼과 같은 그림(2배) + 이름 + 그 밑에 단축키(C · K · I).
## 왼쪽 귀퉁이는 한 도트 깎는다. 바탕은 모두 쪽과 같은 색. 지금 것은 길게 · 밝은 테두리(오른쪽은 열려 쪽에 이어진다) · 크림 이름,
## 다른 것은 짧고 흐린 테두리 · 흐린 그림과 이름. 커서가 책갈피에 있으면 그것에 꺾쇠. 뱃지: 남은 능력치 점은 능력에 붉게,
## 배울 수 있는 수는 기술에 금빛으로 표시한다.
func _tabs() -> void:
	var font := get_theme_default_font()
	var bold := bold_font(font)
	var dim: Color = room.pcol(4).darkened(0.4)
	var cur := _tab_cur()
	for it in _strip():
		var k: String = it.key
		var r: Rect2 = it.r
		var on: bool = it.on
		var bg: Color = room.pcol(1) if on else status_view.base
		if on_tab and k == cur:
			bg = room.pcol(1)
		var x := r.position.x
		var y := r.position.y
		draw_rect(Rect2(x + 1, y, r.size.x - 1, r.size.y), bg)
		draw_rect(Rect2(x, y + 1, 1, r.size.y - 2), bg)
		var ec: Color = room.pcol(2) if on else status_view.edge
		draw_rect(Rect2(x + 1, y, r.size.x - 1 + (1 if on else 0), 1), ec)
		draw_rect(Rect2(x + 1, r.end.y - 1, r.size.x - 1 + (1 if on else 0), 1), ec)
		draw_rect(Rect2(x, y + 1, 1, r.size.y - 2), ec)
		var cx := r.get_center().x
		var bn := 0
		var red := false
		if k == "face":
			var pm: Dictionary = room.party[mi]
			var face: Array = room.party_hud.FACES.get(pm.id, room.party_hud.FACES.wukong)
			icon(self, Vector2(roundf(cx - face.size() * 1.5), y + 6), face, 3, room)
			text(self, font, Vector2(cx, y + 41), NAMES.get(pm.id, pm.id), 10, room.pcol(7 if on else 4), 1)
			if face_switch_active():
				icon(self, Vector2(x + 4, y + 12), ["..7", ".77", "777", ".77", "..7"], 2, room)
				icon(self, Vector2(r.end.x - 10, y + 12), ["7..", "77.", "777", "77.", "7.."], 2, room)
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
		if k == mode:
			draw_rect(Rect2(x, y, 2, r.size.y), room.pcol(4))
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
const WHO_W := 364.0          # 동료 고르기 창 폭(주머니 창 한가운데)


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
	draw_rect(Rect2(Vector2.ZERO, _vs()), Color(room.pcol(0), 0.7))   # 뒤 주머니 창은 어둡게
	var n: int = room.party.size()
	var w := WHO_W
	var h: float = 44.0 + n * WHO_ROW + (16.0 if msg != "" else 0.0) + 46.0
	var r := Rect2((o + (Vector2(PW, PH) - Vector2(w, h)) / 2.0).round(), Vector2(w, h))
	status_view.targets.clear()
	_reward_btns.clear()
	FightView.draw_box(self, r, status_view.base, room.pcol(2), 1)
	_bracket(r, room.pcol(2))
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
		_item_icon(r.position + Vector2(12, 12), gear_key(it), 2, false, it.rar)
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
		if ok:
			status_view.target(rr, "who", i)
		if i == mi:
			FightView.fill_round(self, rr, room.pcol(1))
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
			else:
				t = "체력 %d → %d / %d" % [int(pm.hp), mini(Items.max_hp(pm), int(pm.hp) + int(Items.CONS[row[1]].heal)), Items.max_hp(pm)]
				col = room.pcol(4)
		elif not ok:
			t = Items.requirement(pm, it)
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
	status_view.buttons(Rect2(r.position.x + 2, r.end.y - 40, r.size.x - 4, 38),
		[[KEY_ESCAPE, "Esc", "돌아가기"], [KEY_NONE, "↑↓", "동료"], [KEY_SPACE, "Space", pa]])


## 장비 설명(이름 · 등급·칸·누가 · 줄들). 쓴 아래 끝 y
func _card(it: Dictionary, at: Vector2, w: float, font: Font, bold: Font) -> float:
	var dim: Color = room.pcol(4).darkened(0.4)
	var y := at.y + 14
	for l in wrap_text(bold, it.name, 14, w):
		text(self, bold, Vector2(at.x, y), l, 14, _rar_col(it))
		y += 18
	_gear_text(it, font, Vector2(at.x, y), _gear_sub(it), 9, _rar_col(it) if it.rar != "m" else dim)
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

## 지급은 전투 종료 때 끝난다. 이 창은 내역만 보여 주므로 넘기거나 닫아도 다시 지급하지 않는다.
const RESULT_ROWS := 3
const RESULT_SKILLS := 6


func open_material(kind: String) -> void:
	var options := Skills.newly_available(room.party[0], room.mats, {kind: 1})
	open_result({"title": "주재료 획득" if kind in Skills.MAINS else "부재료 획득",
		"pickup": kind, "options": options}, [])


func _result_pages() -> int:
	return maxi(1, maxi(ceili(gains.size() / float(RESULT_ROWS)), ceili(result.options.size() / float(RESULT_SKILLS))))


func _result_options() -> Array:
	var start := mini(result_page * RESULT_SKILLS, maxi(0, (result.options.size() - 1) / RESULT_SKILLS) * RESULT_SKILLS)
	return result.options.slice(start, start + RESULT_SKILLS)


func _options_height() -> int:
	return 0 if result.options.is_empty() else 26 + 24 * ceili(mini(RESULT_SKILLS, result.options.size()) / 2.0)


func _draw_options(at: Vector2) -> void:
	if result.options.is_empty():
		return
	var font := get_theme_default_font()
	var gold: Color = room.pcol(7)
	var soft := FightView.head_col(room)
	var label := "새로 배우거나 연마할 수 있는 기술"
	draw_rect(Rect2(at + Vector2(16, 4), Vector2(348, 1)), room.pcol(1))
	text(self, font, at + Vector2(20, 20), label, 10, gold)
	if _result_pages() > 1:
		text(self, font, at + Vector2(360, 20), "%d / %d" % [result_page + 1, _result_pages()], 10, soft, 2)
	var options := _result_options()
	for i in options.size():
		var o: Dictionary = options[i]
		var pos := at + Vector2(20 + (i % 2) * 174, 28 + (i / 2) * 24)
		if result_skill == result_page * RESULT_SKILLS + i:
			var focus_rect := Rect2(pos - Vector2(5, 4), Vector2(170, 22))
			draw_rect(focus_rect, room.pcol(1))
			_bracket(focus_rect, gold)
		var rows: Array = status_view.PASSIVE_ICONS[o.id] if o.t == "pas" else FightView.skill_rows(o.id)
		icon(self, pos, rows, 2, room)
		var kind := "연마" if o.t == "up" else ("패시브" if o.t == "pas" else "액티브")
		text(self, font, pos + Vector2(22, 11), kind, 10, gold if o.t == "up" else soft)
		text(self, font, pos + Vector2(60, 11), tr_name(o), 10, room.pcol(4))


func _draw_material() -> void:
	var k: String = result.pickup
	var font := get_theme_default_font()
	var gold: Color = room.pcol(7)
	var at := _reward_panel(380, 78 + _options_height(), "보유 %d개" % room.mats[k], 7)
	icon(self, at + Vector2(23, 18), mat_rows(k), 5, room)
	text(self, font, at + Vector2(78, 34), "%s +1" % Skills.MAT_NAME[k], 20, gold)
	var desc := "기술 습득과 연마에 사용" if k in Skills.MAINS else "기술 습득에 사용"
	text(self, font, at + Vector2(78, 54), desc, 10, FightView.head_col(room))
	_draw_options(at + Vector2(0, 68))



func open_result(summary: Dictionary, gear: Array) -> void:
	result = summary
	gains = gear.duplicate()
	gain_title = summary.title
	result_page = 0
	result_skill = -1
	_show("result")
	if not result.has("pickup"):
		_animate_xp(room.party[0])


## 실제 보상은 이미 지급됐다. 표시만 레벨별로 채우고, 가득 찬 막대는 잠시 금빛으로 둔다.
func _animate_xp(m: Dictionary) -> void:
	if result.xp <= 0 or not is_inside_tree():
		_xp_at(m.xp, m.lv)
		return
	_xp_at(result.start_xp, result.lv)
	_xp_tw = create_tween()
	_xp_tw.finished.connect(queue_redraw)
	_xp_tw.tween_interval(0.10)
	for lv in range(result.lv, m.lv + 1):
		var need := RoomDesign.xp_need(lv)
		var start := float(result.start_xp) if lv == result.lv else 0.0
		var finish := float(m.xp) if lv == m.lv else float(need)
		if finish > start:
			var duration := 0.28 + 0.38 * (finish - start) / need
			_xp_tw.tween_method(_xp_at.bind(lv), start, finish, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if lv < m.lv:
			_xp_tw.tween_interval(0.18)
			_xp_tw.tween_callback(_xp_at.bind(0.0, lv + 1))


func _xp_at(value: float, lv: int) -> void:
	_xp_lv = lv
	_xp_value = value
	queue_redraw()


## 두 열을 유지하며 위아래로 페이지를 넘긴다. 홀수 개면 마지막 줄은 왼쪽 한 칸만 있다.
func _move_result_skill(d: Vector2i) -> void:
	var last: int = result.options.size() - 1
	if result_skill < 0:
		if d.y == 0:
			return
		var end := mini(last, (result_page + 1) * RESULT_SKILLS - 1)
		result_skill = end - end % 2 if d.y < 0 else 0
	elif d.y != 0:
		var row := result_skill / 2 + d.y
		if row < 0 or row > last / 2:
			result_skill = -1
			return
		result_skill = mini(row * 2 + result_skill % 2, last)
	elif d.x != 0:
		var left := result_skill - result_skill % 2
		result_skill = mini(left + (1 if d.x > 0 else 0), last)
	result_page = result_skill / RESULT_SKILLS


func _result_action(key: Key) -> void:
	if key == KEY_UP and result.has("pickup") and not result.options.is_empty():
		_move_result_skill(Vector2i.UP)
		return
	var detail := result_skill >= 0 and key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	if detail or (key == KEY_K and not result.options.is_empty()):
		var chosen: Dictionary = result.options[result_skill] if result_skill >= 0 else _result_options()[0]
		open_train()
		var slots := _tr_slots()
		for i in slots.size():
			if slots[i].o == chosen:
				tr_sel = i
				if detail:
					_open_train_detail(chosen, chosen.t == "up")
				break
	elif key in [KEY_LEFT, KEY_RIGHT] and result_skill < 0:
		result_page = clampi(result_page + (-1 if key == KEY_LEFT else 1), 0, _result_pages() - 1)
	else:
		_gain_action(key)


func _result_controls(foot: Rect2) -> void:
	var actions := []
	if result.has("pickup") and result_skill < 0:
		var close_rect := foot
		if not result.options.is_empty():
			var split := foot.size.x / 2
			_reward_button(Rect2(foot.position, Vector2(split, foot.size.y)), KEY_UP, "↑", "기술 고르기")
			close_rect.position.x += split
			close_rect.size.x -= split
		_reward_button(close_rect, KEY_SPACE, "Space / Enter", "닫기")
		_bracket(close_rect.grow(-3), room.pcol(7))
		return
	if result_skill >= 0:
		_reward_button(Rect2(foot.position, Vector2(106, foot.size.y)), KEY_ESCAPE, "Esc", "닫기")
		_reward_button(Rect2(foot.position + Vector2(106, 0), Vector2(130, foot.size.y)), KEY_NONE, "방향키", "고르기")
		_reward_button(Rect2(foot.position + Vector2(236, 0), Vector2(foot.size.x - 236, foot.size.y)), KEY_SPACE, "Space / Enter", "상세")
		return
	if _result_pages() > 1:
		actions.append([KEY_LEFT, "←", "이전", result_page > 0])
		actions.append([KEY_RIGHT, "→", "다음", result_page + 1 < _result_pages()])
	if not result.options.is_empty():
		actions.append([KEY_K, "K", "기술", true])
	if not gains.is_empty():
		actions.append([KEY_I, "I", "주머니", true])
	actions.append([KEY_SPACE, "Space / Enter", "닫기", true])
	var w := floorf((foot.size.x - 130) / maxi(1, actions.size() - 1))
	for i in actions.size():
		var a: Array = actions[i]
		var width := foot.size.x - i * w if i == actions.size() - 1 else w
		_reward_button(Rect2(foot.position + Vector2(i * w, 0), Vector2(width, foot.size.y)), a[0], a[1], a[2], a[3])


func _draw_result() -> void:
	if result.has("pickup"):
		_draw_material()
		return
	var font := get_theme_default_font()
	var m: Dictionary = room.party[0]
	var gold: Color = room.pcol(7)
	var fg: Color = room.pcol(4)
	var green: Color = room.pcol(3)
	var soft := FightView.head_col(room)
	var stage: int = room.chapter_stage()
	var level := "요기 %d단계" % stage if stage <= RoomDesign.LAST_STAGE else "요기 폭주 +%d" % (stage - RoomDesign.LAST_STAGE)
	if result.stage_up:
		level = "요기 상승!  " + level
	var notes := []
	if result.fled and result.healed < 0:
		notes.append("도주로 체력 %d 감소" % -result.healed)
	if result.lair:
		notes.append("제단에서 보상을 챙기자." if room.lair.site == 3 else "굴 안에 보물상자와 고유 보상이 남아 있다.")
	elif result.ground > 0:
		notes.append("바닥에 전리품 %d개가 남아 있다." % result.ground)
	var growth: bool = result.levels > 0 or result.healed > 0
	var rows := mini(gains.size(), RESULT_ROWS)
	var height := 80 + (22 if result.coins > 0 else 0) + (28 if growth else 0)
	height += result.materials.size() * 22 + rows * 24 + notes.size() * 18 + _options_height()
	var at := _reward_panel(380, height, "%d승  ·  %s" % [room.chapter_wins, level], 7)
	var portrait := _portrait(m.id)
	if portrait != null:
		draw_texture_rect(portrait, Rect2(at + Vector2(15, 10), Vector2(48, 48)), false)
	var leveled := _xp_lv > int(result.lv)
	var lv := "Lv %d → %d" % [result.lv, _xp_lv] if leveled else "Lv %d" % _xp_lv
	text(self, font, at + Vector2(72, 28), lv, 20, gold if leveled else fg)
	text(self, font, at + Vector2(360, 26), "체력  %d / %d" % [m.hp, Items.max_hp(m)], 10, fg, 2)
	var need := RoomDesign.xp_need(_xp_lv)
	var xp := "경험치 +%d" % result.xp if result.xp > 0 else "경험치"
	var full_bar := _xp_value >= need
	text(self, font, at + Vector2(72, 47), xp, 10, green)
	text(self, font, at + Vector2(360, 47), "%d / %d" % [floori(_xp_value), need], 10, gold if full_bar else soft, 2)
	var track := Rect2(at + Vector2(72, 53), Vector2(288, 4))
	bar(self, track, _xp_value / need, gold if full_bar else green, room.pcol(1))
	if _xp_tw != null and _xp_tw.is_running() and not full_bar and (leveled or _xp_value > result.start_xp):
		var fill := roundf(track.size.x * _xp_value / need)
		if fill >= 2:
			draw_rect(Rect2(track.position + Vector2(fill - 2, 0), Vector2(2, 4)), fg)
	var y := 68
	if growth:
		draw_rect(Rect2(at + Vector2(16, y), Vector2(348, 23)), Color(room.pcol(1), 0.65))
		if result.levels > 0:
			icon(self, at + Vector2(23, y + 5), mat_rows("wis"), 2, room)
			text(self, font, at + Vector2(44, y + 15), "깨달음 +%d" % result.levels, 10, gold)
			text(self, font, at + Vector2(114, y + 15), "최대 체력 +%d" % (result.levels * RoomDesign.LV_HP), 10, fg)
		if result.points > 0:
			text(self, font, at + Vector2(205, y + 15), "능력치 +%d점" % result.points, 10, gold)
		text(self, font, at + Vector2(354, y + 15), "체력 +%d" % result.healed, 10, green, 2)
		y += 28
	if result.coins > 0:
		_item_icon(at + Vector2(20, y + 4), "coin", 2)
		text(self, font, at + Vector2(44, y + 15), "엽전 +%d닢" % result.coins, 10, gold)
		text(self, font, at + Vector2(360, y + 15), "보유 %d닢" % room.coins, 10, soft, 2)
		y += 22
	for k in result.materials:
		icon(self, at + Vector2(20, y + 4), mat_rows(k), 2, room)
		text(self, font, at + Vector2(44, y + 15), "%s +%d" % [Skills.MAT_NAME[k], result.materials[k]], 10, fg)
		text(self, font, at + Vector2(360, y + 15), "보유 %d개" % room.mats[k], 10, soft, 2)
		y += 22
	var gear_page := mini(result_page, maxi(0, (gains.size() - 1) / RESULT_ROWS))
	for i in range(gear_page * RESULT_ROWS, mini(gains.size(), (gear_page + 1) * RESULT_ROWS)):
		var it: Dictionary = gains[i]
		_item_icon(at + Vector2(20, y + 5), gear_key(it), 2, false, it.rar)
		_gear_text(it, font, at + Vector2(44, y + 16), Items.label(it), 10, _rar_col(it))
		text(self, font, at + Vector2(360, y + 16), "%s · %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s]], 10, soft, 2)
		y += 24
	_draw_options(at + Vector2(0, y))
	y += _options_height()
	for note in notes:
		text(self, font, at + Vector2(20, y + 14), note, 10, soft)
		y += 18


## 선택한 장비와 같은 부위. 카드 이동 중 창이 흔들리지 않도록 높이는 한 페이지에서 공유한다.
const COMPARE_SPLIT := 230.0
const COMPARE_W := 620.0

func _comparison(it: Dictionary, width: float) -> Dictionary:
	var wearer = _wearer(it)
	var current = wearer.eq.get(it.s) if wearer != null else null
	if current == null:
		return {"height": 40, "empty": "%s · 착용 중인 장비 없음" % Items.SLOT_NAME[it.s]}
	if is_same(current, it):   # 제련 완료 창에서는 이미 착용한 장비 자체를 보여 준다
		return {"height": 0}
	var effects := []
	var rows := 0
	for line in Items.lines_of(current):
		var wrapped := wrap_text(get_theme_default_font(), line, 10, width - COMPARE_SPLIT - 48)
		effects.append(wrapped)
		rows += wrapped.size()
	return {"height": maxi(72, rows * 15 + 20), "item": current, "wearer": Items.CHARS[wearer.id].name, "effects": effects, "rows": rows}


func _draw_comparison(r: Rect2, data: Dictionary) -> void:
	var font := get_theme_default_font()
	var soft := FightView.head_col(room)
	var cy := roundf(r.get_center().y)
	draw_rect(Rect2(r.position + Vector2(14, 0), Vector2(r.size.x - 28, 1)), Color(soft, 0.32))
	if data.has("empty"):
		text(self, font, Vector2(r.get_center().x, cy + 4), data.empty, 10, soft, 1)
		return
	var it: Dictionary = data.item
	var x := r.position.x
	_item_icon(Vector2(x + 24, cy - 14), gear_key(it), 4, false, it.rar)
	var at := Vector2(x + 66, cy + 4)
	text(self, font, at - Vector2(0, 16), "착용 중 · " + data.wearer, 10, soft)
	text(self, font, at, it.name, 10, _rar_col(it))
	_gear_text(it, font, at + Vector2(0, 16), _gear_sub(it), 10, soft)
	draw_rect(Rect2(x + COMPARE_SPLIT, r.position.y + 12, 1, r.size.y - 24), Color(soft, 0.23))
	_reward_effects(Vector2(x + COMPARE_SPLIT + 24, cy + 4 - floorf((data.rows - 1) * 7.5)), data.effects, Items.line_rars(it))


func _draw_gain() -> void:
	var font := get_theme_default_font()
	var capacity := "장비 %d/%d" % [room.bag.size(), Items.BAG_N]
	if gains.size() > 1:
		_gain_list(capacity)
		return

	var item: Dictionary = gains[0]
	var coin := item.has("coin")
	var gold: bool = coin or item.get("rar") == "r"
	var accent_slot := 7 if gold else (3 if item.get("rar") == "u" else 2)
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
		sub = "소모품 · " + Items.usage(key)
		lines = [Items.CONS[key].desc]
		colors = ["m"]
	else:
		key = gear_key(item)
		title = item.name
		sub = _gear_sub(item)
		lines = Items.lines_of(item)
		colors = Items.line_rars(item)

	# 갈무리9는 10px와 20px 두 크기를 쓴다. 이름과 효과가 길면 낱말 단위로 줄을 늘린다
	var compare := _comparison(item, COMPARE_W) if item.has("rar") else {"height": 0}
	var width := COMPARE_W if compare.has("item") else GAIN_W
	var names := wrap_text(font, title, 20, width - GAIN_NAME_X - 14)
	var extra := (names.size() - 1) * 24
	var body_h := 68.0 + extra
	var effects: Array[PackedStringArray] = []
	for line in lines:
		var wrapped := wrap_text(font, line, 10, width - 46)
		effects.append(wrapped)
		body_h += wrapped.size() * 15
	if not effects.is_empty():
		body_h += 8

	var body := _reward_panel(width, body_h + compare.height, capacity, accent_slot, coin)
	if compare.height > 0:
		_draw_comparison(Rect2(body + Vector2(0, body_h), Vector2(width, compare.height)), compare)
	_reward_icon(body + Vector2(40, 34 + extra / 2.0), key, item.get("rar", ""), room.pcol(accent_slot))
	var y := body.y + 30
	for line in names:
		text(self, font, Vector2(body.x + GAIN_NAME_X, y), line, 20, room.pcol(7 if gold else rar_slot(item.get("rar", "m"))))
		y += 24
	var sub_at := Vector2(body.x + GAIN_NAME_X, y - 5)
	if item.has("rar"):
		_gear_text(item, font, sub_at, sub, 10, FightView.head_col(room))
	else:
		text(self, font, sub_at, sub, 10, FightView.head_col(room))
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
		_item_icon(Vector2(body.x + 18, cy - 7), gear_key(it), 2, false, it.rar)
		_gear_text(it, font, Vector2(body.x + 46, cy + 4), Items.label(it), 10, _rar_col(it))
		var kind := "%s %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s]]
		text(self, font, Vector2(body.x + GAIN_W - 16, cy + 4), kind, 10, FightView.head_col(room), 2)


## 획득 창과 궤짝 창은 모서리, 보유량, 아래 단축키 줄을 함께 쓴다
func _reward_panel(w: float, body_h: float, capacity: String, accent_slot: int, coin := false, equip_title := "") -> Vector2:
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
	if equip_title != "":
		icon(self, o + Vector2(15, 10), RoomDesign.HudArt.icon_rows(mode), 2, room)
		text(self, font, o + Vector2(39, 20), equip_title, 10, room.pcol(4))
	elif mode == "pick":
		var pk: Dictionary = picks[0]
		var symbol: Array = RoomDesign.RoomMap.ICON.treasure
		if pk.source == "forge":
			symbol = ["...6...", "..67.6.", ".67776.", ".67476.", "7777777", ".22222.", ".2...2."]
		icon(self, o + Vector2(15, 9), symbol, 2, room)
		text(self, font, o + Vector2(37, 20), pk.title, 10, room.pcol(4))
		var split := 51 + font.get_string_size(pk.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_rect(Rect2(o.x + split, o.y + 12, 1, 10), edge)
		text(self, font, o + Vector2(split + 14, 20), pk.sub if msg == "" else msg, 10, FightView.head_col(room) if msg == "" else room.pcol(7))
	else:
		icon(self, o + Vector2(15, 12), ["..m..", ".mmm.", "mm4mm", ".mmm.", "..m.."], 2, room, accent_slot)
		text(self, font, o + Vector2(32, 20), gain_title, 10, room.pcol(4))
	if mode != "result" and not coin and equip_title == "" and capacity != "":
		var tw := font.get_string_size(capacity, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		icon(self, o + Vector2(w - 30 - tw, 12), RoomDesign.HudArt.icon_rows("bag"), 1, room)
	text(self, font, o + Vector2(w - 16, 20), capacity, 10, FightView.head_col(room), 2)
	draw_rect(Rect2(o.x + 14, o.y + REWARD_TOP, w - 28, 1), Color(edge, 0.55))

	var foot := Rect2(o.x + 2, box.end.y - REWARD_FOOT, w - 4, REWARD_FOOT - 2)
	draw_rect(foot, base.lerp(room.pcol(1), 0.52))
	_reward_btns.clear()
	if equip_title != "":
		return o + Vector2(0, REWARD_TOP)
	if mode == "result":
		_result_controls(foot)
	elif mode == "pick":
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
	if enabled and key != KEY_NONE:
		_reward_btns[key] = r
	var hot := enabled and key != KEY_NONE and _reward_hot == key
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
const PICK_PAGE := 3
var _pick_start := 0
const PICK_W := 230.0
const PICK_GAP := 8.0

func _draw_pick() -> void:
	var font := get_theme_default_font()
	_pick_start = (sel / PICK_PAGE) * PICK_PAGE
	var opts: Array = picks[0].opts.slice(_pick_start, _pick_start + PICK_PAGE)
	var cards_w := opts.size() * PICK_W + (opts.size() - 1) * PICK_GAP
	var width := maxf(492.0 if picks[0].source == "forge" else COMPARE_W, cards_w + 28)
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
		var before := Items.level_of(room.party[0].eq[it.s]) if picks[0].get("leveling", false) else 0
		for line in Items.lines_of(it, before):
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
	var height := effect_y + line_n * 15
	var capacity := "장비 %d/%d" % [room.bag.size(), Items.BAG_N]
	var forging: bool = picks[0].source == "forge"
	var compare_h := 0
	var selected := {}
	if forging:
		height += 32
	else:
		for i in opts.size():
			var data := _comparison(opts[i], width)
			compare_h = maxi(compare_h, data.height)
			if _pick_start + i == sel:
				selected = data
	var body := _reward_panel(width, height + 24 + compare_h, "" if forging else capacity, 7 if forging else (2 if opts[0].rar == "m" else rar_slot(opts[0].rar)))
	_pick_cards.clear()
	for i in opts.size():
		var r := Rect2(body + Vector2((width - cards_w) / 2 + i * (PICK_W + PICK_GAP), 12), Vector2(PICK_W, height))
		_pick_cards.append(r)
		var it: Dictionary = opts[i]
		var cx := r.get_center().x
		if _pick_start + i == sel:
			FightView.draw_box(self, r, Color(room.pcol(2), 0.20), room.pcol(2), 1)
			_bracket(r, room.pcol(4))
		elif _pick_start + i == _pick_hover:
			FightView.draw_box(self, r, Color(room.pcol(2), 0.10), room.pcol(2), 1)
		elif i > 0 and _pick_start + i - 1 != sel:
			draw_rect(Rect2(r.position.x - PICK_GAP / 2, r.position.y + 10, 1, height - 20), room.pcol(1))

		var accent: Color = room.pcol(2 if it.rar == "m" else rar_slot(it.rar))
		_reward_icon(Vector2(cx, r.position.y + 37), gear_key(it), it.rar, accent)
		var y := r.position.y + 88 + (name_n - names[i].size()) * 12
		for title in names[i]:
			text(self, font, Vector2(cx, y), title, 20, _rar_col(it), 1)
			y += 24
		var sub := _gear_sub(it)
		_gear_text(it, font, Vector2(cx, r.position.y + sub_y), sub, 10, FightView.head_col(room), true)

		_reward_effects(r.position + Vector2(24, effect_y), effects[i], Items.line_rars(it))

		if not forging:
			continue
		var current = _equipped_for(it)
		var hint: Color = FightView.head_col(room)
		draw_rect(Rect2(r.position.x + 14, r.end.y - 32, PICK_W - 28, 1), Color(hint, 0.23))
		var note := "기존 효과 유지 · 무작위 희귀 효과 +1"
		if picks[0].get("leveling", false):
			var change := "수치 동일" if Items.lines_of(current) == Items.lines_of(it) else "옵션 유지"
			note = "Lv.%d → Lv.%d · %s" % [Items.level_of(current), Items.level_of(it), change]
		text(self, font, Vector2(cx, r.end.y - 12), note, 10, room.pcol(7), 1)
	if compare_h > 0:
		_draw_comparison(Rect2(body + Vector2(0, height + 24), Vector2(width, compare_h)), selected)


## 카드를 눌러도 바로 가져가지 않는다. 아래 두 동작만 선택을 끝낸다
func _pick_controls(foot: Rect2) -> void:
	var many: bool = picks[0].opts.size() > 1
	var pk: Dictionary = picks[0]
	var leveling: bool = pk.get("leveling", false)
	var toggle: bool = pk.has("modes") and not pk.modes[int(not leveling)].is_empty()
	var bag: bool = pk.source != "forge"
	var w := floorf(foot.size.x / (2 + int(many) + int(toggle or bag)))
	if bag:
		_reward_button(Rect2(foot.position + Vector2(w, 0), Vector2(w, foot.size.y)), KEY_I, "I", "주머니")
		draw_rect(Rect2(foot.position.x + 2*w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
	if toggle:
		_reward_button(Rect2(foot.position.x + w, foot.position.y, w, foot.size.y), KEY_UP, "↑↓", "희귀 제련" if leveling else "레벨 상승")
		draw_rect(Rect2(foot.position.x + 2*w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
	_reward_button(Rect2(foot.position, Vector2(w, foot.size.y)), KEY_ESCAPE, "Esc", "두고 가기" if picks[0].source == "field" else "나중에")
	_reward_button(Rect2(foot.end.x - w, foot.position.y, w, foot.size.y), KEY_SPACE, "Space", ("레벨 올리기" if leveling else "제련하기") if pk.source == "forge" else "가져가기")
	draw_rect(Rect2(foot.position.x + w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
	if many:
		var c := foot.get_center() + Vector2(w / 2 if toggle or bag else 0, 0)
		draw_rect(Rect2(foot.end.x - w, foot.position.y + 10, 1, foot.size.y - 20), room.pcol(2))
		_reward_button(Rect2(c.x - 58, foot.position.y, 36, foot.size.y), KEY_LEFT, "←", "", sel > 0)
		_reward_button(Rect2(c.x + 22, foot.position.y, 36, foot.size.y), KEY_RIGHT, "→", "", sel < picks[0].opts.size() - 1)
		var label := "%d / %d" % [sel + 1, picks[0].opts.size()] if picks[0].opts.size() > PICK_PAGE else "고르기"
		text(self, get_theme_default_font(), c + Vector2(0, 4), label, 10, FightView.head_col(room), 1)


# ---------- 기술창 ----------
const TR_HEAD := 60.0        # 왼쪽 줄 머리(부재료 기호 · 이름과 가진 수) 폭
const TR_SIG_Y := 46.0       # 고유 기술 줄 위 끝(창 위에서)
const TR_GRID_Y := 96.0      # 조합표 첫 줄 위 끝(그 위 8픽셀에 주재료 머리)
const TR_GAP := 4.0
const TR_MIN_H := 27.0       # 이름과 재료·상태 두 줄이 들어가는 최소 높이
const TR_OFF_H := 22.0       # 조합표 밖 액티브 칸(이름 한 줄) 높이


## 재료 · 깨달음 기호(7×7 도트): art/glyph/mat_icons.png(Aseprite로 고친다). 주재료 셋 · 부재료 넷 · 깨달음 차례(MAT_ICON_ORDER)로 가로로 7칸씩:
## 현철 쇳덩이 · 선석 옥 · 금단 알약 · 부적 · 깃털 · 파초잎 · 독니(끝에 독 한 방울) · 깨달음(금빛 반짝임). 회색 8단 = 팔레트 번호, 투명 = 빈 도트
const MAT_ICONS_PNG := "res://art/glyph/mat_icons.png"
const MAT_ICON_ORDER := ["iron", "stone", "pill", "seal", "feather", "leaf", "fang", "wis"]   # Skills.MAINS + SUBS + 깨달음
const MAT_ICON_W := 18.0     # 재료 머리: 기호(7도트 × 2) + 틈 4
static var _mat_icons := {}


## 재료 · 깨달음("wis") 기호 줄(icon 꼴: 글자 = 팔레트 번호, '.' 빈 도트). 없는 것이면 빈 배열
## 아이템 칸 그림(ICON) 또는 'mat:재료' 그림(mat_icons.png). 없으면 빈 배열(부적)
const GearArt := preload("res://scripts/gear_art.gd")


static func gear_key(it: Dictionary) -> String:
	var base: String = it.get("base", "")
	return base if GearArt.ROWS.has(base) else it.s


static func icon_rows(k: String) -> Array:
	if GearArt.ROWS.has(k):
		return GearArt.ROWS[k]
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
## 고유 기술 한 줄(넓게) · 조합표(줄 = 부재료, 칸 = 주재료) · 패시브 3줄 × 4칸 · 조합표 밖에서 전에 배운 액티브
func _tr_slots() -> Array:
	var m: Dictionary = room.party[mi]
	var o := _origin()
	var lx := o.x + 18
	var x0 := lx + TR_HEAD
	var gw := HALF - 26 - TR_HEAD
	var offs := (m.get("acts", []) as Array).filter(func(id): return Skills.main_of(id) == "")
	# 버튼 위 여백 8픽셀과 조합표 밖 기술 자리를 먼저 빼고 두 줄짜리 칸에 높이를 나눈다.
	var grid_y := o.y + TR_GRID_Y
	var pas_rows := ceili(Skills.PAS_COST.size() / 4.0)
	var rows := Skills.SUBS.size() + pas_rows
	var available := _vs().y - FOOT_FROM_BOTTOM - 8 - grid_y
	available -= ceili(offs.size() / 4.0) * (TR_OFF_H + TR_GAP) + (rows - 2) * TR_GAP
	var heading_h := clampf(available - rows * TR_MIN_H, 25, 34)
	var cell_h := clampf(floorf((available - heading_h) / rows), TR_MIN_H, 37)
	var pas_y := grid_y + Skills.SUBS.size() * (cell_h + TR_GAP) - TR_GAP + heading_h
	var cw := (gw - TR_GAP * 2) / 3.0
	var out := [{"o": {"t": "up", "id": Skills.SIG}, "r": Rect2(x0, o.y + TR_SIG_Y, gw, 24), "kind": "sig"}]
	for j in Skills.SUBS.size():
		for k in Skills.MAINS.size():
			var id: String = Skills.GRID[Skills.SUBS[j]][k]
			out.append({"o": {"t": "up" if Skills.has(m, id) else "new", "id": id}, "kind": "act",
				"r": Rect2(x0 + k * (cw + TR_GAP), grid_y + j * (cell_h + TR_GAP), cw, cell_h)})
	var pw := (HALF - 26 - TR_GAP * 3) / 4.0
	for i in Skills.PAS_COST.size():
		out.append({"o": {"t": "pas", "id": Skills.PAS_COST[i][0]}, "kind": "pas",
			"r": Rect2(lx + (i % 4) * (pw + TR_GAP), pas_y + (i / 4) * (cell_h + TR_GAP), pw, cell_h)})
	for i in offs.size():
		out.append({"o": {"t": "up", "id": offs[i]}, "kind": "off",
			"r": Rect2(lx + (i % 4) * (pw + TR_GAP), pas_y + pas_rows * (cell_h + TR_GAP) + (i / 4) * (TR_OFF_H + TR_GAP), pw, TR_OFF_H)})
	return out


## 방향 d로 가장 가까운 칸(없으면 -1): 가는 쪽 거리 + 옆으로 어긋난 거리 ×2. 옆으로 갈 때는 위아래가 겹치는 칸만
static func tr_move(slots: Array, from: int, d: Vector2i) -> int:
	if from == 0 and d.y > 0:
		return 1   # 고유 기술 아래는 조합표 맨 왼쪽 위부터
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
	if tr_slot >= 0:
		if d.x != 0:
			tr_slot = clampi(tr_slot + d.x, 0, Skills.ACTIVE_SLOTS - 1)
		elif not e.echo:
			match e.keycode:
				KEY_ESCAPE, KEY_BACKSPACE:
					tr_slot = -1
				KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
					_confirm_binding()
		return
	if tr_up:
		if d != Vector2i.ZERO:
			var o: Dictionary = _tr_slots()[tr_sel].o
			var m: Dictionary = room.party[mi]
			if o.t != "pas" and Skills.main_of(o.id) != "":
				var action: bool = not read_only() and o.id != Skills.SIG
				if tr_ab < 0:
					if d.y > 0:
						tr_ab = 0
				elif d.x != 0:
					tr_ab = tr_ab - tr_ab % 2 + (1 if d.x > 0 else 0)
				elif d.y < 0 and tr_ab < 2 and action:
					tr_ab = -1
				elif tr_ab + d.y * 2 in range(6):
					tr_ab += d.y * 2
			msg = ""
		elif not e.echo:
			match e.keycode:
				KEY_ESCAPE, KEY_BACKSPACE:
					tr_up = false
					msg = ""
				KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
					_train_ok()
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
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_open_train_detail(slots[tr_sel].o)


func _open_train_detail(o: Dictionary, refine := false) -> void:
	tr_up = true
	tr_ab = 0
	if o.t != "pas" and Skills.main_of(o.id) != "":
		tr_ab = tree_default(room.party[mi], o.id) if refine or o.id == Skills.SIG or read_only() else -1
	msg = ""


## 기술창 칸이 켜고 끌 수 있는 것(배운 액티브: 조합표 칸 · 조합표 밖 칸)인가
static func tr_toggles(m: Dictionary, o: Dictionary) -> bool:
	return String(o.t) == "up" and String(o.id) != Skills.SIG and (m.get("acts", []) as Array).has(o.id)


func _open_binding() -> void:
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	if read_only() or not tr_toggles(m, o):
		return
	tr_up = true
	tr_ab = -1
	msg = ""
	var keys := Skills.bindings(m)
	tr_slot = keys.find(o.id)
	if tr_slot < 0:
		tr_slot = keys.find("")
	if tr_slot < 0:
		tr_slot = keys.size() if keys.size() < Skills.ACTIVE_SLOTS else 0


func _confirm_binding() -> void:
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	if read_only() or tr_slot < 0 or not tr_toggles(m, o):
		return
	var remove := Skills.bindings(m).find(o.id) == tr_slot
	if Skills.bind_slot(m, "" if remove else o.id, tr_slot):
		msg = "%s · %d번 %s" % [Skills.DEFS[o.id].name, tr_slot + 3, "장착 해제" if remove else "장착"]
		tr_slot = -1
		room._refresh_hud()


## 다음 연마의 A부터, 극의라면 실제로 배운 마지막 갈래부터 보여 준다.
static func tree_default(m: Dictionary, id: String) -> int:
	var lv := Skills.level(m, id)
	return lv * 2 if lv < 3 else (5 if Skills.up(m, id, 3) == "B" else 4)


func _train_ok() -> void:
	if read_only():
		msg = "전투 중에는 볼 수만 있다"
		return
	var m: Dictionary = room.party[mi]
	var o: Dictionary = _tr_slots()[tr_sel].o
	if o.t == "up":
		if tr_ab == -1:
			_open_binding()
			return
		var lv := Skills.level(m, o.id)
		if tr_ab / 2 != lv:
			msg = "이미 연마한 단계다" if tr_ab / 2 < lv else Skills.tier(lv + 1) + "부터 연마해야 한다"
			return
	elif o.t == "new" and tr_ab >= 0:
		msg = "기술을 먼저 배워야 한다"
		return
	var c := Skills.check(m, room.mats, o)
	if String(c.state) != "ok":
		msg = c.why
		return
	msg = ""
	_train_take(Skills.BRANCHES[tr_ab % 2] if o.t == "up" else "")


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
			msg = "%s%s 배웠다" % [nm, Bubbles.josa(nm, "을", "를")] + (" · 전투 %d번 키" % (3 + Skills.bindings(m).find(o.id)) if on else " · 상세에서 장착 가능")
		"up":
			var l: Array = Skills.up_lines(m, o.id).back()
			msg = "%s %s: %s" % [Skills.DEFS[o.id].name, Skills.tier(Skills.level(m, o.id)), l[0]]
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
		_item_icon(Vector2(lx, y + 4), gear_key(it), 2, false, it.rar)
		_gear_text(it, bold if it.rar != "m" else font, Vector2(lx + 20, y + 15), Items.label(it), 10, _rar_col(it))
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
		text(self, font, Vector2(rx, bot + 14), "착용 중인 %s: %s" % [Items.SLOT_NAME[cur_it.s], Items.label(eq) if eq != null else "없음"], 9, dim)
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


func foe_portrait(art: int) -> Texture2D:
	var key := "foe%d" % art
	if not _tex.has(key):
		_tex[key] = paletted(FightView.FoeArt.sheet(art), Rect2i((art % 8) * 64, 0, 16, 16), room)
	return _tex[key]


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
	draw_texture_rect(foe_portrait(u.art), pr, false)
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
	var water := foe_fight.water_status(u)
	if not water.is_empty():
		st.append(water)
	if u.chase > 0:
		st.append("추격 %d: 이동 +%d · 맞으면 풀린다" % [u.chase, u.chase])
	for s in st:
		text(self, bold, Vector2(o.x + 14, y + 8), s, 10, room.pcol(3))
		y += 15
	draw_caps(self, Vector2(o.x + w - 14 - caps_width(self, [["Esc", "닫기"]]), o.y + h - 38), [["Esc", "닫기"]], room)
