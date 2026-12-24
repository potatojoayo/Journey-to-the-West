class_name RoomDesign
extends "res://scripts/room.gd"
## 방 디자인 보기: 전투 없이 기호 타일과 나무로 방 하나를 채우고, 손오공 하나가 자유롭게 걸어 다닌다(그림 스타일 시안을 이어받음).
## - 방 짓기(이 장면만의 것): 방 끝 숲 띠 + 타원 숲 덩이 몇 개를 세포 자동자로 다듬어 가장자리가 매끈한 숲, 연못 하나,
##   바위는 숲 가장자리에 박힌 무리 2~3곳, 빈 땅 가운데에는 나무·바위 섬 2~4곳(싸움에서 몸을 숨기고 길을 가르는 장애물).
##   외톨이 바위는 없다. 문 안쪽 비우기·문끼리 이어짐은 room.gd와 같다. 방 밖 둘레는 숲길 빼고 빽빽한 숲
## - 숲 안쪽은 시야 밖: 열린 땅에서 한 칸 안쪽(가장자리) 나무까지만 보이고 두 칸째는 반쯤, 그 안은 어둠(꺾인 모서리도 둥글게 이어지는 어둠 막)
## - 흑풍산: 숲은 덩이째 대나무숲(대나무 네 가지)이 섞이고, 방 변 곳곳은 숲 대신 검은 바위 절벽이 막는다(이웃 방과 같은 변·같은 구간).
##   절벽(CliffArt, 모서리는 45도로 깎거나 채운 도트 윤곽): 남쪽이 열린 쪽은 세 칸 높이 솟은 바위 얼굴, 북쪽이 열린 쪽(방 땅 끝)은 아래로 내려가는 벼랑, 서·동쪽은 옆벽,
##   꼭대기는 검게 두고 어둠 막이 덮는다. 숲길이 절벽을 지나면 양옆 벽 사이 골짜기, 그 흙길에는 돌계단(위 방이 한 단 높다)
## - 빈 땅은 풀포기로 고르게 채우고, 흙길(첫 문에서 다른 문으로 가는 가장 짧은 길 + 문 밖 숲길. 이어진 흙 띠, 넓히는 칸은 물 둘레 한 칸 제외)과 석등
## - 물은 둘: 연못 가운데는 깊은 물(DEEP, 못 들어간다), 둘레 한 칸은 얕은 물(WATER, 걸어 들어간다. 밟아도 젖지 않는다)
##   깊은 물: 안을 비워 두고(검은 물) 둥글게 이어진 두 줄(바깥 3번·안쪽 2번)로 경계를 긋고, 잔물결이 점 둘 → 짧은 줄 둘 →
##   긴 줄 → 마루(가운데 흰 점) → 흐린 줄 순서로 생겼다 사라진다
##   얕은 물: 물에 잠긴 풀포기(한 단계 어두운 번호)가 비치고, 짧은 반짝임이 천천히 흘러가며, 땅과의 경계는 점선 한 줄
## - 반사: 물 아래쪽으로 두 칸 안에 물이 있는 나무·바위·석등은 위아래로 뒤집어 물 위에 한 번 더 그린다(물 모양 밖은 자르고,
##   한 줄 건너 칠하고, 줄마다 좌우로 흔들리고, 번호를 낮춰 어둡게. art/glyph/reflect.gdshader)
## - 그림은 인덱스 색(회색 8단계 = 팔레트 번호. art/glyph_kit.py → godot/art/glyph/tiles.png). 방 전체에 palette.gdshader를 씌워
##   번호를 장면 팔레트 8색으로 바꾼다: 0 바탕·1 짙은 그늘·2 그늘 쪽 색·3 빛 받는 쪽 색·4 밝은 빛·5 땅·길·6 강조·7 강조2
## - 나무는 한 칸 폭 두 칸 높이(위 칸으로 솟아 숲이 겹친다), 한 줄 건너 칠한 줄무늬, 빛 받는 왼쪽과 그늘 오른쪽이 다른 색
## - 손오공(원본 그림 art/sprites/wukong.png → art/glyph_kit.py → wukong_walk.png, 4방향 × 걷기 4장 + 서 있기 2장 + 스킬 자세 1장): 칸칸이 뛰어 다닌다.
##   서 있으면 숨쉬고(머리가 1도트 오르내림) 가끔 눈을 깜빡인다(뒷모습은 꼬리 끝을 튕긴다). 방향을 누르면 다음 칸으로
##   HOP_T초 동안 포물선으로 뛰어(가장 높을 때 LIFT도트) 칸에 내려앉는다. 꾹 누르고 있어도 칸마다 내려앉아 LAND_T초 디딘 뒤
##   다음 칸으로 뛴다. 뛰는 동안은 칸마다 발을 바꿔 든 그림, 발밑 그림자는 땅에 남아 뜬 게 보인다. 막힌 쪽을 누르면 그쪽만 본다
##   카메라가 늦게 따라간다(직접 따라가며 그림판을 늘 정수 픽셀에 세워 떨리지 않게, _follow_camera). 얕은 물에서는 발(아래 도트 4줄)이 잠기고 발밑에 물결 고리가 퍼진다. 물가에서는 물에 비친다
## - 옆 방: 문 밖 숲길 끝에서 바깥으로 누르면 화면을 밀며(젤다식) 옆 방으로. 방 자리 격자에서 이웃한 방은 같은 문을 갖고, 가 본 방은 같은 방
## - 방 지도(오른쪽 위, 도트 기호 칸): 나온 방에 종류 기호(들판은 빈칸), 할 일 남은 방은 밝게, 지금 방은 흰 테두리, 안 가 본 옆 방은 '?'
## - 탐색 어둠: 아직 안 가 본 곳은 숲 너머처럼 까맣고, 손오공 둘레(SEE_R칸, 가장자리 SEE_SOFT칸은 부드럽게)가 SEE_T초에 걸쳐 서서히 밝혀진다.
##   한 번 밝힌 곳은 그대로 밝고, 방마다 기억한다(가 본 방으로 돌아오면 밝힌 그대로. R로 다시 지은 방은 처음부터)
## 조작: 방향키·WASD 이동(나중에 누른 쪽), 마우스 휠·Z 가까이(처음)/넓게(넓게는 도트 하나가 화면 한 점), F11 전체 화면, R 이 자리 방 다시 짓기, Shift+R 이전 seed,
##   P 팔레트(산기슭 숲·달밤·요괴 굴), Y 요기 한 단계 짙게(Shift+Y 옅게), V 탐색 어둠 끄기/켜기(방을 다 보며 디자인할 때)
## - 요기(0 맑음 ~ 4 가득): 셀수록 팔레트 8색이 모두 어두워지고(밝기↓) 빛이 바래며(채도↓) 보랏빛으로 기운다. 요괴 빨강·금빛(6·7번)은
##   바래지 않고 덜 어두워져 어둠 속에서 돋보이고, 바탕(0번)은 그대로
## - 빛(요기가 있을 때): 손오공과 석등 둘레는 맑은 날 색이고 바깥으로 갈수록 요기 색. 어둠을 네 단계로 끊고 경계는 도트마다 디더로
##   섞어 옛 게임식 빛 고리가 된다(art/glyph/palette_light.gdshaderinc). 석등은 불이 켜져 따뜻한 빛무리·짙은 불꽃·일렁임·
##   날아오르는 불티(HD-2D 느낌, Glow: 더하기로 겹쳐 검은 땅에도 빛이 번진다), 손오공 둘레에는 옅고 차가운 빛무리

const GL := "res://art/glyph/"
## 팔레트 8칸: 바탕 · 짙은 그늘 · 그늘 쪽 · 빛 쪽 · 밝은 빛 · 땅·길 · 강조 · 강조2(금빛)
const PALETTES := [
	{name = "산기슭 숲", c = ["080a0b", "12302e", "2c8a86", "9bd34f", "eef3dc", "b0703a", "e24b3b", "f4c64e"]},
	{name = "달밤", c = ["08070f", "1d1840", "4a43a8", "8fb3ff", "eef0ff", "8a4fb0", "ff5a7a", "ffd36a"]},
	{name = "요괴 굴", c = ["0d0807", "351d18", "7a3a2c", "d0884a", "f6e2c8", "5a6a78", "5fd3c9", "ffe07a"]},
]
const K := 2                  # 도트 → 화면 픽셀(칸 32 = 도트 16)
const YOGI_MAX := 4
## 빈 땅 가운데 섬 모양: [자리, 칸]. 나무가 바위 앞(아래 칸)을 가리지 않게 나무는 바위 옆이나 뒤(위 칸)에만 둔다
const ISLANDS := [
	[[Vector2i(-1, 0), TREE], [Vector2i(0, 0), ROCK], [Vector2i(1, 0), TREE]],                              # 나무 사이 바위
	[[Vector2i(0, -1), TREE], [Vector2i(1, -1), TREE], [Vector2i(0, 0), ROCK]],                             # 나무 둘 앞 바위
	[[Vector2i(0, -1), TREE], [Vector2i(0, 0), ROCK], [Vector2i(1, 0), ROCK]],                              # 바위 둘 뒤 나무
	[[Vector2i(0, -1), TREE], [Vector2i(0, 0), TREE], [Vector2i(1, 0), TREE]],                              # 나무 셋 작은 숲
	[[Vector2i(-1, -1), TREE], [Vector2i(0, -1), TREE], [Vector2i(1, -1), TREE], [Vector2i(0, 0), ROCK]],   # 나무 줄 앞 바위
]
const YOGI_NAMES := ["맑음", "옅음", "짙어짐", "짙음", "가득"]
const HERO_LIGHT_R := 3.5 * 32.0   # 요기 어둠 속 손오공 둘레 밝은 반경(픽셀). 반경의 45% 안은 맑은 날 색
const LAMP_LIGHT_R := 3.2 * 32.0   # 석등 둘레 밝은 반경
const LAMP_FLAME := Vector2(0, -17)   # 석등 그림에서 불꽃 자리(발 자리 기준)
const LAMP_LIT := Rect2(Vector2(4, 5) * 16, Vector2(16, 16))     # 석등 불 켜짐(불창 금빛)
const LAMP_UNLIT := Rect2(Vector2(6, 5) * 16, Vector2(16, 16))   # 석등 불 꺼짐(불창 어둠)
const LAMP_STEP := Vector2i(6, 9)   # 길가 석등: 흙길을 따라 이만큼(사이 무작위) 걸을 때마다 하나, 길 양쪽을 번갈아
const LAMP_GAP := 5.0               # 석등끼리 이만큼 넘게 떨어진다(칸)
const LAMP_MAX := 10                # 방 하나에 석등 많아야(빛 목록 16칸 = 손오공 + 석등)
const LIGHTS_MAX := 16              # 셰이더 빛 목록 칸 수(palette_light.gdshaderinc의 lights[])
## 방 안 물건(objects.png 32×32 한 줄, art/glyph_kit.py): 방 종류마다 하나(기획서 '방 유형')
const OBJ_FRAME := {chest = 0, chest_open = 1, box = 9, box_open = 10}
const Lair := preload("res://scripts/lair.gd")
var lair: Lair
var entrance_pause := 0.0
var iris: ColorRect
var final_cleared := false
var final_claimed := false
const CaveGate := preload("res://scripts/cave_gate.gd")
const OBJ_WIDE := ["shrine"]   # 두 칸 폭(발 칸 둘을 막는다)
const FieldEvent := preload("res://scripts/field_event.gd")
const EVENTS := FieldEvent.KINDS
var story: FieldEvent
const LOOK_PEOPLE := ["merchant", "woman", "earthgod", "woodcutter", "peddler"]   # 살펴보기 Shift + 방향키가 건너뛰는 사람(물건 중)
const TOAST_T := 3.0           # 살펴보기 글이 떠 있는 시간(끝 0.5초에 사라진다)
const NO_CELL := Vector2i(-999, -999)
const CHEST_JITTER := 3.0       # 궤짝 자리: 흙길에서 가장 먼 곳을 고르되 이 걸음 안의 차이는 무작위로
const YOGI_TINT := Color(0.72, 0.66, 1.0)   # 요기 빛깔: 곱하면 빨강·초록이 줄고 파랑이 남아 보랏빛 어둠이 된다
const ZOOMS := [1.0, 0.5]     # 0.5면 방 전체가 거의 다 보이고 도트 하나가 화면 한 점
const WEAR_FREQ := 0.09      # 흙길 닳은 정도 노이즈(귀퉁이 단위)
const WEAR_CUT := [0.28, -0.1]   # 이보다 크면 많이 다닌 곳(0), 그다음 보통(1), 나머지 옅은 곳(2)
const DEEP := 4               # 깊은 물(못 들어간다). room.gd의 FLOOR·TREE·WATER·ROCK 다음 값
const CLIFF := 5              # 절벽(못 지나간다). 숲 띠 일부를 바꾼 것
const CLIFF_EDGE := 45        # 이웃한 두 방 사이 변 가운데 절벽이 설 몫(%). 변 하나로 정해 양쪽 방이 같은 절벽을 갖는다
const CLIFF_IN := 3           # 절벽이 방 안으로 들어오는 깊이(칸, 방 가장자리에서). 이 안의 숲만 절벽으로 바뀐다
const REED_SWAY := 0.75      # 물가 갈대가 평소 살랑이는 크기(누움 도트. 반올림해 그림을 고르니 가끔 한 도트씩 눕는다)
const FLOWER_SWAY := 0.7     # 들꽃이 평소 살랑이는 크기(갈대보다 살짝)
const BAMBOO_FREQ := 0.08     # 대나무숲 덩이 노이즈
const BAMBOO_CUT := -0.05     # 노이즈가 이보다 크면 그 숲 칸은 대나무(숲의 절반쯤)
## 대나무 여덟 가지를 고르는 비율(칸 해시 0~19 → 그림 번호). 숲 깊이로 나눈다:
##  - 맨 앞(열린 땅과 맞닿은 깊이 1 칸, 빛을 받는다): 밝은 앞 대가 있는 것만 — 앞뒤 두 대 4 · 큰 잎 덩이 3 · 성긴 셋 3 · 어린 대 3 ·
##    기운 대 3 · 붙은 두 대 4. 어두운 색뿐인 것(우거진 꼭대기·뒤쪽 어두운 대)은 빛 받는 자리에서 그늘처럼 보여 어색하다
##  - 안쪽(깊이 2부터, 어둠 막이 덮기 시작한다): 차분한 것(우거진 꼭대기 5 · 뒤쪽 어두운 대 6)을 많이, 나머지를 조금씩 섞어
##    빽빽해도 어지럽지 않게
const BAMBOO_FRONT := [0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 6, 6, 6, 6]
const BAMBOO_BACK := [0, 0, 1, 2, 2, 3, 4, 5, 5, 5, 5, 5, 6, 6, 7, 7, 7, 7, 7, 7]
const CLIFF_FACE := 3         # 절벽 얼굴 높이(칸). 남쪽이 열린 절벽 칸부터 위로 이만큼이 솟은 얼굴, 그 뒤는 꼭대기(검고 어둠 막이 덮는다)
const CLIFF_DROP := 2         # 벼랑 얼굴 높이(칸). 북쪽이 열린 절벽 칸(방 땅 끝 아래)부터 아래로 이만큼 내려가다 어둠으로 사라진다
const HOP_T := 0.12           # 한 칸 뛰는 시간(초)
const LAND_T := 0.05          # 꾹 누르고 있을 때 칸마다 디디는 시간(초). 한 칸에 HOP_T + LAND_T → 초당 6칸쯤
const LIFT := 3               # 뛸 때 가장 높이 뜨는 높이(도트). 포물선이라 1·2·3·3·2·1로 오르내린다
const STAND_UP := 2           # 캐릭터(손오공·요괴)를 발 자리(칸 아래 끝)에서 이만큼(도트) 올려 그린다: 발이 칸 끝이 아니라 칸 안쪽을 디딘다.
							  # 그림자·물결·물에 비친 그림도 같이 올린다. y 정렬은 그대로 발 자리(칸 아래 끝)로 한다
const IDLE_DELAY := 0.4       # 멈추고 이만큼 지나면 숨쉬기 시작
const BREATH := 0.6           # 숨 한 번(들이쉼·내쉼) 반 주기(초)
const BLINK_EVERY := 3.7      # 눈 깜빡임 주기(초)
const BLINK_T := 0.12         # 눈 감은 시간
const ROW_BREATH := 4         # 손오공 그림 행: 숨 내쉼
const ROW_BLINK := 5          # 눈 깜빡임(뒷모습은 꼬리 튕김)
const ROW_THRUST := 6         # 스킬 자세: 두 손으로 여의봉을 보는 쪽으로 내민다(전투 찌르기·늘어나라 여의봉!)
const DIRS := [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]   # facing 번호 순서(그림 열)
const DIR_ACTIONS := ["ui_down", "ui_up", "ui_left", "ui_right"]
const DIR_KEYS := [KEY_S, KEY_W, KEY_A, KEY_D]
const CAM_SPEED := 8.0        # 손오공 카메라가 따라가는 빠르기(Camera2D 부드럽게 따라가기와 같은 식: 남은 거리 × 빠르기 × delta)
const SLIDE_T := 0.6          # 옆 방으로 넘어갈 때 화면을 미는 시간(초)
const OPP := [1, 0, 3, 2]     # 마주 보는 문(D4 순서: 오른쪽 ↔ 왼쪽, 아래 ↔ 위)
const DG := 15                # 던전 격자(DG×DG, 시작방 (0, 0)이 가운데)
const MAIN := 12              # 시작방에서 보스방까지 가장 짧게 가도 지나는 방 수(줄기)
const SIDE_MIN := 6           # 곁가지 방 수
const SIDE_MAX := 10
const GATHER_MAIN := 4        # 본길 세 방마다 앞 두 방 중 하나
const GATHER_SIDE := 4        # 곁가지 네 방
const DOOR_REACH := 0.7       # 방 짓기: 첫 문에서 걸어서 닿아야 하는 빈 땅 몫(문 하나인 방이 문 앞에서 갇히지 않게)
const GATHER_PATH_FIRST := 100.0   # 채집물 자리 점수: 흙길에서 2~4칸이면 더한다(지형 점수보다 늘 앞선다)
const GATHER_OBJ := {"seal": "비석", "feather": "새 둥지", "leaf": "파초 포기", "fang": "뱀 해골"}
const GATHER_LINE := {"seal": "비석에 부적이 붙어 있다", "feather": "둥지에 깃털이 떨어져 있다", "leaf": "파초잎을 딸 수 있다", "fang": "해골에 독니가 남아 있다"}
const VIS_ROOM := 1           # 그림 층(visibility_layer): 방 그림. 넘어갈 때 찍는 화면은 이것만 담는다
const VIS_HERO := 2           # 손오공(화면에서 감추지 않고 찍은 화면에서만 뺀다)
const VIS_SUN := 4            # 햇빛(넘어갈 때 찍는 화면에 방 그림과 함께 담는다)
const VIS_FOG := 8            # 숲 안쪽 어둠 막·탐색 어둠(넘어가는 동안 옛 방 것을 따로 남긴다)
const FOG_SUB := 4            # 숲 어둠 막: 칸 하나를 이만큼씩 쪼개 그린다
const FOG_BLUR := 8           # 빈 땅 표시를 흐리는 상자 흐림 반경(쪼갠 칸). 가로·세로 세 번씩 → 가우스에 가깝게(칸의 2쯤).
							  # 넓을수록 숲이 꺾인 모서리가 둥글어진다
const FOG_SEE := [0.1, 0.4]   # 흐린 빈 땅 값이 이보다 작으면 다 어둡고, 클수록 밝아져 이 위로는 다 보인다
							  # (곧은 숲 가장자리에서 가장자리 나무 0 · 두 칸째 0.5쯤 · 세 칸째부터 1)
const FOG_HIDE := 0.99        # 나무가 선 칸과 그 위 칸이 모두 이만큼 어두우면 그 나무는 그리지 않는다
const FOG_DIST := [0.9, 2.1]  # 빈 땅에서 실제 거리(칸)로 정한 어둠: 이 안은 밝고 이 밖은 다 어둡다(가장자리 나무 0 · 두 칸째 0.5 · 세 칸째 1)
const SEE_R := 4.0            # 탐색 어둠: 손오공 둘레 이 반경(칸) 안은 다 밝힌다
const SEE_SOFT := 1.5         # 그 바깥 이만큼(칸)은 점점 옅게 밝힌다(부드러운 가장자리)
const SEE_T := 0.6            # 까만 곳이 다 밝혀지는 데 걸리는 시간(초)

var pal_i := 0
var mat: ShaderMaterial
var dirt := {}                # 칸 → 흙길
var wear_nz := FastNoiseLite.new()   # 흙길 닳은 정도(path_wear)
var depth := {}               # 숲 칸 → 열린 땅에서 몇 칸 안쪽인가(1 = 가장자리)
var pond := {}                # 칸 → 물(얕은 물과 깊은 물 모두)
var stairs := {}              # 칸 → 돌계단(양옆이 절벽인 골짜기 숲길: 아래 방과 위 방의 높이 차를 잇는다)
var cliff := {}               # 칸 → 절벽이 선 변(D4 번호). 아래 변(2)은 방보다 낮은 낭떠러지, 나머지는 방보다 높은 땅. 둘레 절벽 칸은 border_trees에서 뺀다
var bamboo_nz := FastNoiseLite.new()   # 대나무숲 덩이
var refl_mat: ShaderMaterial  # 반사 셰이더(팔레트는 방과 같이 바꾼다)
var xray_mat: ShaderMaterial  # 손오공 앞을 가리는 그림용 팔레트(손오공 둘레만 반투명). 팔레트는 방과 같이 바꾼다
var glyph_at := {}            # 칸 → 위 칸으로 솟는 기호(나무·대나무·바위, 16×32). 손오공을 가리는지 볼 때 쓴다
var xray_on := {}             # 지금 반투명으로 바꿔 둔 기호
var refl_root: Node2D         # 반사 그림(땅 위, 물가 선 아래)
var water_top: Node           # 물가 선·잔물결·반짝임 중 맨 앞(반사를 그 아래에 끼운다)
var extras := 0               # 나무·바위 말고 놓은 소품 수(갈대·석등)
var wk_sprite: Sprite2D       # 손오공 그림(칸 그림을 region으로 고른다)
var wk_refl: Sprite2D         # 물에 비친 손오공
var wk_wade: Node2D           # 얕은 물 발밑 물결 고리
var wk_light: Glow            # 손오공 둘레 옅은 빛무리(요기가 있을 때)
var wk_shadow: Node2D         # 발밑 그림자(뛰어도 땅에 남는다)
var facing := 0               # 0 아래 · 1 위 · 2 왼 · 3 오른(그림 열)
var step_row := 0             # 걷기 그림 행
var pose_row := -1            # 0 이상이면 서 있는 동안 숨쉬기·깜빡임 대신 이 행(전투 스킬 자세)
var wading := false
var hop_from := Vector2.ZERO  # 뛰기 시작한 자리(발 자리). 가는 칸은 player_cell
var hop_t := -1.0             # 뛰는 중이면 0~1, 서 있으면 -1
var land_t := 0.0             # 내려앉은 뒤 다음 칸으로 뛰기까지 남은 시간
var hop_n := 0                # 몇 번째 뛰기인가(칸마다 드는 발을 바꾼다)
var lift := 0.0               # 지금 뜬 높이(도트)
var idle_t := 0.0             # 서 있은 시간(서 있기 숨쉬기·깜빡임)
var held: Array[Vector2i] = []   # 누르고 있는 방향(나중에 누른 것이 끝)
var queued := Vector2i.ZERO      # 뛰는 동안 새로 누른 방향: 짧게 눌렀다 놓아도 다음 칸으로 간다
var yogi := 0                 # 요기 단계(0 ~ YOGI_MAX)
var lamps: Array[Glow] = []   # 석등 빛무리(불꽃 자리)
var lantern_cells := {}       # 석등 칸(못 지나간다)
var obj_cells := {}           # 방 안 물건 칸 → 종류(못 지나간다. 부딪히면 살펴본다, 궤짝은 앞에서 Space로 연다)
var obj_sprite: Sprite2D      # 이 방 물건 그림(없으면 null)
var room_event := {}          # 사건방 자리 → 사건(EVENTS 하나, 방마다 다르다)
var touched := NO_CELL        # 방향키를 누른 채 부딪힌 물건 칸(한 번 누름에 한 번만 살펴본다)
var toast: Label              # 전투 조작 안내
var banner: Label             # 장소명과 챕터 결과
var banner_left := 0.0
var bubbles: Bubbles          # 캐릭터 머리 위 말풍선
var toast_t := 0.0
var lantern_sprites: Array[Sprite2D] = []   # 석등 그림(불 켜짐·꺼짐을 바꾼다)
var tall := {}                # 긴풀 칸 → 모양(0·1). 지나갈 수 있다
var sun: Node2D               # 낮 햇빛(빛줄기·먼지·눈부심). 요기가 짙어지면 사라진다
var tall_sprites := {}        # 긴풀 칸 → 그림(TallGrass)
var interaction_light: Node2D
var light_tex: GradientTexture2D   # 빛무리 그림(가운데 흰빛 → 가장자리 투명, 부드럽게)
var flash_lights: Array = []       # 잠깐 켜지는 빛(전투 타격 섬광, FightView.Shine이 매 프레임 채운다): Vector4(x, y, 반경, 세기)
var room_pos := Vector2i.ZERO   # 세계 격자에서 이 방 자리(옆 방은 문 쪽으로 한 칸)
var chest_levels := {}          # 첫 방문 때 정한 방별 보물상자 레벨
var visited := {}               # 가 본 방 자리(방 지도에 칸으로 남는다)
var elite_kinds := {}           # 정예 방 자리 → 처음 마주친 정예 종류
var room_type := {}             # 방 자리 → 종류(start 시작방 · field 들판 · treasure 보물 · merchant 상인 · rest 쉼터 · event 사건 · elite 정예 · boss 보스). 없으면 들판
var room_todo := {}             # 할 일이 남은 방(상자를 못 찾았다·정예를 못 잡았다·사건을 지나쳤다): 지도에서 밝게, 아니면 흐리게
var room_lair := {}             # 방 → {site, prize, cleared, claimed, chest_taken, choices}. 두 보상을 모두 받으면 room_todo에서 지운다
const LAIR_SITES := [
	["늑대굴", "능허자", "바위 틈에 늑대 졸개·늑대 요괴·늑대 궁수가 있다."],
	["뱀굴", "백의수사", "물가에 독사·늑대 졸개·늑대 궁수가 있다."],
	["관음원 지하 보물고", "금지장로", "잿불 요괴·바위 요괴·곰 문지기가 있다. 장로는 불 위에서 회복한다."],
]
const LAIR_HINTS := {
	"wis": "안쪽에서 선단을 굽는 향기가 난다.",
	"spring": "맑은 샘물이 흐르는 소리가 들린다.",
	"forge": "쇠를 달구는 화로의 열기가 느껴진다.",
}
const LOOT_LEFT := "아직 챙길게 남아있군..."
const LAIR_XP := 60
const LAIR_COINS := 15
var room_met := {}              # 정예와 한 번이라도 싸운 방(그 전에는 들판처럼 보인다)
var icon_known := {}            # 정체가 드러난 방(지도에 기호): 방 물건이 밝혀지거나, 물건 없는 방은 빈 땅을 FOUND_EMPTY 넘게 밝히면. 보스방은 들어설 때(시작방은 늘 안다: RoomMap.look)
const LOOK_EDGE := 2.5         # 살펴보기: 커서가 화면 가장자리 이만큼(칸) 안으로 오면 카메라가 민다
const FOUND_EMPTY := 0.75       # 물건 없는 방(들판·싸우기 전 정예)은 걸을 수 있는 칸의 이 몫을 밝히면 '눈에 띄는 것 없음'으로 확정
const EMPTY_LINES := [   # 빈 방으로 확정될 때 손오공 말풍선(하나를 무작위로)
	"화안금정으로 훑어봐도… 텅 빈 방이군.",
	"쳇, 허탕이다. 다음 방으로!",
	"요괴 냄새도, 보물 냄새도 없다.",
	"개미 새끼 한 마리 없군.",
	"여의봉 휘두를 일도 없겠네.",
]


## 빈 방 말풍선 줄 하나(EMPTY_LINES에서 무작위)
static func empty_line() -> Array:
	return [[EMPTY_LINES[randi() % EMPTY_LINES.size()]], "", 4]
var floor_fi := PackedInt32Array()   # 이 방 걸을 수 있는 칸마다 탐색 어둠 반 칸 번호(칸 가운데)
var boss_pos := Vector2i.ZERO   # 보스방 자리(줄기 끝). 바로 옆 방에 들어서면 지도에 뜬다
var links := {}                 # 문이 난 변(_edge_key). 던전 밖이나 이어지지 않은 변에는 문이 없다
var room_dist := {}             # 던전 방 자리 → 시작방에서 문을 따라 몇 방
var boss_seen := false
var room_map: Control           # 화면 오른쪽 위 작은 지도(RoomMap, 두 배 도트, 지금 방 둘레 5×3칸)
var full_map: Control           # M으로 펴는 전체 지도(가 본 방 모두, 화면 가운데, 두 배 도트)
const MAP_SCALE := 2            # 지도 도트 하나 = 화면 픽셀 둘(기호가 또렷하게)
const FULL_MAP_SCALE := 4       # 전체 지도 도트 하나 = 화면 픽셀 넷
const FULL_MAP_FILL := Vector2(0.9, 0.85)   # 전체 지도 판이 덮는 화면 몫
const MAP_SCROLL := 6.0         # 전체 지도를 방향키로 미는 빠르기(방/초)
const HUD_MARGIN := 6           # HUD·작은 지도와 화면 가장자리 사이(픽셀)
const HUD_ALPHA := 0.8          # HUD(파티·요기) 불투명도: 칸 없이 그림만 반투명하게, 둘레에 부드러운 그늘
const WINS_PER_STAGE := 4       # 챕터 전체에서 전투 네 번을 이기면 다음 무리부터 한 단계 상승
const LAST_STAGE := YOGI_MAX + 1  # 5단계까지 보상과 숲 색이 바뀐다. 이후 폭주 단계는 무리 크기만 키운다
const CHAR_HP := {wukong = 30, bajie = 28, wujing = 30, sanzang = 20}   # 처음 최대 체력(M6 프로토타입)
const XP_FIRST := 30            # 첫 레벨업(Lv 1 → 2) 경험치. 그다음은 XP_LEVEL + XP_GROW × (Lv - 1)
const XP_LEVEL := 100
const XP_GROW := 25
var party: Array = []           # 파티(맨 앞이 손오공, 넷까지). 캐릭터마다 {id, lv, hp, max(레벨로 오른 바탕 최대 체력, 장비 몫은 Items.max_hp), xp,
								# buffs: {효과: 남은 전투}, eq: 부위별 장비 또는 null}. 레벨은 캐릭터마다 따로
var coins := 0                  # 엽전(파티 전체)
var mats := {}                  # 재료 주머니(파티 공용, 소지품 칸을 안 쓴다): 재료 id → 개수(Skills.MAINS 주재료 · SUBS 부재료). 기술창(K)에서 깨달음과 함께 쓴다
var bag: Array = []             # 장비 주머니(파티 공용, Items.BAG_N칸)
var items := {}                 # 소모품 → 개수(모두 Items.ITEM_N개까지)
var unseen_items: Array = []   # 주머니를 연 뒤 얻은 장비(원본 참조)와 소모품(종류별로 한 개당 한 줄)
var new_items: int:
	get:
		return unseen_items.size()
var ground_loot := {}           # 땅에 떨어진 장비: 방 자리 → {칸: 아이템 또는 재료 {mat: id}}. 전투에서 요괴가 떨어뜨리고, 밟으면 줍는다(안 주우면 그 방에 남는다)
var loot_nodes := {}            # 지금 방의 떨어진 장비 그림: 칸 → LootArt
var shops := {}                 # 상인방 자리 → 남은 물건(처음 말을 걸 때 정한다)
var box_open := {}              # 연 작은 함: Vector3i(방 x, 방 y, 칸 번호)
var box_sprites := {}           # 이 방 작은 함 칸 → 그림(못 지나간다. 앞에서 Space로 연다)
var main_path: Array = []       # 줄기 방 자리(시작방 다음부터 보스방 앞까지 MAIN개, 차례대로)
var gather_at := {}             # 채집물이 있는 방 자리 → 부재료(seal 비석 · feather 새 둥지 · leaf 파초 포기 · fang 뱀 해골). 던전마다 여덟 방
var gathered := {}              # 채집한 방(그 자리는 다시 생기지 않는다)
var gather_sprites := {}        # 이 방 채집물 칸 → 그림(못 지나간다. 앞에서 Space로 줍는다)
var loot_rng := RandomNumberGenerator.new()   # 장비·작은 함 굴리기
var ui: PartyUI                 # 화면 가운데 창(주머니·캐릭터 창 · 장비 고르기 · 상인 · 요괴 정보)
var look: LookMode              # 살펴보기(Tab) 중이면 커서
var party_hud: Control          # 왼쪽 아래 파티 HUD(HudArt): 엽전, 캐릭터마다 얼굴·Lv·체력·경험치·효과
var yogi_hud: Control           # 작은 지도 아래 챕터 승수와 요기 단계
const PASSAGE_DEPTH := 3
var fight_passages := {}  # 전투 중 문 밖 칸 → FLOOR 또는 길 끝을 막는 TREE·ROCK
var fight_mats := {}         # 전투 중 실제 주운 재료와 굴 처치 보상
var fight_gains: Array = []  # 전투 중 주운 장비

var starting_fight := false     # 전투를 여는 중(판을 밝히는 동안, fight_view가 생기기 전)
var bag_btn: HudButton          # 오른쪽 아래 구석 주머니 버튼: 주머니 + 새 아이템 뱃지, 그 밑에 I 키. 누르면 주머니 창
var train_btn: HudButton        # 그 왼쪽 기술 버튼: 두루마리 + 지금 배울 수 있는 수(금빛 뱃지), 그 밑에 K 키. 누르면 기술창
var char_btn: HudButton         # 그 왼쪽 캐릭터 버튼: 사람, 그 밑에 C 키. 누르면 캐릭터 창
var look_btn: HudButton         # 그 왼쪽 살펴보기 버튼: 칸 모서리, 그 밑에 Tab 키. 누르면 살펴보기

var room_seeds := {}            # 방 자리 → seed(가 본 방은 같은 방으로 돌아온다. R로 다시 지으면 그 자리 방이 바뀐다)
const NORTH := 3
const GATE_DEPTH := 3
var temple_link := false
var monk_chats := preload("res://scripts/monk_chats.gd").new()
var descending := false
var world_seed := 0             # 던전(방 배치·방 종류)과 방 seed를 정하는 seed. N으로 새로 뽑는다
@export var dungeon_seed := -1  # 정해 두면 그 던전(첫 방은 room_seed 그대로). -1이면 켤 때마다 무작위(첫 방 seed = 던전 seed)
var sliding := false            # 옆 방으로 넘어가는 중(조작을 받지 않는다)
var slide_cam: Camera2D         # 넘어가는 동안 쓰는 카메라(한계 없이 옛 화면 자리 → 새 방 화면 자리)
var slide_from := Vector2.ZERO
var slide_to := Vector2.ZERO
var slide_t := 0.0
var slide_skip := 0
var slide_dir := Vector2i.ZERO
var shot: TextureRect           # 넘어가기 직전 화면(방 아래 층에 깔고 나가는 쪽으로 밀어낸다)
var slide_fog: Node2D           # 넘어가는 동안 남겨 둔 옛 방 어둠 막
var fog_a := PackedFloat32Array()   # 숲 어둠 막 투명도(칸을 FOG_SUB로 쪼갠 점마다, 방 + 둘레 숲). 나무를 그릴지도 이것으로 정한다
var fog_w := 0
var unseen: Sprite2D            # 탐색 어둠(어둠 막의 자식, 반 칸마다 한 점)
var fow_w := 0                  # 탐색 어둠 그림 크기(반 칸 단위: 방 + 둘레 숲)
var fow_h := 0
var fow_goal := PackedFloat32Array()   # 반 칸마다 가야 할 어둠(1 까망 ~ 0 밝힘). 줄기만 한다
var fow_now := PackedFloat32Array()    # 지금 어둠(goal로 SEE_T초에 걸쳐 내려간다)
var fow_img: Image
var fow_tex: ImageTexture
var fading := {}                # 아직 밝혀지는 중인 반 칸 번호
var explored := {}              # Vector3i(방 자리 x, y, seed) → 그 방에서 밝힌 것(fow_goal)
var fow_on := true              # V로 끄면 탐색 어둠을 감춘다(밝힌 기록은 계속)
var zoom_i := 0
var cam_pos := Vector2.ZERO     # 손오공 카메라가 부드럽게 따라가는 자리(소수). 실제 카메라는 이걸 한계로 자르고 그림판이 정수 픽셀에 서게 맞춘 자리


static func cell_hash(x: int, y: int, salt: int) -> int:
	var n := (x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)
	n = (n ^ (n >> 13)) * 1274126177
	return absi(n ^ (n >> 16))


static func ix(i: int, a := 1.0) -> Color:
	var v := i / 7.0
	return Color(v, v, v, a)


func _init() -> void:
	UiFont.apply()   # 게임 글꼴(갈무리9 픽셀 10px)을 테마 기본 글꼴로: 창 · HUD를 만들기 전에


func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = load(GL + "palette.gdshader")
	material = mat
	refl_mat = ShaderMaterial.new()
	refl_mat.shader = load(GL + "reflect.gdshader")
	refl_mat.set_shader_parameter("px", float(K))
	xray_mat = ShaderMaterial.new()
	xray_mat.shader = mat.shader
	xray_mat.set_shader_parameter("xray", true)
	get_tree().node_added.connect(_inherit_palette)
	light_tex = GradientTexture2D.new()
	light_tex.width = 256
	light_tex.height = 256
	light_tex.fill = GradientTexture2D.FILL_RADIAL
	light_tex.fill_from = Vector2(0.5, 0.5)
	light_tex.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()   # 빛이 가운데서 빠르게 줄고 가장자리로 길게 번진다
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	for st in [[0.15, 0.62], [0.35, 0.3], [0.6, 0.1], [0.8, 0.03]]:
		g.add_point(st[0], Color(1, 1, 1, st[1]))
	light_tex.gradient = g
	_build_hud()
	if dungeon_seed < 0:
		room_seed = randi() % 100000
		world_seed = room_seed
	else:
		world_seed = dungeon_seed
	gen_dungeon(world_seed)
	doors = _field_doors()
	if party.is_empty():
		_start_party()
	room_seeds[room_pos] = room_seed
	visited[room_pos] = true
	super()               # room.gd: 방 짓기 → 그림 데이터 → 땅 → 나무·바위 → (손오공 대신) 카메라
	_place_lanterns()
	_place_room_object()
	_place_boxes()
	_place_gather()
	_index_floor()
	_apply_palette()
	set_zoom(0)   # 가까이 보기로 시작(Z로 넓게)
	enc_rng.randomize()
	loot_rng.randomize()
	if temple_link:
		_start_mountain()
	else:
		_enc_plan(doors[1] if doors.size() > 1 else doors[0], player_cell)


## 방 아래 그림은 모두 방의 팔레트 셰이더를 물려받는다(화면 위 글은 CanvasLayer라 빠진다)
func _inherit_palette(n: Node) -> void:
	if n is CanvasItem and is_ancestor_of(n) and (n as CanvasItem).get_canvas_layer_node() == null and (n as CanvasItem).material == null:
		(n as CanvasItem).use_parent_material = true


func pcol(i: int) -> Color:
	return Color(PALETTES[pal_i].c[i])


## 요기를 입힌 팔레트 i번 색(a = 요기/YOGI_MAX): 회색 쪽으로 35%·a 바래고 → 요기 빛깔을 곱하고 → 밝기 60%·a 줄인다.
## 강조(6·7번: 요괴 빨강·금빛)는 바래지도 물들지도 않고 25%·a만 어두워져 어둠 속에서 돋보인다. 바탕(0번)은 그대로
func ycol(i: int) -> Color:
	var c := pcol(i)
	var a := float(yogi) / YOGI_MAX
	if i == 0 or a == 0.0:
		return c
	if i >= 6:
		return Color(c.r, c.g, c.b) * (1.0 - 0.25 * a)
	var g := c.get_luminance()
	var d := c.lerp(Color(g, g, g), 0.35 * a) * Color.WHITE.lerp(YOGI_TINT, a)
	var k := 1.0 - 0.6 * a
	return Color(d.r * k, d.g * k, d.b * k)


## 팔레트를 셰이더에 넣는다: c = 맑은 날 색, d = 요기 색(빛 반경 밖). 빛무리는 요기가 있을 때만(석등에 불이 켜진다)
func _apply_palette() -> void:
	for i in 8:
		for m in [mat, refl_mat, xray_mat]:
			m.set_shader_parameter("c%d" % i, pcol(i))
			m.set_shader_parameter("d%d" % i, ycol(i))
	RenderingServer.set_default_clear_color(ycol(0))
	var a := float(yogi) / YOGI_MAX
	for l in lamps:
		l.visible = a > 0.0
		l.strength = 0.6 + 0.4 * a
	if sun != null:   # 햇빛: 맑으면 가득, 요기 1이면 반, 2부터는 없다
		var st := clampf(1.0 - a * 2.0, 0.0, 1.0)
		sun.visible = st > 0.0
		(sun.material as ShaderMaterial).set_shader_parameter("strength", st)
	for s in lantern_sprites:   # 요기가 있으면 불을 켠다(불창 금빛), 맑으면 꺼진 석등(불창 어둠)
		s.region_rect = LAMP_LIT if a > 0.0 else LAMP_UNLIT
		if s.has_meta("refl"):
			(s.get_meta("refl") as Sprite2D).region_rect = s.region_rect
	if wk_light != null:
		wk_light.visible = a > 0.0
		wk_light.strength = 0.5 * a
	_update_lights()
	_refresh_hud()


## 빛 반경(손오공·석등)을 셰이더에 넣는다. 요기가 없으면 빛도 없다(어둠이 없으니). 손오공이 움직이니 매 프레임
func _update_lights() -> void:
	var ls := PackedVector4Array()
	if yogi > 0 and player != null:
		ls.append(Vector4(player.global_position.x, player.global_position.y - 14.0, HERO_LIGHT_R, 1.0))
		for l in lamps:
			ls.append(Vector4(l.global_position.x, l.global_position.y, LAMP_LIGHT_R, 1.0))
		for e in flash_lights:
			ls.append(e)
	var n := mini(ls.size(), LIGHTS_MAX)
	ls.resize(LIGHTS_MAX)
	for m in [mat, refl_mat, xray_mat]:
		m.set_shader_parameter("lights", ls)
		m.set_shader_parameter("light_count", n)


func _process(delta: float) -> void:
	if iris.visible:
		return
	if lair != null:
		_lair_camera()
	elif slide_cam != null:
		_slide_step(delta)
	else:
		_follow_camera(delta)
	_update_xray()
	if full_map != null and full_map.visible:   # 전체 지도: 방향키(WASD)로 민다, 두 키면 대각선
		var v := Vector2.ZERO
		for i in 4:
			if Input.is_action_pressed(DIR_ACTIONS[i]) or Input.is_key_pressed(DIR_KEYS[i]):
				v += Vector2(DIRS[i])
		scroll_full_map(v, delta)
	if lair == null:
		_reveal(delta)
	if banner_left > 0.0:
		banner_left = maxf(0.0, banner_left - delta)
		banner.modulate.a = minf(1.0, banner_left / 0.4)
		banner.visible = banner_left > 0.0 and not full_map.visible and not ui_blocking()
	if toast_t > 0.0:
		toast_t -= delta
		toast.add_theme_color_override("font_color", pcol(4))
		toast.modulate.a = clampf(toast_t / 0.5, 0.0, 1.0)
		toast.visible = toast_t > 0.0
	if yogi > 0:
		_update_lights()
	swing_t = maxf(0.0, swing_t - delta)


func set_yogi(n: int) -> void:
	yogi = clampi(n, 0, YOGI_MAX)
	_apply_palette()


func cycle_palette() -> void:
	pal_i = (pal_i + 1) % PALETTES.size()
	_apply_palette()


# ---------- 다시 짓기 ----------
## 같은 자리에서 다른 방(seed)으로 다시 짓는다
func regenerate(seed_: int) -> void:
	fight_passages.clear()
	bubbles.dismiss()
	hunt_arts.fill(null)  # 이전 방 그림은 아래에서 world와 함께 지운다
	if hunt_cells.has(room_pos) and room_seeds.get(room_pos) != seed_:
		hunt_cells[room_pos] = _fresh_cells()  # R로 지형을 바꾸면 새 길 밖에서 다시 고른다
	room_seed = seed_
	room_seeds[room_pos] = seed_
	for c in get_children():
		if not (c is CanvasLayer) and c != slide_cam:
			remove_child(c)
			c.queue_free()
	t = PackedByteArray()
	dark.clear()
	water.clear()
	border_trees.clear()
	dirt.clear()
	pond.clear()
	cliff.clear()
	stairs.clear()
	lamps.clear()
	lantern_cells.clear()
	lantern_sprites.clear()
	tall_sprites.clear()
	obj_cells.clear()
	obj_sprite = null
	box_sprites.clear()
	gather_sprites.clear()
	touched = NO_CELL
	glyph_at.clear()
	xray_on.clear()
	rng.seed = room_seed
	_gen_room()
	_build_visual_data()
	_build_ground()
	_build_props()
	_spawn_player(door_in(doors[1] if doors.size() > 1 else doors[0]))
	_place_lanterns()
	_place_room_object()
	_place_boxes()
	_place_gather()
	_index_floor()
	_restore_hunt()
	_apply_palette()
	set_zoom(zoom_i)
	_enc_plan(doors[1] if doors.size() > 1 else doors[0], player_cell)


# ---------- 방 짓기(방 디자인용) ----------
## 방 끝 숲 띠 + 타원 숲 덩이 3~5개 → 세포 자동자로 다듬기(이웃 8칸 중 숲 5칸 이상이면 숲, 2칸 이하면 빈 땅) → 연못 →
## 바위 무리(숲 가장자리에 박힌다, _place_outcrops) → 빈 땅 가운데 나무·바위 섬(_place_islands) → 문 안쪽 비우기 →
## 문끼리 이어지고 빈 땅이 넉넉하고 문에서 빈 땅의 DOOR_REACH 넘게 걸어서 닿는지 확인
func _gen_room() -> void:
	var nz := FastNoiseLite.new()
	nz.frequency = 0.18
	for tries in 400:
		nz.seed = rng.randi()
		t.resize(MW * MH)
		t.fill(FLOOR)
		for y in MH:
			for x in MW:
				var d := mini(mini(x, y), mini(MW - 1 - x, MH - 1 - y))
				if 1.7 - d * 0.75 + nz.get_noise_2d(x, y) * 0.6 > 0.5:
					_put(Vector2i(x, y), TREE)
		for k in rng.randi_range(3, 5):
			var c := Vector2(rng.randf_range(4, MW - 5), rng.randf_range(3, MH - 4))
			var r := Vector2(rng.randf_range(2.0, 5.0), rng.randf_range(1.5, 3.2))
			for y in MH:
				for x in MW:
					var q := Vector2((x - c.x) / r.x, (y - c.y) / r.y)
					if q.length_squared() <= 1.0 + nz.get_noise_2d(x * 2.0, y * 2.0) * 0.5:
						_put(Vector2i(x, y), TREE)
		_smooth_trees(2)
		if rng.randf() < 0.75:
			for attempt in 40:
				var c := Vector2(rng.randf_range(6, MW - 7), rng.randf_range(4, MH - 5))
				if at(Vector2i(c)) != FLOOR or doors.any(func(dd): return Vector2(door_in(dd)).distance_to(c) < 7.0):
					continue
				var r := Vector2(rng.randf_range(2.6, 4.4), rng.randf_range(1.9, 2.9))
				for y in MH:
					for x in MW:
						var q := Vector2((x + 0.5 - c.x) / r.x, (y + 0.5 - c.y) / r.y)
						if q.length_squared() <= 1.0 + nz.get_noise_2d(x * 3.0, y * 3.0) * 0.2 and at(Vector2i(x, y)) == FLOOR:
							_put(Vector2i(x, y), WATER)
				_smooth_water(2)
				_deepen()
				break
		_place_outcrops()
		_place_islands()
		for d in doors:
			var p := door_in(d)
			for i in 3:
				var c: Vector2i = p - D4[d] * i
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						_put(c + Vector2i(dx, dy), FLOOR)
		var open := 0
		for v in t:
			open += 1 if v == FLOOR else 0
		if _doors_connected() and open >= MW * MH * 0.45 and _door_floor() >= open * DOOR_REACH:
			return


## 첫 문에서 걸어서 닿는 방 안 빈 땅 칸 수. 문이 하나인 막다른 방은 _doors_connected가 늘 맞으니,
## 들어서자마자 나무에 갇힌 방(문 앞 몇 칸만 닿는다)을 이것으로 거른다
func _door_floor() -> int:
	var start := door_in(doors[0])
	var seen := {start: true}
	var q: Array[Vector2i] = [start]
	var n := 0
	while not q.is_empty():
		var c: Vector2i = q.pop_back()
		if in_map(c) and at(c) == FLOOR:
			n += 1
		for d in D4:
			var nb: Vector2i = c + d
			if not seen.has(nb) and walkable(nb):
				seen[nb] = true
				q.append(nb)
	return n


## 연못 물가 다듬기: 상하좌우에 물이 하나 이하인 물 칸은 땅으로(삐죽 나온 칸), 셋 이상인 빈 땅은 물로(파인 칸)
## 바위 무리 2~3곳(무리마다 2~4칸): 빈 땅과 맞닿은 숲 가장자리 나무 칸에서 시작해 가장자리를 따라 옆 칸으로 번진다.
## 나무 자리를 바위가 차지하니 숲이 바위를 감싼 듯 보이고 빈 땅은 줄지 않는다. 문 다섯 칸 안은 피한다
func _place_outcrops() -> void:
	var edge: Array[Vector2i] = []
	for y in range(1, MH - 1):
		for x in range(1, MW - 1):
			var p := Vector2i(x, y)
			if at(p) == TREE and D4.any(func(dd): return at(p + dd) == FLOOR) and doors.all(func(dd): return Vector2(door_in(dd)).distance_to(Vector2(p)) >= 5.0):
				edge.append(p)
	for k in rng.randi_range(2, 3):
		if edge.is_empty():
			return
		var group: Array[Vector2i] = [edge[rng.randi_range(0, edge.size() - 1)]]
		for n in rng.randi_range(1, 3):
			var nb: Array[Vector2i] = []
			for g in group:
				for dd in D4:
					if edge.has(g + dd) and not group.has(g + dd):
						nb.append(g + dd)
			if nb.is_empty():
				break
			group.append(nb[rng.randi_range(0, nb.size() - 1)])
		for g in group:
			_put(g, ROCK)
			edge.erase(g)


## 빈 땅 가운데 섬 2~4곳: 둘레 5×5가 모두 빈 땅인 자리(숲·물·다른 섬과 떨어진 곳, 문 다섯 칸 밖)에 ISLANDS 모양 하나.
## 섬끼리는 다섯 칸 넘게 띄운다. 숲 다듬기·바위 무리 다음에 놓아 섬이 지워지거나 바위로 바뀌지 않는다
func _place_islands() -> void:
	var spots: Array[Vector2i] = []
	for y in range(3, MH - 3):
		for x in range(3, MW - 3):
			var c := Vector2i(x, y)
			if doors.any(func(d): return Vector2(door_in(d)).distance_to(Vector2(c)) < 6.5):   # 섬 칸(가운데 ±1)도 문 다섯 칸 밖
				continue
			var clear := true
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					clear = clear and at(c + Vector2i(dx, dy)) == FLOOR
			if clear:
				spots.append(c)
	var placed: Array[Vector2i] = []
	for k in rng.randi_range(2, 4):
		spots = spots.filter(func(s): return placed.all(func(o): return maxi(absi(o.x - s.x), absi(o.y - s.y)) >= 5))
		if spots.is_empty():
			return
		var c: Vector2i = spots[rng.randi_range(0, spots.size() - 1)]
		placed.append(c)
		for part in ISLANDS[rng.randi_range(0, ISLANDS.size() - 1)]:
			_put(c + part[0], part[1])


func _smooth_water(times: int) -> void:
	for n in times:
		var next := t.duplicate()
		for y in MH:
			for x in MW:
				var p := Vector2i(x, y)
				var c := 0
				for d in D4:
					c += 1 if at(p + d) == WATER else 0
				if at(p) == WATER and c <= 1:
					next[y * MW + x] = FLOOR
				elif at(p) == FLOOR and c >= 3:
					next[y * MW + x] = WATER
		t = next


## 연못 가운데를 깊은 물로: 이웃 8칸이 모두 물인 물 칸(둘레 한 칸은 얕은 물로 남는다)
func _deepen() -> void:
	var next := t.duplicate()
	for y in MH:
		for x in MW:
			var p := Vector2i(x, y)
			if at(p) != WATER:
				continue
			var all := true
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var v := at(p + Vector2i(dx, dy))
					if v != WATER and v != DEEP:
						all = false
			if all:
				next[y * MW + x] = DEEP
	t = next


## 숲을 세포 자동자로 다듬는다(물·바위는 그대로). 방 밖은 숲으로 친다
func _smooth_trees(times: int) -> void:
	for n in times:
		var next := t.duplicate()
		for y in MH:
			for x in MW:
				var p := Vector2i(x, y)
				if at(p) == WATER or at(p) == ROCK or at(p) == DEEP:
					continue
				var c := 0
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if (dx != 0 or dy != 0) and at(p + Vector2i(dx, dy)) == TREE:
							c += 1
				if c >= 5:
					next[y * MW + x] = TREE
				elif c <= 2:
					next[y * MW + x] = FLOOR
		t = next


# ---------- 그림 데이터: 둘레 숲, 물, 흙길, 숲 깊이 ----------
func _build_visual_data() -> void:
	super()
	border_trees.clear()   # 방 밖 둘레는 숲길만 빼고 빽빽한 숲(안쪽은 어차피 시야 밖)
	for y in range(-BORDER, MH + BORDER):
		for x in range(-BORDER, MW + BORDER):
			var p := Vector2i(x, y)
			if not in_map(p) and not _corridor(p):
				border_trees.append(p)
	_place_cliffs()
	bamboo_nz.seed = room_seed + 91
	bamboo_nz.frequency = BAMBOO_FREQ
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == WATER or at(Vector2i(x, y)) == DEEP:
				pond[Vector2i(x, y)] = true
	var a := door_in(doors[0])
	var path := {}
	for d in doors:
		for c in _floor_path(a, door_in(d)):
			path[c] = true
		for i in BORDER + 1:   # 문에서 바깥 숲길로 이어진다
			path[door_at(d) + D4[d] * i] = true
	wear_nz.seed = room_seed + 13
	wear_nz.frequency = WEAR_FREQ
	var nz := FastNoiseLite.new()
	nz.seed = room_seed + 11
	nz.frequency = 0.25
	var wide := {}
	for c in path:
		dirt[c] = true
		for d in D4:
			var n: Vector2i = c + d
			if not path.has(n) and nz.get_noise_2d(n.x, n.y) > 0.4:   # 길은 한 칸, 가끔 옆으로 한 칸 넓다
				wide[n] = true
	for c in dirt.keys():
		if not _dirt_ok(c, true):   # 길 자체는 물가로밖에 못 가면 물가도 지난다(끊기면 길이 이어져 보이지 않는다)
			dirt.erase(c)
	# 넓은 곳은 물가 한 칸(갈대 자리)을 피하고, 길을 따라 두 칸 이상 이어지거나 굽은 곳 안쪽을 채울 때만(흙길 이웃 둘 이상).
	# 한 칸만 삐죽 나오면 막다른 갈래처럼 보인다. 빠진 칸 때문에 이웃이 모자라게 된 칸도 다시 뺀다
	for c in wide.keys():
		if not _dirt_ok(c):
			wide.erase(c)
	var changed := true
	while changed:
		changed = false
		for c in wide.keys():
			if D4.filter(func(d): return dirt.has(c + d) or wide.has(c + d)).size() < 2:
				wide.erase(c)
				changed = true
	for c in wide:
		dirt[c] = true
	_place_stairs()
	_place_tall_grass()
	_build_depth()


## 긴풀 덩이: 노이즈가 높은 빈 땅을 덩이째(빈 땅의 열에 한두 칸쯤). 흙길·물가 한 칸(갈대 자리)·문 세 칸 안은 뺀다
func _place_tall_grass() -> void:
	tall.clear()
	var nz := FastNoiseLite.new()
	nz.seed = room_seed + 77
	nz.frequency = 0.14
	for y in MH:
		for x in MW:
			var c := Vector2i(x, y)
			if at(c) != FLOOR or dirt.has(c) or stairs.has(c) or near_water(c) or doors.any(func(d): return Vector2(door_in(d)).distance_to(Vector2(c)) < 3.0):
				continue
			if nz.get_noise_2d(x, y) > 0.28:
				tall[c] = cell_hash(x, y, room_seed + 31) % 2


## 절벽: 방 네 변 가운데 절벽이 선 변(edge_cliff)마다, 그 변 쪽 둘레 숲과 방 가장자리 CLIFF_IN칸 안의 숲을 절벽으로 바꾼다.
## 변을 따라 edge_cliff가 정한 구간(lo~hi)만. 나무 자리만 바뀌니 걸을 수 있는 땅·문 숲길은 그대로(숲길은 절벽 사이 골짜기가 된다)
func _place_cliffs() -> void:
	for d in 4:
		var seg := edge_cliff(room_pos, d)
		if seg.x < 0.0:
			continue
		for y in range(-BORDER, MH + BORDER):
			for x in range(-BORDER, MW + BORDER):
				var p := Vector2i(x, y)
				var inward: int = [MW - 1 - x, x, MH - 1 - y, y][d]   # 그 변에서 방 안쪽으로 몇 칸(밖이면 음수)
				if inward > CLIFF_IN:
					continue
				var t := clampf(((y if d <= 1 else x) + 0.5) / float(MH if d <= 1 else MW), 0.0, 1.0)
				if t < seg.x or t > seg.y:
					continue
				if cliff.has(p):
					cliff[p] = d   # 두 변이 겹치는 모서리: 나중 변(아래 2 · 위 3)이 정한다
				elif in_map(p) and at(p) == TREE:
					_put(p, CLIFF)
					cliff[p] = d
				elif not in_map(p) and border_trees.has(p):
					border_trees.erase(p)
					cliff[p] = d
	_narrow_gorges()
	_thicken_cliffs()


## 계단 골짜기는 좁게: 위·아래 변 절벽이 문 자리까지 덮으면 그 문 숲길(다섯 칸)의 양 끝 한 칸씩을 절벽으로(세 칸 골짜기).
## 걸을 수도 없다(walkable). 이웃 방은 같은 변·같은 구간이라 같이 좁아져 넘어갈 때 어긋나지 않는다
func _narrow_gorges() -> void:
	for d in [2, 3]:
		if not doors.has(d) or not gorge_door(d):
			continue
		for i in range(1, BORDER + 1):
			var c: Vector2i = door_at(d) + D4[d] * i
			for sx in [-2, 2]:
				cliff[c + Vector2i(sx, 0)] = d


## 위·아래 문 d의 숲길이 절벽 사이 골짜기인가(그 변 절벽 구간이 문 자리를 덮는다)
func gorge_door(d: int) -> bool:
	var seg := edge_cliff(room_pos, d)
	var t := (door_at(d).x + 0.5) / float(MW)
	return seg.x >= 0.0 and t >= seg.x and t <= seg.y


## 절벽을 두껍게: 띠가 얇으면 얼굴이 낮게 서고 바로 뒤에 숲 나무가 같은 높이로 서서, 높은 땅이 아니라 평지에 벽만 세운 듯 보인다.
## 솟은 얼굴 밑단(남쪽이 열린 절벽 칸)부터 위로 얼굴 CLIFF_FACE칸 + 꼭대기 두 칸, 벼랑 맨 위(북쪽이 열린 절벽 칸)부터 아래로
## CLIFF_DROP칸 + 세 칸 안의 나무를 절벽으로 바꾼다(열린 땅을 만나면 멈춘다. 나무 자리만 바뀌니 걸을 땅은 그대로).
## 꼭대기 윗면과 낭떠러지 아래는 그리지 않고(검정) 어둠 막이 덮으니, 그 너머 숲은 어둠 속에 묻혀 보이지 않는다
func _thicken_cliffs() -> void:
	var grow := {}
	for c in cliff:
		var reach := []
		if not cliff.has(c + Vector2i.DOWN) and c.y + 1 < MH + BORDER:
			reach.append([Vector2i.UP, CLIFF_FACE + 2])
		if not cliff.has(c + Vector2i.UP) and c.y - 1 >= -BORDER and not _tree_cell(c + Vector2i.UP):
			reach.append([Vector2i.DOWN, CLIFF_DROP + 4])
		for r in reach:
			for k in range(1, r[1]):
				var q: Vector2i = c + r[0] * k
				if cliff.has(q) or grow.has(q):
					continue
				if not _tree_cell(q):
					break
				grow[q] = cliff[c]
	for q in grow:
		if in_map(q):
			_put(q, CLIFF)
		else:
			border_trees.erase(q)
		cliff[q] = grow[q]


## 숲 나무 칸인가(방 안 나무 또는 둘레 숲, 판 안만)
func _tree_cell(q: Vector2i) -> bool:
	if q.x < -BORDER or q.y < -BORDER or q.x >= MW + BORDER or q.y >= MH + BORDER:
		return false
	return at(q) == TREE if in_map(q) else border_trees.has(q)


## 방 자리 a의 d쪽 변에 절벽이 서는가: 서면 변을 따라 (시작, 끝) 몫(0~1), 아니면 (-1, -1). 문처럼 변 하나로 정해 이웃 방과 같다
func edge_cliff(a: Vector2i, d: int) -> Vector2:
	var b: Vector2i = a + D4[d]
	var lo: Vector2i = a if d == 0 or d == 2 else b
	var h := cell_hash(lo.x, lo.y, world_seed * 2 + 7 + (0 if d <= 1 else 1))
	if h % 100 >= CLIFF_EDGE:
		return Vector2(-1, -1)
	var start := 0.0 if (h / 100) % 3 == 0 else ((h / 300) % 40) / 100.0   # 셋에 하나는 변 처음부터
	var end := 1.0 if (h / 7) % 3 == 0 else minf(1.0, start + 0.45 + ((h / 13000) % 50) / 100.0)
	return Vector2(start, end)


## 돌계단: 양옆(서·동)이 절벽인 골짜기의 열린 칸. 위·아래 변 절벽은 아래 방에서는 솟은 벽, 위 방에서는 내려다보는 벼랑이라
## 두 방 사이에 높이 차가 있다. 그 사이를 지나는 골짜기 숲길에 계단을 그려 '여기서 오르내린다'가 보이게 한다.
## 골짜기(_narrow_gorges로 세 칸) 바닥 전체에 깐다: 위·아래 문 숲길이나 그 문 앞 방 가장자리(CLIFF_IN칸 안, 문 두 칸 옆까지)의 열린 칸 가운데,
## 옆으로 다섯 칸 안에서 처음 만나는 막힌 칸이 양쪽 모두 절벽인 것(숲·물 등이면 아니다). 방 안 절벽 틈에는 깔지 않는다.
## 한 덩이로: 숲길 끝(바깥)에서 방 쪽으로 줄마다 문 가운데 칸부터 옆으로 이어진 칸만, 가운데 칸이 안 되는 줄에서 멈춘다
## (방 가장자리 넓은 땅에서 멀리 절벽 둘을 보고 따로 떨어진 계단 칸이 생기지 않게)
func _place_stairs() -> void:
	for d in [2, 3]:
		if not doors.has(d) or not gorge_door(d):
			continue
		var a := door_at(d)
		for i in range(BORDER, -CLIFF_IN - 1, -1):
			var c: Vector2i = a + D4[d] * i
			if not _stair_ok(c):
				break
			stairs[c] = true
			for dx in [-1, 1]:
				for k in range(1, 3):
					var p: Vector2i = c + Vector2i(dx * k, 0)
					if not _stair_ok(p):
						break
					stairs[p] = true


## 계단을 깔 수 있는 칸: 열린 칸(절벽·나무·막힌 땅 아님)이고 옆으로 처음 만나는 막힌 칸이 양쪽 모두 절벽
func _stair_ok(p: Vector2i) -> bool:
	if cliff.has(p) or is_tree(p) or (in_map(p) and at(p) != FLOOR) or (not in_map(p) and not walkable(p)):
		return false
	return _cliff_side(p, -1) and _cliff_side(p, 1)


func _cliff_side(p: Vector2i, dx: int) -> bool:
	for k in range(1, 6):
		var q := p + Vector2i(dx * k, 0)
		if cliff.has(q):
			return true
		if is_tree(q) or (in_map(q) and at(q) != FLOOR):
			return false
	return false


## 절벽 칸이 얼굴 맨 아래에서 몇 칸 위인가: 바로 아래(남쪽)가 절벽이 아니면 0. CLIFF_FACE 칸까지만 센다
func cliff_k(p: Vector2i) -> int:
	var k := 0
	while k < CLIFF_FACE and (cliff.has(p + Vector2i.DOWN * (k + 1)) or p.y + k + 1 >= MH + BORDER):
		k += 1
	return k


## 절벽 칸이 벼랑 맨 위(바로 위가 열린 칸)에서 몇 칸 아래인가. CLIFF_DROP 칸까지만 센다(판 밖 위는 절벽이 이어진다고 본다)
func cliff_k_up(p: Vector2i) -> int:
	var k := 0
	while k < CLIFF_DROP and (cliff.has(p + Vector2i.UP * (k + 1)) or p.y - k - 1 < -BORDER):
		k += 1
	return k


## 절벽 얼굴이 보이는 칸인가: 솟은 얼굴(남쪽이 열린 쪽) 또는 벼랑 얼굴(북쪽이 열린 쪽). 아니면 꼭대기(시야를 가린다)
func cliff_face(p: Vector2i) -> bool:
	return cliff.has(p) and (cliff_k(p) < CLIFF_FACE or cliff_k_up(p) < CLIFF_DROP)


## 시야를 가리는가(어둠 막): 숲과 절벽 꼭대기. 절벽 얼굴은 열린 땅처럼 다 보이고 그 뒤 꼭대기부터 어두워진다
func blocks_view(p: Vector2i) -> bool:
	if cliff.has(p):
		return not cliff_face(p)
	return is_tree(p)


## 보스방 바로 옆 방에 들어서면 그 문이 붉은 봉인 문이 되고 지도에 보스방이 뜬다
func _check_boss() -> void:
	for d in doors_at(room_pos):
		if room_pos + D4[d] == boss_pos:
			boss_seen = true


## 방보다 높은 절벽 땅인가(위·옆 변). 아래 변 절벽은 방보다 낮은 낭떠러지
func cliff_high(p: Vector2i) -> bool:
	return cliff.has(p) and cliff[p] != 2


## 대나무숲 덩이인가(그 칸의 나무를 대나무로 그린다)
func is_bamboo(p: Vector2i) -> bool:
	return bamboo_nz.get_noise_2d(p.x, p.y) > BAMBOO_CUT


func is_tree(p: Vector2i) -> bool:
	if in_map(p):
		return at(p) == TREE
	return border_trees.has(p) or p.x < -BORDER or p.y < -BORDER or p.x >= MW + BORDER or p.y >= MH + BORDER


## 숲 깊이: 열린 땅(숲이 아닌 칸)과 8방향으로 맞닿은 숲이 1, 그 안쪽으로 한 칸씩 +1
func _build_depth() -> void:
	depth.clear()
	var q: Array[Vector2i] = []
	for y in range(-BORDER, MH + BORDER):
		for x in range(-BORDER, MW + BORDER):
			var p := Vector2i(x, y)
			if not is_tree(p):
				continue
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if not depth.has(p) and not is_tree(p + Vector2i(dx, dy)):
						depth[p] = 1
						q.append(p)
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n: Vector2i = c + Vector2i(dx, dy)
				if is_tree(n) and not depth.has(n) and n.x >= -BORDER and n.y >= -BORDER and n.x < MW + BORDER and n.y < MH + BORDER:
					depth[n] = depth[c] + 1
					q.append(n)


## 흙길 귀퉁이(반 칸)의 닳은 정도: 0 많이 다닌 곳(넓고 짙음) · 1 보통 · 2 풀이 덮어 가늘고 옅은 곳(path.png 줄).
## 귀퉁이 단위 노이즈라 몇 칸에 걸쳐 굵어졌다 가늘어졌다 한다. 문 두 칸 안은 늘 많이 다닌 곳(어디로 나가는지 잘 보이게)
func path_wear(p: Vector2i, qx: int, qy: int) -> int:
	if doors.any(func(d): return Vector2(door_at(d)).distance_to(Vector2(p)) <= 2.5):
		return 0
	var n := wear_nz.get_noise_2d(p.x * 2 + qx, p.y * 2 + qy)
	return 0 if n > WEAR_CUT[0] else (1 if n > WEAR_CUT[1] else 2)


func near_water(c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if pond.has(c + Vector2i(dx, dy)):
				return true
	return false


func _dirt_ok(c: Vector2i, shore_ok := false) -> bool:
	if not shore_ok and near_water(c):
		return false
	return at(c) == FLOOR if in_map(c) else not border_trees.has(c) and not cliff.has(c)


## 빈 땅으로 가장 짧은 길(물가 한 칸은 되도록 피한다). 없으면 걸을 수 있는 칸으로
func _floor_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	for strict in [true, false]:
		var prev := {a: a}
		var q: Array[Vector2i] = [a]
		while not q.is_empty():
			var c: Vector2i = q.pop_front()
			if c == b:
				var out: Array[Vector2i] = []
				while c != a:
					out.append(c)
					c = prev[c]
				out.append(a)
				return out
			for d in D4:
				var n: Vector2i = c + d
				if prev.has(n) or not walkable(n):
					continue
				if strict and (at(n) != FLOOR or near_water(n)):
					continue
				prev[n] = c
				q.append(n)
	return []


# ---------- 땅·나무·석등 ----------
func _build_ground() -> void:
	var g := GlyphGround.new()
	g.room = self
	g.tex = load(GL + "tiles.png")
	g.path_tex = load(GL + "path.png")
	add_child(g)
	var ca := CliffArt.new()
	ca.room = self
	add_child(ca)
	_build_water()


# ---------- 물: 깊은 물(두 줄 경계·검은 물·잔물결) + 얕은 물(점선 물가·잠긴 풀·반짝임) ----------
## 물 칸을 도트(칸 하나 = 도트 16) 마스크로 펴서 세 번 흐린 뒤 0.5로 자르면 볼록한 모서리는 둥글게 깎이고 오목한 곳은 메워진다.
## 물 전체 마스크의 가장자리는 점선(2번, 얕은 물과 땅의 경계), 깊은 물 마스크의 가장자리는 바깥 선(3번)·한 겹 안쪽 선(2번)이고
## 그 안은 검게 채운다. 깊은 물 안쪽 도트는 잔물결 자리. 물 전체 마스크는 반사를 자르는 데도 쓴다
var mask_tex: ImageTexture
var mask_rect := Rect2()


func _build_water() -> void:
	water_top = null
	mask_tex = null
	if pond.is_empty():
		return
	var lo := Vector2i(MW, MH)
	var hi := Vector2i(-1, -1)
	for c in pond:
		lo = lo.min(c)
		hi = hi.max(c)
	lo -= Vector2i.ONE
	hi += Vector2i.ONE
	var w := (hi.x - lo.x + 1) * 16
	var h := (hi.y - lo.y + 1) * 16
	var all := _water_mask(lo, w, h, func(c): return pond.has(c))
	var deep := _water_mask(lo, w, h, func(c): return at(c) == DEEP)
	var in_all := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < w and y < h and all[y * w + x] >= 0.5
	var in_deep := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < w and y < h and deep[y * w + x] >= 0.5
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var fill := Image.create(w, h, false, Image.FORMAT_RGBA8)   # 깊은 물 안 검정(반사 아래에 깐다)
	var mask := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var edge := {}
	for y in h:
		for x in w:
			if in_all.call(x, y):
				mask.set_pixel(x, y, Color(1, 1, 1, 1))
				if (not in_all.call(x - 1, y) or not in_all.call(x + 1, y) or not in_all.call(x, y - 1) or not in_all.call(x, y + 1)) and (x + y) % 2 == 0:
					img.set_pixel(x, y, ix(2))   # 얕은 물가: 점선
			if in_deep.call(x, y) and (not in_deep.call(x - 1, y) or not in_deep.call(x + 1, y) or not in_deep.call(x, y - 1) or not in_deep.call(x, y + 1)):
				edge[Vector2i(x, y)] = true
				img.set_pixel(x, y, ix(3))
	var spots: Array[Vector2] = []
	for y in h:
		for x in w:
			if not in_deep.call(x, y) or edge.has(Vector2i(x, y)):
				continue
			if edge.has(Vector2i(x - 1, y)) or edge.has(Vector2i(x + 1, y)) or edge.has(Vector2i(x, y - 1)) or edge.has(Vector2i(x, y + 1)):
				img.set_pixel(x, y, ix(2))
			else:
				fill.set_pixel(x, y, ix(0))   # 깊은 물 안은 검게(잠긴 풀이 비치지 않는다)
				if deep[y * w + x] >= 0.999 and x % 3 == 0 and y % 3 == 0:
					spots.append((Vector2(lo * 16) + Vector2(x, y)) * K)
	mask_tex = ImageTexture.create_from_image(mask)
	mask_rect = Rect2(Vector2(lo) * CS, Vector2(w, h) * K)
	var deep_fill := Sprite2D.new()
	deep_fill.name = "DeepFill"
	deep_fill.texture = ImageTexture.create_from_image(fill)
	deep_fill.centered = false
	deep_fill.position = Vector2(lo) * CS
	deep_fill.scale = Vector2(K, K)
	add_child(deep_fill)
	var shore := Sprite2D.new()
	shore.name = "Shore"
	shore.texture = ImageTexture.create_from_image(img)
	shore.centered = false
	shore.position = Vector2(lo) * CS
	shore.scale = Vector2(K, K)
	add_child(shore)
	water_top = shore
	var sh := Shimmer.new()
	sh.name = "Shimmer"
	for c in pond:
		if at(c) == WATER:
			sh.cells.append(c)
	sh.seed_ = room_seed
	add_child(sh)
	if not spots.is_empty():
		var rip := Ripples.new()
		rip.name = "Ripples"
		rip.spots = spots
		rip.count = clampi(spots.size() / 6, 2, 12)
		rip.seed_ = room_seed
		add_child(rip)


## 칸 판정으로 도트 마스크를 만들고 세 번 흐린다(0.5 넘으면 물)
func _water_mask(lo: Vector2i, w: int, h: int, is_water: Callable) -> PackedFloat32Array:
	var m := PackedFloat32Array()
	m.resize(w * h)
	for y in h:
		for x in w:
			m[y * w + x] = 1.0 if is_water.call(lo + Vector2i(x / 16, y / 16)) else 0.0
	for k in 3:   # 세 번 흐리면 모서리가 둥근 호에 가까워진다
		m = _box_blur(m, w, h, 4)
	return m


## 가로·세로 상자 흐림(반지름 r, 바깥은 0)
static func _box_blur(m: PackedFloat32Array, w: int, h: int, r: int) -> PackedFloat32Array:
	var tmp := PackedFloat32Array()
	tmp.resize(w * h)
	var n := float(r * 2 + 1)
	for y in h:
		for x in w:
			var acc := 0.0
			for k in range(-r, r + 1):
				var xx := x + k
				if xx >= 0 and xx < w:
					acc += m[y * w + xx]
			tmp[y * w + x] = acc / n
	var out := PackedFloat32Array()
	out.resize(w * h)
	for y in h:
		for x in w:
			var acc := 0.0
			for k in range(-r, r + 1):
				var yy := y + k
				if yy >= 0 and yy < h:
					acc += tmp[yy * w + x]
			out[y * w + x] = acc / n
	return out


func _glyph(region: Rect2, at_cell: Vector2i, offset := Vector2(-8, -15)) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(GL + "tiles.png")
	s.centered = false
	s.region_enabled = true
	s.region_rect = region
	s.scale = Vector2(K, K)
	s.offset = offset
	s.position = foot(at_cell)
	world.add_child(s)
	_reflect(s, at_cell)
	if region.size.y > 16:
		glyph_at[at_cell] = s
	return s


## 물 아래쪽 두 칸 안에 물이 있으면 이 그림을 위아래로 뒤집어 발 자리를 축으로 물 위에 그린다(물 모양 밖은 셰이더가 자른다)
func _reflect(s: Sprite2D, at_cell: Vector2i) -> void:
	if mask_tex == null or refl_root == null:
		return
	if not (pond.has(at_cell + Vector2i.DOWN) or pond.has(at_cell + Vector2i.DOWN * 2)):
		return
	var r := Sprite2D.new()
	r.material = refl_mat
	r.texture = s.texture
	r.centered = false
	r.region_enabled = true
	r.region_rect = s.region_rect
	r.scale = s.scale
	r.flip_v = true
	r.offset = Vector2(s.offset.x, -(s.offset.y + s.region_rect.size.y))   # 발 줄을 축으로 아래로 뒤집힌다
	r.position = s.position
	refl_root.add_child(r)
	s.set_meta("refl", r)   # 그림을 바꾸면(석등 불) 반사도 같이 바꾼다


func _tree_region(p: Vector2i) -> Rect2:
	var h := cell_hash(p.x, p.y, room_seed + 5) % 20
	if is_bamboo(p):
		var pick: Array = BAMBOO_FRONT if depth.get(p, 1) <= 1 else BAMBOO_BACK
		return Rect2(pick[h] * 16, 16, 16, 32)
	var v := 0 if h < 12 else (1 if h < 16 else (3 if h < 19 else 2))
	return Rect2(v * 16, 48, 16, 32)


func _build_props() -> void:
	refl_root = null
	refl_mat.set_shader_parameter("enabled", mask_tex != null)
	if mask_tex != null:
		refl_mat.set_shader_parameter("water_mask", mask_tex)
		refl_mat.set_shader_parameter("mask_origin", mask_rect.position)
		refl_mat.set_shader_parameter("mask_size", mask_rect.size)
		refl_root = Node2D.new()
		refl_root.name = "Reflections"
		add_child(refl_root)
		move_child(refl_root, water_top.get_index())   # 물가 선·잔물결 아래, 땅 위
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	if _at_temple_road():
		var gate := preload("res://scripts/temple_gate.gd").new()
		gate.position = foot(_gate_cell())
		gate.scale = Vector2(K, K)
		gate.material = CanvasItemMaterial.new()
		gate.halo = light_tex
		world.add_child(gate)
	loot_nodes.clear()
	_sync_loot()
	extras = 0
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 7 + 1
	var cells: Array[Vector2i] = border_trees.duplicate()
	for y in MH:
		for x in MW:
			if at(Vector2i(x, y)) == TREE or at(Vector2i(x, y)) == ROCK:
				cells.append(Vector2i(x, y))
	_calc_fog()
	for p in cells:
		if in_map(p) and at(p) == ROCK:
			# 큰 바위(16×32, 손오공보다 높게 솟아 위 칸으로 조금 넘어온다): 큰 바위 하나가 대부분, 가끔 바위 둘 무더기
			_glyph(Rect2(Vector2(4 if pr.randf() < 0.65 else 5, 3) * 16, Vector2(16, 32)), p, Vector2(-8, -31))
			continue
		if tree_hidden(p):
			continue   # 시야 밖(어둠 막이 다 덮는다)
		# 나무(16×32, 위 칸으로 솟는다)는 칸에 맞춰 줄 세운다: 큰 전나무가 대부분, 중간·잎나무·작은 둘이 가끔.
		# 빛이 늘 왼쪽에서 오므로 좌우는 뒤집지 않는다. 낮은 덤불 그림은 쓰지 않는다(못 지나가는 칸인데 넘어갈 수 있어 보여서)
		_glyph(_tree_region(p), p, Vector2(-8, -31))
	for c in tall:
		var g := TallGrass.new()
		g.texture = load(GL + "tall_grass.png")
		g.centered = false
		g.region_enabled = true
		g.scale = Vector2(K, K)
		g.offset = Vector2(-8, -15.5)
		g.position = foot(c) + Vector2(0, 1)   # 같은 칸에 선 손오공보다 한 줄 앞: 다리·허리를 풀잎이 가린다
		g.variant = tall[c]
		g.cell = c
		world.add_child(g)
		tall_sprites[c] = g
		extras += 1
	_place_reeds()
	_place_flowers()
	_build_fog()
	_build_sun()
	interaction_light = preload("res://scripts/interaction_light.gd").new(self)
	add_child(interaction_light)


## 낮 햇빛: 방과 둘레 숲을 덮는 사각형 하나에 sunlight.gdshader(더하기). 숲 어둠 막(z 5) 아래, 나무·손오공 위(z 4)
func _build_sun() -> void:
	var m := ShaderMaterial.new()
	m.shader = load(GL + "sunlight.gdshader")
	var span := Vector2(MW + BORDER * 2, MH + BORDER * 2) * CS
	m.set_shader_parameter("px", float(K))
	m.set_shader_parameter("origin", Vector2(room_pos) * span)   # 빛줄기 무늬를 세계 자리로: 옆 방과 이음매 없이 이어진다
	sun = SunRect.new()
	sun.material = m   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다
	sun.rect = Rect2(Vector2(-BORDER, -BORDER) * CS, span)
	sun.z_index = 4
	sun.visibility_layer = VIS_SUN
	add_child(sun)


## 물가 갈대: 물과 맞닿은 빈 땅(흙길 아님)의 절반쯤. 걸음은 막지 않는 꾸밈이고, 물 위로 반사가 진다.
## 긴풀과 같은 움직임(TallGrass, reeds.png 일곱 장): 평소에도 살랑이고(sway), 바람이 지나가면 눕고, 손오공이 들어가면
## 들어온 쪽으로 밀려 흔들리다 서 있는 동안 갈라지고, 떠나면 가는 쪽으로 끌려갔다 선다. 갈대는 손오공보다 한 줄 앞에 그려
## 들어가면 갈대 사이에 선다(가는 줄기라 손오공이 비쳐 보인다)
func _place_reeds() -> void:
	for y in MH:
		for x in MW:
			var p := Vector2i(x, y)
			if at(p) != FLOOR or dirt.has(p) or not D4.any(func(d): return pond.has(p + d)):
				continue
			if cell_hash(x, y, room_seed + 21) % 10 < 5:
				var g := TallGrass.new()
				g.texture = load(GL + "reeds.png")
				g.centered = false
				g.region_enabled = true
				g.region_rect = Rect2(32, 0, 16, 16)   # 선 것(반사가 이 그림으로 시작한다)
				g.scale = Vector2(K, K)
				g.offset = Vector2(-8, -16)
				g.position = foot(p) + Vector2(0, 1)   # 같은 칸에 선 손오공보다 한 줄 앞: 들어가면 갈대 사이에 선다(긴풀과 같다)
				g.cell = p
				g.sway = REED_SWAY
				g.splashy = false
				world.add_child(g)
				_reflect(g, p)
				tall_sprites[p] = g
				extras += 1


## 들꽃: 빈 땅(흙길·긴풀·갈대 칸 아님) 스물셋에 하나꼴. 갈대와 같은 움직임(TallGrass, flowers.png 일곱 장)으로 평소 살짝 살랑이고
## (FLOWER_SWAY), 바람이 지나가면 눕고, 손오공이 밟으면 들어온 쪽으로 밀렸다가 서 있는 동안 내려앉는다. 손오공 뒤에 그린다(발 줄 그대로)
func _place_flowers() -> void:
	for y in MH:
		for x in MW:
			var p := Vector2i(x, y)
			if at(p) != FLOOR or dirt.has(p) or stairs.has(p) or tall.has(p) or tall_sprites.has(p) or cell_hash(x, y, room_seed) % 23 != 0:
				continue
			var g := TallGrass.new()
			g.texture = load(GL + "flowers.png")
			g.centered = false
			g.region_enabled = true
			g.region_rect = Rect2(32, 0, 16, 16)
			g.scale = Vector2(K, K)
			g.offset = Vector2(-8, -15)
			g.position = foot(p)
			g.cell = p
			g.sway = FLOWER_SWAY
			g.splashy = false
			world.add_child(g)
			_reflect(g, p)
			tall_sprites[p] = g
			extras += 1


## 어둠 막: 칸을 FOG_SUB×FOG_SUB로 쪼개 빈 땅(나무가 아닌 칸)에서 멀수록 어둡게 덮는다. 두 가지로 재서 밝은 쪽을 쓴다
##  - 넓게 흐린 빈 땅(빈 땅 1·숲 0을 상자 흐림 가로·세로 세 번씩 → 가우스에 가깝게, FOG_SEE): 숲이 빈 땅 쪽으로 볼록하게 꺾인
##    모서리는 양쪽 빈 땅의 빛을 함께 받아 둥글게 밝아진다
##  - 빈 땅까지 실제 거리(유클리드 거리 변환, FOG_DIST): 빈 땅이 숲 쪽으로 볼록한 모서리 둘레는 둥근 띠로 보이고,
##    숲 속으로 오목하게 들어간 작은 빈 땅도 늘 밝다(넓게 흐린 값만 쓰면 어두워진다)
## 그래서 숲 가장자리 나무만 보이고 안쪽은 어둠이며, 칸 계단도 직각 모서리도 없이 둥글게 이어진다
func _calc_fog() -> void:
	var sub := FOG_SUB
	var cw := MW + BORDER * 2
	var ch := MH + BORDER * 2
	var w := cw * sub
	var h := ch * sub
	var open := PackedFloat32Array()
	open.resize(cw * ch)
	for y in ch:
		for x in cw:
			open[y * cw + x] = 0.0 if blocks_view(Vector2i(x - BORDER, y - BORDER)) else 1.0
	var a := PackedFloat32Array()
	a.resize(w * h)
	var far := PackedFloat32Array()   # 거리 변환 입력: 빈 땅 0, 숲은 아주 큰 값
	far.resize(w * h)
	for y in h:
		for x in w:
			var o := open[(y / sub) * cw + x / sub]
			a[y * w + x] = o
			far[y * w + x] = 0.0 if o > 0.5 else 1e9
	for i in 3:
		a = _blur_pass(a, w, h, FOG_BLUR, true)
		a = _blur_pass(a, w, h, FOG_BLUR, false)
	var d2 := _edt(far, w, h)
	for i in a.size():
		var by_blur := 1.0 - smoothstep(FOG_SEE[0], FOG_SEE[1], a[i])
		var by_dist := smoothstep(FOG_DIST[0], FOG_DIST[1], sqrt(d2[i]) / sub)
		a[i] = minf(by_blur, by_dist)
	fog_a = a
	fog_w = w


## 나무가 선 칸과 그 위 칸(나무 그림은 16×32라 위 칸으로 솟는다)이 모두 어둠 막에 다 덮이면 true: 그 나무는 그리지 않는다.
## 깊이 대신 실제 어둠으로 정해, 둥글게 밝아진 모서리 둘레에서 희미한 나무가 칸 경계에서 뚝 끊기지 않는다
func tree_hidden(p: Vector2i) -> bool:
	var sub := FOG_SUB
	for cy in [p.y - 1, p.y]:
		for y in range((cy + BORDER) * sub, (cy + BORDER + 1) * sub):
			for x in range((p.x + BORDER) * sub, (p.x + BORDER + 1) * sub):
				var i := y * fog_w + x
				if y >= 0 and x >= 0 and x < fog_w and i < fog_a.size() and fog_a[i] < FOG_HIDE:
					return false
	return true


## 어둠 막 그림: _calc_fog가 정한 투명도(fog_a)를 칸 크기로 키워 덮는다
func _build_fog() -> void:
	var sub := FOG_SUB
	var w := fog_w
	var h := fog_a.size() / w
	var bytes := PackedByteArray()
	bytes.resize(w * h * 2)   # 밝기 0 + 투명도
	for i in w * h:
		bytes[i * 2 + 1] = roundi(clampf(fog_a[i], 0.0, 1.0) * 255.0)
	var fog := Sprite2D.new()
	fog.name = "Fog"
	fog.texture = ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_LA8, bytes))
	fog.centered = false
	fog.position = Vector2(-BORDER, -BORDER) * CS
	fog.scale = Vector2(CS, CS) / sub
	fog.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fog.z_index = 5
	fog.visibility_layer = VIS_FOG
	add_child(fog)
	_build_unseen(fog)


## 2차원 제곱 거리 변환: f가 0인 점까지 가장 가까운 거리²(점 단위). 가로 줄마다, 그다음 세로 줄마다 1차원 변환
static func _edt(f: PackedFloat32Array, w: int, h: int) -> PackedFloat32Array:
	var out := f.duplicate()
	var line := PackedFloat32Array()
	line.resize(w)
	for y in h:
		for x in w:
			line[x] = out[y * w + x]
		var r := _edt1(line, w)
		for x in w:
			out[y * w + x] = r[x]
	line.resize(h)
	for x in w:
		for y in h:
			line[y] = out[y * w + x]
		var r := _edt1(line, h)
		for y in h:
			out[y * w + x] = r[y]
	return out


## 1차원 제곱 거리 변환(Felzenszwalb–Huttenlocher, 포물선 아래 껍질)
static func _edt1(f: PackedFloat32Array, n: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(n)
	var v := PackedInt32Array()
	v.resize(n)
	var z := PackedFloat32Array()
	z.resize(n + 1)
	var k := 0
	v[0] = 0
	z[0] = -INF
	z[1] = INF
	for q in range(1, n):
		var s := ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * (q - v[k]))
		while s <= z[k]:
			k -= 1
			s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2.0 * (q - v[k]))
		k += 1
		v[k] = q
		z[k] = s
		z[k + 1] = INF
	k = 0
	for q in n:
		while z[k + 1] < q:
			k += 1
		d[q] = (q - v[k]) * (q - v[k]) + f[v[k]]
	return d


## 상자 흐림 한 번(horiz면 가로, 아니면 세로). 판 밖은 가장자리 값으로 본다
static func _blur_pass(a: PackedFloat32Array, w: int, h: int, r: int, horiz: bool) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(a.size())
	var n := w if horiz else h
	var step := 1 if horiz else w
	var inv := 1.0 / (2 * r + 1)
	for j in (h if horiz else w):
		var base := j * w if horiz else j
		var acc := 0.0
		for k in range(-r, r + 1):
			acc += a[base + clampi(k, 0, n - 1) * step]
		for i in n:
			out[base + i * step] = acc * inv
			acc += a[base + mini(i + r + 1, n - 1) * step] - a[base + maxi(i - r, 0) * step]
	return out


## 탐색 어둠: 반 칸마다 한 점인 까만 그림을 어둠 막의 자식으로 얹는다(넘어갈 때 어둠 막과 함께 옛 자리에 남는다).
## 이 방(자리·seed)에서 밝혀 둔 게 있으면 그대로, 처음이면 다 까맣게
func _build_unseen(fog: Sprite2D) -> void:
	fow_w = (MW + BORDER * 2) * 2
	fow_h = (MH + BORDER * 2) * 2
	var kept = explored.get(_fow_key())
	if kept == null:
		fow_goal = PackedFloat32Array()
		fow_goal.resize(fow_w * fow_h)
		fow_goal.fill(1.0)
	else:
		fow_goal = (kept as PackedFloat32Array).duplicate()
	fow_now = fow_goal.duplicate()
	fading.clear()
	fow_img = Image.create(fow_w, fow_h, false, Image.FORMAT_RGBA8)
	for i in fow_now.size():
		fow_img.set_pixel(i % fow_w, i / fow_w, Color(0, 0, 0, fow_now[i]))
	fow_tex = ImageTexture.create_from_image(fow_img)
	unseen = Sprite2D.new()
	unseen.name = "Unseen"
	unseen.texture = fow_tex
	unseen.centered = false
	unseen.scale = Vector2(FOG_SUB, FOG_SUB) / 2.0   # 어둠 막은 칸마다 FOG_SUB점, 탐색 어둠은 반 칸마다 한 점
	unseen.visibility_layer = VIS_FOG
	unseen.visible = fow_on
	fog.add_child(unseen)


func _fow_key() -> Vector3i:
	return Vector3i(room_pos.x, room_pos.y, room_seed)


## 이 방에서 밝힌 것을 기억해 둔다(방을 떠나거나 다시 짓기 전에)
func _save_fow() -> void:
	if not fow_goal.is_empty():
		explored[_fow_key()] = fow_goal.duplicate()


## 손오공 둘레를 밝힌다: 반 칸마다 손오공 가운데까지 거리로 가야 할 어둠을 정하고(SEE_R 안 0, 그 바깥 SEE_SOFT에 걸쳐 1로),
## 더 밝아지는 쪽으로만 바꾼다. 밝혀지는 중인 반 칸은 SEE_T초에 걸쳐 서서히 밝아진다
func _reveal(delta: float) -> void:
	if unseen == null or player == null or not is_instance_valid(unseen):
		return
	var c := (player.position + Vector2(0, 3 - CS / 2.0) + Vector2(BORDER, BORDER) * CS) / (CS / 2.0)   # 반 칸 단위
	var reach := (SEE_R + SEE_SOFT) * 2.0
	var grew := false
	for y in range(maxi(0, floori(c.y - reach)), mini(fow_h - 1, ceili(c.y + reach)) + 1):
		for x in range(maxi(0, floori(c.x - reach)), mini(fow_w - 1, ceili(c.x + reach)) + 1):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c) / 2.0
			var g := clampf((d - SEE_R) / SEE_SOFT, 0.0, 1.0)
			var i := y * fow_w + x
			if g < fow_goal[i]:
				fow_goal[i] = g
				fading[i] = true
				grew = true
	if grew:
		_check_found()
	if fading.is_empty():
		return
	var step := delta / SEE_T
	for i in fading.keys():
		var v := maxf(fow_goal[i], fow_now[i] - step)
		fow_now[i] = v
		fow_img.set_pixel(i % fow_w, i / fow_w, Color(0, 0, 0, v))
		if v <= fow_goal[i]:
			fading.erase(i)
	fow_tex.update(fow_img)


## 칸 c 가운데의 탐색 어둠 반 칸 번호
func _cell_fi(c: Vector2i) -> int:
	return ((c.y + BORDER) * 2 + 1) * ((MW + BORDER * 2) * 2) + (c.x + BORDER) * 2 + 1


## 이 방 걸을 수 있는 칸 목록(탐색 어둠 번호로). 석등·물건을 놓은 뒤에
func _index_floor() -> void:
	floor_fi = PackedInt32Array()
	for y in MH:
		for x in MW:
			if walkable(Vector2i(x, y)):
				floor_fi.append(_cell_fi(Vector2i(x, y)))


## 방 정체 드러내기(기획: 들어가서 찾아야 안다): 방 물건(궤짝·상인·산신각·굴 입구·사건)의 발 칸이 밝혀지면 그 방 기호가 지도에 붙는다.
## 물건 없는 방(들판, 싸우기 전 정예)은 걸을 수 있는 칸의 FOUND_EMPTY 넘게 밝히면 '눈에 띄는 것 없음'으로 확정(지도 점 셋이 빈칸으로,
## 손오공 머리 위 말풍선(EMPTY_LINES 중 무작위). 싸우는 중에 확정되면 전투가 끝난 뒤 말풍선에 함께).
## 흙길만 지나가면 보통 절반쯤만 밝혀지니 확정하려면 돌아다녀야 한다. 시작방은 처음부터 알고, 보스방은 들어설 때 드러난다
func _check_found() -> void:
	if icon_known.has(room_pos) or room_type.get(room_pos, "field") == "start" or fow_goal.is_empty():
		return
	if not obj_cells.is_empty():
		for q in obj_cells:
			if fow_goal[_cell_fi(q)] < 0.5:
				icon_known[room_pos] = true
				room_map.queue_redraw()
				return
		return
	var lit := 0
	for i in floor_fi:
		if fow_goal[i] < 0.5:
			lit += 1
	if not floor_fi.is_empty() and lit >= floor_fi.size() * FOUND_EMPTY:
		icon_known[room_pos] = true
		room_map.queue_redraw()
		if hunt_cells.has(room_pos):
			return  # 이긴 방(그림자가 떠도는 방)이니 빈 방 대사는 생략한다
		if fight_view == null and not starting_fight and bubbles != null:
			bubbles.say("lead", [empty_line()])


## M: 전체 지도를 펴고 접는다(Esc로도 접는다). 펴면 지금 방이 가운데, 펴 있는 동안 작은 지도는 숨고 방향키는 손오공 대신 지도를 민다
func set_full_map(on: bool) -> void:
	full_map.visible = on
	room_map.visible = not on
	party_hud.visible = not on
	yogi_hud.visible = not on
	if on:
		full_map.view = Vector2(room_pos)
		_fit_full_map()
	_refresh_hud()


## 전체 지도 판: 화면의 FULL_MAP_FILL 몫을 덮는 판을 FULL_MAP_SCALE 배로 화면 가운데에
func _fit_full_map() -> void:
	var vis := get_viewport().get_visible_rect().size
	var k := FULL_MAP_SCALE
	full_map.panel = Vector2i((vis * FULL_MAP_FILL / k).floor())
	full_map.scale = Vector2.ONE * k
	full_map.size = Vector2(full_map.panel)
	full_map.position = ((vis - Vector2(full_map.panel) * k) / 2.0).floor()
	full_map.queue_redraw()


## 전체 지도 밀기: v 쪽(대각선이면 두 축 다)으로 MAP_SCROLL 방/초. 가 본 방·'?'·뜬 보스방 범위 밖으로는 가운데가 나가지 않는다
func scroll_full_map(v: Vector2, delta: float) -> void:
	if v == Vector2.ZERO:
		return
	var b: Rect2 = full_map.known_bounds()
	full_map.view = (full_map.view + v.normalized() * MAP_SCROLL * delta).clamp(b.position, b.end)
	full_map.queue_redraw()


func set_fow(on: bool) -> void:
	fow_on = on
	if unseen != null and is_instance_valid(unseen):
		unseen.visible = on
	_refresh_hud()


## 손오공: 그림(칸 그림 region), 물에 비친 그림, 발밑 물결 고리, 어둠 속 빛, 따라가는 카메라
func _spawn_player(at_cell: Vector2i) -> void:
	var tex: Texture2D = load(GL + "wukong_walk.png")
	player = Node2D.new()
	player.visibility_layer = VIS_HERO
	player_cell = at_cell
	player.position = foot(at_cell)
	hop_t = -1.0
	land_t = 0.0
	idle_t = 0.0
	hop_n = 0
	lift = 0.0
	queued = Vector2i.ZERO
	wk_refl = Sprite2D.new()   # 비친 그림은 몸보다 먼저(아래) 그린다
	wk_refl.material = refl_mat
	wk_refl.texture = tex
	wk_refl.centered = false
	wk_refl.region_enabled = true
	wk_refl.flip_v = true
	wk_refl.scale = Vector2(K, K)
	wk_refl.offset = Vector2(-8, -1 - STAND_UP)
	player.add_child(wk_refl)
	wk_wade = Wade.new()
	wk_wade.visible = false
	wk_wade.position.y = -STAND_UP * K
	player.add_child(wk_wade)
	wk_shadow = FootShadow.new()
	wk_shadow.position.y = -STAND_UP * K
	player.add_child(wk_shadow)
	wk_sprite = Sprite2D.new()
	wk_sprite.texture = tex
	wk_sprite.centered = false
	wk_sprite.region_enabled = true
	wk_sprite.scale = Vector2(K, K)
	wk_sprite.offset = Vector2(-8, -15 - STAND_UP)
	player.add_child(wk_sprite)
	wk_light = Glow.new(light_tex)   # 옅고 차가운 빛무리(요기에 따라 _apply_palette가 켠다)
	wk_light.color = Color(0.7, 0.78, 1.0)
	wk_light.radius = 80.0
	wk_light.position = Vector2(0, -14 - STAND_UP * K)
	wk_light.visible = false
	player.add_child(wk_light)
	camera = Camera2D.new()
	camera.limit_left = -BORDER * CS
	camera.limit_top = -BORDER * CS
	camera.limit_right = (MW + BORDER) * CS
	camera.limit_bottom = (MH + BORDER) * CS
	camera.position_smoothing_enabled = false   # 부드럽게 따라가기는 직접 한다(_follow_camera): 그림판이 늘 정수 픽셀에 서게
	camera.top_level = true                    # 손오공 자식이지만 자리는 직접 정한다
	player.add_child(camera)
	world.add_child(player)
	camera.make_current()
	snap_camera()
	facing = 0
	step_row = 0
	_update_wading()
	_show_frame()


## 지금 방향·걷기 행의 그림을 고른다. 뜬 만큼 그림을 올리고 비친 그림은 내린다.
## 얕은 물에서는 물 높이(발 위 도트 4줄) 아래를 잘라 잠긴 듯이(떠오르면 그만큼 덜 잠긴다)
func _show_frame() -> void:
	var l := roundi(lift)
	var h := mini(16, 12 + l) if wading else 16
	wk_sprite.region_rect = Rect2(facing * 16, step_row * 16, 16, h)
	wk_sprite.offset.y = -15 - l - STAND_UP
	wk_refl.region_rect = Rect2(facing * 16, step_row * 16, 16, 16)
	wk_refl.offset.y = -1 + l - STAND_UP   # 올라간 발 줄을 축으로 뒤집는다
	wk_wade.visible = wading
	wk_shadow.visible = not wading


## 방향키·WASD: 누르고 있는 방향 중 나중에 누른 쪽으로 뛴다
func _physics_process(delta: float) -> void:
	if player == null or iris.visible:
		return
	if descending:
		tick(Vector2i.DOWN if player_cell.y < -1 else Vector2i.ZERO, delta)
		descending = player_cell.y < -1 or hop_t >= 0
		return
	if entering_lair():
		_advance_entrance(delta)
		return
	if ui_blocking() and fight_view == null:   # 창이 떠 있거나 살펴보는 동안 손오공은 뛰던 칸에 내려앉고 선다
		held.clear()
		queued = Vector2i.ZERO
		tick(Vector2i.ZERO, delta)
		return
	if fight_view != null:   # 싸우는 동안은 전투 화면이 손오공을 움직인다(칸 고르기·찌르기)
		held.clear()
		queued = Vector2i.ZERO
		fight_view.physics(delta)
		return
	if full_map != null and full_map.visible:   # 전체 지도가 펴 있으면 방향키는 지도를 민다: 손오공은 뛰던 칸에 내려앉고 선다
		queued = Vector2i.ZERO
		tick(Vector2i.ZERO, delta)
		return
	for i in 4:
		var d: Vector2i = DIRS[i]
		var on := Input.is_action_pressed(DIR_ACTIONS[i]) or Input.is_key_pressed(DIR_KEYS[i])
		if on and not held.has(d):
			held.append(d)
			if hop_t >= 0.0 or land_t > 0.0:
				queued = d
		elif not on and held.has(d):
			held.erase(d)
	if held.is_empty():
		touched = NO_CELL
	tick(held.back() if held.size() > 0 and not sliding else Vector2i.ZERO, delta)


## 칸칸이 뛰기 한 번(d: 누르고 있는 방향, 없으면 0). 서 있으면 바로 뛰고, 뛰면 칸에 내려앉아 LAND_T초 디딘 뒤
## 아직 누르고 있으면(또는 뛰는 동안 새로 눌렀으면) 다음 칸으로. 남은 시간은 다음 단계로 넘긴다
func tick(d: Vector2i, delta: float) -> void:
	var left := delta
	while left > 0.0:
		if hop_t >= 0.0:
			var need := (1.0 - hop_t) * HOP_T
			if left < need:
				hop_t += left / HOP_T
				break
			left -= need
			hop_t = -1.0          # 내려앉음
			land_t = LAND_T
			_rustle_land(player_cell, DIRS[facing])
			_landed()
			if fight_view != null:
				d = Vector2i.ZERO   # 숨은 요괴가 나왔다: 누르고 있어도 더 걷지 않는다
			if swing_wait:   # 뛰는 중에 누른 찌르기
				swing_wait = false
				if not ui_blocking():
					swing()
		elif land_t > 0.0:
			var u := minf(left, land_t)
			land_t -= u
			left -= u
		elif thrusting:   # 찌르는 동안은 서서(누르고 있던 방향은 찌르기가 끝나면 이어 뛴다)
			break
		else:
			var nxt := d if d != Vector2i.ZERO else queued
			queued = Vector2i.ZERO
			if nxt == Vector2i.ZERO or not _start_hop(nxt):
				break
	if hop_t >= 0.0:
		player.position = hop_from.lerp(foot(player_cell), hop_t).round()
		lift = LIFT * 4.0 * hop_t * (1.0 - hop_t)
	else:
		player.position = foot(player_cell)
		lift = 0.0
	idle_t = idle_t + delta if hop_t < 0.0 else 0.0
	step_row = (1 if hop_n % 2 == 1 else 3) if hop_t >= 0.0 else (pose_row if pose_row >= 0 else idle_row(idle_t))
	_update_wading()
	_show_frame()


## 서 있을 때 그림 행: 멈추고 IDLE_DELAY 뒤부터 BREATH마다 선 것(0)과 숨 내쉼(4)을 오가고(숨 내쉼은 머리가 내려가며 꼬리 끝도
## 같이 말려 내려간다), BLINK_EVERY마다 BLINK_T 동안 깜빡임(5)
func idle_row(t: float) -> int:
	if t < IDLE_DELAY:
		return 0
	if t > 1.0 and fmod(t, BLINK_EVERY) < BLINK_T:
		return ROW_BLINK
	return ROW_BREATH if int((t - IDLE_DELAY) / BREATH) % 2 == 1 else 0


## 손오공을 c칸에 바로 세운다(뛰기·디딤·미뤄 둔 방향 · 미뤄 둔 찌르기 모두 멈춤)
func place_player(c: Vector2i) -> void:
	player_cell = c
	hop_t = -1.0
	swing_wait = false
	land_t = 0.0
	idle_t = 0.0
	queued = Vector2i.ZERO
	tick(Vector2i.ZERO, 0.0)


## d쪽을 보고, 걸을 수 있는 칸이면 뛰기 시작(가는 칸을 바로 잡는다). 막혔으면 보기만 하고 false
func _start_hop(d: Vector2i) -> bool:
	facing = DIRS.find(d)
	var to := player_cell + d
	if _at_temple_road() and d == Vector2i.UP and to.y == -GATE_DEPTH and not sliding:
		_to_temple()
		return false
	if obj_cells.has(to):
		_touch_object(to)
		return false
	if box_sprites.has(to) or gather_sprites.has(to):   # 부딪히면 돌아서 보기만(열기·줍기는 Space 또는 Enter)
		touched = to
		return false
	if shade_in_front():   # 떠도는 그림자 쪽: 걷지 않고 돌아서기만(Space로 찔러 쫓아낸다. 그림자가 들어오면 싸운다)
		return false
	if not walkable(to):
		var x := exit_door(player_cell, d)
		if x >= 0 and not sliding:
			_leave(x)
		return false
	hop_from = foot(player_cell)
	_rustle_leave(player_cell, d)
	player_cell = to
	hop_t = 0.0
	hop_n += 1
	return true


## 긴풀에 내려앉음: 들어온 쪽(d)으로 세게 밀고 풀 조각이 튄다. 서 있는 동안은 살짝 갈라진 채
func _rustle_land(c: Vector2i, d: Vector2i) -> void:
	if tall_sprites.has(c):
		var g: TallGrass = tall_sprites[c]
		g.push(d, TallGrass.LAND_PUSH)
		g.part_rest = 1.0
		g.splash()


## 긴풀을 떠남: 가는 쪽(d)으로 조금 끌려갔다가 닫힌다
func _rustle_leave(c: Vector2i, d: Vector2i) -> void:
	if tall_sprites.has(c):
		var g: TallGrass = tall_sprites[c]
		g.push(d, TallGrass.LEAVE_PUSH)
		g.part_rest = 0.0


## 얕은 물: 지금 그림이 있는 칸(뛰는 중이면 지나는 칸)으로 정한다
func _update_wading() -> void:
	var c := Vector2i(floori(player.position.x / CS), floori(player.position.y / CS))
	wading = in_map(c) and at(c) == WATER


## 걸을 수 있는 칸: room.gd(빈 땅·얕은 물)에서 석등·방 안 물건 자리는 뺀다(막힌다). 방 밖은 문 밖 숲길(다섯 칸 너비, 둘레 두께만큼)
func walkable(p: Vector2i) -> bool:
	if lair != null:
		return lair.can_walk(p)
	if not in_map(p):
		if not fight_passages.is_empty():
			return fight_passages.get(p) == FLOOR
		if _at_temple_road() and p.y < 0:
			return p.y > -GATE_DEPTH and absi(p.x - door_at(NORTH).x) <= 1
		return _corridor(p) and not cliff.has(p)
	return super(p) and not lantern_cells.has(p) and not obj_cells.has(p) and not box_sprites.has(p) and not gather_sprites.has(p)


## 첫 문에서 걸어서 닿는 칸 수(block 칸은 막힌 셈 친다)
func _reach_count(block := Vector2i(-99, -99)) -> int:
	var start := door_in(doors[0])
	var seen := {start: true}
	var q: Array[Vector2i] = [start]
	while not q.is_empty():
		var c: Vector2i = q.pop_back()
		for d in D4:
			var n: Vector2i = c + d
			if not seen.has(n) and n != block and walkable(n):
				seen[n] = true
				q.append(n)
	return seen.size()


## 석등(맑으면 꺼진 석등, 요기가 있으면 불이 켜진다: 둘레가 맑은 날 색으로 밝고, 빛무리·불티). 흙길가에만 놓아 문과 문을 잇는 길을 표시한다
## (요괴를 덜 만나고 싶으면 석등 따라 흙길로 빨리 지나간다. 숨은 요괴는 그래도 다음 문 전에 한 번은 나온다 — 기획서 '숨은 요괴').
## 문마다 첫 문까지 흙길을 따라 걸으며 LAMP_STEP(6~9, 무작위) 걸음마다 길 옆 빈 땅에 하나. 길 양쪽을 번갈아(한쪽이 안 되면 반대쪽),
## 문 가까이 첫 석등은 조금 일찍(문 앞을 밝힌다). 앞 길과 겹친 구간은 이미 놓인 석등 곁을 지나며 걸음을 다시 센다.
## 석등끼리 LAMP_GAP 넘게 떨어지고, 긴풀·계단·손오공 칸엔 없고, 좁은 목을 막아 빈 땅 한쪽을 가두는 자리엔 놓지 않는다. 방 하나에 많아야 LAMP_MAX
func _place_lanterns() -> void:
	var lr := RandomNumberGenerator.new()
	lr.seed = room_seed * 7 + 3
	var a := door_in(doors[0])
	var side := 1
	for d in doors:
		var path := _floor_path(a, door_in(d))   # 문 d에서 첫 문 쪽으로
		var step := lr.randi_range(LAMP_STEP.x, LAMP_STEP.y) - 3
		var walked := 0
		for i in path.size():
			var c: Vector2i = path[i]
			if not in_map(c) or not dirt.has(c):
				continue
			walked += 1
			if lantern_cells.keys().any(func(o): return absi(o.x - c.x) + absi(o.y - c.y) <= 1):
				walked = 0   # 이미 놓인 석등 곁(겹친 구간)
				continue
			if walked < step:
				continue
			var nb: Vector2i = path[i + 1] if i + 1 < path.size() else path[i - 1] if i > 0 else c + Vector2i.RIGHT
			var dir: Vector2i = (nb - c).sign()
			var perp := Vector2i(dir.y, -dir.x)
			for sd in [side, -side]:
				var n: Vector2i = c + perp * sd
				if _lamp_ok(n):
					_add_lantern(n)
					side = -sd
					walked = 0
					step = lr.randi_range(LAMP_STEP.x, LAMP_STEP.y)
					break
			if lantern_cells.size() >= LAMP_MAX:
				return


## 석등 자리: 방 안 빈 땅(흙길·긴풀·계단 아님), 손오공 칸 아님, 다른 석등과 LAMP_GAP 넘게, 빈 땅 한쪽을 가두지 않는다
func _lamp_ok(n: Vector2i) -> bool:
	if not in_map(n) or at(n) != FLOOR or dirt.has(n) or tall.has(n) or stairs.has(n) or lantern_cells.has(n) or n == player_cell:
		return false
	if lantern_cells.keys().any(func(o): return Vector2(o).distance_to(Vector2(n)) <= LAMP_GAP):
		return false
	return _reach_count(n) >= _reach_count() - 1


func _add_lantern(n: Vector2i) -> void:
	lantern_cells[n] = true
	var s := _glyph(LAMP_UNLIT, n)
	lantern_sprites.append(s)
	extras += 1
	var l := Glow.new(light_tex)   # 따뜻한 빛무리 + 짙은 불꽃 + 일렁임 + 불티
	l.radius = 104.0
	l.core = 7.0
	l.sparks = 4
	l.flicker = 0.08
	l.seed_ = float(n.x * 7 + n.y * 13)
	l.position = s.position + LAMP_FLAME   # 석등 그림(2배로 키운 스프라이트)의 자식으로 두면 같이 커지니 방에 바로 붙인다
	l.visible = false
	add_child(l)
	lamps.append(l)


# ---------- 방 안 물건 ----------
## 이 방에 놓을 물건: 중간보스 굴이 있는 들판은 굴 입구, 보물방 붉은 궤짝, 상인방 떠돌이 상인, 쉼터 산신각, 사건방은 그 사건. 그 밖엔 없음("")
func room_object(pos: Vector2i) -> String:
	if room_lair.has(pos) or room_type.get(pos) == "boss":
		return "cave"
	match room_type.get(pos, "field"):
		"treasure":
			return "chest"
		"merchant":
			return "merchant"
		"rest":
			return "shrine"
		"event":
			return room_event.get(pos, EVENTS[0])
	return ""


## 방 안 물건 놓기: 빈 땅(흙길·긴풀·꽃·석등·계단·물 아님)에서 문마다 여섯 칸 넘게, 손오공에게서 세 칸 넘게 떨어지고,
## 둘레 여덟 칸이 모두 걸을 수 있는 자리(그래야 둘러 가고 다가가 부딪힐 수 있다) 중 방 가운데에 가까운 곳(조금 흔든다).
## 그런 자리가 없으면 둘레 조건만 풀고 빈 땅이 갇히지 않는 자리. 열어 본 궤짝은 연 그림으로.
## 보물방 궤짝만은 길가에서 떨어진 깊은 곳: 흙길에서 걸어서 가장 먼 빈 땅(깊이가 CHEST_JITTER 안으로 비슷하면 무작위), 빈 땅이 갇히지 않는 자리.
## 숲 속 막다른 틈 끝 같은 곳이 많아, 궤짝을 가지러 가는 걸음만큼 숨은 요괴를 밟을 위험이 붙는다
func _chest_level() -> int:
	if not chest_levels.has(room_pos):
		chest_levels[room_pos] = Items.roll_level(_lair_rng(703), party[0].lv, true)
	return chest_levels[room_pos]


func _place_room_object() -> void:
	if room_lair.has(room_pos) or room_object(room_pos) == "chest":
		_chest_level()
	obj_cells.clear()
	obj_sprite = null
	var kind := room_object(room_pos)
	if kind == "":
		return
	var wide: bool = OBJ_WIDE.has(kind)
	var pr := RandomNumberGenerator.new()
	pr.seed = room_seed * 11 + 5
	var mid := Vector2(MW / 2.0, MH / 2.0)
	var reach0 := _reach_count()
	var deep := _path_depth() if kind == "chest" else {}
	var spots := []
	for y in range(1, MH - 1):
		for x in range(1, MW - (2 if wide else 1)):
			var c := Vector2i(x, y)
			var foot_cells: Array[Vector2i] = [c]
			if kind == "cave":
				# c는 문 중심. 앞 한 칸은 언제나 걸어 들어올 수 있게 비운다.
				if not in_map(c + Vector2i.DOWN) or not walkable(c + Vector2i.DOWN):
					continue
				foot_cells.append(c + Vector2i.LEFT)
				foot_cells.append(c + Vector2i.RIGHT)
			elif wide:
				foot_cells.append(c + Vector2i.RIGHT)
			if not foot_cells.all(func(q): return _obj_ground(q)):
				continue
			if doors.any(func(dd): return Vector2(door_in(dd)).distance_to(Vector2(c)) < 6.0) or Vector2(player_cell).distance_to(Vector2(c)) < 3.0:
				continue
			if kind == "chest":   # 궤짝: 흙길에서 걸어서 가장 먼 곳(가는 길에 숨은 요괴를 밟을 위험), 깊이가 비슷하면 무작위
				if deep.has(c):
					spots.append([-deep[c] - pr.randf() * CHEST_JITTER, c, foot_cells, false])
				continue
			spots.append([Vector2(c).distance_to(mid) + pr.randf() * 4.0, c, foot_cells, _ring_clear(foot_cells)])
	spots.sort_custom(func(a, b): return a[0] < b[0])
	for strict in [true, false]:
		for sp in spots:
			if strict and not sp[3]:
				continue
			for q in sp[2]:
				obj_cells[q] = kind
			if strict or _reach_count() == reach0 - sp[2].size():
				_obj_sprite(kind, sp[1], wide)
				return
			obj_cells.clear()


## 흙길에서 걸어서 몇 걸음인지(방 안 걸을 수 있는 칸마다, 흙길 칸은 0). 흙길에서 닿지 않는 칸은 없다
func _path_depth() -> Dictionary:
	var dist := {}
	var q: Array[Vector2i] = []
	for c in dirt:
		if in_map(c) and walkable(c):
			dist[c] = 0
			q.append(c)
	var i := 0
	while i < q.size():
		var c: Vector2i = q[i]
		i += 1
		for d in D4:
			var n: Vector2i = c + d
			if in_map(n) and not dist.has(n) and walkable(n):
				dist[n] = dist[c] + 1
				q.append(n)
	return dist


func _obj_ground(q: Vector2i) -> bool:
	return in_map(q) and at(q) == FLOOR and not dirt.has(q) and not tall.has(q) and not tall_sprites.has(q) \
		and not lantern_cells.has(q) and not stairs.has(q) and not pond.has(q)


## 발 칸들 둘레 여덟 칸이 모두 걸을 수 있나(방 안)
func _ring_clear(foot_cells: Array[Vector2i]) -> bool:
	for q in foot_cells:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n: Vector2i = q + Vector2i(dx, dy)
				if not foot_cells.has(n) and not (in_map(n) and walkable(n)):
					return false
	return true


func _obj_sprite(kind: String, c: Vector2i, wide: bool) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.region_enabled = true
	s.scale = Vector2(K, K)
	if kind == "cave":
		s.texture = CaveGate.texture()
		s.region_rect = Rect2(Vector2.ZERO, s.texture.get_size())
		s.offset = Vector2(-24, -31)
	elif kind in EVENTS or kind in ["merchant", "shrine"]:
		s.texture = FieldEvent.Art.texture(kind, not room_todo.has(room_pos))
		s.region_rect = Rect2(0, 0, 32, 32)
		s.offset = Vector2(-8 if wide else -16, -31)
	else:
		s.texture = load(GL + "objects.png")
		var f: int = OBJ_FRAME["chest_open" if kind == "chest" and not room_todo.has(room_pos) else kind]
		s.region_rect = Rect2(f * 32, 0, 32, 32)
		s.offset = Vector2(-8 if wide else -16, -31)
	s.position = foot(c)
	world.add_child(s)
	_reflect(s, c)
	for q in obj_cells:
		glyph_at[q] = s   # 손오공이 뒤로 가면 비쳐 보이게
	obj_sprite = s
	if kind == "merchant":
		var lantern := Glow.new(light_tex)
		lantern.radius = 64
		lantern.core = 6
		lantern.flicker = 0.08
		lantern.position = s.position + Vector2(15, -41)
		add_child(lantern)
	extras += 1


## 굴 문에 부딪히면 힌트만 준다. 거래와 대화는 앞에서 Space·Enter로 시작한다.
func _touch_object(c: Vector2i) -> void:
	if touched == c:
		return
	touched = c
	if obj_cells[c] == "cave" and _at_gate():
		_gate_hint()


## 작은 함(어느 방에나 0~2개, 보스방엔 없다. 기획서 '곁가지'): 방 seed로 늘 같은 자리. 빈 땅(흙길·긴풀·물·계단 아님)에서 문마다 네 칸 넘게,
## 손오공에게서 세 칸 넘게, 다른 물건과 세 칸 넘게 떨어지고, 놓아도 빈 땅이 갇히지 않는 자리. 숲 가장자리(막힌 이웃이 많은 칸)를 먼저.
## 열어 봐야 안다: 엽전(3~6 × 요기) 50% · 약초 25% · 부적 25%. 소모품이 가득 차면 열지 않고 둔다. 연 함은 연 그림으로 남는다
func _place_boxes() -> void:
	box_sprites.clear()
	if room_type.get(room_pos, "field") == "boss":
		return
	var br := RandomNumberGenerator.new()
	br.seed = room_seed * 13 + 9
	var n := br.randi_range(0, 2)
	if n == 0:
		return
	var far := func(c: Vector2i) -> bool:
		for q in obj_cells.keys() + box_sprites.keys():
			if Vector2(q).distance_to(Vector2(c)) < 3.0:
				return false
		return true
	var spots := []
	for y in range(1, MH - 1):
		for x in range(1, MW - 1):
			var c := Vector2i(x, y)
			if not _obj_ground(c) or not far.call(c):
				continue
			if doors.any(func(dd): return Vector2(door_in(dd)).distance_to(Vector2(c)) < 4.0) or Vector2(player_cell).distance_to(Vector2(c)) < 3.0:
				continue
			var shut := 0
			for d in D4:
				if not walkable(c + d):
					shut += 1
			spots.append([-shut * 2.0 - br.randf() * 3.0, c])
	spots.sort_custom(func(a, b): return a[0] < b[0])
	var reach0 := _reach_count()
	for sp in spots:
		if box_sprites.size() >= n:
			break
		var c: Vector2i = sp[1]
		if not far.call(c):
			continue
		box_sprites[c] = null
		if _reach_count() != reach0 - box_sprites.size():
			box_sprites.erase(c)
			continue
		var s := Sprite2D.new()
		s.texture = load(GL + "objects.png")
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(OBJ_FRAME["box_open" if box_open.has(_box_key(c)) else "box"] * 32, 0, 32, 32)
		s.scale = Vector2(K, K)
		s.offset = Vector2(-16, -31)
		s.position = foot(c)
		world.add_child(s)
		_reflect(s, c)
		box_sprites[c] = s
		extras += 1


## 채집물(gather_at에 있는 방이면 하나): 방 seed로 늘 같은 자리. 빈 땅에서 흙길과 2~4칸 떨어진 곳을 먼저(그런 자리가 없을 때만 다른 곳),
## 그 안에서 종류마다 어울리는 땅을 먼저(_gather_fit). 문마다 네 칸 넘게, 손오공에게서 세 칸 넘게, 방 안 물건·작은 함과 세 칸 넘게,
## 놓아도 빈 땅이 갇히지 않고 걸어서 닿는 자리.
## 미니맵에는 없다. 주우면 빈 흔적 그림으로 남는다
func _place_gather() -> void:
	gather_sprites.clear()
	if not gather_at.has(room_pos) or room_type.get(room_pos, "field") == "boss":
		return
	var kind: String = gather_at[room_pos]
	var gr := RandomNumberGenerator.new()
	gr.seed = room_seed * 17 + 5
	var far := func(c: Vector2i) -> bool:
		for q in obj_cells.keys() + box_sprites.keys():
			if Vector2(q).distance_to(Vector2(c)) < 3.0:
				return false
		return true
	var dd := _dirt_dist()
	var spots := []
	for y in range(1, MH - 1):
		for x in range(1, MW - 1):
			var c := Vector2i(x, y)
			if not _obj_ground(c) or not far.call(c):
				continue
			if doors.any(func(d): return Vector2(door_in(d)).distance_to(Vector2(c)) < 4.0) or Vector2(player_cell).distance_to(Vector2(c)) < 3.0:
				continue
			var dist: int = dd.get(c, 99)
			var score := _gather_fit(kind, c) + gr.randf() * 2.0 + (GATHER_PATH_FIRST if dist >= 2 and dist <= 4 else 0.0)
			spots.append([-score, c])
	spots.sort_custom(func(a, b): return a[0] < b[0])
	var reach0 := _reach_count()
	for sp in spots:
		var c: Vector2i = sp[1]
		gather_sprites[c] = null
		if _reach_count() != reach0 - 1:   # 갇힌 칸이거나 놓으면 다른 곳이 갇힌다
			gather_sprites.erase(c)
			continue
		var s := Sprite2D.new()
		s.texture = load(GL + "gatherables.png")
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(gather_frame(kind, gathered.has(room_pos)) * 32, 0, 32, 32)
		s.scale = Vector2(K, K)
		s.offset = Vector2(-16, -31)
		s.position = foot(c)
		world.add_child(s)
		_reflect(s, c)
		gather_sprites[c] = s
		return


## gatherables.png 프레임: 부재료 차례(Skills.SUBS)마다 둘(줍기 전 · 주운 뒤)
static func gather_frame(kind: String, spent: bool) -> int:
	return Skills.SUBS.find(kind) * 2 + (1 if spent else 0)


## 채집물이 어울리는 땅(클수록 먼저): 부적 비석은 바위 옆·절벽 아래, 깃털 새 둥지는 숲 가장자리,
## 파초잎은 물가·긴풀 곁, 독니 뱀 해골은 바위틈·막다른 곳
func _gather_fit(kind: String, c: Vector2i) -> float:
	var rock := 0
	var tree := 0
	var wet := 0
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := c + Vector2i(dx, dy)
			if n == c:
				continue
			if in_map(n) and at(n) == ROCK:
				rock += 1
			elif is_tree(n):
				tree += 1
			if pond.has(n) or tall.has(n):
				wet += 1
	var shut := 0
	for d in D4:
		if not walkable(c + d):
			shut += 1
	var up := c + Vector2i.UP
	match kind:
		"seal":
			return rock * 2.0 + (3.0 if cliff.has(up) and int(cliff[up]) != 2 else 0.0)
		"feather":
			return minf(tree, 4.0)
		"leaf":
			return wet * 1.5
		"fang":
			return rock * 1.5 + shut
	return 0.0


## 칸마다 가장 가까운 흙길까지 거리(8방향 걸음, 방 안). 흙길이 없으면 비어 있다
func _dirt_dist() -> Dictionary:
	var dist := {}
	var q: Array = []
	for c in dirt:
		if in_map(c):
			dist[c] = 0
			q.append(c)
	var i := 0
	while i < q.size():
		var c: Vector2i = q[i]
		i += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n := c + Vector2i(dx, dy)
				if in_map(n) and not dist.has(n):
					dist[n] = int(dist[c]) + 1
					q.append(n)
	return dist


## 채집물을 줍는다: 부재료 1개를 재료 주머니에. 그 자리는 다시 생기지 않고 빈 흔적만 남는다
func _gather(c: Vector2i) -> void:
	if gathered.has(room_pos) or not gather_at.has(room_pos):
		bubbles.mutter("이건 아까 챙겼지.")
		return
	var kind: String = gather_at[room_pos]
	gathered[room_pos] = true
	if gather_sprites.get(c) != null:
		gather_sprites[c].region_rect.position.x = gather_frame(kind, true) * 32
	_receive_material(kind)


## 필드에서는 직접 닫는 창으로, 전투 중에는 종료 시 한꺼번에 보여 준다.
func _receive_material(kind: String) -> void:
	mats[kind] = int(mats.get(kind, 0)) + 1
	if fight_view != null:
		fight_mats[kind] = int(fight_mats.get(kind, 0)) + 1
		bubbles.say("lead", [[got_parts(Skills.MAT_NAME[kind], 7), "mat:" + kind, 7]])
		_refresh_hud()
	else:
		held.clear()
		queued = Vector2i.ZERO
		ui.open_material(kind)


## 굴 입구 가운데 문 바로 아래에서 위를 바라보고 있나
func _at_gate() -> bool:
	var gate := player_cell + Vector2i.UP
	return facing == 1 and obj_cells.get(gate) == "cave" and obj_sprite != null and obj_sprite.position == foot(gate)


func _gate_hint() -> void:
	if room_pos == boss_pos:
		bubbles.mutter("흑풍대왕도 별수 없더군!" if final_cleared else "흑풍동이군. 곰 녀석, 딱 기다려라!")
	else:
		var state: Dictionary = room_lair[room_pos]
		if state.claimed:
			bubbles.mutter("여긴 다 챙겼지." if state.chest_taken else "참, 안에 보물상자를 두고 왔지!")
		else:
			bubbles.mutter({"wis":"킁킁… 선단 굽는 냄새로군!", "spring":"안에서 물소리가 들리는군.", "forge":"이 열기… 안에 화로가 있겠군!"}[state.prize])


## 굴로 들어갈 때만 바깥 문에 초점을 둔다. 안쪽과 귀환 장면은 오공을 따라간다.
func _iris_frame(closed: float, gate: bool) -> void:
	var base: float = ZOOMS[zoom_i] if lair == null else 1.0
	camera.zoom = Vector2.ONE * base * (1.0 + 0.05 * closed)
	camera.force_update_scroll()
	var focus := foot(player_cell + Vector2i.UP) if gate else player.position
	var mat_iris := iris.material as ShaderMaterial
	mat_iris.set_shader_parameter("focus_px", get_global_transform_with_canvas() * (focus - Vector2(0, 16)))
	mat_iris.set_shader_parameter("closed", closed)


func cross_lair(change: Callable) -> void:
	if iris.visible:
		return
	held.clear()
	queued = Vector2i.ZERO
	iris.show()
	_iris_frame(0.0, lair == null)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_iris_frame.bind(lair == null), 0.0, 1.0, 0.25)
	tw.tween_callback(change)
	tw.tween_interval(0.05)
	tw.tween_method(_iris_frame.bind(false), 1.0, 0.0, 0.35)
	tw.tween_callback(iris.hide)


func _lair_camera() -> void:
	camera.zoom = Vector2.ONE
	camera.global_position = Lair.CENTER + Vector2(0, 8)


func _enter_lair() -> void:
	var final := room_pos == boss_pos
	var info: Dictionary = {"site":3, "prize":"final", "cleared":final_cleared} if final else room_lair[room_pos]
	lair = Lair.new(info.site, info.prize, player_cell, info.cleared, final_claimed if final else info.claimed)
	lair.chest_taken = final or info.chest_taken
	add_child(lair)
	move_child(lair, world.get_index())
	camera.limit_right = 100000
	camera.limit_bottom = 100000
	_lair_camera()
	bubbles.clear()
	held.clear()
	facing = 1
	place_player(Lair.ENTRY)
	_refresh_hud()
	_banner(lair.data.title)
	if lair.cleared:
		bubbles.mutter("여긴 다 챙겼지." if lair.claimed and lair.chest_taken else LOOT_LEFT)
	else:
		entrance_pause = 0.2


func entering_lair() -> bool:
	return iris.visible or (lair != null and not lair.cleared and not lair.fighting)


func _advance_entrance(delta: float) -> void:
	if entrance_pause > 0.0:
		entrance_pause -= delta
		return
	if player_cell != Lair.START or hop_t >= 0.0:
		# 마지막 도약을 마치면 제자리에 착지한 뒤 전투 연출로 넘긴다.
		tick(Vector2i.ZERO if player_cell == Lair.START else Vector2i.UP, minf(delta, HOP_T))
		if player_cell == Lair.START and hop_t < 0.0:
			entrance_pause = 0.18
		return
	start_fight()


func _leave_lair() -> void:
	bubbles.dismiss()
	banner_left = 0.0
	banner.hide()
	var outside := lair.field_cell
	lair.queue_free()
	lair = null
	camera.limit_right = (MW + BORDER) * CS
	camera.limit_bottom = (MH + BORDER) * CS
	held.clear()
	facing = 0
	place_player(outside)
	set_zoom(zoom_i)
	snap_camera()
	toast_t = 0.0
	toast.hide()
	_refresh_hud()


func _use_lair() -> void:
	if player_cell == Lair.ENTRY:
		cross_lair(_leave_lair)
		return
	var c: Vector2i = player_cell + DIRS[facing]
	if c not in lair.reward_cells():
		set_look(true)
		return
	if not lair.available(c):
		bubbles.mutter("빈 궤짝이군." if c == Lair.CHEST or c == Lair.ALTAR else "이건 아까 썼잖아.")
		return
	if lair.site == 3:
		if _lair_equipment("흑풍산을 평정했다"):
			final_claimed = true
			lair.claimed = true
	elif c == Lair.CHEST:
		ui.open_pick("보물상자", "장비 셋 중 하나를 고른다", lair_chest_options(), "lair")
		interaction_light.burst(c)
	elif room_lair[room_pos].prize == "forge":
		if not ui.open_forge():
			bubbles.mutter("희귀로 만들거나 레벨을 올릴 장비를 입고 와야겠군.")
	else:
		claim_lair_prize()
	lair.queue_redraw()


## 새로 얻은 장비만 기록한다. 착용을 해제한 장비는 제외한다.
func store_gear(it: Dictionary) -> void:
	bag.append(it)
	unseen_items.append(it)


func _lair_equipment(title: String) -> bool:
	if bag.size() >= Items.BAG_N:
		bubbles.mutter("장비 주머니부터 좀 비워야겠군.")
		return false
	var it := Items.make(loot_rng, "r", "", "wukong", Items.roll_level(loot_rng, party[0].lv, true))
	store_gear(it)
	ui.open_gain([it], title)
	interaction_light.burst(Lair.ALTAR)
	return true


func can_open_front() -> bool:
	return not _front_action().is_empty()


func _front_action() -> String:
	if fight_view != null or entering_lair():
		return ""
	var c: Vector2i = player_cell + DIRS[facing]
	if lair != null:
		if player_cell == Lair.ENTRY:
			return "굴 나가기"
		if not lair.available(c):
			return ""
		if c == Lair.CHEST:
			return "보물상자 열기"
		if c == Lair.ALTAR:
			return "보물 받기"
		return str(lair.gift[0]) + " 사용"
	if _at_gate():
		var cleared: bool = final_cleared if room_pos == boss_pos else room_lair[room_pos].cleared
		return "굴 들어가기" if cleared else "굴 입장 · 전투 시작"
	if obj_cells.get(c) == "merchant":
		return "거래하기" if shops.has(room_pos) else "말 걸기"
	if obj_cells.get(c) == "shrine" and room_todo.has(room_pos):
		return "산신각 참배하기"
	if obj_cells.get(c, "") in EVENTS and room_todo.has(room_pos):
		return "살펴보기" if obj_cells[c] in ["buddha", "statue"] else "말 걸기"
	if obj_cells.get(c, "") == "chest" and room_todo.has(room_pos):
		return "보물상자 열기"
	if gather_sprites.has(c) and not gathered.has(room_pos):
		return str(Skills.MAT_NAME[gather_at[room_pos]]) + " 줍기"
	if box_sprites.has(c) and not box_open.has(_box_key(c)):
		return "작은 함 열기"
	return ""


func action_hint() -> String:
	if fight_view != null or starting_fight or sliding or hop_t >= 0.0 or thrusting or ui_blocking() or full_map.visible:
		return ""
	return _front_action()


## Space: 바라보는 칸(손오공 앞)의 궤짝·작은 함을 연다. 없으면 아무 일도 없다
func open_front() -> bool:
	if entering_lair():
		return false
	if lair != null or _at_gate():
		if fight_view == null and hop_t < 0.0 and not sliding:
			if lair != null:
				_use_lair()
			else:
				cross_lair(_enter_lair)
		return true
	var c: Vector2i = player_cell + DIRS[facing]
	if obj_cells.get(c) in ["merchant", "shrine"]:
		if hop_t < 0.0 and not thrusting and not ui_blocking():
			story.visit(obj_cells[c])
	elif obj_cells.get(c, "") in EVENTS:
		if hop_t < 0.0 and not thrusting and room_todo.has(room_pos) and not ui_blocking():
			story.begin(obj_cells[c])
	elif obj_cells.get(c, "") == "chest":
		_open_chest()
	elif box_sprites.has(c):
		_open_box(c)
	elif gather_sprites.has(c):
		_gather(c)
	else:
		return false
	return true


## 붉은 궤짝을 연다(할 일 끝, 지도에서 흐리게): 장비 셋 중 하나를 가져가는 창. 주머니가 가득하면 열지 않고 둔다
func _open_chest() -> void:
	if not room_todo.has(room_pos):
		bubbles.mutter("빈 궤짝이군.")
	elif bag.size() >= Items.BAG_N:
		bubbles.mutter("주머니가 가득 찼군. 좀 비우고 오자.")
	else:
		room_todo.erase(room_pos)
		obj_sprite.region_rect.position.x = OBJ_FRAME["chest_open"] * 32
		ui.open_pick("붉은 궤짝", "장비 셋 중 하나를 고른다", Items.chest_opts(loot_rng, _chest_level()))
		interaction_light.burst(obj_cells.find_key("chest"))
		_refresh_ui()


func _box_key(c: Vector2i) -> Vector3i:
	return Vector3i(room_pos.x, room_pos.y, c.y * MW + c.x)


func _open_box(c: Vector2i) -> void:
	var key := _box_key(c)
	if box_open.has(key):
		bubbles.mutter("쳇, 빈 함이잖아.")
		return
	var k := Items.small_box(loot_rng)
	var got := {}   # 얻은 것 상자(떨어진 장비를 주웠을 때와 같은 창)에 띄울 것: {coin: 닢} 또는 {cons: 소모품}
	if k == "coin":
		var n := roundi(loot_rng.randi_range(3, 6) * yogi_mul(chapter_stage(), COIN_YOGI))
		coins += n
		got = {"coin": n}
	else:
		if Items.count(items) >= Items.ITEM_N:
			bubbles.mutter("소모품이 가득 찼군. 좀 쓰고 오자.")
			return
		items[k] = int(items.get(k, 0)) + 1
		unseen_items.append(k)
		got = {"cons": k}
	if not ui.is_open():
		ui.open_gain([got], "작은 함을 열었다")
	box_open[key] = true
	if box_sprites.has(c):
		box_sprites[c].region_rect.position.x = OBJ_FRAME["box_open"] * 32
	_refresh_hud()


func _banner(text: String, result := false) -> void:
	banner.text = text
	banner.anchor_top = 0.5 if result else 0.0
	banner.anchor_bottom = banner.anchor_top
	banner.offset_top = -15 if result else 18
	banner.offset_bottom = banner.offset_top + 30
	banner.add_theme_font_size_override("font_size", 18 if result else 14)
	banner.add_theme_color_override("font_color", pcol(7 if result else 4))
	banner_left = 2.5 if result else 1.8
	banner.modulate.a = 1.0
	banner.show()


func show_toast(text: String) -> void:
	if toast == null:
		return
	toast.text = text
	toast.visible = true
	toast.modulate.a = 1.0
	toast_t = TOAST_T


# ---------- 던전(방 배치·방 종류) ----------
## 기획(걸어서 알아내는 방 지도)과 M6 프로토타입 genDungeon 그대로. DG×DG 격자 가운데 (0, 0)이 시작방:
## - 줄기: 한 칸씩 MAIN+1번 뻗고 끝이 보스방(가장 짧게 가도 방 MAIN개를 지난다)
## - 곁가지: 보스방 말고 아무 방에서 1~2칸씩, 모두 SIDE_MIN~SIDE_MAX방. 방은 모두 20~24개
## - 새 방은 붙일 방 말고는 어느 방과도 닿지 않게 놓는다(지름길 없는 나무 모양)
## - 방 종류: 상인(거리 4~)·쉼터(6~)·보물 둘·사건 둘(2~)을 막다른 방에 먼저, 중간보스 굴 셋은 거리 2~5·6~9·10~의 들판 방 안에 하나씩,
##   정예 둘(3~), 나머지 들판. 할 일이 있는 방(보물·상인·쉼터·사건·정예·굴)은 처음엔 할 일이 남은 방(지도에서 밝게)
## 같은 seed면 같은 던전. 500번 해서 안 되면(갇히면) 다시 뽑는다
func gen_dungeon(seed_: int) -> void:
	elite_kinds.clear()
	if story != null:
		story.reset()
	final_cleared = false
	final_claimed = false
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	for tries in 500:
		if _try_dungeon(r):
			_pick_gather_rooms(seed_)
			# 별도 난수로 섞어 기존 방 구성과 채집 위치를 보존한다.
			var pr := RandomNumberGenerator.new()
			pr.seed = seed_ * 31 + 17
			var prizes := LAIR_HINTS.keys()
			for site in room_lair.values():
				site.prize = prizes.pop_at(pr.randi_range(0, prizes.size() - 1))
			return
	push_error("던전을 만들지 못했다")


func _try_dungeon(r: RandomNumberGenerator) -> bool:
	links.clear()
	room_dist.clear()
	room_type.clear()
	room_todo.clear()
	room_lair.clear()
	room_event.clear()
	main_path.clear()
	room_dist[Vector2i.ZERO] = 0
	var cur := Vector2i.ZERO
	for i in MAIN + 1:   # 줄기
		var p: Variant = _grow(cur, r)
		if p == null:
			return false
		_add_room(p, cur)
		cur = p
		main_path.append(p)
	boss_pos = cur
	main_path.pop_back()   # 보스방은 뺀다
	var want := r.randi_range(SIDE_MIN, SIDE_MAX)   # 곁가지
	var side := 0
	for g in 300:
		if side >= want:
			break
		var pool: Array = room_dist.keys().filter(func(c): return c != boss_pos)
		var at: Vector2i = pool[r.randi_range(0, pool.size() - 1)]
		for k in r.randi_range(1, 2):
			var p: Variant = _grow(at, r) if side < want else null
			if p == null:
				break
			_add_room(p, at)
			at = p
			side += 1
	if side < want:
		return false
	room_type[Vector2i.ZERO] = "start"
	room_type[boss_pos] = "boss"
	for spec in [["merchant", 4], ["rest", 6], ["treasure", 2], ["treasure", 2], ["event", 2], ["event", 2]]:
		var c: Variant = _pick_room(r, spec[1], 999, true)
		if c == null:
			c = _pick_room(r, 1, 999, true)
		if c == null:
			return false
		room_type[c] = spec[0]
		room_todo[c] = true
	for band in [[2, 5], [6, 9], [10, 999]]:   # 중간보스 굴(들판 방 안의 작은 방)
		var c: Variant = _pick_room(r, band[0], band[1], false)
		if c == null:
			return false
		room_lair[c] = {"site": room_lair.size(), "cleared": false, "claimed": false, "chest_taken": false}
		room_todo[c] = true
	for i in 2:
		var c: Variant = _pick_room(r, 3, 999, false)
		if c != null:
			room_type[c] = "elite"
			room_todo[c] = true
	var evs: Array = EVENTS.duplicate()   # 사건방마다 다른 사건
	for i in range(evs.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var tmp: String = evs[i]
		evs[i] = evs[j]
		evs[j] = tmp
	for c in room_type:
		if room_type[c] == "event":
			room_event[c] = evs[room_event.size() % evs.size()]
	return true


## c에서 뻗을 수 있는 이웃 자리(무작위 차례로 처음 맞는 것), 없으면 null
func _grow(c: Vector2i, r: RandomNumberGenerator) -> Variant:
	var o := [0, 1, 2, 3]
	for i in range(3, 0, -1):
		var j := r.randi_range(0, i)
		var tmp: int = o[i]
		o[i] = o[j]
		o[j] = tmp
	for d in o:
		var p: Vector2i = c + D4[d]
		if temple_link and p == Vector2i.UP:
			continue
		if absi(p.x) <= DG / 2 and absi(p.y) <= DG / 2 and not room_dist.has(p) \
				and D4.all(func(dd): return not room_dist.has(p + dd) or p + dd == c):
			return p
	return null


func _add_room(p: Vector2i, from: Vector2i) -> void:
	room_dist[p] = room_dist[from] + 1
	links[_edge_key(from, D4.find(p - from))] = true


## 본길 1~2, 4~5, 7~8, 10~11번 방에서 하나씩, 곁가지 네 방에서 하나씩 채집한다.
func _pick_gather_rooms(seed_: int) -> void:
	gather_at.clear()
	var r := RandomNumberGenerator.new()
	r.seed = seed_ * 31 + 7
	var rooms := []
	for k in GATHER_MAIN:
		rooms.append(main_path[k * 3 + r.randi_range(0, 1)])
	var side: Array = room_dist.keys().filter(func(c): return not main_path.has(c) and c != Vector2i.ZERO and c != boss_pos)
	side.sort()
	for k in GATHER_SIDE:
		if side.is_empty():
			break
		rooms.append(side.pop_at(r.randi_range(0, side.size() - 1)))
	# 세 종류를 본길에 먼저 배정하고 남은 한 종류는 곁가지에 배정한다.
	var pool := Skills.SUBS.duplicate()
	var kinds := []
	for i in 3:
		kinds.append(pool.pop_at(r.randi_range(0, pool.size() - 1)))
	kinds.append(Skills.SUBS[r.randi_range(0, Skills.SUBS.size() - 1)])
	kinds.append(pool.pop_back())
	while kinds.size() < rooms.size():
		var options := Skills.SUBS.filter(func(id): return kinds.count(id) < 3)
		kinds.append(options[r.randi_range(0, options.size() - 1)])
	# 본길과 곁가지를 따로 섞어 중복 재료가 나오는 순서를 고정하지 않는다.
	for start in [0, GATHER_MAIN]:
		var end: int = GATHER_MAIN if start == 0 else kinds.size()
		for i in range(end - 1, start, -1):
			var j := r.randi_range(start, i)
			var tmp: String = kinds[i]
			kinds[i] = kinds[j]
			kinds[j] = tmp
	for i in rooms.size():
		gather_at[rooms[i]] = kinds[i]


## 아직 들판(굴도 없는)이고 거리가 lo~hi인 방 하나(leaf면 막다른 방을 먼저), 없으면 null
func _pick_room(r: RandomNumberGenerator, lo: int, hi: int, leaf: bool) -> Variant:
	var o: Array = room_dist.keys().filter(func(c): return room_type.get(c, "field") == "field" and not room_lair.has(c) \
		and room_dist[c] >= lo and room_dist[c] <= hi)
	if leaf:
		var l: Array = o.filter(func(c): return doors_at(c).size() == 1)
		if not l.is_empty():
			o = l
	return null if o.is_empty() else o[r.randi_range(0, o.size() - 1)]


## 변 하나의 이름: 왼쪽(위쪽) 방 자리 + 가로(0)·세로(1). 양쪽 방이 같은 이름으로 부른다
func _edge_key(a: Vector2i, d: int) -> Vector3i:
	var lo: Vector2i = a if d == 0 or d == 2 else a + D4[d]
	return Vector3i(lo.x, lo.y, 0 if d <= 1 else 1)


## N: 새 던전(seed_)을 뽑아 시작방부터 다시(가 본 방·밝힌 곳·지도 모두 지운다). 첫 방 seed = 던전 seed
## 레벨 lv에서 다음 레벨까지 경험치(M6 프로토타입 xpNeed)
static func xp_need(lv: int) -> int:
	return XP_FIRST if lv <= 1 else XP_LEVEL + XP_GROW * (lv - 1)


func _start_party() -> void:
	party = [new_member("wukong")]
	mats.clear()


## 새 파티원(Lv 1, 체력 가득, 깨달음 0, 재료 없음)
static func new_member(id: String) -> Dictionary:
	var mx: int = CHAR_HP[id]
	var m := {"id": id, "lv": 1, "hp": mx, "max": mx, "xp": 0, "buffs": {}, "eq": {}, "pts": 0, "ups": {}, "wis": START_WIS}
	for slot in Items.SLOTS:
		m.eq[slot] = null
	Skills.start(m)   # 배운 스킬: 고유 기술만(sk · acts · on · pas)
	return m


## 현재 챕터의 모든 방이 공유한다. 0~3승은 1단계, 16~19승은 5단계, 20승부터 폭주.
func chapter_stage() -> int:
	return 1 + floori(float(chapter_wins) / WINS_PER_STAGE)


func new_dungeon(seed_: int) -> void:
	monk_chats = preload("res://scripts/monk_chats.gd").new()
	if lair != null:
		_leave_lair()
	if bubbles != null:
		bubbles.clear()
	ground_loot.clear()
	world_seed = seed_
	gen_dungeon(world_seed)
	room_pos = Vector2i.ZERO
	visited.clear()
	chest_levels.clear()
	visited[room_pos] = true
	room_met.clear()
	chapter_wins = 0
	yogi = 0
	hunt_cells.clear()
	hunt_at.clear()
	steps = 0
	last_fight = -1000000
	icon_known.clear()
	shops.clear()
	box_open.clear()
	gathered.clear()
	boss_seen = false
	room_seeds.clear()
	explored.clear()
	doors = _field_doors()
	if full_map.visible:
		set_full_map(false)
	regenerate(world_seed)
	if temple_link:
		_start_mountain()
	_refresh_hud()


# ---------- 숨은 요괴(전투) ----------
## 기획(공용 규칙 · M6 프로토타입 encPlan): 방에 들어선 뒤 걸음 수로 나온다. 쉼터·보스방에는 없다(시작방에는 있다).
## 첫 번째는 다음 문에 닿기 전에 꼭: 들어온 자리에서 다른 문까지 가장 짧은 걸음(문을 나서는 걸음 빼고) hi 안에서
## max(ENC_MIN, hi/2, 조용한 걸음) ~ hi걸음째. 막다른 방은 ENC_DEAD걸음 안에서.
## 전투 뒤 ENC_QUIET걸음은 기습하지 않는다(다른 방에도 이어짐). 이긴 방에서는 떠도는 그림자에 닿을 때만 싸운다.
const ENC_MIN := 5
const HUNT_WAIT := 10     # 이긴 방: 전투가 끝나고 이만큼 걸으면 떠도는 그림자가 (다시) 나타난다
const SHADE_N := 2        # 이긴 방에 떠도는 그림자 수(하나만 있으면 방 구석에 있을 때 잘 안 보인다)
const SHADE_APART := 12.0 # 그림자가 나타날 자리는 다른 그림자에게서 이만큼(칸) 넘게 떨어진 곳을 먼저
const SHADE_KEEP := 8.0   # 떠돌 때 다른 그림자와 이만큼(칸) 안이면 더 가까워지는 칸으로는 가지 않는다
const SHADE_SEE := 4.0    # 그림자가 손오공을 알아차리는 거리(칸)
const SHADE_FAR := 5      # 그림자가 나타나는 자리: 손오공에게서 걸어서 이만큼 넘게 떨어진 길 밖
const SHADE_WANDER_T := 0.9   # 떠돌 때 한 칸 옮기는 시간(초)
const SHADE_CHASE_T := 0.4    # 알아차리고 다가올 때 한 칸(손오공 한 칸 HOP_T보다 훨씬 느려 달아날 수 있다)
const SHADE_BANG_T := 0.7     # 알아차린 '!'가 떠 있는 시간(전투 조우 '!'처럼 처음엔 크게 튀어나온다)
const SHADE_BANG_GAP := 1.5   # 놓친 지 이만큼 지나야 다시 알아차릴 때 '!'를 띄운다(4칸 언저리에서 깜빡이지 않게)
const SWING_T := 0.3      # Space 휘두르기 한 번(이 동안 다시 못 휘두른다)
const ENC_DEAD := 16
const ENC_QUIET := 40
const ELITE_UP := 2       # 정예 보상만 요기 +2단계

const XP_RANDOM := 30     # 무리 처치 경험치(정예 ×1.5)
const XP_YOGI := 25       # 요기 단계마다 경험치 +25%
const COIN_RAND := 6      # 무리 처치 엽전 6±2(정예 ×2)
const COIN_YOGI := 25     # 요기 단계마다 엽전 +25%
const LV_HP := 3          # 레벨 업: 최대 체력 +3, 지금 체력도 +3
const START_WIS := 0      # 시작 깨달음(재료는 없이). 레벨이 오를 때마다 1
const STAT_LV := 5        # 고비 레벨: Lv 5·10·15…마다 능력치 점 1(캐릭터 창에서 공격·방어·이동·기술 중 하나 +1)
var enc_rng := RandomNumberGenerator.new()
var enc_on := true        # E로 끄고 켠다(방 둘러보기)
var steps := 0            # 던전에서 걸은 걸음
var room_steps := 0       # 이 방에 들어선 뒤 걸음
var enc_next := -1        # 이 방에서 다음 숨은 요괴가 나올 걸음(-1 없음)
var last_fight := -1000000   # 마지막 전투가 끝난 걸음
var chapter_wins := 0
var hunt_cells := {}      # 첫 승리를 거둔 방 → 그림자 SHADE_N마리가 저마다 마지막으로 있던 칸(NO_CELL이면 새로 고른다). 이 방의 기습은 끝났다
var hunt_at := {}         # 첫 승리를 거둔 방 → 그림자마다 (다시) 나타나는 걸음(steps가 이만큼이 되면)
var hunt_arts: Array = [] # 지금 방의 떠도는 그림자(자리 번호 HuntArt.slot마다, 없으면 null)
var fight_shade := -1     # 지금 싸우는 그림자의 자리 번호(그림자와 싸우는 게 아니면 -1)
var shade_rng := RandomNumberGenerator.new()
var swing_t := 0.0        # 휘두르는 중(남은 초). 이 동안은 다시 못 휘두른다
var swing_wait := false   # 뛰는 중에 누른 찌르기: 칸에 내려앉으면 바로 찌른다(서서 찌르는 것과 같은 모습)
var thrusting := false    # 밖에서 찌르는 모션 중(_thrust): 이 동안은 다음 칸으로 뛰지 않는다
var fight_view: FightView # 싸우는 중이면 전투 화면
var fight_elite := false
var fight_stage := 1


## 방에 들어섰다(ent: 들어온 문, from: 처음 디딜 방 안 칸): 이 방 첫 숨은 요괴 걸음을 정한다
func _enc_plan(ent: int, from: Vector2i) -> void:
	room_steps = 0
	enc_next = -1
	if hunt_cells.has(room_pos) or room_type.get(room_pos, "field") in ["rest", "boss"] or (story != null and story.ambush()):
		return
	var dmin := _exit_dist(ent, from)
	var hi := maxi(2, (ENC_DEAD + 1 if dmin < 0 else dmin) - 1)
	var quiet := maxi(0, last_fight + ENC_QUIET - steps)
	if quiet > hi:   # 조용한 걸음이 문까지 이어지면 그 뒤 조금 지나서(문을 지나면 다음 방에서 다시 정한다)
		enc_next = quiet + enc_rng.randi_range(2, 8)
	else:
		enc_next = enc_rng.randi_range(mini(hi, maxi(maxi(ENC_MIN, roundi(hi * 0.5)), quiet)), hi)


## from(방 안, 이 칸을 디디는 것이 첫걸음)에서 들어온 문이 아닌 문 어귀(방 가장자리 다섯 칸)까지 걸음 수. 없으면 -1(막다른 방)
func _exit_dist(ent: int, from: Vector2i) -> int:
	var goal := {}
	for d in doors:
		if d == ent:
			continue
		var side := Vector2i(absi(D4[d].y), absi(D4[d].x))
		for k in range(-2, 3):
			goal[door_at(d) + side * k] = true
	if goal.is_empty() or not walkable(from):
		return -1
	var dist := {from: 1}
	var q: Array[Vector2i] = [from]
	var i := 0
	while i < q.size():
		var c: Vector2i = q[i]
		i += 1
		if goal.has(c):
			return dist[c] + 1
		for dd in D4:
			var n: Vector2i = c + dd
			if not dist.has(n) and in_map(n) and walkable(n):
				dist[n] = dist[c] + 1
				q.append(n)
	return -1


## 길 밖의 빈 땅. 문 어귀와 상자·사람 바로 앞, 전리품 위에는 서지 않는다.
func _hunt_ground(c: Vector2i) -> bool:
	if not _obj_ground(c) or not walkable(c) or loot_here().has(c):
		return false
	for d in doors:
		if c.distance_squared_to(door_in(d)) < 4:
			return false
	for d in D4:
		if obj_cells.has(c + d) or box_sprites.has(c + d) or gather_sprites.has(c + d):
			return false
	return true


## 전투가 끝난 손오공의 자리에서 실제로 걸어갈 수 있는 칸들. 숲길에서 끝났을 때만 숲길에서 방 안으로 이어 간다.
func _hunt_distances(block := NO_CELL, from := NO_CELL) -> Dictionary:
	var o: Vector2i = player_cell if from == NO_CELL else from
	var dist := {o: 0}
	var queue: Array[Vector2i] = [o]
	var i := 0
	while i < queue.size():
		var c := queue[i]
		i += 1
		for d in D4:
			var n: Vector2i = c + d
			if n != block and not dist.has(n) and (in_map(n) or not in_map(c)) and walkable(n):
				dist[n] = dist[c] + 1
				queue.append(n)
	return dist


## 그림자가 나타날 자리: 손오공에게서 걸어서 SHADE_FAR걸음 넘게 떨어진 길 밖 빈 땅. 다른 그림자(others)에게서
## SHADE_APART칸 넘게 떨어진 곳을 먼저(모자라면 가장 먼 곳), 그다음 손오공에게서 SHADE_FAR+2걸음쯤을(같으면 방 seed로)
func _shade_spot(from := NO_CELL, others: Array = []) -> Vector2i:
	var dist := _hunt_distances(NO_CELL, from)
	var best := NO_CELL
	var best_s := 1 << 40
	for c in dist:
		if dist[c] < 3 or not _hunt_ground(c) or others.has(c):
			continue
		var s: int = absi(dist[c] - SHADE_FAR - 2) * 1000 + cell_hash(c.x, c.y, room_seed + steps) % 1000
		if dist[c] < SHADE_FAR:
			s += 100000000
		var near := SHADE_APART
		for o in others:
			near = minf(near, Vector2(c).distance_to(Vector2(o)))
		s += int(ceilf(SHADE_APART - near)) * 100000
		if s < best_s:
			best_s = s
			best = c
	return best


## 첫 승리를 거둔 방의 그림자 자리들: 모두 새로 고른다
static func _fresh_cells() -> Array:
	var a := []
	a.resize(SHADE_N)
	a.fill(NO_CELL)
	return a


## 지금 방에 나와 있는 그림자들
func shades() -> Array:
	return hunt_arts.filter(func(s): return s != null)


## c 칸에 보이는 그림자(없으면 null)
func shade_at(c: Vector2i) -> HuntArt:
	for s in shades():
		if s.visible and s.cell == c:
			return s
	return null


## 이긴 방이면 나타날 걸음(hunt_at)이 된 그림자들을 다시 둔다(방에 들어올 때 · 싸움이 끝났을 때). 마지막 칸에서,
## 손오공에게 너무 가까우면(SHADE_FAR걸음 안) 다른 그림자와 떨어진 새 자리. from: 거리를 잴 칸(기본은 손오공 칸, 옆 방에서 들어올 땐 처음 디딜 칸)
func _restore_hunt(from := NO_CELL) -> void:
	for s in shades():
		s.hide()
		s.queue_free()
	hunt_arts.clear()
	hunt_arts.resize(SHADE_N)
	if not hunt_cells.has(room_pos) or room_type.get(room_pos, "field") in ["rest", "boss"]:
		return
	var cells: Array = hunt_cells[room_pos]
	var dist := _hunt_distances(NO_CELL, from)
	for i in SHADE_N:
		var c: Vector2i = cells[i]
		if c != NO_CELL and (not _hunt_ground(c) or int(dist.get(c, 0)) < SHADE_FAR):
			cells[i] = NO_CELL
	for i in SHADE_N:
		if steps >= int(hunt_at[room_pos][i]):
			_spawn_shade(i, from)


## i번째 그림자를 둔다: 마지막 칸이 없으면(NO_CELL) 새 자리(_shade_spot, 다른 그림자에게서 멀리).
## 무리는 나타날 때 챕터의 지금 단계로 정하고, 그 무리가 그대로 싸운다
func _spawn_shade(i: int, from := NO_CELL) -> void:
	var cells: Array = hunt_cells[room_pos]
	var c: Vector2i = cells[i]
	if c == NO_CELL:
		var others := []
		for j in SHADE_N:
			if j != i and cells[j] != NO_CELL:
				others.append(cells[j])
		c = _shade_spot(from, others)
		cells[i] = c
	if c == NO_CELL:
		return
	shade_rng.seed = cell_hash(c.x, c.y, room_seed + steps)
	var s := HuntArt.new()
	s.room = self
	s.slot = i
	s.cell = c
	s.from = c
	s.to = c
	s.position = foot(c)
	s.pack = Fight.new(self, cell_hash(c.x, c.y, room_seed + chapter_wins)).pick_foes(chapter_stage())
	s.visible = enc_on
	hunt_arts[i] = s
	world.add_child(s)


## i번째 그림자가 물러났다(쫓아냈다 · 싸웠다): HUNT_WAIT걸음 뒤 다른 곳에 다시 나타난다. 그 그림(없으면 null)을 돌려준다
func _shade_gone(i: int) -> HuntArt:
	var s: HuntArt = hunt_arts[i] if i < hunt_arts.size() else null
	if i < hunt_arts.size():
		hunt_arts[i] = null
	hunt_cells[room_pos][i] = NO_CELL
	hunt_at[room_pos][i] = steps + HUNT_WAIT
	return s


## 싸움이 끝났다: 싸운 그림자는 물러나고, 숨겨 둔 다른 그림자는 다시 떠돈다(손오공에게 너무 가까우면 떨어진 새 자리)
func _after_shade_fight() -> void:
	if fight_shade >= 0 and hunt_cells.has(room_pos):
		var s := _shade_gone(fight_shade)
		if s != null:
			s.queue_free()
	fight_shade = -1
	_restore_hunt()


## 손오공이 칸에 내려앉았다: 방 안이면 한 걸음 세고, 숨은 요괴 걸음이 되면 싸운다.
## 이긴 방에서는 기습 대신 HUNT_WAIT걸음 뒤 그림자가 나타나고, 그림자 칸을 밟으면 싸운다
func _landed() -> void:
	if lair != null:
		return
	if fight_view != null or sliding:
		return
	if loot_here().has(player_cell):   # 떨어진 장비를 밟으면 줍는다(주머니가 가득 차면 그 자리에 둔다. 재료는 늘)
		if bag.size() < Items.BAG_N or loot_here()[player_cell].has("mat"):
			take_loot(loot_here()[player_cell], player_cell)
		else:
			bubbles.mutter("주머니가 가득 찼군. 일단 여기 두자.")
	if not in_map(player_cell):
		return
	steps += 1
	room_steps += 1
	if not enc_on:
		return
	if hunt_cells.has(room_pos):
		for i in SHADE_N:
			if i < hunt_arts.size() and hunt_arts[i] == null and steps >= int(hunt_at[room_pos][i]):
				_spawn_shade(i)
		var s := shade_at(player_cell)
		if s != null:
			start_fight(s)
	elif enc_next >= 0 and room_steps >= enc_next:
		start_fight()


## 그림자가 손오공을 본다: 손오공이 방 안 SHADE_SEE칸 안
func shade_sees(s: HuntArt) -> bool:
	return in_map(player_cell) and Vector2(s.cell).distance_to(Vector2(player_cell)) <= SHADE_SEE


## 그림자가 멈춰 있어야 할 때: 싸우는 중·창·살펴보기·전체 지도·방 넘어가기
func shade_paused() -> bool:
	return lair != null or fight_view != null or starting_fight or sliding or ui_blocking() or full_map.visible


## 그림자의 다음 칸. 손오공이 방 안 SHADE_SEE칸 안이면 걸어서 가까워지는 칸(길 위도 간다),
## 아니면 길 밖 빈 땅을 떠돈다(바로 전 칸으로 되돌아가지 않고, 가끔 멈춘다. 다른 그림자와 SHADE_KEEP칸 안이면 더 가까워지지 않는다).
## 다른 그림자가 있는(들어가는) 칸으로는 가지 않는다. 제자리면 멈춘다
func shade_next(s: HuntArt) -> Vector2i:
	if shade_sees(s):
		var dist := _hunt_distances()
		var best := s.cell
		var bd: int = dist.get(s.cell, 1 << 20)
		for d in D4:
			var n: Vector2i = s.cell + d
			if dist.has(n) and dist[n] < bd and not _shade_taken(s, n):
				best = n
				bd = dist[n]
		s.chasing = best != s.cell
		if s.chasing:
			return best
	s.chasing = false
	var opts := []
	for d in D4:
		var n: Vector2i = s.cell + d
		if n != s.prev and n != player_cell and _hunt_ground(n) and not _shade_taken(s, n):
			opts.append(n)
	var apart := opts.filter(func(n): return _shade_apart(s, n))
	if not apart.is_empty():
		opts = apart
	if opts.is_empty():
		return s.prev if s.prev != NO_CELL and s.prev != player_cell and in_map(s.prev) and walkable(s.prev) and not _shade_taken(s, s.prev) else s.cell
	if shade_rng.randf() < 0.25:
		return s.cell
	return opts[shade_rng.randi() % opts.size()]


## 다른 그림자가 n 칸에 있거나 들어가는 중이다
func _shade_taken(s: HuntArt, n: Vector2i) -> bool:
	for o in shades():
		if o != s and (o.cell == n or o.to == n):
			return true
	return false


## 떠도는 그림자가 n 칸으로 가도 다른 그림자들과 떨어져 있다(SHADE_KEEP칸 넘게, 아니면 지금보다 가까워지지 않는다)
func _shade_apart(s: HuntArt, n: Vector2i) -> bool:
	for o in shades():
		if o == s:
			continue
		var d_new := Vector2(n).distance_to(Vector2(o.cell))
		if d_new < SHADE_KEEP and d_new < Vector2(s.cell).distance_to(Vector2(o.cell)):
			return false
	return true


## 그림자가 새 칸에 들어섰다: 자리를 기억하고, 손오공 칸이면 싸운다
func shade_moved(s: HuntArt) -> void:
	hunt_cells[room_pos][s.slot] = s.cell
	if s.cell == player_cell and in_map(player_cell) and not shade_paused():
		start_fight(s)


## 찌르기 모션(FightView._stance + _lunge와 같다): 두 손으로 여의봉을 내민 자세(ROW_THRUST)로 d쪽으로 LUNGE픽셀
## 0.06초에 내밀었다 0.09초에 돌아오고, 그동안 여의봉이 앞 칸까지 늘어났다 줄어든다(StaffArt). 끝나면 서 있는 자세로
func _thrust(d: Vector2i) -> void:
	thrusting = true
	pose_row = ROW_THRUST
	step_row = ROW_THRUST
	_show_frame()
	var st := StaffArt.new()
	st.room = self
	st.dir = d
	world.add_child(st)
	var tw := create_tween()
	tw.tween_property(wk_sprite, "position", Vector2(d) * FightView.LUNGE, 0.06)
	tw.tween_property(wk_sprite, "position", Vector2.ZERO, 0.09)
	tw.tween_interval(StaffArt.OUT_T + StaffArt.HOLD_T + StaffArt.IN_T - 0.15)
	tw.tween_callback(func():
		thrusting = false
		pose_row = -1
		step_row = 0
		_show_frame())


## 손오공 바로 앞 칸의 그림자(그 칸으로 들어오는 중이어도, 없으면 null)
func shade_front() -> HuntArt:
	if fight_view != null:
		return null
	var front: Vector2i = player_cell + DIRS[facing]
	for s in shades():
		if s.visible and (s.cell == front or (s.move < 1.0 and s.to == front)):
			return s
	return null


func shade_in_front() -> bool:
	return shade_front() != null


## Space(앞에 열 것이 없을 때): 바라보는 쪽으로 찌른다(전투의 찌르기 자세, 여의봉이 앞 칸까지 늘어난다).
## 바로 앞의 그림자를 맞히면(전투에서 요괴가 찌르기에 맞는 타격감 그대로, _shade_hit) 그림자는 흩어져 사라지고 싸우지 않는다.
## 그 그림자만 HUNT_WAIT걸음 뒤 다른 곳에 다시 나타난다(다른 그림자는 그대로 떠돈다)
func swing() -> bool:
	if swing_t > 0.0 or fight_view != null or starting_fight or sliding or lair != null:
		return false
	# 방 경계 밖에도 손오공이 걸어 다니는 숲길이 있다.
	if not in_map(player_cell) and not walkable(player_cell):
		return false
	if hop_t >= 0.0:   # 뛰는 중: 내려앉으면 찌른다(뛰는 그림에 찌르는 여의봉만 따로 나오지 않게)
		swing_wait = true
		return false
	swing_wait = false
	swing_t = SWING_T
	_thrust(DIRS[facing])
	var s := shade_front()
	if s != null:
		_shade_gone(s.slot)
		s.vanish(StaffArt.OUT_T + FightView.WHITE_T)   # 여의봉 끝이 닿아 맞고(흰 실루엣), 곧 흩어진다
		_shade_hit(s, DIRS[facing])
		return true
	return false


## 찌른 여의봉 끝이 그림자에 닿은 순간(StaffArt.OUT_T 뒤): 전투에서 요괴가 찌르기에 맞는 것과 같다(FightView._impact) —
## 흰 실루엣(WHITE_T) · 닿은 자리(몸 가운데에서 8픽셀 앞) 타격 불꽃 · 불티 · 섬광 · 화면 툭 2픽셀 · 멈칫 STOP_POKE
func _shade_hit(s: HuntArt, d: Vector2i) -> void:
	await get_tree().create_timer(StaffArt.OUT_T).timeout
	if not is_instance_valid(s) or fight_view != null:
		return
	var fx := HitFx.new()
	fx.room = self
	fx.dir = Vector2(d)
	fx.at = (s.position + Vector2(0, HuntArt.MID_Y * K) - fx.dir * 8.0).round()
	add_child(fx)
	s.white = FightView.WHITE_T
	await FightView.hit_stop(get_tree(), FightView.STOP_POKE)


## 요기가 짙을수록 경험치·엽전도 많이: 단계마다 +pct%(1단계 ×1)
static func yogi_mul(st: int, pct: int) -> float:
	return 1.0 + pct / 100.0 * (clampi(st, 1, LAST_STAGE) - 1)


## 첫 조우의 요기로 정한다. 두 방의 정예는 서로 다르다.
func elite_kind(pos: Vector2i, stage: int) -> String:
	if not elite_kinds.has(pos):
		var pool := Fight.elite_pool(stage)
		for kind in elite_kinds.values():
			pool.erase(kind)
		elite_kinds[pos] = pool[cell_hash(pos.x, pos.y, world_seed + 719) % pool.size()]
	return elite_kinds[pos]


## 전투를 시작할 때 무리와 보상을 정한다. 이겨서 오른 단계는 다음 전투부터 적용한다.
## shade: 닿은 떠도는 그림자(그 무리와 싸운다). 싸우는 동안 그림자들은 숨긴다
func start_fight(shade: HuntArt = null) -> void:
	if fight_view != null or starting_fight:
		return
	bubbles.clear()
	fight_mats = {}
	fight_gains = []
	var elite: bool = lair == null and room_type.get(room_pos, "field") == "elite" and room_todo.has(room_pos)
	if lair == null:
		enc_next = -1
	fight_elite = elite
	var stage := chapter_stage()
	fight_stage = stage + (ELITE_UP if elite else 0)
	if elite:
		room_met[room_pos] = true
		icon_known[room_pos] = true   # 정예와 마주치면 탐색률과 관계없이 금관을 표시한다
		room_map.queue_redraw()
	held.clear()
	queued = Vector2i.ZERO
	if full_map.visible:
		set_full_map(false)
	var f := Fight.new(self if lair == null else lair, enc_rng.randi())
	f.inventory = items
	var m: Dictionary = party[0]
	var st := Items.stats(m)
	var h := Fight.make_hero(m["hp"], st.max, player_cell)
	h.atk = st.atk
	h.move = st.move
	h.def = st.def
	h.tech = st.tech
	h.fx = Items.fx(m)
	if m.buffs.has("bless"):
		h.fx["open_guard"] = h.f("open_guard") + FieldEvent.GUARD
		m.buffs.erase("bless")
	h.fx["sd"] = int(h.fx.get("sd", 0)) + Items.up_of(m, "atk")   # 능력치 점 공격 +1은 스킬 직접 피해도 +1
	Skills.start(m)
	h.sk = m.sk.duplicate()
	for id in h.sk.keys():   # 전투에는 켠 액티브만(꺼 둔 것은 이 전투에서 못 쓴다)
		if id != Skills.SIG and not Skills.is_on(m, id):
			h.sk.erase(id)
	h.pas = m.pas.duplicate()
	h.face = DIRS[facing]
	if lair != null:
		lair.arm(f, h)
		_mount_fight(f, Lair.AREA)
		toast_t = 0.0
		toast.hide()
		_refresh_hud()
		return
	var kinds: Array
	if elite:
		kinds = f.elite_pack(stage, elite_kind(room_pos, stage))
	else:
		kinds = shade.pack if shade != null else f.pick_foes(stage)
	if story != null and story.fighting:
		kinds = ["wolfkin", "grunt"] if story.kind == "woodcutter" else ["fox", "grunt"]
	fight_shade = shade.slot if shade != null else -1
	for s in shades():
		s.hide()
	_build_fight_passages()
	var area := f.setup(h, kinds, Vector2i(MW, MH), elite)
	# 이 무리의 장비(무리마다 35%쯤 하나, 정예는 꼭)는 요괴 하나가 지닌다(정예가 있으면 정예): 쓰러지면 그 칸에 떨어진다
	var drop := Items.drop(loot_rng, mini(fight_stage, LAST_STAGE), elite, party[0].lv)
	if not drop.is_empty():
		var fs: Array = f.foes()
		var el: Array = fs.filter(func(u): return u.elite)
		var carrier: Fight.Unit = el[0] if not el.is_empty() else fs[loot_rng.randi_range(0, fs.size() - 1)]
		f.loot_of[carrier.id] = drop
	if first_win_here():   # 그 방 첫 승리: 마지막으로 쓰러지는 요괴가 주재료 하나(무작위)를 떨어뜨린다
		f.last_drop = {"mat": Skills.MAINS[loot_rng.randi_range(0, Skills.MAINS.size() - 1)]}
	f.ground = loot_here()
	f.bag_free = Items.BAG_N - bag.size()
	starting_fight = true
	reveal_rect(area)
	starting_fight = false
	_mount_fight(f, area)
	_refresh_hud()


## 전투 생성과 화면 연출을 분리한다. 자동 진행 시험은 전투만 실행한다.
func _mount_fight(f: Fight, area: Rect2i) -> void:
	_draw_fight_barriers()
	fight_view = FightView.new(self, f, area)
	add_child(fight_view)


## 말풍선을 띄울 캐릭터 그림(발 자리): lead = 대표 캐릭터(손오공). 없으면 null
func speaker(key: String) -> Node2D:
	return player if key == "lead" else null


## 말풍선 꼬리 끝이 발 자리에서 얼마나 위인지(월드 픽셀). 전투 중에는 머리 위 체력 칸(FightView.HEAD, 여러 줄이면 hp_rise) 위로
func speaker_head(key: String) -> float:
	if key == "lead" and fight_view != null and fight_view.fight.hero() != null:
		return -FightView.HEAD + FightView.hp_rise(fight_view.fight.hero().max_hp) + 6.0
	return Bubbles.HEAD


## 말풍선 조각: '이름(이)로군!'(이름은 slot 빛깔, 굵게면 굵게)
static func got_parts(name: String, slot: int, bold := false) -> Array:
	return [[name, slot, bold], Bubbles.josa(name, "이로군!", "로군!")]


## 지금 방의 떨어진 장비(칸 → 아이템). 전투(Fight.ground)도 이것을 그대로 쓴다
func loot_here() -> Dictionary:
	if not ground_loot.has(room_pos):
		ground_loot[room_pos] = {}
	return ground_loot[room_pos]


## 떨어진 장비 그림을 지금 방의 땅 장비에 맞춘다(없어진 칸은 지우고 새 칸은 놓는다)
func _sync_loot() -> void:
	var here := loot_here()
	for c in loot_nodes.keys():
		if not here.has(c):
			if is_instance_valid(loot_nodes[c]):
				loot_nodes[c].queue_free()
			loot_nodes.erase(c)
	for c in here:
		_add_loot_art(c, here[c])


func _add_loot_art(at: Vector2i, it: Dictionary) -> LootArt:
	if loot_nodes.has(at) or world == null:
		return null
	var a := LootArt.new()
	a.it = it
	a.position = foot(at) - Vector2(0, 1)   # 같은 칸에 선 캐릭터보다 한 줄 뒤
	world.add_child(a)
	loot_nodes[at] = a
	return a


## 전투 판정은 모든 드롭을 미리 기록한다. 아직 연출 순서가 오지 않은 물건은 그리지 않는다.
func loot_fall(from: Vector2i, at: Vector2i) -> void:
	var here := loot_here()
	if not here.has(at):
		return
	var art := _add_loot_art(at, here[at])
	if art != null:
		art.fall_from(foot(from) - Vector2(0, 1))


## 이 방에서 이기면 첫 승리(주재료를 떨어뜨린다): 아직 기습이 끝나지 않은 일반 · 정예 방(쉼터 · 두목 방은 아니다)
func first_win_here() -> bool:
	return not hunt_cells.has(room_pos) and room_type.get(room_pos, "field") not in ["rest", "boss"]


## 떨어진 장비를 주웠다: 주머니에(새 아이템 +1), 땅에서는 치운다. 필드에서는 얻은 장비 상자(ui gain)를 띄우고,
## 전투 중에는 대표 캐릭터 머리 위에 '이름(이)로군!'만(fight_gains에 모았다가 전투가 끝나면 한 번에 상자로).
## 재료는 재료 주머니로 보내고 새로 가능한 기술을 안내한다.
func take_loot(it: Dictionary, at: Vector2i) -> void:
	loot_here().erase(at)
	if it.has("mat"):
		_sync_loot()
		_receive_material(it.mat)
		return
	store_gear(it)
	_sync_loot()
	if fight_view == null and not ui.is_open():
		ui.open_gain([it], "장비를 얻었다")
	else:
		if fight_view != null:
			fight_gains.append(it)
		var grade := PartyUI.rar_slot(it.rar)
		bubbles.say("lead", [[got_parts(it.name, grade, it.rar != "m"), PartyUI.gear_key(it), grade, it.rar]])
	_refresh_hud()


func _record_victory() -> void:
	chapter_wins += 1
	if chapter_wins % WINS_PER_STAGE == 0:
		set_yogi(chapter_stage() - 1)


func _show_rewards(result: Dictionary, f: Fight) -> void:
	var m: Dictionary = party[0]
	result.coins = coins - result.coins
	result.levels = int(m.lv) - result.lv
	result.points = int(m.get("pts", 0)) - result.points
	result.healed = int(m.hp) - f.hero().hp
	result.materials = fight_mats
	result.ground = f.ground.size()
	result.stage_up = chapter_wins % WINS_PER_STAGE == 0
	result.options = Skills.newly_available(m, mats, fight_mats, result.levels)
	bubbles.clear()
	held.clear()
	ui.open_result(result, fight_gains)
	fight_gains = []
	fight_mats = {}


func _lair_info() -> Dictionary:
	if room_pos == boss_pos:
		return {"title":"흑풍동", "sub":"흑풍대왕", "slot":7, "lines":["흑풍산을 평정했다." if final_cleared else "곰 문지기 하나와 늑대 요괴 둘이 지킨다.", "가운데 문 앞에서 Space로 들어간다."]}
	var state: Dictionary = room_lair[room_pos]
	var site: Array = LAIR_SITES[state.site]
	var detail: String = site[2]
	var hint: String = LAIR_HINTS[state.prize]
	if state.cleared:
		detail = "굴 안이 조용하다."
		if state.claimed:
			hint = "이미 보상을 받았다." if state.chest_taken else "보물상자가 남아 있다."
		elif not state.chest_taken:
			detail = "보물상자가 남아 있다."
	return {"cave": true, "title": site[0], "sub": site[1], "slot": 7, "line_slots": [4, 7],
		"lines": [detail, hint]}


## 굴 전투의 승리 처리 전용. 바깥 들판의 첫 승리와 그림자 상태에는 손대지 않는다.
func win_lair() -> bool:
	if not room_lair.has(room_pos) or room_lair[room_pos].cleared:
		return false
	room_lair[room_pos].cleared = true
	var m: Dictionary = party[0]
	var mat: String = Skills.MAINS[loot_rng.randi_range(0, Skills.MAINS.size() - 1)]
	mats[mat] = int(mats.get(mat, 0)) + 1
	coins += LAIR_COINS
	gain_xp(m, LAIR_XP)
	fight_mats[mat] = int(fight_mats.get(mat, 0)) + 1
	_record_victory()
	_refresh_hud()
	return true


## 상자와 고유 보상은 각각 한 번. 보상 난수를 분리해 다시 열거나 순서를 바꿔도 결과가 같다.
func _lair_rng(salt: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = cell_hash(room_pos.x, room_pos.y, world_seed + salt)
	return r


func lair_chest_options() -> Array:
	var state: Dictionary = room_lair.get(room_pos, {})
	if state.is_empty() or not state.cleared or state.chest_taken:
		return []
	if not state.has("choices"):
		state.choices = Items.chest_opts(_lair_rng(701), _chest_level())
	return state.choices


func _mark_lair_taken(key: String) -> void:
	var state: Dictionary = room_lair[room_pos]
	state[key] = true
	if state.claimed and state.chest_taken:
		room_todo.erase(room_pos)
	if lair != null:
		lair.claimed = state.claimed
		lair.chest_taken = state.chest_taken
		lair.queue_redraw()
	_refresh_hud()


func claim_lair_chest(index: int) -> bool:
	var opts := lair_chest_options()
	if index < 0 or index >= opts.size() or bag.size() >= Items.BAG_N:
		return false
	store_gear(opts[index])
	_mark_lair_taken("chest_taken")
	return true


func forge_options(leveling := false) -> Array:
	var opts := []
	var state: Dictionary = room_lair.get(room_pos, {})
	if state.is_empty() or not state.cleared or state.claimed or state.prize != "forge":
		return opts
	for slot in Items.SLOTS:
		var it = party[0].eq.get(slot)
		if it == null:
			continue
		if leveling:
			var upgraded := Items.level_up(it, party[0].lv)
			if not upgraded.is_empty():
				opts.append(upgraded)
		elif it.rar == "m":
			opts.append(it)
	return opts


func claim_lair_prize(slot := "", leveling := false) -> bool:
	var state: Dictionary = room_lair.get(room_pos, {})
	if state.is_empty() or not state.cleared or state.claimed:
		return false
	var m: Dictionary = party[0]
	match state.prize:
		"wis":
			m.wis += 1
			bubbles.say("lead", [[[["깨달음 +1", 7, true, "mat:wis"]], "", 7]])
		"spring":
			var healed := Items.heal(m, roundi(Items.max_hp(m) * 0.4))
			if healed == 0:
				bubbles.mutter("아직 쌩쌩한데? 나중에 마시자.")
				return false
			bubbles.mutter("크으, 시원하다! 체력 +%d" % healed)
		"forge":
			if not Items.SLOTS.has(slot) or m.eq.get(slot) == null:
				return false
			var improved := Items.level_up(m.eq[slot], m.lv) if leveling else Items.reforge(m.eq[slot], _lair_rng(702))
			if improved.is_empty():
				return false
			Items.wear(m, slot, improved)
		_:
			return false
	_mark_lair_taken("claimed")
	return true


## 얼음 위에서 전투가 끝나면 녹은 뒤에도 설 수 있는 가장 가까운 땅으로 돌아간다.
func _leave_ice(f: Fight) -> void:
	if not f.ice.has(player_cell) or fight_stand(player_cell):
		return
	for radius in range(1, maxi(MW, MH)):
		for c in Fight.ring(player_cell, radius):
			if in_map(c) and walkable(c):
				place_player(c)
				return


## 승리하면 지급된 보상과 성장 내역을 결과창에 모은다. 바닥에 남은 전리품은 획득에 포함하지 않는다.
## 쓰러지면 새 던전으로 넘어가며 화면 중앙에 알린다.
## 장비: 경험치 +%(xp), 레벨업하면 회복(lv_heal), 끝나면 회복(rest)
func end_fight(how: String) -> void:
	if fight_view == null or how not in ["won", "lost"]:
		return
	toast_t = 0.0
	toast.hide()
	var f: Fight = fight_view.fight
	var m: Dictionary = party[0]
	var g := Items.fx(m)
	_clear_fight_passages()
	if story != null:
		story.battle_ended(how)
	if lair == null and how != "lost":
		_leave_ice(f)
	var result := {"lv": int(m.lv), "start_xp": int(m.xp), "points": int(m.get("pts", 0)), "coins": coins, "xp": 0,
		"title": "정예 요괴 처치" if fight_elite else "전투 승리", "lair": lair != null}
	if lair != null and how != "lost":
		m.hp = f.hero().hp
		fight_view.queue_free()
		fight_view = null
		lair.fighting = false
		held.clear()
		lair.cleared = true
		lair.queue_redraw()
		if not lair.fight_stand(player_cell):
			place_player(Lair.ENTRY)
		if lair.site == 3:
			final_cleared = true
			_record_victory()
			result.title = "흑풍산을 평정했다!"
		elif win_lair():
			result.xp = LAIR_XP
			result.title = "%s 처치" % LAIR_SITES[lair.site][1]
		Items.heal(m, int(g.get("rest", 0)))
		_show_rewards(result, f)
		_refresh_hud()
		return
	if how == "won":
		m["hp"] = f.hero().hp
		var xp := roundi(XP_RANDOM * yogi_mul(fight_stage, XP_YOGI) * (1.5 if fight_elite else 1.0) * (1.0 + int(g.get("xp", 0)) / 100.0))
		var coin := roundi((COIN_RAND + enc_rng.randi_range(-2, 2)) * yogi_mul(fight_stage, COIN_YOGI) * (2.0 if fight_elite else 1.0))
		coins += coin
		result.xp = xp
		var ups := gain_xp(m, xp)
		if ups > 0:
			Items.heal(m, int(g.get("lv_heal", 0)) * ups)
		if fight_elite:
			room_todo.erase(room_pos)
		Items.heal(m, int(g.get("rest", 0)))
	fight_view.queue_free()
	fight_view = null
	last_fight = steps
	if how == "lost":
		fight_gains = []
		fight_mats = {}
		_start_party()
		coins = 0
		bag.clear()
		unseen_items.clear()
		items.clear()
		new_dungeon(randi() % 100000)
		_refresh_hud()
		_banner("손오공이 쓰러졌다… 새 던전에서 다시 시작한다", true)
		return
	_record_victory()
	if first_win_here():   # 첫 승리(일반·정예): 주재료는 마지막 요괴가 떨어뜨렸다(밟으면 줍는다)
		hunt_cells[room_pos] = _fresh_cells()   # 첫 승리: 이 방의 기습은 끝, 이제 떠도는 그림자들(HUNT_WAIT걸음 뒤)
		var at := []
		for i in SHADE_N:
			at.append(steps + HUNT_WAIT)
		hunt_at[room_pos] = at
	_after_shade_fight()
	_show_rewards(result, f)
	_refresh_hud()


## 경험치를 받고 넘치는 만큼 레벨 업(최대 체력 +LV_HP, 지금 체력도. 고비 레벨 STAT_LV마다 능력치 점 1). 오른 레벨 수
static func gain_xp(m: Dictionary, xp: int) -> int:
	m["xp"] += xp
	var n := 0
	while m["xp"] >= xp_need(m["lv"]):
		m["xp"] -= xp_need(m["lv"])
		m["lv"] += 1
		m["max"] += LV_HP
		m["hp"] += LV_HP
		if m["lv"] % STAT_LV == 0:
			m["pts"] = int(m.get("pts", 0)) + 1
		m["wis"] = int(m.get("wis", 0)) + 1   # 레벨마다 깨달음 1(기술창에서 재료와 함께 쓴다)
		n += 1
	return n


## 파티의 남은 능력치 점(캐릭터 버튼 뱃지)
func stat_pts() -> int:
	var n := 0
	for m in party:
		n += int(m.get("pts", 0))
	return n


## 방 사이 숲길의 안쪽 세 줄을 전장에 포함한다. 좁은 골짜기는 기존 절벽을 그대로 둔다.
func _build_fight_passages() -> void:
	for d in doors:
		var outward: Vector2i = D4[d]
		var side := Vector2i(-outward.y, outward.x)
		var end := door_at(d) + outward * (PASSAGE_DEPTH + 1)
		var rocky := stairs.has(end)
		for sign_ in [-1, 1]:
			rocky = rocky or cliff.has(end + side * 3 * sign_)
		for k in range(-2, 3):
			for i in range(PASSAGE_DEPTH + 1):
				var c := end + side * k - outward * i
				if not cliff.has(c):
					fight_passages[c] = FLOOR if i > 0 else (ROCK if rocky else TREE)


func _draw_fight_barriers() -> void:
	for c in fight_passages:
		if fight_passages[c] == FLOOR:
			continue
		var region := _tree_region(c)
		if fight_passages[c] == ROCK:
			region = Rect2(64 + cell_hash(c.x, c.y, room_seed) % 2 * 16, 48, 16, 32)
		var s := _glyph(region, c, Vector2(-8, -31))
		s.modulate.a = 0.0
		s.create_tween().tween_property(s, "modulate:a", 1.0, 0.2)


func _clear_fight_passages() -> void:
	for c in fight_passages:
		if fight_passages[c] == FLOOR or not glyph_at.has(c):
			continue
		var s: Sprite2D = glyph_at[c]
		glyph_at.erase(c)
		var tw := s.create_tween()
		tw.tween_property(s, "modulate:a", 0.0, 0.18)
		tw.tween_callback(s.queue_free)
	fight_passages.clear()


func fight_stand(p: Vector2i) -> bool:
	return walkable(p) if in_map(p) else fight_passages.get(p) == FLOOR


## 전투: 깊은 물 칸(밀리면 빠진다. 걸어서는 못 들어간다)
func fight_deep(p: Vector2i) -> bool:
	return in_map(p) and at(p) == DEEP


## 전투: 낭떠러지 칸(방보다 낮은 아래 변 절벽, 밀리면 떨어진다). 위·옆 변 절벽은 방보다 높은 벽이라 부딪힌다
func fight_drop(p: Vector2i) -> bool:
	return in_map(p) and cliff.has(p) and not cliff_high(p)


## 전투: 물 칸(연못 둘레 얕은 물과 가운데 깊은 물). 불바닥이 붙지 않는다
func fight_water(p: Vector2i) -> bool:
	return pond.has(p)


## 전투: 방 안 칸(나무·바위·물도). 먹구름·뛰어넘기가 고르는 판
func fight_in(p: Vector2i) -> bool:
	return in_map(p) or fight_passages.has(p)


## 전투: 화살·여의봉을 막는 칸(방 밖·나무·바위·절벽·석등·물건). 물은 깊어도 막지 않는다
func fight_shot(p: Vector2i) -> bool:
	if not in_map(p):
		return fight_passages.get(p) != FLOOR
	if lantern_cells.has(p) or obj_cells.has(p):
		return true
	var v := at(p)
	return v == TREE or v == ROCK or v == CLIFF


## 판(r, 방 칸)을 탐색 어둠에서 모두 밝힌다(싸우는 곳은 다 보여야 한다)
func reveal_rect(r: Rect2i) -> void:
	if fow_goal.is_empty():
		return
	for y in range((r.position.y + BORDER) * 2, (r.end.y + BORDER) * 2):
		for x in range((r.position.x + BORDER) * 2, (r.end.x + BORDER) * 2):
			var i := y * fow_w + x
			if i >= 0 and i < fow_goal.size() and fow_goal[i] > 0.0:
				fow_goal[i] = 0.0
				fading[i] = true
	_check_found()


# ---------- 옆 방으로 넘어가기 ----------
## 이웃한 두 방 사이 변에 문이 있는가(던전에서 이어진 변만). 양쪽 방이 같은 변 이름(_edge_key)으로 묻는다
func edge_open(a: Vector2i, d: int) -> bool:
	return links.has(_edge_key(a, d))


## 관음원은 던전의 방 수나 지도 연결에는 넣지 않고 시작 방의 실제 지형에만 길을 낸다.
func _at_temple_road() -> bool:
	return temple_link and room_pos == Vector2i.ZERO and lair == null


func _field_doors() -> Array[int]:
	var out := doors_at(room_pos)
	if _at_temple_road():
		out.append(NORTH)
	return out


func _gate_cell() -> Vector2i:
	return door_at(NORTH) + Vector2i.UP * GATE_DEPTH


func _start_mountain() -> void:
	_enc_plan(NORTH, door_at(NORTH))
	_from_temple()


func _from_temple() -> void:
	held.clear()
	facing = DIRS.find(Vector2i.DOWN)
	place_player(_gate_cell())
	snap_camera()
	_reveal(SEE_T)
	descending = true
	iris.show()
	_iris_frame(1.0, false)
	var tw := create_tween()
	tw.tween_method(_iris_frame.bind(false), 1.0, 0.0, 0.32)
	tw.tween_callback(iris.hide)


func _to_temple() -> void:
	held.clear()
	queued = Vector2i.ZERO
	iris.show()
	var tw := create_tween()
	tw.tween_method(_iris_frame.bind(true), 0.0, 1.0, 0.25)
	tw.tween_callback(_visit_temple)


## 산 전체를 잠시 멈춰 두면 재방문해도 안개·전투까지 남은 걸음·드롭이 그대로 남는다.
func _visit_temple() -> void:
	var temple = load("res://scenes/guanyin.tscn").instantiate()
	temple.arriving = true
	temple.chats = monk_chats
	var layers: Array[CanvasLayer] = []
	for layer in find_children("*", "CanvasLayer", true, false):
		if layer.visible:
			layers.append(layer)
			layer.hide()
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	temple.departed.connect(func():
		process_mode = Node.PROCESS_MODE_INHERIT
		show()
		for layer in layers:
			layer.show()
		camera.make_current()
		_from_temple()
	, CONNECT_ONE_SHOT)
	get_parent().add_child(temple)


func doors_at(pos: Vector2i) -> Array[int]:
	var out: Array[int] = []
	for d in 4:
		if edge_open(pos, d):
			out.append(d)
	return out


## 방 자리의 seed: 처음 가는 자리는 자리로 정하고 기억한다
func seed_at(pos: Vector2i) -> int:
	if not room_seeds.has(pos):
		room_seeds[pos] = cell_hash(pos.x, pos.y, world_seed + 101) % 100000
	return room_seeds[pos]


## 숲길 끝 줄(문에서 바깥으로 둘레 두께만큼)에 서서 바깥쪽(d)으로 누르면 그 문 번호, 아니면 -1
func exit_door(c: Vector2i, d: Vector2i) -> int:
	for x in doors:
		var k := c - door_at(x)
		if D4[x] == d and _corridor(c) and k.x * d.x + k.y * d.y == BORDER:
			return x
	return -1


## 문 x로 나가 옆 방으로(화면 밀기 없이 바로). 그 방을 짓고(처음이면 자리로 seed를 정하고, 가 본 방은 같은 방),
## 손오공은 들어오는 문 숲길 끝 바로 바깥 칸(나간 자리와 같은 줄)에 세운다. hop이면 바로 한 칸 뛰어 들어오기 시작
func go_room(x: int, hop := true) -> void:
	var e: int = OPP[x]
	var k := player_cell - door_at(x)
	var side := Vector2i(k.x * absi(D4[x].y), k.y * absi(D4[x].x))   # 숲길 가운데 줄에서 옆으로 어긋난 만큼
	_save_fow()
	room_pos += D4[x]
	visited[room_pos] = true
	if room_type.get(room_pos, "field") == "boss":
		icon_known[room_pos] = true   # 보스방은 들어서면 보스가 보인다
	_check_boss()
	doors = _field_doors()
	regenerate(seed_at(room_pos))
	place_player(door_at(e) + D4[e] * (BORDER + 1) + side)
	facing = DIRS.find(D4[x])   # 가던 쪽을 보고 선다
	_show_frame()
	_enc_plan(e, door_at(e) + side)
	_restore_hunt(door_at(e) + side)   # 그림자는 들어온 자리에서 떨어진 곳에
	if hop:
		_start_hop(D4[x])


## 옆 방으로 넘어가기(화면 밀기): 지금 화면을 손오공·어둠 막만 빼고 따로 찍어(같은 세계를 보는 보이지 않는 화면, VIS_ROOM·VIS_SUN만)
## 방 아래 층에 깔고 → 옆 방을 지은 뒤 → 카메라를 옛 화면 가운데(새 방 좌표로 옮긴 자리)에서 새 방 화면 가운데로 SLIDE_T초 동안 옮기며
## 찍은 화면도 같은 만큼 밀어낸다. 두 방은 둘레 숲끼리 맞닿아 있다고 본다(방 사이 = 방 + 둘레 두 겹)라 이음매 없이 붙어 움직인다.
## 손오공은 화면에서 감추지 않는다: 옛 자리와 같은 화면 자리(새 방 숲길 끝 바로 바깥)에서 미는 동안 한 칸 스르륵 미끄러져 들어온다.
## 햇빛은 방에 붙어 있어 옛 방 것은 찍은 화면에 담겨 함께 밀려 나가고, 새 방 것은 새 방과 함께 들어온다(세계 자리 무늬라 이음매 없이).
## 옛 방 어둠 막은 옛 자리로 옮겨 밀기가 끝날 때까지 남긴다(찍은 화면 위)
func _leave(x: int) -> void:
	sliding = true
	var from := camera.get_screen_center_position()
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		var vp := get_viewport()
		var sub := SubViewport.new()
		sub.world_2d = vp.world_2d
		sub.size = Vector2i(vp.get_visible_rect().size)
		sub.canvas_cull_mask = VIS_ROOM | VIS_SUN
		sub.canvas_item_default_texture_filter = vp.canvas_item_default_texture_filter
		sub.snap_2d_transforms_to_pixel = vp.snap_2d_transforms_to_pixel
		sub.snap_2d_vertices_to_pixel = vp.snap_2d_vertices_to_pixel
		sub.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(sub)
		sub.canvas_transform = vp.canvas_transform   # 붙인 뒤에 정한다(세계 그림판이 이어져야 받는다)
		await get_tree().process_frame   # 이 프레임에 그려지고, 다음 프레임 처음에 읽는다
		await get_tree().process_frame
		img = sub.get_texture().get_image()
	if img != null and not img.is_empty():
		shot.texture = ImageTexture.create_from_image(img)
		shot.size = get_viewport().get_visible_rect().size
		shot.position = Vector2.ZERO
		shot.visible = true
	var shift := Vector2(D4[x]) * Vector2(MW + BORDER * 2, MH + BORDER * 2) * CS   # 옛 방 → 새 방 좌표
	# 밀기 카메라를 방을 짓기 전에 먼저 쓴다: 쓰던 카메라를 지우면 Godot가 다음 프레임에 새 손오공 카메라를 대신 쓰게 해서
	# 한 프레임 새 방이 보이고 손오공이 사라진다. 밀기 카메라는 다시 짓기에서도 지우지 않는다
	slide_cam = Camera2D.new()
	slide_cam.zoom = camera.zoom
	slide_cam.position = from
	add_child(slide_cam)
	slide_cam.make_current()
	var old_fog := get_node_or_null("Fog")
	if old_fog != null:
		remove_child(old_fog)
	go_room(x, false)
	if old_fog != null:
		old_fog.name = "OldFog"
		old_fog.position -= shift
		add_child(old_fog)
		slide_fog = old_fog
	slide_dir = D4[x]
	slide_from = from - shift
	slide_to = view_center(foot(player_cell + D4[x]))
	slide_cam.position = slide_from
	slide_cam.make_current()
	slide_t = 0.0
	slide_skip = 1


## 화면 밀기 한 프레임. 방을 지은 프레임은 시간이 길게 잡히니 건너뛰고(프레임마다 1/30초까지만 센다).
## 손오공은 뛰지 않고 선 그림 그대로 화면과 같은 빠르기로 한 칸 스르륵 미끄러져 들어온다(옮긴 티가 안 나게)
func _slide_step(delta: float) -> void:
	if slide_skip > 0:
		slide_skip -= 1
		return
	slide_t = minf(1.0, slide_t + minf(delta, 1.0 / 30.0) / SLIDE_T)
	var e := 0.5 - 0.5 * cos(slide_t * PI)
	var a := foot(player_cell)
	player.position = a.lerp(a + Vector2(slide_dir) * CS, e).round()
	idle_t = 0.0   # 미는 동안은 숨쉬기도 멈춘 선 그림
	slide_cam.position = slide_from.lerp(slide_to, e).round()
	shot.position = -(slide_cam.position - slide_from) * slide_cam.zoom
	if slide_t >= 1.0:
		shot.visible = false
		shot.texture = null
		camera.make_current()
		snap_camera()
		slide_cam.queue_free()
		slide_cam = null
		if slide_fog != null:
			slide_fog.queue_free()
			slide_fog = null
		place_player(player_cell + slide_dir)
		sliding = false


## 손오공 카메라: cam_pos가 손오공을 부드럽게 따라가고(CAM_SPEED), 실제 카메라는 그 자리를 한계로 자른 뒤
## 그림판 원점(화면 가운데 - 카메라 × 확대)이 정수 픽셀이 되게 맞춘 자리에 둔다. 화면 크기가 홀수면 가운데가 반 픽셀이라
## 그대로 두면 그림판이 반 픽셀에 서고, 그림마다 반올림이 위아래로 갈려 1픽셀씩 따로 떨린다(움직이다 한 번씩 화면이 떨리던 까닭)
func _follow_camera(delta: float) -> void:
	if camera == null or not is_instance_valid(camera) or player == null:
		return
	var goal: Vector2 = _look_cam() if look != null else player.global_position - position   # 방 노드 자리(전투 화면 툭)는 빼고 따라간다
	cam_pos += (goal - cam_pos) * minf(1.0, CAM_SPEED * delta)
	_place_camera()


## 살펴보는 동안 카메라: 커서가 화면 가장자리 LOOK_EDGE칸 안으로 들어가면 그만큼 민다(가운데로 끌어오지 않는다)
func _look_cam() -> Vector2:
	var p := Vector2(look.cell) * CS + Vector2(CS, CS) / 2.0
	var half := get_viewport().get_visible_rect().size / camera.zoom / 2.0 - Vector2(CS, CS) * LOOK_EDGE
	var c := view_center(cam_pos)
	var g := cam_pos
	for i in 2:
		if p[i] < c[i] - half[i]:
			g[i] = c[i] - (c[i] - half[i] - p[i])
		elif p[i] > c[i] + half[i]:
			g[i] = c[i] + (p[i] - c[i] - half[i])
		else:
			g[i] = c[i]
	return g


## 가린 손오공 비치기: 손오공 바로 아래 줄(발 칸 아래 칸과 그 양옆)의 솟은 기호(나무·대나무·바위)는 y 정렬로 손오공 앞에 그려진다.
## 그림이 손오공 그림과 겹치면 반투명 재질(xray_mat: 손오공 둘레 타원만 반투명)로 바꾸고, 안 겹치게 되면 되돌린다.
## 서 있는 칸의 긴풀·갈대는 일부러 앞에 그리는 것이라 그대로 둔다
func _update_xray() -> void:
	if player == null or wk_sprite == null or not is_instance_valid(wk_sprite):
		return
	var hero := Rect2(wk_sprite.global_position + wk_sprite.offset * K, wk_sprite.region_rect.size * K)
	xray_mat.set_shader_parameter("xray_center", hero.get_center())
	var c := Vector2i(floori(player.position.x / CS), floori(player.position.y / CS))
	var now := {}
	for dx in range(-1, 2):
		var s: Sprite2D = glyph_at.get(c + Vector2i(dx, 1))
		if s != null and is_instance_valid(s) and Rect2(s.position + s.offset * K, s.region_rect.size * K).intersects(hero):
			now[s] = true
	for s in xray_on:
		if not now.has(s) and is_instance_valid(s):
			s.material = null
			s.use_parent_material = true
	for s in now:
		if not xray_on.has(s):
			s.use_parent_material = false
			s.material = xray_mat
	xray_on = now


## 따라가기를 건너뛰고 손오공 자리로 바로(방을 지을 때·넘어가기를 마칠 때)
func snap_camera() -> void:
	if camera == null or player == null:
		return
	cam_pos = player.global_position - position
	_place_camera()


func _place_camera() -> void:
	var vis := get_viewport().get_visible_rect().size
	var z := camera.zoom
	var o := (vis / 2.0 - view_center(cam_pos) * z).round()   # 그림판 원점을 정수 픽셀로
	camera.global_position = (vis / 2.0 - o) / z


## 손오공 카메라가 p를 따라갈 때의 화면 가운데(Camera2D처럼 왼쪽·위 한계 먼저, 그다음 오른쪽·아래 한계로 자른다)
func view_center(p: Vector2) -> Vector2:
	var half := get_viewport().get_visible_rect().size / camera.zoom / 2.0
	var lo := Vector2(camera.limit_left, camera.limit_top)
	var hi := Vector2(camera.limit_right, camera.limit_bottom)
	var c := p
	for i in 2:
		var a := c[i] - half[i]
		if a < lo[i]:
			a = lo[i]
		if a + half[i] * 2.0 > hi[i]:
			a = hi[i] - half[i] * 2.0
		c[i] = a + half[i]
	return c


# ---------- 조작 ----------
## 전체 화면 ↔ 최대화 창
func toggle_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


func set_zoom(i: int) -> void:
	zoom_i = clampi(i, 0, ZOOMS.size() - 1)
	camera.zoom = Vector2.ONE * ZOOMS[zoom_i]
	_place_camera()
	_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if descending or entering_lair() or (story != null and story.calling()):
		return
	if story != null and story.active:
		story.handle(event)
		get_viewport().set_input_as_handled()
		return
	if ui != null and ui.handle(event):   # 창이 떠 있으면 키는 모두 창으로
		get_viewport().set_input_as_handled()
		return
	if look != null:   # 살펴보는 동안은 커서만 움직인다
		if look.handle(event):
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_TAB, KEY_I, KEY_C, KEY_K] \
			and not sliding and not full_map.visible and (fight_view == null or fight_view.can_act()):
		if event.keycode == KEY_TAB:
			set_look(true)
		else:
			open_window({KEY_I: "bag", KEY_C: "char", KEY_K: "train"}[event.keycode])
		get_viewport().set_input_as_handled()
		return
	if fight_view != null:
		if fight_view.handle(event):
			get_viewport().set_input_as_handled()
			return
		if event is InputEventKey and event.keycode in [KEY_R, KEY_N, KEY_M, KEY_B, KEY_ESCAPE]:
			return   # 싸우는 동안은 다시 짓기·새 던전·지도를 막는다
	if lair != null:
		if event is InputEventKey and event.pressed and not event.echo and fight_view == null:
			if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				open_front()
			elif event.keycode == KEY_ESCAPE and hop_t < 0.0:
				cross_lair(_leave_lair)
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(zoom_i - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom_i + 1)
	elif event is InputEventKey and event.pressed and not event.echo and not sliding:
		var key: Key = event.keycode
		if key == KEY_NONE and event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			key = event.physical_keycode
		match key:
			KEY_P:
				cycle_palette()
			KEY_R:
				_save_fow()
				regenerate(room_seed + (-1 if event.shift_pressed else 1))
			KEY_N:
				new_dungeon(randi() % 100000)
			KEY_V:
				set_fow(not fow_on)
			KEY_M:
				set_full_map(not full_map.visible)
			KEY_ESCAPE:
				if full_map.visible:
					set_full_map(false)
			KEY_Z:
				set_zoom((zoom_i + 1) % ZOOMS.size())
			KEY_F11:
				toggle_fullscreen()
			KEY_Y:
				set_yogi(posmod(yogi + (-1 if event.shift_pressed else 1), YOGI_MAX + 1))
			KEY_E:
				enc_on = not enc_on
				for s in shades():
					s.visible = enc_on
				bubbles.mutter("이젠 요괴들이 덤벼들겠군." if enc_on else "요괴 걱정 없이 둘러볼까?")
			KEY_B:
				if in_map(player_cell) and hop_t < 0.0 and not full_map.visible:
					start_fight()
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:   # 앞의 궤짝·작은 함을 연다. 열 것이 없으면 여의봉을 휘두른다(싸우는 동안은 안 된다)
				if fight_view == null and not full_map.visible and not open_front():
					swing()


# ---------- 살펴보기(Tab) · 창 ----------
## 창이 떠 있거나 살펴보는 중(걷기·전투 조작을 멈춘다)
func ui_blocking() -> bool:
	return look != null or (ui != null and ui.is_open()) or (story != null and (story.active or story.calling()))


func set_look(on: bool) -> void:
	if on == (look != null):
		return
	if on:
		look = LookMode.new(self)
		add_child(look)
	else:
		look.queue_free()
		look = null
	held.clear()
	queued = Vector2i.ZERO
	_refresh_ui()


## 창이 닫혔다: 살펴보던 중이면 같은 칸을 다시 보인다
func ui_closed() -> void:
	if story != null:
		story.after_rewards()
	if look != null:
		look.refresh()
	_refresh_ui()


## 주머니 창(bag: I 키 · 주머니 버튼) · 캐릭터 창(char: C 키) 열기, 살펴보기 버튼(look)은 살펴보기(Tab 키와 같다). 창이 이미 떠 있거나 방을 넘어가는 중·전체 지도·살펴보기면 안 연다
func open_window(kind: String) -> void:
	if entering_lair() or story.active or ui.is_open() or sliding or full_map.visible or look != null or (fight_view != null and not fight_view.can_act()):
		return
	if kind == "look":   # 살펴보기 버튼(Tab 키와 같다)
		set_look(true)
		return
	if kind == "bag":
		ui.open_bag(0)
	elif kind == "train":
		ui.open_train(0)
	else:
		ui.open_char(0)
	_refresh_ui()


func _refresh_ui() -> void:
	if look != null and look.panel != null:   # 창이 뜨면 살펴보기 정보 칸은 숨는다(커서는 남는다)
		look.panel.visible = not ui.is_open()
	if fight_view != null:
		fight_view._refresh()
	_refresh_hud()


func look_start() -> Vector2i:
	return player_cell


## 살펴보기 Shift + 방향키가 건너뛰는 캐릭터 칸: 전투 중엔 살아 있는 유닛, 밖에서는 손오공과 사람(어둠 속은 빼고, 넓은 물건은 첫 칸)
func look_people() -> Array:
	if fight_view != null:
		return fight_view.fight.units.filter(func(u): return u.alive()).map(func(u): return u.cell)
	var out := [player_cell]
	if lair != null:
		return out + (lair.reward_cells() if lair.cleared else lair.guard.keys())
	for s in shades():   # 떠도는 그림자(어둠 속에서도 붉은 눈은 보인다)
		if s.visible:
			out.append(s.cell)
	var seen := {}
	for c in obj_cells:
		var kind: String = obj_cells[c]
		if not LOOK_PEOPLE.has(kind) or seen.has(kind):
			continue
		if fow_on and not fow_goal.is_empty() and fow_goal[_cell_fi(c)] > 0.5:
			continue
		seen[kind] = true
		out.append(c)
	return out


func look_ok(c: Vector2i) -> bool:
	if lair != null:
		return lair.fight_in(c) or c == Lair.ENTRY or c in lair.reward_cells()
	return fight_in(c) or walkable(c)


## 커서 아래 요괴가 다음 차례에 칠 수 있는 칸(전투 중에만)
func look_threat(c: Vector2i) -> Dictionary:
	if fight_view == null:
		return {}
	var u: Fight.Unit = fight_view.fight.unit_at(c)
	return fight_view.fight.threat(u) if u != null and not u.ally else {}


## Space: 커서 아래 캐릭터를 자세히(아군 → 캐릭터 창, 요괴 → 요괴 정보)
func look_open(c: Vector2i) -> void:
	if fight_view != null:
		var u: Fight.Unit = fight_view.fight.unit_at(c)
		if u == null:
			return
		if u.ally:
			ui.open_char(0)
		else:
			ui.open_foe(u, fight_view.fight)
	elif c == player_cell:
		ui.open_char(0)
	_refresh_ui()


## 칸 c가 무엇인지: {title, sub, slot(제목 색), hp: [지금, 최대], stats, lines, open(Space로 자세히 볼 수 있나)}
func look_info(c: Vector2i) -> Dictionary:
	if fight_view != null:
		var u: Fight.Unit = fight_view.fight.unit_at(c)
		if u != null:
			return _unit_info(u, c)
	elif c == player_cell:
		var m: Dictionary = party[0]
		var st := Items.stats(m)
		var out := {"title": "손오공", "sub": "Lv %d" % m["lv"], "hp": [m["hp"], st.max], "open": true,
			"stats": "공격 %d · 방어 %d · 이동 %d" % [st.atk, st.def, st.move], "lines": []}
		return out
	if lair != null:
		return lair.inspect(c)
	var sh := shade_at(c)
	if sh != null:   # 어둠 속이어도 붉은 눈은 보인다
		return {"title": "떠도는 그림자", "slot": 6, "sub": "선택 전투 · %d마리" % sh.pack.size(),
			"lines": ["닿으면 싸운다. 가까이 가면 다가온다", "바로 앞에 왔을 때 Space로 찌르면 사라진다", "(10걸음 뒤 다른 곳에 다시 나타난다)"]}
	if fow_on and not fow_goal.is_empty() and fow_goal[_cell_fi(c)] > 0.5:
		return {"title": "어둠", "lines": ["아직 밝히지 않은 곳이다"]}
	if loot_here().has(c) and loot_here()[c].has("mat"):
		var mk: String = loot_here()[c].mat
		return {"mat": mk, "title": Skills.MAT_NAME[mk], "sub": "떨어진 재료 · 주재료", "slot": 7,
			"lines": ["기술창(K)에서 깨달음과 함께 기술을 배우고 연마한다", "밟으면 줍는다"]}
	if loot_here().has(c):
		var it: Dictionary = loot_here()[c]
		return {"equip": PartyUI.gear_key(it), "title": Items.label(it), "sub": "떨어진 장비 · %s %s" % [Items.RAR_NAME[it.rar], Items.SLOT_NAME[it.s]],
			"slot": PartyUI.rar_slot(it.rar), "lines": Items.lines_of(it) + ["밟으면 줍는다"],
			"line_slots": Items.line_rars(it).map(func(r): return PartyUI.rar_slot(r))}
	if gather_sprites.has(c):
		var gk: String = gather_at.get(room_pos, "seal")
		var left := not gathered.has(room_pos)
		return {"mat": gk, "title": GATHER_OBJ[gk], "sub": "채집 · %s" % Skills.MAT_NAME[gk], "slot": 5 if left else 4,
			"lines": [GATHER_LINE[gk] + ". 앞에서 Space로 줍는다" if left else "이미 주웠다. 다시 생기지 않는다"]}
	if box_sprites.has(c):
		var shut := not box_open.has(_box_key(c))
		return {"title": "작은 함" if shut else "빈 함", "slot": 5 if shut else 4,
			"lines": ["열어 봐야 안다(엽전·약초·부적). 앞에서 Space로 연다" if shut else "이미 열었다"]}
	if obj_cells.has(c):
		var kind: String = obj_cells[c]
		if kind == "cave":
			return _lair_info()
		if kind == "chest":
			return {"title": "붉은 궤짝" if room_todo.has(room_pos) else "빈 궤짝", "slot": 6 if room_todo.has(room_pos) else 4,
				"lines": ["앞에서 Space로 열면 장비 셋 중 하나를 가져간다" if room_todo.has(room_pos) else "이미 열었다"]}
		if kind in EVENTS:
			var done := not room_todo.has(room_pos)
			var title: String = FieldEvent.NAMES[kind]
			if done and kind == "woman":
				title = "빈 바구니"
			if done and kind == "woodcutter":
				title = "나무꾼"
			if done and kind == "statue":
				title = "복원한 불상"
			return {"title": title, "slot": 7, "lines": ["이미 살펴봤다."] if done else [FieldEvent.HINTS[kind], "앞에서 Space 또는 Enter"]}
		if kind == "merchant":
			return {"title":"떠돌이 상인", "slot":7, "lines":["장비·소모품·재료를 사고 보관 장비를 판다.", "앞에서 Space 또는 Enter"]}
		if kind == "shrine":
			var note := "휴식·수련·변환 중 한 가지를 고른다."
			if not room_todo.has(room_pos):
				note = "이미 산신의 도움을 받았다."
			elif story.exchanges > 0:
				note = "재료를 한 번 더 변환할 수 있다."
			return {"title":"산신각", "slot":7, "lines":[note]}
	if lantern_cells.has(c):
		return {"title": "석등", "lines": ["지나갈 수 없다. 화살·여의봉을 막는다", "요기가 짙어지면 불이 켜진다"]}
	return _ground_info(c)


## 땅 이름과 설명(전투에 쓰이는 규칙만)
func _ground_info(c: Vector2i) -> Dictionary:
	if fight_view != null and fight_view.fight.ice.has(c):
		return {"title":"얼음", "lines":["전투가 끝날 때까지 걸을 수 있다."]}
	if fight_view != null and fight_view.fight.stones.has(c):
		var when := "이번" if fight_view.fight.stones[c] <= fight_view.fight.turn else "다음"
		return {"title": "돌원숭이", "lines": ["분신이 남긴 바위. %s 아군 차례가 끝나면 사라진다." % when]}
	if lair != null:
		return lair.inspect(c)
	var block := "지나갈 수 없다. 화살·여의봉을 막고, 밀리면 부딪힌다"
	if cliff.has(c) or at(c) == CLIFF:
		if cliff_high(c):
			return {"title": "절벽", "sub": "방보다 높은 바위벽", "lines": ["지나갈 수 없다. 밀리면 부딪힌다"]}
		return {"title": "낭떠러지", "sub": "방보다 낮은 벼랑", "slot": 6, "lines": ["밀려 떨어지면 바로 쓰러진다"]}
	match at(c) if in_map(c) else fight_passages.get(c, FLOOR):
		DEEP:
			return {"title": "깊은 물", "sub": "연못 가운데", "slot": 2,
				"lines": ["걸어서는 못 들어간다. 화살·여의봉은 지나간다", "밀려 빠지면 젖고, 그 안에서는 행동 없이 한 칸씩만"]}
		WATER:
			return {"title": "물", "sub": "얕은 물", "slot": 2, "lines": ["발목까지 차는 물. 지나갈 수 있고 젖지 않는다"]}
		TREE:
			return {"title": "대나무" if is_bamboo(c) else "나무", "slot": 3, "lines": [block]}
		ROCK:
			return {"title": "바위", "lines": [block]}
	if stairs.has(c):
		return {"title": "돌계단", "lines": ["골짜기를 오르내리는 길"]}
	if dirt.has(c):
		return {"title": "흙길", "slot": 5, "lines": ["문과 문을 잇는 길. 석등이 길을 따라 선다"]}
	if tall_sprites.has(c):
		var path: String = tall_sprites[c].texture.resource_path
		if path.contains("reeds"):
			return {"title": "갈대", "slot": 3, "lines": ["물가 갈대. 지나갈 수 있다"]}
		if path.contains("flowers"):
			return {"title": "들꽃", "slot": 3, "lines": ["지나갈 수 있다"]}
		return {"title": "긴풀", "slot": 3, "lines": ["지나갈 수 있다"]}
	return {"title": "풀밭", "slot": 3, "lines": ["지나갈 수 있다"]}


const LOOK_EFFECTS := {"bleed":"출혈", "burn":"화상", "torn":"찢어진 상처", "weak":"약화", "frail":"취약"}


## 전투 중 캐릭터 정보(커서 아래)
func _unit_info(u: Fight.Unit, c: Vector2i) -> Dictionary:
	var f: Fight = fight_view.fight
	var ground: String = _ground_info(c).title
	var lines := []
	if u.poison > 0:
		lines.append("독 %d · 차례 시작에 피해를 받고 1 감소" % u.poison)
	if u.stun > 0:
		lines.append("기절: 다음 차례를 쉰다")
	elif u.hold > 0:
		lines.append("기절: 다음 차례가 시작될 때 깨어난다")
	var water := f.water_status(u)
	if not water.is_empty():
		lines.append(water)
	if u.chase > 0:
		lines.append("추격 %d: 이동 +%d · 맞으면 풀린다" % [u.chase, u.chase])
	var effects := PackedStringArray()
	for id in LOOK_EFFECTS:
		if u.get(id) > 0:
			effects.append("%s %d" % [LOOK_EFFECTS[id], u.get(id)])
	if not effects.is_empty():
		lines.append(" · ".join(effects))
	if u.ally:
		if u == f.hero():
			for key in f.item_buffs:
				lines.append("%s · %d턴" % [Items.CONS[key].name, f.buff_left(key)])
		return {"title": u.name, "sub": ground, "hp": [u.hp, u.max_hp], "open": true, "lines": lines,
			"stats": "공격 %d · 방어 %d · 이동 %d" % [u.atk + u.f("dmg"), u.def, f.move_of(u)]}
	lines.append("붉은 선: 다음 차례에 칠 수 있는 곳" if not f.threat(u).is_empty() else "다음 차례에 칠 수 있는 곳이 없다")
	var boosted := f.inspired(u, u.cell)
	if u.elite:
		var data: Dictionary = Fight.ELITES[u.kind]
		lines.push_front("%s · %s" % [data.title, data.desc])
	elif boosted:
		lines.push_front("무리의 기세 · 공격 +1")
	return {"foe_art": u.art, "elite":u.elite, "line_slots":[7] if u.elite or boosted else [], "title": u.name, "sub": ground, "slot": 7 if u.elite else 4, "hp": [u.hp, u.max_hp], "open": true, "lines": lines,
		"stats": "공격 %d%s · 이동 %d · %s" % [u.atk + int(boosted), " · 방어 %d" % u.def if u.def else "", f.move_of(u), "사거리 %d" % u.reach_l if u.reach_l > 1 else "근접"]}


# ---------- 화면 위 글 ----------
func _build_hud() -> void:
	var under := CanvasLayer.new()   # 방(층 0) 아래: 넘어가기 직전 화면. 새 방은 그 위에 그려지고 손오공도 가려지지 않는다
	under.layer = -1
	add_child(under)
	shot = TextureRect.new()
	shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shot.visible = false
	under.add_child(shot)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	room_map = RoomMap.new()
	room_map.room = self
	room_map.span = Vector2i(2, 1)
	room_map.scale = Vector2.ONE * MAP_SCALE
	room_map.anchor_left = 1.0
	room_map.anchor_right = 1.0
	room_map.offset_left = -room_map.width() * MAP_SCALE - 6
	room_map.offset_right = room_map.offset_left + room_map.width()
	room_map.offset_top = HUD_MARGIN
	room_map.offset_bottom = HUD_MARGIN + room_map.height()
	layer.add_child(room_map)
	yogi_hud = HudArt.new()
	yogi_hud.room = self
	yogi_hud.kind = "yogi"
	layer.add_child(yogi_hud)
	party_hud = HudArt.new()
	party_hud.room = self
	layer.add_child(party_hud)
	full_map = RoomMap.new()
	full_map.room = self
	full_map.full = true
	full_map.scale = Vector2.ONE * MAP_SCALE
	full_map.visible = false
	layer.add_child(full_map)
	toast = Label.new()
	toast.anchor_right = 1.0
	toast.anchor_top = 1.0
	toast.anchor_bottom = 1.0
	toast.offset_top = -34
	toast.offset_bottom = -14
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_font_size_override("font_size", 12)
	toast.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	toast.add_theme_constant_override("outline_size", 5)
	toast.visible = false
	layer.add_child(toast)
	banner = Label.new()
	banner.anchor_right = 1.0
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	banner.add_theme_constant_override("outline_size", 5)
	banner.hide()
	layer.add_child(banner)
	bag_btn = HudButton.new()
	bag_btn.room = self
	layer.add_child(bag_btn)
	train_btn = HudButton.new()
	train_btn.room = self
	train_btn.kind = "train"
	layer.add_child(train_btn)
	char_btn = HudButton.new()
	char_btn.room = self
	char_btn.kind = "char"
	layer.add_child(char_btn)
	look_btn = HudButton.new()
	look_btn.room = self
	look_btn.kind = "look"
	layer.add_child(look_btn)
	bubbles = Bubbles.new()
	bubbles.room = self
	layer.add_child(bubbles)
	var top := CanvasLayer.new()   # 창(주머니·캐릭터 창 · 장비 고르기 · 상인 · 요괴 정보)은 HUD 위에
	top.layer = 3
	add_child(top)
	ui = PartyUI.new(self)
	top.add_child(ui)
	story = FieldEvent.new()
	story.room = self
	top.add_child(story)
	var curtain := CanvasLayer.new()
	curtain.layer = 5
	add_child(curtain)
	iris = ColorRect.new()
	iris.hide()
	iris.material = ShaderMaterial.new()
	iris.material.shader = preload("res://art/glyph/iris.gdshader")
	curtain.add_child(iris)
	iris.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## 화면 표시 새로 고침(지도·파티·요기·주머니 버튼). 왼쪽 위 안내 글은 없앴다(조작은 README).
## 파티·엽전·요기·새 아이템 수가 바뀌면 부른다. 알림 글은 파티 HUD와 주머니 버튼 사이 남은 폭의 가운데에(파티가 넷이 되어도 겹치지 않게)
func _refresh_hud() -> void:
	if room_map != null:
		room_map.queue_redraw()
	if party_hud != null:
		party_hud.rebuild()
		yogi_hud.rebuild()
		# 전투 동안: 파티·엽전 HUD를 숨기고(체력은 손오공 머리 위에), 알림 글은 화면 폭 가운데·스킬 칸 위로
		var fighting := fight_view != null
		party_hud.visible = not fighting and not full_map.visible and not (ui != null and ui.is_open()) and not (story != null and story.active)
		if room_map != null:   # 세 창(화면 전체 반투명 쪽)이 떠 있으면 작은 지도 · 요기도 숨긴다: 쪽 뒤에는 방만 비친다
			room_map.visible = lair == null and not full_map.visible and not (ui != null and ui.is_open() and ui.full())
			yogi_hud.visible = room_map.visible
		bag_btn.refresh()
		train_btn.refresh()
		char_btn.refresh()
		look_btn.refresh()
		bag_btn.visible = party_hud.visible and look == null   # 살펴보기 정보 칸·키가 그 자리에 뜬다
		train_btn.visible = bag_btn.visible
		char_btn.visible = bag_btn.visible
		look_btn.visible = bag_btn.visible
		toast.offset_left = 0 if fighting else HUD_MARGIN + party_hud.size_d.x * MAP_SCALE + HUD_MARGIN
		toast.offset_right = 0 if fighting else look_btn.offset_left - HUD_MARGIN
		toast.offset_top = -34 - (FightView.BAR_UP + 4 if fighting else 0)
		toast.offset_bottom = -14 - (FightView.BAR_UP + 4 if fighting else 0)
	if full_map != null and full_map.visible:
		_fit_full_map()


## 검은 바탕 + 칸마다 기호: 빈 땅은 대부분 비우고 가끔 풀포기, 흙길은 이어진 흙 띠(가끔 돌), 물은 물결과 물가 테두리
## 절벽 그림(땅 층, 도트 = 화면 2픽셀): 칸 타일을 쌓지 않고 세계 도트 좌표로 이어서 그린다(옆 칸과 무늬가 이어진다).
## 윤곽은 칸이 아니라 도트 단위 마스크(_in): 절벽 칸에서 바깥으로 튀어나온 모서리는 45도로 깎고(CHAMFER도트), 안쪽으로 꺾인
## 모서리는 열린 칸 쪽으로 45도로 조금 채운다(FILL도트). 그래서 모서리가 직각 성벽이 아니라 대각선 바위 면으로 돈다.
## 걸을 수 있는 칸은 그대로(칸 단위). 마스크 경계에서 그린다:
##  - 얼굴: 아래가 마스크 밖인 점부터 위로 CLIFF_FACE칸(48도트)까지 마스크 안을 따라 솟는다. 윗선은 들쭉날쭉(노이즈로 0~5도트 깎임).
##    대각선 경계에서는 열마다 밑선이 한 도트씩 달라 비스듬한 평행사변형 면이 된다.
##    면은 세로로 길쭉한 셀 노이즈 조각(바위 기둥·판): 조각마다 빛 쪽 2번 또는 그늘 1번, 조각 사이 금은 비우고(검은 틈),
##    윗선 아래 네 줄은 빛 맺힌 턱(빛 조각 4번·그늘 조각 2번), 맨 아래 세 줄은 발치 그늘 1번. 면은 세계 도트 ROW(3)줄에 한 줄만
##    칠하고(나무보다 듬성한 줄무늬), 턱만 두 줄에 한 줄로 또렷하게. 금(CRACK)이 넓어 줄이 군데군데 끊긴다
##  - 벼랑: 위가 마스크 밖(열린 땅, 방 땅 끝 = 내려다보는 쪽)인 점부터 아래로 CLIFF_DROP칸(32도트) 내려가다 아랫선이 성기게
##    끊겨 어둠으로 사라진다(남쪽을 보는 면이라 보인다. 아래 방에서 보면 같은 변이 솟은 절벽이라 높이가 맞는다)
##  - 옆벽: 옆이 마스크 밖(열린 땅)이고 위아래는 마스크 안인 점(경계가 곧게 서는 곳)부터 안쪽 8도트에 세로 바위 벽(바깥 두 도트는 곧은 모서리: 서쪽을 보면 빛 4·2번,
##    동쪽을 보면 2·1번, 안쪽은 바위 면). 숲길이 절벽을 지나면 양옆에 벽이 서서 골짜기로 보인다
##  - 꼭대기 윗면과 낭떠러지 아래는 그리지 않는다(검정, 어둠 막이 덮는다): 보이지 않는 게 낫다.
##    벼랑 얼굴은 아래로 갈수록 짙은 1번으로 어두워지고 땅 끝 턱에 풀이 걸친다. 솟은 절벽 바로 앞 땅은 땅 층이 그늘로 어둡게 그린다
##  - 판(방 + 둘레) 밖은 가장자리 칸을 이어 본다: 옆 방으로 절벽이 이어지면 거기서 얼굴·벽을 그리지 않는다
## 그리는 순서: 옆벽 → 벼랑 → 얼굴(얼굴이 맨 위)
class CliffArt extends Node2D:
	const CHAMFER := 11           # 튀어나온 모서리를 깎는 크기(도트, 칸 16)
	const FILL := 9               # 꺾여 들어간 모서리를 채우는 크기(도트)
	const ROW := 3                # 바위 면은 세계 도트 ROW줄에 한 줄만 칠한다(턱·모서리는 두 줄에 한 줄로 또렷하게)
	const CRACK := -0.8           # 조각 사이 금 문턱(클수록 금이 넓어 줄이 군데군데 끊긴다)
	var room
	var rock := FastNoiseLite.new()
	var crack := FastNoiseLite.new()
	var rim := FastNoiseLite.new()
	var corner := {}              # 칸 → 모서리 비트(1 북서·2 북동·4 남서·8 남동). 절벽 칸이면 깎기, 열린 칸이면 채우기

	func _ready() -> void:
		for n in [rock, crack]:
			n.noise_type = FastNoiseLite.TYPE_CELLULAR
			n.frequency = 0.16
			n.cellular_jitter = 0.9
			n.seed = room.room_seed + 3
		rock.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
		crack.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		rim.seed = room.room_seed + 5
		rim.frequency = 0.18

	## 칸이 절벽인가(판 밖은 가장 가까운 판 안 칸을 본다: 옆 방으로 이어진다)
	func _c(p: Vector2i) -> bool:
		var B: int = room.BORDER
		p = Vector2i(clampi(p.x, -B, room.MW + B - 1), clampi(p.y, -B, room.MH + B - 1))
		return room.cliff.has(p)

	func _corners() -> void:
		corner.clear()
		var B: int = room.BORDER
		var dirs := [[Vector2i(-1, -1), 1], [Vector2i(1, -1), 2], [Vector2i(-1, 1), 4], [Vector2i(1, 1), 8]]
		for y in range(-B, room.MH + B):
			for x in range(-B, room.MW + B):
				var p := Vector2i(x, y)
				var me: bool = room.cliff.has(p)
				if not me and room.is_tree(p):
					continue
				var bits := 0
				for d in dirs:
					var v: Vector2i = d[0]
					var a := _c(p + Vector2i(v.x, 0))
					var b := _c(p + Vector2i(0, v.y))
					var c := _c(p + v)
					if me and not a and not b and not c:
						bits |= d[1]           # 튀어나온 모서리: 깎는다
					elif not me and a and b and c:
						bits |= d[1]           # 꺾여 들어간 모서리: 채운다
				if bits != 0:
					corner[p] = bits

	## 도트 (X, Y)가 절벽 마스크 안인가
	func _in(X: int, Y: int) -> bool:
		var p := Vector2i(floori(X / 16.0), floori(Y / 16.0))
		var me := _c(p)
		var bits: int = corner.get(p, 0)
		if bits == 0:
			return me
		var dx := X - p.x * 16
		var dy := Y - p.y * 16
		var r := CHAMFER if me else FILL
		var hit := (bits & 1 and dx + dy < r) or (bits & 2 and 15 - dx + dy < r) \
			or (bits & 4 and dx + 15 - dy < r) or (bits & 8 and 30 - dx - dy < r)
		return me != hit

	## 마스크 밖 도트가 열린 땅인가(숲 쪽 경계에는 벽·벼랑을 그리지 않는다)
	func _open_at(X: int, Y: int) -> bool:
		return not room.is_tree(Vector2i(floori(X / 16.0), floori(Y / 16.0)))

	## 바위 면 한 점의 번호: 세로로 길쭉한 조각(가로 1 : 세로 0.4)마다 빛·그늘, 조각 사이 금이면 -1(비움)
	func _rock(X: int, Y: int) -> int:
		if crack.get_noise_2d(X, Y * 0.4) < CRACK:
			return -1
		return 2 if rock.get_noise_2d(X, Y * 0.4) > -0.15 else 1

	func _dot(X: int, Y: int, i: int) -> void:
		draw_rect(Rect2(X * 2, Y * 2, 2, 2), RoomDesign.ix(i))

	func _draw() -> void:
		_corners()
		# 경계가 지나는 칸: 절벽 칸 가운데 여덟 이웃에 절벽 아닌 칸이 있는 것 + 채우는 칸
		var edge := {}
		for c in room.cliff:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if not _c(c + Vector2i(dx, dy)):
						edge[c] = true
		for c in corner:
			edge[c] = true
		var faces := []
		var drops := []
		var rim_dots: Array[Vector2i] = []   # 모서리 없는 절벽 칸은 가장자리 줄만 경계가 될 수 있다
		for i in 16:
			rim_dots.append(Vector2i(i, 0))
			rim_dots.append(Vector2i(i, 15))
			if i > 0 and i < 15:
				rim_dots.append(Vector2i(0, i))
				rim_dots.append(Vector2i(15, i))
		var all_dots: Array[Vector2i] = []
		for dy in 16:
			for dx in 16:
				all_dots.append(Vector2i(dx, dy))
		for c in edge:
			var bent := corner.has(c)
			for d in (all_dots if bent else rim_dots):
				var X: int = c.x * 16 + d.x
				var Y: int = c.y * 16 + d.y
				if bent and not _in(X, Y):
					continue
				if not _in(X, Y + 1):
					faces.append(Vector2i(X, Y))
				if not _in(X, Y - 1) and _open_at(X, Y - 1):
					drops.append(Vector2i(X, Y))
				# 옆벽은 경계가 곧게 서는 곳만(위아래가 다 마스크 안): 대각선 경계는 얼굴·벼랑이 맡는다.
				# 대각선에서도 벽을 그리면 얼굴 턱과 벽 모서리 줄이 나란히 두 번 그어진다
				var upright := _in(X, Y - 1) and _in(X, Y + 1)
				if upright and not _in(X - 1, Y) and _open_at(X - 1, Y):
					_wall(X, Y, 1)
				if upright and not _in(X + 1, Y) and _open_at(X + 1, Y):
					_wall(X, Y, -1)
		for d in drops:
			_drop(d.x, d.y)
		for f in faces:
			_face(f.x, f.y)

	## 얼굴 한 열: 밑점 (X, Yb)에서 위로
	func _face(X: int, Yb: int) -> void:
		var top_k: int = room.CLIFF_FACE * 16 - 1 - int((rim.get_noise_2d(X, 0.0) * 0.5 + 0.5) * 5.0)
		var k_end := top_k
		for k in top_k + 1:
			if not _in(X, Yb - k):
				k_end = k - 1
				break
		for k in k_end + 1:
			var Y := Yb - k
			var lip := k >= k_end - 4
			if Y % (2 if lip else ROW) != 0:
				continue
			var i := _rock(X, Y)
			if i < 0:
				continue
			if lip:
				i = 4 if i == 2 else 2          # 윗선 턱
			elif k <= 3:
				i = 1                           # 발치 그늘
			_dot(X, Y, i)

	## 옆벽 한 줄: 바깥 점 (X, Y)에서 안쪽(dir: 1 오른쪽·-1 왼쪽)으로 8도트. dir 1이면 서쪽을 보는 벽(빛)
	func _wall(X: int, Y: int, dir: int) -> void:
		var lit := dir == 1
		for w in 8:
			var x := X + w * dir
			if not _in(x, Y):
				break
			if w <= 1:
				if w == 1 and Y % 2 != 0:
					continue
				_dot(x, Y, (4 if w == 0 else 2) if lit else (2 if w == 0 else 1))
				continue
			if Y % ROW != 0:
				continue
			var i := _rock(x, Y)
			if i < 0 or (w >= 6 and (x + Y) % 3 == 0):
				continue
			_dot(x, Y, i)

	## 벼랑 한 열: 윗점 (X, Yt)에서 아래로
	func _drop(X: int, Yt: int) -> void:
		var end_k: int = room.CLIFF_DROP * 16 - 1 - int((rim.get_noise_2d(X, 80.0) * 0.5 + 0.5) * 9.0)
		for k in end_k + 1:
			var Y := Yt + k
			if not _in(X, Y):
				break
			if Y % (2 if k <= 3 else ROW) != 0:
				continue
			var i := _rock(X, Y)
			if i < 0:
				continue
			if k <= 3:
				i = 4 if i == 2 else 2          # 땅 끝 턱
				if (X * 13 + Yt) % 7 == 0:
					i = 3                       # 땅 끝에 걸친 풀
			elif k > end_k * 0.45:
				i = 1                           # 아래로 갈수록 어둡다(낭떠러지 속으로)
				if k > end_k - 8 and (X * 7 + k) % 3 == 0:
					continue                    # 아랫선은 성기게 끊겨 어둠으로
			_dot(X, Y, i)


class GlyphGround extends Node2D:
	var room
	var tex: Texture2D
	var path_tex: Texture2D

	func _draw() -> void:
		var B: int = room.BORDER
		draw_rect(Rect2(Vector2(-B, -B) * 32, Vector2(room.MW + B * 2, room.MH + B * 2) * 32), Color.BLACK)
		for y in range(-B, room.MH + B):
			for x in range(-B, room.MW + B):
				var p := Vector2i(x, y)
				var h: int = RoomDesign.cell_hash(x, y, room.room_seed)
				var src := Vector2i(-1, -1)
				if room.cliff.has(p):
					pass   # 절벽은 CliffArt가 그린다. 꼭대기 윗면·낭떠러지 아래는 보이지 않게 검게 둔다
				elif room.stairs.has(p):
					_stair_cell(p)
				elif room.in_map(p) and room.at(p) == room.WATER:
					# 얕은 물: 잠긴 풀포기가 비친다(밝기 2/3 = 번호 한 단계 아래: 빛 쪽 3번 → 그늘 쪽 2번)
					draw_texture_rect_region(tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(h % 4, 0) * 16, Vector2(16, 16)), Color(0.667, 0.667, 0.667))
				elif room.in_map(p) and room.at(p) == RoomDesign.DEEP:
					pass   # 깊은 물 안은 비워 둔다(물가 선과 잔물결이 따로 그린다)
				elif room.dirt.has(p):
					_path_cell(p, h)
				elif room.tall.has(p):
					pass   # 긴풀이 덮는다
				elif (room.in_map(p) and room.at(p) == room.FLOOR) or (not room.in_map(p) and not room.border_trees.has(p) and not room.cliff.has(p)):
					var k := h % 20
					src = Vector2i(k % 4, 0) if k >= 2 else Vector2i(-1, -1)   # 열에 아홉은 풀포기
				elif room.in_map(p) and room.at(p) == room.ROCK:
					src = Vector2i(3, 0)
				if src.x >= 0:
					# 솟은 절벽 바로 앞(바로 위 칸이 얼굴 밑단) 땅은 절벽 그늘: 풀포기를 한 단계 어둡게(밝기 2/3 = 번호 한 단계 아래)
					var shade: bool = not room.cliff.has(p) and room.cliff.has(p + Vector2i.UP) and room.cliff_high(p + Vector2i.UP)
					draw_texture_rect_region(tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(src) * 16, Vector2(16, 16)), Color(0.667, 0.667, 0.667) if shade else Color.WHITE)

	## 돌계단 한 칸(골짜기 바닥 전체): 세계 도트 네 줄마다 계단 한 단(맨 윗줄 디딤판 끝은 빛 맺힌 4번, 군데군데 2번 · 그 아래 챌판 2번(한 칸 건너) ·
	## 그늘 1번 · 빈 줄). 남쪽을 보는 챌판이 보여 골짜기를 오르는 쪽(북쪽)으로 단이 이어진다. 옆 칸과 단이 이어진다(세계 도트 줄로 센다)
	func _stair_cell(p: Vector2i) -> void:
		for dy in 16:
			var Y := p.y * 16 + dy
			var ph := posmod(Y, 4)
			if ph == 3:
				continue
			for dx in 16:
				var X := p.x * 16 + dx
				var i := -1
				if ph == 0:
					i = 4 if posmod(X * 7 + p.y * 3, 11) > 2 else 2
				elif ph == 1:
					i = 2 if X % 2 == 0 else -1
				else:
					i = 1
				if i >= 0:
					draw_rect(Rect2(X * 2, Y * 2, 2, 2), RoomDesign.ix(i))

	## 흙길 한 칸: 이어진 띠로 보이게 네 귀퉁이(8×8 도트)를 따로 고른다. 귀퉁이 쪽 가로·세로·대각 이웃이 흙길인지로
	## path.png의 0 외딴 · 1 세로로 이어짐 · 2 가로로 이어짐 · 3 안쪽 모서리 · 4 가득 중 같은 귀퉁이를, 닳은 정도(room.path_wear) 줄에서 붙인다.
	## 옅은 귀퉁이가 둘 이상인 칸은 둘에 하나꼴로 길 위에 풀포기가 올라오고, 옅은 데가 없는 칸은 다섯에 하나꼴로 돌(path.png 0줄 5~7)
	func _path_cell(p: Vector2i, h: int) -> void:
		var faded := 0
		for qy in 2:
			for qx in 2:
				var s := Vector2i(qx * 2 - 1, qy * 2 - 1)
				var k := path_case(room.dirt.has(p + Vector2i(s.x, 0)), room.dirt.has(p + Vector2i(0, s.y)), room.dirt.has(p + s))
				var w: int = room.path_wear(p, qx, qy)
				if w == 2:
					faded += 1
				draw_texture_rect_region(path_tex, Rect2(Vector2(p) * 32 + Vector2(qx, qy) * 16, Vector2(16, 16)), Rect2(Vector2(k * 16 + qx * 8, w * 16 + qy * 8), Vector2(8, 8)))
		if faded >= 2 and h % 2 == 0:
			draw_texture_rect_region(tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(3, 0) * 16, Vector2(16, 16)))
		elif faded == 0 and h % 5 == 0:
			draw_texture_rect_region(path_tex, Rect2(Vector2(p) * 32, Vector2(32, 32)), Rect2(Vector2(5 + (h / 5) % 3, 0) * 16, Vector2(16, 16)))

	## 귀퉁이 그림 고르기: 옆(가로)·위아래(세로)·대각 이웃이 흙길인가
	static func path_case(side: bool, vert: bool, diag: bool) -> int:
		if not side and not vert:
			return 0
		if not side:
			return 1
		if not vert:
			return 2
		return 4 if diag else 3


## 긴풀 한 칸(tall_grass.png: 줄 = 모양, 열 = 왼쪽 2·1 · 선 것 · 오른쪽 1·2 · 갈라짐 1·2). 풀잎 끝을 용수철 둘로 움직인다:
## - 눕기(lean, -2~2도트): 옆으로 지나가면 가는 쪽으로 밀렸다가 되튕겨 한 번 살짝 반대로 넘어간 뒤 선다(덜 감쇠한 용수철)
## - 갈라짐(part, 0~2도트): 위아래로 들어오면 잎이 양옆으로 갈라지고, 손오공이 서 있는 동안은 살짝 갈라진 채로 있다가 떠나면 닫힌다
## - 바람: 몇 초에 한 번 바람 앞머리가 왼쪽에서 오른쪽으로 방을 훑고, 지나가는 칸마다 오른쪽으로 살짝 민다
## 내려앉을 때는 풀 조각 둘이 도트 하나 크기로 튀었다 떨어진다
class TallGrass extends Sprite2D:
	const STIFF := 180.0         # 용수철 세기
	const DAMP := 7.0            # 감쇠: 2도트 눕고 → 1도트 되넘어가고 → 선다(0.4초쯤)
	const LAND_PUSH := 38.0      # 내려앉을 때 미는 세기(끝이 2도트까지)
	const LEAVE_PUSH := 21.0     # 떠날 때(1도트)
	const GUST_PUSH := 22.0      # 바람(1도트)
	const GUST_EVERY := 7.0      # 바람 주기(초)
	const GUST_SPEED := 9.0      # 바람이 지나가는 빠르기(칸/초)
	var variant := 0
	var cell := Vector2i.ZERO
	var lean := 0.0
	var lean_v := 0.0
	var part := 0.0
	var part_v := 0.0
	var part_rest := 0.0         # 손오공이 서 있으면 1(살짝 갈라짐)
	var gust_d := -99.0          # 지난 프레임 바람 앞머리와의 거리
	var bits: Array = []         # 튀는 풀 조각 [자리, 속도, 남은 시간](도트 단위)
	var shown := -1              # 지금 그림 열
	var sway := 0.0              # 평소 살랑임 크기(누움 도트). 물가 갈대만 쓴다(긴풀은 0)
	var splashy := true          # 내려앉을 때 풀 조각이 튀는가

	func _ready() -> void:
		show_col(2)

	func show_col(c: int) -> void:
		shown = c
		region_rect = Rect2(c * 16, variant * 16, 16, 16)
		if has_meta("refl"):   # 물에 비친 그림도 같이
			(get_meta("refl") as Sprite2D).region_rect = region_rect

	## 손오공이 d쪽으로 지나가며 민다. 옆이면 눕고, 위아래면 갈라진다
	func push(d: Vector2i, strength: float) -> void:
		if d.x != 0:
			lean_v += d.x * strength
		else:
			part_v += strength

	func splash() -> void:
		if not splashy:
			return
		var h := RoomDesign.cell_hash(cell.x, cell.y, int(Time.get_ticks_msec()))
		bits = []
		for k in 2:
			var vx := float((h >> (k * 4)) % 9 - 4) * 4.0
			bits.append([Vector2(float((h >> (k * 3 + 1)) % 9) - 4.0, -6.0), Vector2(vx, -30.0 - float(k) * 8.0), 0.4])

	func _process(delta: float) -> void:
		var dt := minf(delta, 1.0 / 30.0)
		var front := fmod(Time.get_ticks_msec() / 1000.0, GUST_EVERY) * GUST_SPEED - 4.0   # 바람 앞머리(칸 x)
		var gd := front - float(cell.x) - float(cell.y) * 0.3
		if gust_d < 0.0 and gd >= 0.0 and gd < 2.0:
			lean_v += GUST_PUSH
		gust_d = gd
		var rest := 0.0
		if sway > 0.0:   # 평소 살랑임: 칸마다 박자가 다른 느린 물결 둘을 겹쳐 쉬는 자리를 옮긴다
			var t := Time.get_ticks_msec() / 1000.0
			var ph := float(RoomDesign.cell_hash(cell.x, cell.y, 9) % 628) / 100.0
			rest = sway * (0.7 * sin(t * 1.3 + ph) + 0.3 * sin(t * 2.9 + ph * 1.7))
		lean_v += (-STIFF * (lean - rest) - DAMP * lean_v) * dt
		lean += lean_v * dt
		part_v += (-STIFF * (part - part_rest) - DAMP * part_v) * dt
		part += part_v * dt
		var lp := clampi(roundi(lean), -2, 2)
		var pp := clampi(roundi(part), 0, 2)
		var c := 2 + lp   # 옆으로 눕는 움직임이 먼저, 멈춰 있으면 갈라짐
		if absf(lean) < 0.5 and pp > 0:
			c = 5 + pp - 1
		if c != shown:
			show_col(c)
		if not bits.is_empty():
			for b in bits:
				b[1].y += 120.0 * delta
				b[0] += b[1] * delta
				b[2] -= delta
			bits = bits.filter(func(b): return b[2] > 0.0)
			queue_redraw()

	func _draw() -> void:
		for b in bits:
			draw_rect(Rect2((b[0] as Vector2).floor(), Vector2(1, 1)), RoomDesign.ix(3))


## 방 지도(아이작식, 도트 기호 칸, 기획: 걸어서 알아내는 방 지도). 작은 지도는 화면 오른쪽 위에 지금 방을 가운데 두고 좌우 span.x칸·위아래 span.y칸(2·1),
## 두 배 도트(MAP_SCALE). 전체 지도(full, M)는 화면 대부분을 덮는 판(panel)에 네 배 도트로, 가운데(view)를 방향키로 민다(판 가장자리는 잘라 그린다).
##  - 처음엔 시작방만, 가 본 방에서 문으로 이어진 안 가 본 방은 짙은 1번 '?'
##  - 방 정체가 드러나면(icon_known: 방 물건을 보거나 물건 없는 방을 다 둘러봄, 보스방은 들어설 때. 시작방은 처음부터) 그 방 종류 기호(7×7 ICON)가 붙는다:
##    시작방(절)·보물(상자)·상인(엽전)·쉼터(모닥불)·사건(두루마리)·정예(금관)·보스(요괴 탈). 가 봤지만 아직 정체를 모르는 방은 점 셋(덜 뒤짐, 2번).
##    들판은 기호 없는 빈칸, 정예방은 정예와 싸우기 전에는 들판처럼 보인다
##  - 할 일이 남은 방(room_todo)은 제 색 기호에 그늘 쪽 2번 테두리(밝게), 끝난 방은 기호·테두리 모두 짙은 1번(흐리게)
##  - 중간보스 굴이 있는 들판 방은 굴 입구를 보면 칸 오른쪽 위에 작은 굴 입구('중' 표시, 흙길 5번)
##  - 지금 방: 흰 4번 테두리(지도에 하나뿐). 안은 정체가 드러났으면 기호·빈 방이면 빈칸, 아직 모르면 '?'(탐색 중, 모른 채 나오면 점 셋). 손오공 얼굴은 그리지 않는다
##  - 보스방 바로 옆 방에 들어서면 보스방이 붉은 6번 테두리로 뜨고, 그 문 이음선은 붉은 봉인 문(두 줄 굵기에 금빛 점)
##  - 문: 가 본 방의 문마다 옆 칸으로 이음선(흙길 5번)
## 바탕은 검정, 바깥 테두리는 어두운 회색 실선(다른 창과 같은 FightView.draw_box · line_col). 색은 장면 팔레트(맑은 날 색)를 따른다
class RoomMap extends Control:
	const CW := 11                # 방 한 칸(픽셀)
	const CH := 11
	const GAP := 3                # 칸 사이(문 이음선이 지나간다)
	const EDGE := 1               # 바깥 테두리
	const BG_ALPHA := 0.6           # 작은 지도 바탕 불투명도(방 칸 안은 다 까맣게)
	const FULL_BG_ALPHA := 0.8      # 전체 지도는 화면 대부분을 덮으니 더 진하게
	const ICON := {   # 7×7. 숫자는 팔레트 번호
		"start": ["...7...", ".66666.", "6666666", ".1.1.1.", ".1.1.1.", ".1.5.1.", "1111111"],
		"treasure": ["..777..", ".76667.", "7677767", "..707..", "7677767", "7666667", ".7...7."],
		"merchant": ["..777..", ".77777.", "777.777", "77...77", "777.777", ".77777.", "..777.."],
		"rest": ["...6...", "..667..", ".66776.", ".67776.", "..777..", ".5.5.5.", "5.5.5.5"],
		"event": ["5444445", ".41114.", ".44444.", ".41414.", ".44444.", ".41114.", "5444445"],
		"elite": ["...4...", "7..7..7", "77.7.77", "7776777", ".77677.", ".55555.", ".77777."],
		"boss": ["7.....7", "66...66", ".66666.", "6766676", "6666666", ".6.6.6.", "..666.."],
		"unknown": [".......", ".......", ".......", ".2.2.2.", ".......", ".......", "......."],   # 가 봤지만 아직 정체 모름(덜 뒤짐)
		"exploring": ["..222..", ".2...2.", "....2..", "...2...", ".......", "...2...", "......."],   # 지금 방, 아직 정체 모름(탐색 중): 안 가 본 방 '?'와 같은 꼴·같은 자리, 밝은 2번
	}
	const QUESTION := [".111.", "1...1", "...1.", "..1..", ".....", "..1.."]
	const LAIR := ["555", "5.5"]
	var room
	var span := Vector2i(3, 2)    # 가운데에서 좌우·위아래로 보이는 방 수
	var full := false             # 전체 지도: 판 크기(panel)가 정해져 있고, 가운데(view, 방 단위 소수)를 방향키로 민다
	var panel := Vector2i.ZERO
	var view := Vector2.ZERO

	func width() -> int:
		return panel.x if full else (span.x * 2 + 1) * (CW + GAP) + GAP + EDGE * 2

	func height() -> int:
		return panel.y if full else (span.y * 2 + 1) * (CH + GAP) + GAP + EDGE * 2

	func inner() -> Rect2:
		return Rect2(EDGE, EDGE, width() - EDGE * 2, height() - EDGE * 2)

	## 지도 위 방 자리 p의 칸(지도 밖이면 크기 0). 전체 지도는 판 가장자리에 걸친 칸도 돌려준다(그릴 때 판 안만 칠한다)
	func cell_rect(p: Vector2i) -> Rect2:
		if full:
			var at := (Vector2(width(), height()) / 2.0 + (Vector2(p) - view) * (CW + GAP) - Vector2(CW, CH) / 2.0).floor()
			var r := Rect2(at, Vector2(CW, CH))
			return r if r.intersects(inner()) else Rect2()
		var d: Vector2i = p - room.room_pos
		if absi(d.x) > span.x or absi(d.y) > span.y:
			return Rect2()
		return Rect2(EDGE + GAP + (d.x + span.x) * (CW + GAP), EDGE + GAP + (d.y + span.y) * (CH + GAP), CW, CH)

	## 토지신이 알려 준 길은 실제 방문 기록과 따로 표시한다.
	func chart() -> Dictionary:
		return room.room_dist if room.story != null and room.story.mapped else room.visited

	func known_bounds() -> Rect2:
		var cells: Array = chart().keys() + unknown()
		if room.boss_seen and not chart().has(room.boss_pos):
			cells.append(room.boss_pos)
		var r := Rect2(Vector2(cells[0]), Vector2.ZERO)
		for c in cells:
			r = r.expand(Vector2(c))
		return r

	## 안 가 본 옆 방: 가 본 방에서 문으로 이어진 칸(지도에 뜬 보스방은 빼고)
	func unknown() -> Array:
		var out := []
		for v in chart():
			for d in room.doors_at(v):
				var n: Vector2i = v + room.D4[d]
				if not chart().has(n) and not out.has(n) and not (room.boss_seen and n == room.boss_pos):
					out.append(n)
		return out

	## 방 p를 지도에 어떻게 그리나: {icon: 기호 이름(빈칸이면 ""), frame: 테두리 번호(-1이면 없음), dim: 흐리게, lair: '중' 표시, q: '?'}
	func look(p: Vector2i) -> Dictionary:
		if not room.visited.has(p) and room.boss_seen and p == room.boss_pos:
			return {"icon": "boss", "frame": 6, "dim": false, "lair": false, "q": false}
		if not chart().has(p):
			return {"icon": "", "frame": -1, "dim": true, "lair": false, "q": unknown().has(p)}
		var t: String = room.room_type.get(p, "field")
		var on_chart: bool = room.story != null and room.story.mapped and t != "boss"
		var known: bool = on_chart or room.icon_known.has(p) or t == "start"   # 시작방은 처음부터 안다
		var shown: bool = known and t != "field" and (t != "elite" or room.room_met.has(p))
		var dim: bool = not room.room_todo.get(p, false)
		var cur: bool = p == room.room_pos
		var icon := t if shown else ("" if known else ("exploring" if cur else "unknown"))   # 지금 방은 흰 테두리(손오공 얼굴은 그리지 않는다)
		var frame := 4 if cur else (2 if shown and not dim else 1)
		return {"icon": icon, "frame": frame, "dim": dim and icon != "unknown" and icon != "exploring", "lair": room.room_lair.has(p) and known, "q": false}

	func _pattern(at: Vector2, rows: Array, dim := false) -> void:
		var clip := inner()
		for y in rows.size():
			var row: String = rows[y]
			for x in row.length():
				var ch := row[x]
				if ch != "." and clip.has_point(at + Vector2(x, y)):
					var i := 0 if ch == "e" else int(ch)
					draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), room.pcol(1 if dim and i != 0 else i))

	func _frame(r: Rect2, c: Color) -> void:
		var clip := inner()
		for line in [Rect2(r.position, Vector2(CW, 1)), Rect2(r.position + Vector2(0, CH - 1), Vector2(CW, 1)),
				Rect2(r.position, Vector2(1, CH)), Rect2(r.position + Vector2(CW - 1, 0), Vector2(1, CH))]:
			var l: Rect2 = line.intersection(clip)
			if l.has_area():
				draw_rect(l, c)

	func _draw() -> void:
		var W := width()
		var Hh := height()
		var clip := inner()
		var bg: Color = room.pcol(0)
		bg.a = FULL_BG_ALPHA if full else BG_ALPHA
		FightView.draw_box(self, Rect2(0, 0, W, Hh), bg, FightView.line_col(room, true), 1.0)   # 바탕은 반투명(뒤 방이 비친다) + 바깥 회색 실선
		for v in chart():   # 문 이음선(보스방으로 가는 문은 붉은 봉인 문)
			var r := cell_rect(v)
			if r.size == Vector2.ZERO:
				continue
			for d in room.doors_at(v):
				var dv: Vector2i = room.D4[d]
				var c := (r.position + Vector2(CW / 2, CH / 2)).floor()
				var seal: bool = room.boss_seen and v + dv == room.boss_pos
				var link := Rect2(c.x, r.end.y, 1, GAP) if dv == Vector2i.DOWN else (Rect2(c.x, r.position.y - GAP, 1, GAP) if dv == Vector2i.UP \
					else (Rect2(r.end.x, c.y, GAP, 1) if dv == Vector2i.RIGHT else Rect2(r.position.x - GAP, c.y, GAP, 1)))
				if seal:
					link = link.grow_individual(0, 0, 1 if dv.y != 0 else 0, 1 if dv.x != 0 else 0)
				var lc: Rect2 = link.intersection(clip)
				if lc.has_area():
					draw_rect(lc, room.pcol(6 if seal else 5))
				var dot: Rect2 = Rect2(link.get_center().floor(), Vector2.ONE).intersection(clip)
				if seal and dot.has_area():
					draw_rect(dot, room.pcol(7))
		var cells: Array = unknown()
		if room.boss_seen and not chart().has(room.boss_pos):
			cells.append(room.boss_pos)
		cells.append_array(chart().keys())
		for p in cells:
			var r := cell_rect(p)
			if r.size == Vector2.ZERO:
				continue
			var lk := look(p)
			var fill: Rect2 = r.intersection(clip)   # 방 칸('?' 칸도) 안은 까맣게 채워 기호가 뒤 방에 묻히지 않게
			if fill.has_area():
				draw_rect(fill, room.pcol(0))
			if lk["q"]:
				_pattern(r.position + Vector2(3, 2), QUESTION)
				continue
			if lk["frame"] >= 0:
				_frame(r, room.pcol(lk["frame"]))
			if lk["icon"] != "":
				_pattern(r.position + Vector2(2, 2), ICON[lk["icon"]], lk["dim"])
			if lk["lair"]:
				_pattern(r.position + Vector2(7, 1), LAIR, lk["dim"])


## 햇빛 사각형(그림은 셰이더가 다 한다)
class SunRect extends Node2D:
	var rect := Rect2()

	func _draw() -> void:
		draw_rect(rect, Color.WHITE)


## 빛무리(HD-2D 느낌): 더하기로 겹쳐 그려 검은 땅 위에도 빛이 번진다(팔레트 셰이더를 타지 않는 매끈한 빛).
## 넓고 옅은 빛무리 + 안쪽 빛무리 + (core) 불꽃 자리 짙은 빛, (flicker) 불꽃처럼 세기가 빠르게 조금씩 흔들리고,
## (sparks) 불티가 도트 하나 크기로 흔들리며 날아올라 사라진다. 다른 그림보다 앞(z 6)에 그린다
class Glow extends Node2D:
	var tex: Texture2D
	var color := Color(1.0, 0.62, 0.3)   # 주황 쪽: 청록 돌·풀에 더해져도 민트빛이 되지 않게
	var radius := 96.0
	var core := 0.0
	var sparks := 0
	var flicker := 0.0
	var strength := 1.0
	var seed_ := 0.0
	var time := 0.0

	func _init(t: Texture2D) -> void:
		tex = t
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다
		z_index = 6
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _process(delta: float) -> void:
		time += delta
		if visible:
			queue_redraw()

	func _draw() -> void:
		var f := 1.0 + flicker * (0.6 * sin(time * 13.0 + seed_) + 0.4 * sin(time * 7.3 + seed_ * 2.1))
		var s := strength * f
		_blob(radius, 0.2 * s, color)
		_blob(radius * 0.4, 0.24 * s, color)
		if core > 0.0:
			_blob(core * (0.95 + 0.1 * f), 0.8 * s, Color(1.0, 0.8, 0.5))
		for k in sparks:
			var period := 1.6 + fmod(k * 0.37, 0.7)
			var u := fmod(time / period + k * 0.618 + seed_ * 0.1, 1.0)
			var p := Vector2(sin(u * 5.0 + k * 2.3) * 3.0 + (k - (sparks - 1) / 2.0) * 3.0, -2.0 - u * 36.0)
			p = (p / 2.0).floor() * 2.0   # 도트(2픽셀) 칸에 맞춘다
			draw_rect(Rect2(p, Vector2(2, 2)), Color(1.0, 0.85, 0.5, sin(u * PI) * s))

	func _blob(r: float, a: float, c: Color) -> void:
		draw_texture_rect(tex, Rect2(-r, -r, r * 2.0, r * 2.0), false, Color(c.r, c.g, c.b, a))


## 발밑 그림자: 발 자리 한 줄(도트 8칸, 1번 짙은 그늘). 뛰어서 떠도 땅에 남아 떠 있는 게 보인다
class FootShadow extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-8, 0, 16, 2), RoomDesign.ix(1))


## 얕은 물에 선 손오공 발밑 물결 고리: 납작한 고리 두 개가 커지며 흐려진다(도트 단위, 번호 4 → 2)
class Wade extends Node2D:
	var time := 0.0

	func _process(delta: float) -> void:
		time += delta
		if visible:
			queue_redraw()

	func _draw() -> void:
		for k in 2:
			var f := fmod(time * 1.2 + k * 0.5, 1.0)
			var rx := roundi(3 + f * 5) * 2
			var col := RoomDesign.ix(4) if f < 0.4 else RoomDesign.ix(2)
			for i in range(-rx, rx + 1, 2):
				var y := roundi(sqrt(maxf(0.0, 1.0 - float(i * i) / float(rx * rx))) * rx * 0.3 / 2.0) * 2
				if absi(i) > rx - 3 or (i / 2) % 2 == 0:
					draw_rect(Rect2(i, -y - 2, 2, 2), col)
					draw_rect(Rect2(i, y - 2, 2, 2), col)


## 얕은 물 반짝임: 얕은 물 칸마다 짧은 줄(2번, 가끔 가운데가 4번) 하나가 초당 도트 3칸씩 오른쪽으로 흘러간다(칸 안에서 돈다)
class Shimmer extends Node2D:
	var cells: Array[Vector2i] = []
	var seed_ := 0
	var time := 0.0

	func _process(delta: float) -> void:
		time += delta
		queue_redraw()

	func _draw() -> void:
		var col := RoomDesign.ix(2)
		var glint := RoomDesign.ix(4)
		for c in cells:
			var h := RoomDesign.cell_hash(c.x, c.y, seed_ + 9)
			var y := 3 + h % 10
			var x0 := int(fmod(time * 3.0 + h % 16, 16.0))
			var o := Vector2(c) * 32
			for i in 3:
				var xx := (x0 + i) % 16
				draw_rect(Rect2(o + Vector2(xx, y) * 2, Vector2(2, 2)), glint if i == 1 and (h / 16) % 4 == 0 else col)


## 잔물결: 물가에서 떨어진 자리에 몇 개가 저마다 점 둘 → 짧은 줄 둘 → 긴 줄 → 마루(가운데 흰 점) → 흐린 줄로 생겼다 사라지고,
## 잠깐 쉬었다가 다른 자리에서 다시 생긴다(도트 단위, 팔레트 번호로 칠한다)
class Ripples extends Node2D:
	const FRAME := 0.16
	const STEPS := 5
	var spots: Array[Vector2] = []
	var count := 3
	var seed_ := 0
	var rng := RandomNumberGenerator.new()
	var items: Array = []   # [자리, 단계(-1이면 쉬는 중), 남은 시간]

	func _ready() -> void:
		rng.seed = seed_ * 17 + 3
		for i in count:
			items.append([_pick(), rng.randi_range(-1, STEPS - 1), rng.randf_range(0.0, 0.6)])

	func _pick() -> Vector2:
		return spots[rng.randi_range(0, spots.size() - 1)] if not spots.is_empty() else Vector2.ZERO

	func _process(delta: float) -> void:
		if spots.is_empty():
			return
		for it in items:
			it[2] -= delta
			if it[2] > 0.0:
				continue
			it[1] += 1
			if it[1] >= STEPS:          # 다 사라지면 쉬었다가 다른 자리에서
				it[1] = -1
				it[0] = _pick()
				it[2] = rng.randf_range(0.2, 1.0)
			else:
				it[2] = FRAME
		queue_redraw()

	func _dash(c: Vector2, x0: int, x1: int, y: int, col: Color) -> void:
		draw_rect(Rect2(c + Vector2(x0, y) * 2, Vector2(x1 - x0 + 1, 1) * 2), col)

	func _draw() -> void:
		var lit := RoomDesign.ix(3)
		var hi := RoomDesign.ix(4)
		var dim := RoomDesign.ix(2)
		for it in items:
			var c: Vector2 = it[0]
			match it[1]:
				0:
					_dash(c, -3, -3, 0, lit)
					_dash(c, 3, 3, 0, lit)
				1:
					_dash(c, -4, -2, 0, lit)
					_dash(c, 2, 4, 0, lit)
				2:
					_dash(c, -4, 4, 0, lit)
				3:
					_dash(c, -4, -2, 0, lit)
					_dash(c, 2, 4, 0, lit)
					_dash(c, -1, 1, -1, lit)
					_dash(c, 0, 0, -1, hi)
				4:
					_dash(c, -4, 4, 0, dim)


## HUD 그림(칸 없이 그림만, 지도와 같은 두 배 도트, 기획: 파티는 왼쪽 아래, 방 정보는 작은 지도 곁).
##  - party(왼쪽 아래): 맨 위 엽전(지도의 상인 기호 + 금빛 숫자), 그 아래 캐릭터마다 한 줄 — 얼굴 7×7, Lv, 체력 막대(붉은 6번, 잃은 만큼 1번)와
##    그 밑 경험치 한 줄(금빛 7번), 체력 숫자(30% 아래면 붉게), 걸린 효과(부적: 누런 종이에 표시 색 / 연꽃: 절 축복·업보)와 남은 전투 수.
##    손오공(party[0])이 맨 아래, 동료는 위로 한 줄씩 쌓인다
##  - yogi(작은 지도 아래): 붉은 눈, 단계, 1승씩 차는 네 칸 × 다섯 묶음, 누적 승수. 폭주면 +N과 다음 폭주까지의 네 칸
## 숫자·Lv는 3×5 도트 글자(글꼴 없이). 밝은 땅 위에서도 읽히게 그림 둘레에 1도트 검은 테두리와,
## 그림을 GROW도트 부풀려 흐린(상자 흐림 세 번) 부드러운 검은 그늘을 깐다(가장자리 없이 사라져 칸처럼 보이지 않는다). 전체는 HUD_ALPHA로 반투명
class HudArt extends Control:
	const PAD := 14               # 그늘이 퍼질 여백(도트)
	const GROW := 5               # 그늘: 그림을 이만큼 부풀린 뒤
	const BLUR := 4               # 이 반지름으로 세 번 흐린다
	const SHADE_GAIN := 1.6       # 흐린 값 × GAIN(1에서 자름) × SHADE_ALPHA = 그늘 불투명도
	const SHADE_ALPHA := 0.75
	const ROW := 10               # 파티 줄 간격(도트)
	const BAR_W := 30
	# 숲·달밤·굴 팔레트에서도 단계 색은 일정하게 유지한다. 8번부터 HUD 전용 색.
	const YOGI_COLORS := [Color("9bd34f"), Color("56dace"), Color("f4ce55"), Color("ff9146"), Color("ff534b"), Color("f57bd6")]
	const YOGI_INK := 8
	const TRACK_X := 13
	const GROUP_W := RoomDesign.WINS_PER_STAGE * 2 + 2
	const FONT := {
		"0": ["111", "1.1", "1.1", "1.1", "111"], "1": [".1.", "11.", ".1.", ".1.", "111"], "2": ["111", "..1", "111", "1..", "111"],
		"3": ["111", "..1", ".11", "..1", "111"], "4": ["1.1", "1.1", "111", "..1", "..1"], "5": ["111", "1..", "111", "..1", "111"],
		"6": ["111", "1..", "111", "1.1", "111"], "7": ["111", "..1", ".1.", ".1.", ".1."], "8": ["111", "1.1", "111", "1.1", "111"],
		"9": ["111", "1.1", "111", "..1", "111"], "/": ["..1", "..1", ".1.", "1..", "1.."], "+": ["...", ".1.", "111", ".1.", "..."],
		"L": ["1..", "1..", "1..", "1..", "111"], "v": ["...", "...", "1.1", "1.1", ".1."],
	}
	const FACES := {   # 7×7, e = 눈(0번)
		"wukong": ["..5.5..", ".55555.", "5777775", "5444445", "54e4e45", "5544455", ".54445."],    # 손오공 얼굴
		"bajie": ["55...55", "5544455", ".4e4e4.", "4455544", "45e5e54", "4455544", ".44444."],     # 저팔계: 처진 귀, 넓은 돼지 코
		"wujing": [".44444.", "6444446", "64e4e46", "6444446", "6666666", ".66666.", "4.4.4.4"],    # 사오정: 민머리, 붉은 옆머리·수염, 해골 목걸이
		"sanzang": [".7.7.7.", "7777777", ".44444.", ".4e4e4.", ".44444.", "..444..", ".66666."],  # 삼장법사: 비로관, 붉은 가사
	}
	const COIN := ["..777..", ".77777.", "777.777", "77...77", "777.777", ".77777.", "..777.."]   # 지도의 상인 기호(엽전)
	const WISP := ["...2...", "..22.2.", ".2222..", "2262622", "2222222", ".22222.", "..2.2.."]   # 요기: 붉은 눈의 기운
	const TALISMAN := ["77777", "77m77", "7mmm7", "77m77", "7m7m7", "77777", "..7.."]            # 부적(m = 표시 색)
	const LOTUS := ["..m..", ".mmm.", "m.m.m", "mmmmm", ".mmm."]                                   # 절 축복·업보
	# 오른쪽 아래 버튼 그림: art/glyph/hud_icons.png(Aseprite로 고친다). 9×9 칸 다섯을 가로로: 살펴보기 칸 모서리 · 캐릭터 사람 · 기술 두루마리 · 주머니 ·
	# 공격 그림(오른쪽 위로 뻗은 칼: 날 · 코등이 · 자루 · 칼자루 끝, 누가 걷든 같다).
	# 다른 그림처럼 회색 8단 = 팔레트 번호(0 검정 · 36 짙은 그늘 · 73 그늘 · 109 빛 쪽 · 146 크림 · 182 흙 · 219 붉음 · 255 금빛), 투명 = 빈칸
	# (둘레의 검은 테두리와 그늘은 저절로). 크림(4) 윗선과 그늘 색(2) 아랫선으로 형태를 잡고, 장면 팔레트를 따라 색이 바뀐다
	const ICONS_PNG := "res://art/glyph/hud_icons.png"
	const ICON_ORDER := ["look", "char", "train", "bag", "attack"]
	static var _icons := {}       # kind → 줄 글자들(_pattern 꼴: . 빈칸 · 숫자 팔레트 번호 · e 검정). 처음 쓸 때 PNG에서 읽는다
	const CHAR_W := 15            # 캐릭터 버튼 그림 자리(도트): 사람 9 + 머리 오른쪽 밖 뱃지(8부터 한 자리 7)
	const BAG_Y := 3              # 주머니 그림 위로 뱃지가 올라올 자리(도트)
	const BAG_W := 15             # 주머니 버튼 그림 자리(도트): 주머니 9 + 오른쪽 밖 뱃지(8부터 한 자리 7)
	const BAG_H := 12
	const BUFF := {   # 효과 → [그림, 표시 색]
		"geumgang": [TALISMAN, 6], "cheolgap": [TALISMAN, 2], "chukji": [TALISMAN, 3], "bless": [LOTUS, 7], "curse": [LOTUS, 6],
	}
	var room
	var kind := "party"
	var dots := {}                # 도트 자리 → 팔레트 번호(그림)
	var edge := {}                # 그림 둘레 1도트(검은 테두리)
	var size_d := Vector2i.ZERO   # 그림 크기(도트)
	var shade: ImageTexture
	var at := Vector2.ZERO        # bag·char: 그림 (0, 0) 도트가 놓일 부모 안 자리(화면 픽셀)
	var solid := Rect2i()         # bag·char: 그림 밖이지만 그늘을 까는 칸(도트) = 그림 밑 키 자리. 키 밑 그늘이 고르게 짙어 윗면이 한 색
	var pop := 1.0                # bag·char: 그림(도트·테두리)만 이만큼 키운다(그늘은 제자리). 축은 pop_c 도트
	var pop_c := Vector2.ZERO
	var draw_shade := true        # false면 그늘은 남이 그린다(HudButton: 네 버튼 그늘을 그림들보다 아래에)

	func _init() -> void:
		scale = Vector2.ONE * RoomDesign.MAP_SCALE
		modulate.a = RoomDesign.HUD_ALPHA
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # 그늘 그림만 매끈하게 늘린다(도트는 칠한 네모라 그대로)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _put(x: int, y: int, i: int) -> void:
		dots[Vector2i(x, y)] = i

	func _pattern(x: int, y: int, rows: Array, mark := 0) -> void:
		for j in rows.size():
			var row: String = rows[j]
			for k in row.length():
				var ch := row[k]
				if ch != ".":
					_put(x + k, y + j, 0 if ch == "e" else (mark if ch == "m" else int(ch)))

	## 3×5 도트 글자. 다음 글자 자리를 돌려준다
	func _text(x: int, y: int, t: String, i: int) -> int:
		for ch in t:
			var g: Array = FONT[ch]
			for j in g.size():
				for k in (g[j] as String).length():
					if g[j][k] == "1":
						_put(x + k, y + j, i)
			x += (g[0] as String).length() + 1
		return x

	func _bar(x: int, y: int, w: int, h: int, frac: float, fill: int) -> void:
		var n := roundi(w * clampf(frac, 0.0, 1.0))
		for k in w:
			for j in h:
				_put(x + k, y + j, fill if k < n else 1)

	func _build_party() -> void:
		var rows: Array = room.party.duplicate()
		rows.reverse()   # 손오공(맨 앞)이 맨 아래
		_pattern(0, 0, COIN)
		_text(9, 1, str(room.coins), 7)
		var y := 11
		for m in rows:
			_pattern(0, y, FACES.get(m["id"], FACES["wukong"]))
			var nx := _text(9, y + 1, "Lv", 4)
			_text(nx + 1, y + 1, str(m["lv"]), 4)
			var mx := Items.max_hp(m)
			_bar(27, y + 1, BAR_W, 4, float(m["hp"]) / mx, 6)
			_bar(27, y + 6, BAR_W, 1, float(m["xp"]) / RoomDesign.xp_need(m["lv"]), 7)
			_text(27 + BAR_W + 2, y, "%d/%d" % [m["hp"], mx], 6 if m["hp"] * 10 <= mx * 3 else 4)
			var fx := 82
			for b in m["buffs"]:
				var bf: Array = BUFF.get(b, BUFF["geumgang"])
				_pattern(fx, y, bf[0], bf[1])
				fx = _text(fx + 6, y + 1, str(m["buffs"][b]), 4) + 2
			y += ROW

	func _build_yogi() -> void:
		var st: int = room.chapter_stage()
		var wins: int = room.chapter_wins
		var ink := YOGI_INK + mini(st - 1, RoomDesign.LAST_STAGE)
		var count := str(wins)
		var count_x := 71 - count.length() * 4
		_pattern(0, 0, WISP)
		if st <= RoomDesign.LAST_STAGE:
			_text(8, 1, str(st), ink)
			for group in RoomDesign.LAST_STAGE:
				var left := TRACK_X + group * GROUP_W
				for k in RoomDesign.WINS_PER_STAGE:
					var x := left + k * 2
					var fill := ink if group * RoomDesign.WINS_PER_STAGE + k < wins else 1
					# 작은 눈금은 윗줄에만, 단계 경계는 위아래로 두 도트 띄운다.
					_bar(x, 1, 2, 4, 1.0, fill)
					if k > 0:
						_put(x, 1, 0)
				if group == st - 1:
					_bar(left, 6, GROUP_W - 2, 1, 1.0, ink)
		else:
			var x := _text(8, 1, "+%d" % (st - RoomDesign.LAST_STAGE), ink) + 1
			var pitch := floori(float(count_x - 1 - x) / RoomDesign.WINS_PER_STAGE)
			for k in RoomDesign.WINS_PER_STAGE:
				_bar(x + k * pitch, 1, pitch - 2, 4, 1.0, ink if k < wins % RoomDesign.WINS_PER_STAGE else 1)
		_text(count_x, 1, count, 4)

	## 오른쪽 아래 버튼 그림(kind: look · char · train · bag · attack)을 hud_icons.png에서 읽어 _pattern 줄 글자로. 칸 크기는 그림 높이(9)
	static func icon_rows(k: String) -> Array:
		if _icons.is_empty():
			var img: Image = (load(ICONS_PNG) as Texture2D).get_image()
			if img.is_compressed():
				img.decompress()
			var n := img.get_height()
			for i in ICON_ORDER.size():
				var rows := []
				for y in n:
					var r := ""
					for x in n:
						var c := img.get_pixel(i * n + x, y)
						var slot := int(round(c.r * 7.0))
						r += "." if c.a < 0.5 else ("e" if slot == 0 else str(slot))
					rows.append(r)
				_icons[ICON_ORDER[i]] = rows
		return _icons[k]

	## bag(주머니 버튼): 주머니, 새 아이템이 있으면 오른쪽 위에 붉은 둥근 칸 + 크림 숫자(99까지). 겹친 자리 둘레는 검은 도트로 끊는다
	func _build_bag() -> void:
		_pattern(0, BAG_Y, icon_rows("bag"))
		_badge(room.new_items, 8)   # 주머니 오른쪽 위 밖에(주머니를 덜 가린다)

	## 그림 오른쪽 위 붉은 둥근 칸(왼쪽 끝 x0 도트)에 크림 숫자 n(0이면 없음). 뱃지가 덮은 그림 둘레는 검은 도트로 끊는다.
	## fill · ink: 칸과 숫자 팔레트 번호(기술 버튼은 금빛 칸에 검은 숫자)
	func _badge(n: int, x0 := 6, fill := 6, ink := 4) -> void:
		if n <= 0:
			return
		var before := dots.duplicate()
		var t := str(mini(n, 99))
		var w := t.length() * 4 + 3
		for x in w:
			for y in 7:
				if (x == 0 or x == w - 1) and (y == 0 or y == 6):
					continue
				_put(x0 + x, y, fill)
		_text(x0 + 2, 1, t, ink)
		var fresh := {}
		for p in dots:
			if not before.has(p) or before[p] != dots[p]:
				fresh[p] = true
		for p in fresh:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q: Vector2i = p + Vector2i(dx, dy)
					if before.has(q) and not fresh.has(q):
						dots[q] = 0

	## 값이 바뀌면 그림·테두리·그늘을 다시 짓고 자리를 잡는다
	func rebuild() -> void:
		dots.clear()
		edge.clear()
		match kind:
			"party":
				_build_party()
			"bag":
				_build_bag()
			"char":
				_pattern(0, BAG_Y, icon_rows("char"))   # 주머니와 같은 높이(아래 끝을 맞춘다)
				_badge(room.stat_pts(), 8)   # 남은 능력치 점: 머리를 가리지 않게 머리 오른쪽 밖에
			"look":
				_pattern(0, BAG_Y, icon_rows("look"))
			"train":
				_pattern(0, BAG_Y, icon_rows("train"))
				_badge(HudButton.badge_n(room, "train"), 8, 7, 0)   # 지금 배울 수 있는 것: 금빛 칸에 검은 숫자(기술 탭 뱃지와 같다)
			_:
				_build_yogi()
		size_d = solid.end if solid.has_area() else Vector2i.ZERO
		for p in dots:
			size_d = Vector2i(maxi(size_d.x, p.x + 1), maxi(size_d.y, p.y + 1))
		for p in dots:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q: Vector2i = p + Vector2i(dx, dy)
					if not dots.has(q):
						edge[q] = true
		_build_shade()
		var k: int = RoomDesign.MAP_SCALE
		var m: int = RoomDesign.HUD_MARGIN
		if kind in ["bag", "train", "char", "look"]:     # 부모(주머니·기술·캐릭터·살펴보기 버튼) 안 at 자리
			anchor_left = 0.0
			anchor_right = 0.0
			anchor_top = 0.0
			anchor_bottom = 0.0
			offset_left = at.x - PAD * k
			offset_top = at.y - PAD * k
		elif kind == "party":   # 왼쪽 아래
			anchor_left = 0.0
			anchor_right = 0.0
			anchor_top = 1.0
			anchor_bottom = 1.0
			offset_left = m - PAD * k
			offset_top = -m - (size_d.y + PAD) * k
		else:                 # 작은 지도 아래, 지도 왼쪽 안쪽에 맞춘다
			var rm = room.room_map
			anchor_left = 1.0
			anchor_right = 1.0
			anchor_top = 0.0
			anchor_bottom = 0.0
			offset_left = rm.offset_left + 3 * k - PAD * k
			offset_top = rm.offset_top + rm.height() * k + 5 * k - PAD * k
		offset_right = offset_left + size_d.x + PAD * 2
		offset_bottom = offset_top + size_d.y + PAD * 2
		queue_redraw()

	## 그늘: 그림 칸 1 → GROW만큼 부풀림 → BLUR로 세 번 흐림(가로·세로, 누적합이라 칸 수에 비례). 도트 하나 = 그늘 그림 한 칸
	func _build_shade() -> void:
		var w := size_d.x + PAD * 2
		var h := size_d.y + PAD * 2
		var a := PackedFloat32Array()
		a.resize(w * h)
		for p in dots:
			a[(p.y + PAD) * w + p.x + PAD] = 1.0
		for y in range(solid.position.y, solid.end.y):
			for x in range(solid.position.x, solid.end.x):
				a[(y + PAD) * w + x + PAD] = 1.0
		a = _pass(a, w, h, GROW, true, true)
		a = _pass(a, w, h, GROW, false, true)
		for n in 3:
			a = _pass(a, w, h, BLUR, true, false)
			a = _pass(a, w, h, BLUR, false, false)
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		var c: Color = room.pcol(0)
		for y in h:
			for x in w:
				img.set_pixel(x, y, Color(c.r, c.g, c.b, minf(1.0, a[y * w + x] * SHADE_GAIN) * SHADE_ALPHA))
		shade = ImageTexture.create_from_image(img)

	## 한 줄씩 창(반지름 r) 합: grow면 창 안에 하나라도 있으면 1, 아니면 평균(상자 흐림). 판 밖은 0
	static func _pass(a: PackedFloat32Array, w: int, h: int, r: int, horiz: bool, grow: bool) -> PackedFloat32Array:
		var out := PackedFloat32Array()
		out.resize(w * h)
		var n := w if horiz else h
		var lines := h if horiz else w
		var pre := PackedFloat32Array()
		pre.resize(n + 1)
		for l in lines:
			for i in n:
				pre[i + 1] = pre[i] + a[(l * w + i) if horiz else (i * w + l)]
			for i in n:
				var s := pre[mini(n, i + r + 1)] - pre[maxi(0, i - r)]
				out[(l * w + i) if horiz else (i * w + l)] = (1.0 if s > 0.0001 else 0.0) if grow else s / (2 * r + 1)
		return out

	func _draw() -> void:
		if shade != null and draw_shade:
			draw_texture(shade, Vector2.ZERO)
		var o := Vector2(PAD, PAD)
		if pop != 1.0:
			var c := o + pop_c
			draw_set_transform(c - c * pop, 0.0, Vector2.ONE * pop)
		var black: Color = room.pcol(0)
		for q in edge:
			draw_rect(Rect2(o + Vector2(q), Vector2.ONE), black)
		for q in dots:
			var slot: int = dots[q]
			var color: Color = room.pcol(slot) if slot < YOGI_INK else YOGI_COLORS[slot - YOGI_INK]
			draw_rect(Rect2(o + Vector2(q), Vector2.ONE), color)


## 떠도는 그림자(이긴 방의 선택 전투, 방마다 SHADE_N마리가 서로 떨어져): 길 밖을 천천히 떠도는 검은 그림자와 붉은 눈. 땅에 고인 그림자에서 옅은 두건 모양이
## 손오공 키만큼 피어오르고, 눈은 손오공 눈동자와 같은 높이(같은 줄에 선 것이 보이게). 몸은 땅 무늬를 가리고,
## 눈(Eyes)은 어둠 막 위에 그려 아직 안 밝힌 어둠 속에서도 보인다. 떠돌 때는 눈이 작고 가끔 깜빡, 다가올 때는 크게 뜬 채.
## 손오공이 SHADE_SEE칸 안에 들어오면 알아차려 머리 위에 '!'가 튀어나오고 곧바로(SHADE_CHASE_T) 다가온다.
## 칸에서 칸으로 SHADE_WANDER_T(다가올 땐 SHADE_CHASE_T)에 걸쳐 옮기고, 반을 넘으면 그 칸에 있는 것으로 친다(cell)
class HuntArt extends Node2D:
	var room: RoomDesign
	var slot := 0                # 방의 몇 번째 그림자(hunt_arts · hunt_cells · hunt_at 자리)
	var cell: Vector2i
	var from: Vector2i
	var to: Vector2i
	var prev := RoomDesign.NO_CELL   # 바로 전 칸(떠돌 때 되돌아가지 않는다)
	var move := 1.0              # 0 → 1 옮겨 가는 중(1 = 섰다)
	var rest := 0.8              # 서서 다음 걸음까지(초)
	var chasing := false
	var pack: Array
	var age := 0.0
	var eyes: Eyes
	var fade := -1.0             # 흩어지는 중(초, -1 = 아니다). VANISH_T 동안 옅어지며 몸이 줄고 요기 점이 흩어진다
	var fade_wait := 0.0         # 흩어지기 전에 기다릴 초(여의봉 끝이 닿아 흰 실루엣이 지날 때까지)
	var white := 0.0             # 맞은 흰 실루엣 남은 초(전투 FightView.WHITE_T와 같다, 멈칫 동안은 그대로)
	var alert := false           # 손오공을 보고 있다
	var lost := RoomDesign.SHADE_BANG_GAP   # 손오공을 놓친 지(초): 처음 알아차릴 때는 '!'
	var bang := 0.0              # 머리 위 '!' 남은 초
	const VANISH_T := 0.35
	## 그림(도트, 그림자 자리 = 발 자리에서 1도트 위 기준). 손오공 그림은 발에서 17도트 위가 꼭대기, 눈동자는 7번째 줄(발에서 10도트 위)
	const EYE_Y := -9            # 작은 눈 줄 = 손오공 눈동자 줄. 크게 뜬 눈은 한 줄 위까지(-10 ~ -9)
	const MID_Y := -5            # 몸 가운데(찔렸을 때 맞는 자리)
	const BODY := [[-13, 2], [-12, 4], [-11, 5], [-10, 5], [-9, 5], [-8, 5], [-7, 4], [-6, 4], [-5, 3], [-4, 3]]   # 두건(옅게) [줄, 반너비]
	const POOL := [[-3, 4], [-2, 6], [-1, 7], [0, 7], [1, 6], [2, 4]]   # 땅에 고인 그림자

	func _ready() -> void:
		eyes = Eyes.new()
		eyes.s = self
		eyes.z_index = 6   # 어둠 막(5) 위
		add_child(eyes)

	## 알아차리기: 손오공이 보이게 된 순간 곧바로 다가오기 시작하고, 놓친 지 SHADE_BANG_GAP이 지났으면 '!'를 띄운다
	func notice(sees: bool, delta: float) -> void:
		bang = maxf(0.0, bang - delta)
		if sees and not alert:
			alert = true
			chasing = true   # 옮기던 걸음도 빨라지고 눈을 크게 뜬다
			rest = minf(rest, 0.0)
			if lost >= RoomDesign.SHADE_BANG_GAP:
				bang = RoomDesign.SHADE_BANG_T
		elif not sees:
			if alert:
				lost = 0.0
			alert = false
			lost += delta

	## 찔렸다: 그 자리에 멈춰 wait초 뒤부터 흩어져 사라진다(방은 이미 이 그림자를 놓았다)
	func vanish(wait: float) -> void:
		fade_wait = wait
		fade = 0.0

	func _process(delta: float) -> void:
		age += delta
		white = maxf(0.0, white - delta)
		if fade >= 0.0:
			if fade_wait > 0.0:
				fade_wait -= delta
			else:
				fade += delta
				modulate.a = clampf(1.0 - fade / VANISH_T, 0.0, 1.0)
				if fade >= VANISH_T:
					queue_free()
					return
			queue_redraw()
			eyes.queue_redraw()
			return
		if not room.shade_paused():
			notice(room.shade_sees(self), delta)
			if move < 1.0:
				move = minf(1.0, move + delta / (RoomDesign.SHADE_CHASE_T if chasing else RoomDesign.SHADE_WANDER_T))
				if move >= 0.5 and cell != to:
					cell = to
					room.shade_moved(self)
			else:
				rest -= delta
				if rest <= 0.0:
					step()
		var k := move * move * (3.0 - 2.0 * move)
		position = (room.foot(from).lerp(room.foot(to), k) + Vector2(sin(age * 2.6) * 2.0, -2.0)).round()
		queue_redraw()
		eyes.queue_redraw()

	## 다음 칸을 정해 옮기기 시작한다(제자리면 잠깐 선다)
	func step() -> void:
		var n: Vector2i = room.shade_next(self)
		from = cell
		to = n
		if n == cell:
			rest = room.shade_rng.randf_range(0.4, 1.0)
			return
		prev = cell
		move = 0.0
		rest = 0.05 if chasing else room.shade_rng.randf_range(0.2, 0.9)

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * RoomDesign.K)
		var g := clampf(fade / VANISH_T, 0.0, 1.0) if fade >= 0.0 and fade_wait <= 0.0 else 0.0   # 흩어진 정도
		for part in [[BODY, 0.6], [POOL, 0.93]]:
			for r in part[0]:
				var w := roundi(r[1] * (1.0 - g))
				draw_rect(Rect2(-w, r[0], w * 2 + 1, 1), RoomDesign.ix(4) if white > 0.0 else RoomDesign.ix(0, part[1]))
		if g > 0.0:   # 흩어진다: 요기 점이 몸 가운데에서 사방으로 튄다
			for i in 8:
				var a := TAU * i / 8.0 + 0.4
				draw_rect(Rect2((Vector2(0, MID_Y) + Vector2.from_angle(a) * (3.0 + g * 9.0)).round(), Vector2.ONE), RoomDesign.ix(6, 1.0 - g))
			return
		for i in 3:   # 두건 위로 피어오르는 요기 한 점씩
			var ph := fmod(age * 0.8 + i / 3.0, 1.0)
			draw_rect(Rect2(-3 + i * 3, -14 - ph * 6, 1, 1), RoomDesign.ix(6, 0.6 * (1.0 - ph)))

	class Eyes extends Node2D:
		var s: HuntArt

		func _draw() -> void:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * RoomDesign.K)
			if s.fade >= 0.0 or s.chasing:   # 찔렸다(놀라 흩어진다) · 다가온다: 크게 뜬 채
				for x in [-4, 2]:
					draw_rect(Rect2(x, HuntArt.EYE_Y - 1, 2, 2), RoomDesign.ix(6))
			elif fmod(s.age, 2.4) < 1.9:
				for x in [-3, 2]:
					draw_rect(Rect2(x, HuntArt.EYE_Y, 2, 1), RoomDesign.ix(6))
			if s.bang > 0.0 and s.fade < 0.0:   # 알아차린 '!': 전투 조우 '!'처럼 처음엔 크게(4배 → 3배) 튀어나왔다가 제 크기로, 두건 위에
				var e := RoomDesign.SHADE_BANG_T - s.bang
				var dot := 4.0 if e < 0.06 else (3.0 if e < 0.12 else 2.0)
				draw_set_transform(Vector2.ZERO)
				FightView.pix_pattern(self, Vector2(0, (HuntArt.BODY[0][0] - 2) * RoomDesign.K - 5 - (dot - 2.0) * 3.0), FightView.BANG, dot)


## 필드의 타격 효과(그림자를 찔렀을 때): 전투 타격과 같은 그림 — 타격 불꽃(FightView.draw_burst) · 불티 · 섬광 빛무리(더하기 빛) ·
## 어두운 방(요기)이면 그 자리가 잠깐 빛(room.flash_lights) · 화면 툭(방 그림 전체를 dir 쪽으로 KICK_PX픽셀, KICK_T에 되돌아온다).
## 다 끝나면 스스로 지워진다
class HitFx extends Node2D:
	const KICK_PX := 2.0          # 찌르기에 맞을 때(FightView._impact: 쓰러뜨리지 않는 찌르기)
	var room: RoomDesign
	var at := Vector2.ZERO
	var dir := Vector2.DOWN
	var big := false
	var burst_t := 0.0
	var embers: Array = []
	var flash := {}
	var kick_t := FightView.KICK_T
	var glow: Glow

	func _ready() -> void:
		z_index = 5   # 전투의 위 표시(Top)와 같은 층
		embers = FightView.new_embers(at, dir, big)
		flash = {"p": at, "t": 0.0, "big": big}
		glow = Glow.new()
		glow.fx = self
		add_child(glow)
		_kick()

	func _process(delta: float) -> void:
		burst_t += delta
		embers = FightView.tick_embers(embers, delta)
		flash.t += delta
		kick_t = maxf(0.0, kick_t - delta)
		_kick()
		var lit: bool = flash.t < FightView.flash_dur(big)
		room.flash_lights = [FightView.flash_light(flash)] if lit else []
		queue_redraw()
		glow.queue_redraw()
		if not lit and embers.is_empty() and burst_t >= FightView.burst_life(big) and kick_t <= 0.0:
			queue_free()

	func _kick() -> void:
		room.position = (dir * KICK_PX * kick_t / FightView.KICK_T).round()

	func _exit_tree() -> void:
		if room.fight_view == null:
			room.position = Vector2.ZERO
			room.flash_lights = []

	func _draw() -> void:
		if burst_t < FightView.burst_life(big):
			FightView.draw_burst(self, at, burst_t, big)
		FightView.draw_embers(self, embers)

	## 더하기 빛(전투 FightView.Shine과 같은 섞기, 팔레트를 거치지 않는다): 섬광 빛무리 · 불티 빛무리
	class Glow extends Node2D:
		var fx

		func _init() -> void:
			var m := CanvasItemMaterial.new()
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			material = m   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다
			z_index = 1    # 부모(5) 위: 전투 Shine(6)과 같은 층
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if fx.flash.t < FightView.flash_dur(fx.big):
				FightView.draw_flash(self, fx.room.light_tex, fx.flash)
			FightView.draw_ember_glows(self, fx.room.light_tex, fx.embers)


## 밖에서 찌를 때 늘어나는 여의봉: 찌르기 자세의 여의봉 끝 도트(FightView.STAFF_TIP)에서 바라보는 쪽으로 곧게 앞 칸까지
## (그 칸 몸 가운데를 REACH_PAST픽셀 지나서) OUT_T에 늘어나 HOLD_T 머물고 IN_T에 줄어든다.
## 그림은 전투의 늘어난 여의봉과 같다: 1도트 굵기, 대 5번 · 끝 금빛 7번 · 양옆과 끝 둘레 0번. 끝은 찌르며 내민 손을 따라간다
class StaffArt extends Node2D:
	const OUT_T := 0.07
	const HOLD_T := 0.05
	const IN_T := 0.09
	const REACH_PAST := 6.0
	var room: RoomDesign
	var dir := Vector2i.DOWN
	var age := 0.0
	var reach := 2.0             # 다 늘어났을 때 길이(픽셀)

	func _ready() -> void:
		z_index = 3
		var c: Vector2 = room.foot(room.player_cell + dir) + Vector2(0, -14 - FightView.UP)
		reach = maxf(2.0, floorf(((c - tip()).dot(Vector2(dir)) + REACH_PAST) / 2.0) * 2.0)

	## 찌르기 자세에서 여의봉 끝 금빛 도트의 왼쪽 위(월드)
	func tip() -> Vector2:
		var ws: Sprite2D = room.wk_sprite
		return room.player.position + ws.position + (ws.offset + Vector2(FightView.STAFF_TIP[room.facing])) * RoomDesign.K

	## 지금 늘어난 정도(0~1)
	func out_k() -> float:
		if age < OUT_T:
			return sin(age / OUT_T * PI / 2.0)
		if age < OUT_T + HOLD_T:
			return 1.0
		return clampf(1.0 - (age - OUT_T - HOLD_T) / IN_T, 0.0, 1.0)

	func _process(delta: float) -> void:
		age += delta
		if age >= OUT_T + HOLD_T + IN_T:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var from := tip()
		var u := Vector2(dir)
		var n := int(floorf(reach * out_k() / 2.0))
		var side := Vector2(-u.y, u.x)
		for k in n + 1:
			var p := from + u * k * 2.0
			draw_rect(Rect2(p + side * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
			draw_rect(Rect2(p - side * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
		draw_rect(Rect2(from + u * (n + 1) * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
		for k in n + 1:
			draw_rect(Rect2(from + u * k * 2.0, Vector2(2, 2)), RoomDesign.ix(7 if k == n else 5))


## 땅에 떨어진 장비(세계 그림, 칸 발 자리 바로 뒤): 아이템 아이콘(PartyUI.ICON 7×7, 도트 하나 = K픽셀)을 희귀도 테두리
## (PartyUI.ring_of: 검은 띠 + 희귀 금빛 7 · 일반 크림 4)로 감싸 땅에서 띄워 그리고 밑에 그늘. 재료({mat: id})는 재료 기호에 금빛 테두리.
## 천천히 한 도트 오르내리고(BOB_T), 가끔 테두리 바깥 오른쪽 위에 십자 반짝(희귀도 색).
## 떨어질 때(fall_from)는 쓰러진 자리에서 포물선(ARC)으로 날아와 FALL_T에 내려앉고 한 번 통 튄다
class LootArt extends Node2D:
	const FALL_T := 0.36
	const ARC := 26.0
	const BOB_T := 1.6
	const GLINT_T := 2.4         # 반짝이는 간격
	const GLINT_ON := 0.3
	var it: Dictionary = {}
	var age := 0.0
	var fall_t := -1.0           # 떨어지는 중이면 0부터(-1 = 놓였다)
	var from := Vector2.ZERO
	var to := Vector2.ZERO

	func fall_from(p: Vector2) -> void:
		to = position
		from = p
		fall_t = 0.0
		position = from

	func _process(delta: float) -> void:
		age += delta
		if fall_t >= 0.0:
			fall_t += delta
			var k := clampf(fall_t / FALL_T, 0.0, 1.0)
			position = (from.lerp(to, k) + Vector2(0, -sin(PI * k) * ARC)).round()
			if k >= 1.0:
				fall_t = -1.0
				position = to
				age = 0.0
		queue_redraw()

	func _draw() -> void:
		var k: float = RoomDesign.K
		var flying := fall_t >= 0.0
		if not flying:   # 그늘(땅에 붙은 납작한 검은 타원)
			draw_rect(Rect2(-3 * k, -k, 7 * k, k), RoomDesign.ix(0, 0.5))
			draw_rect(Rect2(-4 * k, -k, k, k), RoomDesign.ix(0, 0.25))
			draw_rect(Rect2(4 * k, -k, k, k), RoomDesign.ix(0, 0.25))
		var hop := 0.0
		if not flying and age < 0.2:   # 내려앉으며 한 번 통
			hop = roundf(sin(age / 0.2 * PI) * 2.0) * k
		var bob := k if (not flying and fmod(age, BOB_T) < BOB_T / 2.0) else 0.0
		var o := Vector2(-3 * k - k / 2.0, -10 * k - bob - hop).round()   # 테두리 아래 끝이 그늘 위에 오게 한 도트 더 띄운다
		var sk := "mat:" + String(it.mat) if it.has("mat") else PartyUI.gear_key(it)
		if PartyUI.icon_rows(sk).is_empty():
			sk = "b"
		var rows: Array = PartyUI.icon_rows(sk)
		var ring := PartyUI.ring_of(sk)   # 희귀도 테두리(검은 띠 + 희귀 금빛 · 일반 크림). 재료는 금빛
		var gold: bool = it.has("mat") or it.get("rar", "m") == "r"
		var rs := 7 if gold else PartyUI.rar_slot(String(it.get("rar", "m")))
		for p in ring:
			draw_rect(Rect2(o + Vector2(p) * k, Vector2(k, k)), RoomDesign.ix(rs) if ring[p] < 0 else RoomDesign.ix(0, 0.85))
		for j in rows.size():
			var row: String = rows[j]
			for i in row.length():
				if row[i] != ".":
					draw_rect(Rect2(o + Vector2(i, j) * k, Vector2(k, k)), RoomDesign.ix(int(row[i])))
		if not flying and fmod(age, GLINT_T) < GLINT_ON:   # 반짝
			var gs := rs
			var c := o + Vector2(9, -3) * k   # 테두리 바깥 오른쪽 위
			draw_rect(Rect2(c, Vector2(k, k)), RoomDesign.ix(gs))
			for d in [Vector2(-k, 0), Vector2(k, 0), Vector2(0, -k), Vector2(0, k)]:
				draw_rect(Rect2(c + d, Vector2(k, k)), RoomDesign.ix(gs, 0.6))
