class_name FightView
extends Node2D
## 전투 화면: 숨은 요괴가 나오면 방(RoomDesign) 그 자리에서 싸운다. 규칙 계산은 fight.gd(Fight), 여기는 보여 주기와 조작.
## - 요괴 그림: art/glyph/yokai_walk.png(요괴마다 64×96, 손오공과 같은 칸 배치 — 열 아래·위·왼·오른, 행 걷기 0~3·숨 내쉼·깜빡임).
##   칸칸이 뛰어 걷고(손오공처럼 0.12초 포물선), 서 있으면 숨쉬고 깜빡인다. 바라보는 쪽 그림을 쓴다(뒷치기가 보인다).
##   머리 위에 체력 칸(남은 몫에 따라 초록·주황·빨강, 잃은 칸은 1번). 손오공도 머리 위에 같은 규칙의 체력 칸.
##   기절하면 머리 위에 금빛 고리(7번)가 걸리고 작은 별 둘(4번)이 돈다(Halo, 고리 뒤쪽 반은 그림 뒤·앞쪽 반은 그림 앞).
##   쉬고 난 뒤 아직 기절(곧 깨어남)이면 점을 하나 걸러 찍은 고리만
## - 전투 HUD(화면 아래): 왼쪽부터 아이콘 칸 여섯(1 기본 공격 · 2 고유 기술 · 3~6 액티브, 안 배운 칸은 점선 빈 칸. SkillBar):
##   칸마다 스킬 기호(skill_icons.png) · 밑에 숫자 키 · 강화 점, 고른 칸은 밝은 회색 바탕 + 꺾쇠, 쿨타임 중이면 기호가 흐리고 남은 턴.
##   설명은 겨눈(마우스를 올린) 스킬 하나만 칸 줄 오른쪽 설명 칸에.
##   오른쪽 아래에 밝은 회색 키보드 키와 그 아래 하는 일(Space 대기 · F 도망, 겨누는 중이면 Space 확정 · Esc 취소, 대기 방향을 고르는 중이면 Space 대기 · Esc 취소).
##   파티·엽전 HUD는 전투 동안 숨긴다
## - 바닥 표시(방 그림 위, 나무·손오공 아래): 이번 턴에 설 수 있는 칸은 1번 바탕 + 2번 경계, 마우스를 올린 칸은 4번 귀퉁이.
##   겨누면 이동 범위 대신 스킬이 닿는 칸을 붉은(6번) 칸 모양으로, 맞을 요괴에 4번 귀퉁이, 밀려날 길은 점선(4번),
##   설 자리에는 그 요괴가 반투명하게(멈춘 모습, 천천히 옅어졌다 짙어진다).
##   위에는 들어갈 피해 숫자(쓰러지면 해골), 기절할 요괴는 설 자리 머리 위에 옅은 고리(별 없이)
## - 조작(손오공 차례): 방향키·WASD 그쪽으로 한 칸씩(이번 턴 시작 칸에서 3걸음 안), 누르고 있으면 계속 걷는다. 못 가는 쪽(요괴·나무·바위·
##   이동 범위 끝)이면 그쪽으로 돌아서기만 한다(요괴 쪽이어도 찌르지 않는다: 스킬은 숫자 키·스킬 칸으로만 고른다).
##   갈 수 있는 쪽을 보고 제자리에 서려면 대기에서 고른다: Space → 방향키·마우스로 바라볼 쪽(눈높이에 바닥과 나란한 고리 위 네 화살, 고른 쪽 밝게) → Space.
##   1 찌르기 겨눔(바라보는 쪽 먼저, 그쪽에 요괴가 없으면 요괴가 붙은 쪽), 2 또는 Q 늘어나라 여의봉! 겨눔(맞힐 요괴가 있는 쪽 먼저).
##   겨누는 중 방향키는 방향만 바꾸고 Space로 확정, Esc 겨눔 취소(스킬은 보던 쪽으로 돌아가고, 대기 방향은 고른 쪽 그대로.
##   겨누지 않았으면 시작 칸으로),
##   F 두 번 도망(체력 -3). 마우스: 칸을 누르면 그리로 걷고, 겨누는 중이면 마우스 쪽으로 방향, 누르면 확정.
##   스킬 칸·키 칸을 누르면 그 키를 누른 것과 같다
## - 액티브(3~6, Skills.DEFS의 aim): 방향 스킬(바늘 · 근두운 박치기)은 늘어나라 여의봉!처럼 방향을 고르고, 나머지는 칸을 고른다 —
##   고를 수 있는 칸에 작은 2번 귀퉁이, 고른 칸 4번 귀퉁이, 닿는 칸은 붉게, 손오공이 옮겨 갈 칸은 금빛 귀퉁이. 방향키는 그쪽 가장 가까운
##   고를 칸으로, 마우스는 그 칸으로, Space·클릭 확정. 자기 자리 스킬(휘두르기 · 발구르기 · 바위 둔갑)은 처음부터 손오공 칸을 골라 둔다.
##   분신술은 칸을 하나씩 고르고(금빛), 다 고르거나 고른 칸을 다시 누르면 세운다. 모션은 아직 없다(뛰기·던지기는 곧게 옮긴다)
## - 털 분신: 손오공 그림을 옅게(FoeArt.hero_tex). 손오공이 행동하면 아직 안 움직인 분신 차례(조작 중인 분신에 금빛 귀퉁이):
##   방향키 2칸 · Space 대기 · 1 찌르기(2레벨 찌르기) · X 다음 아군 · E 남은 아군 모두 대기하고 턴 끝 · R 분신과 자리 바꾸기(2레벨 자리 바꾸기)
## - 발밑 표시: 기절 ★ · 젖음 · 추격 >> · 출혈(핏방울) · 화상(불꽃) · 찢어진 상처, 손오공은 바위 둔갑도. 바닥에 불바닥 · 꽂힌 봉 · 먹구름

const HOP_T := 0.12
const LAND_T := 0.05
const LIFT := 3.0
const SLIDE_T := 0.06          # 밀려 한 칸
const LUNGE := 6.0             # 칠 때 내미는 거리(픽셀)
## 스킬 자세(RoomDesign.ROW_THRUST)에서 여의봉 끝 금빛 도트(그림 16×16 안, 열 순서 아래·위·왼·오른): 늘어나라 여의봉!은 여기서 늘어난다
const STAFF_TIP := [Vector2i(7, 15), Vector2i(7, 0), Vector2i(0, 10), Vector2i(15, 10)]
## 늘어나라 여의봉! 박자: 천천히 나가 빨라졌다 닿으며 잦아들고(ease in-out) → 멈칫 → 밀리는 요괴를 따라간 뒤 서지 않고 곧바로 같은 결로 줄어든다
const STAFF_OUT_T := 0.14
const STAFF_IN_T := 0.12
## 타격감: 맞는 순간 화면 전체가 멈칫(초, 시간 흐름 0) · 화면이 친 쪽으로 툭(픽셀) · 맞은 그림이 흰 실루엣(초) · 닿은 자리에 불꽃
const STOP_POKE := 0.06
const STOP_STRETCH := 0.09
const STOP_FOE := 0.07          # 요괴가 손오공을 칠 때
const STOP_KILL := 0.14
const STOP_BUMP := 0.04         # 밀려 부딪힐 때
const KICK_T := 0.12            # 화면 툭이 돌아오는 시간
## 전투 시작 장면(_intro, 2초 남짓. Space·Enter·Esc·클릭이면 건너뛰고, 방향키는 장면을 끊지 않는다): ① 번쩍 · 머리 위 큰 '!' · 화면 툭 · 멈칫 → ② 위아래 검은 띠가 들어오고
## 손오공에게서 칸 물결이 퍼진다(판 끝을 넘어 RING_OUT걸음 더 가며 옅어져 사라진다) → ③ 이름 띠(요괴 수 · 이름)가 오른쪽에서 들어와 읽히고 왼쪽으로 빠진다 →
## ④ 필드에서만 요괴가 하나씩 높이서 떨어져 쿵(먼지 · 화면 툭, 정예는 멈칫까지) → ⑤ 띠가 걷히고 스킬 칸·키 칸이 아래에서 올라온다
const INTRO_BARS := 40.0        # 위아래 검은 띠 높이(픽셀). 안쪽 가장자리에 회색 선
const INTRO_FLASH_T := 0.16     # 번쩍이 사그라드는 시간(진짜 시간: 멈칫 동안에도 사그라든다)
const INTRO_STOP := 0.1         # 조우 순간 멈칫
const INTRO_BANG_T := 0.9       # 머리 위 '!'가 떠 있는 시간(처음 0.06초는 도트 4배, 다음 0.06초는 3배로 튀어나온다)
const RING_SPEED := 22.0        # 칸 물결이 퍼지는 빠르기(칸 걸음/초). 판 끝(보통 9걸음)까지 0.4초쯤
const RING_OUT := 7.0           # 판(Fight.AREA) 끝을 넘어 더 가는 걸음 수: 화면 가장자리 가까이까지
const RING_FADE := 5.0          # 물결 끝 이만큼(걸음) 동안 맨 앞이 옅어지며 사라진다(판 끝에서 뚝 끊기지 않게)
const RING_SLOTS := [4, 2, 1]    # 칸 물결 빛깔(팔레트 번호): 손오공에게서 가까운 칸은 흰빛, 멀수록 청록 → 어두운 청록. 칸마다 빛깔은 그대로
const RING_TRAIL := 3.0         # 물결이 지나간 칸은 이만큼(칸 걸음) 동안 옅어지며 사라진다
const RING_A := 0.5             # 물결 맨 앞 칸 불투명도
const INTRO_HOLD := 0.55        # 이름 띠를 읽는 시간
const INTRO_DROP_T := 0.14      # 요괴 하나가 떨어지는 시간
const INTRO_DROP_PX := 72.0     # 그만큼 위에서 떨어진다
const DUST_T := 0.4             # 착지 먼지가 퍼지는 시간
## 부딪히면 그 자리(둘 사이·벽 앞, 몸 가운데 높이)에서 '부딪힘!'이 곧게 떠오르며 사라진다(Words: 피해 숫자와 같은 꼴, 장면 팔레트 금빛 7번 · 0번 테두리)
const WORD_T := 0.6            # 떠 있는 시간(피해 숫자 NUM_T와 같다. 멈칫 동안은 그대로 선다)
const WORD_RISE := 16.0        # 떠오르는 높이(픽셀, 피해 숫자 NUM_RISE와 같다)
const WORD_SIZE := 10          # 갈무리9 한 배: 한글 높이가 피해 숫자(3×5 도트 × 2 = 10픽셀)와 같다
const WORD_DOT_LIFT := 0.0     # 글 속 도트 숫자(3×5 × 2)를 바탕선에서 이만큼 올려 글과 같은 높이에
const WORD_EDGE := 2.0         # 글 테두리 두께(픽셀, 8방향으로 밀어 찍는다)
## 떠오르는 글·피해 숫자가 겹치지 않게: 새로 띄울 것이 이미 떠 있는 것(지금 자리)과 겹치면 겹치지 않을 때까지 한 줄씩 위에서 시작한다
const POP_STEP := 12.0          # 한 줄(픽셀)
const POP_TRIES := 6
const WHITE_T := 0.07           # 흰 실루엣(멈칫 동안은 시간이 안 흘러 그대로 남는다)
## HD-2D식 빛(더하기로 겹쳐 그려 검은 땅에도 번진다): 닿은 자리 섬광 · 튀는 불티 · 어둠 속 순간 조명 · 여의봉 빛과 잔광
const FLASH_T := 0.24           # 섬광이 사그라드는 시간(큰 타격 × 1.3). 멈칫 동안은 가장 밝은 채로 선다
const FLASH_R := 40.0           # 섬광 빛무리 반경(큰 타격 × 1.5)
const FLASH_LIGHT_R := 80.0     # 어두운 방(요기)에서 잠깐 켜지는 빛 반경(큰 타격 × 1.4)
const EMBERS := 5               # 불티 수(큰 타격 8)
const EMBER_G := 420.0          # 불티 중력(픽셀/초²)
## 칼 휘두르기(요괴 그림 행 6 들기 · 7 벤 뒤, 지금은 늑대 졸개 · 늑대 요괴 그림만): 들고 뒤로 살짝 젖혔다가 → 베며 앞으로, 벤 빛 호가 앞을 쓸고 지나간다
const SWING_ART := [0, 7]       # 휘두르기 그림이 있는 요괴 그림 번호(yokai_walk.png: 0 늑대 졸개 · 7 늑대 요괴)
const ROW_WINDUP := 6
const ROW_SLASH := 7
const WINDUP_T := 0.16          # 칼을 들고 멈칫(예비 동작)
const SLASH_T := 0.1            # 벤 빛 호 머리가 처음부터 끝까지 지나가는 시간(그 가운데쯤에 닿는다)
const SLASH_FADE := 0.14        # 머리가 다 지나간 뒤 꼬리가 따라 사라지는 시간
const SLASH_R := 20.0           # 호 반경(몸 가운데에서, 픽셀)
const SLASH_ARC := 80.0         # 보는 쪽에서 양옆으로 몇 도까지 쓰는지
## 활 쏘기(요괴 그림 행 6 당기기 · 7 쏜 뒤, 지금은 늑대 궁수 그림만): 시위를 당기며 뒤로 젖혀 겨누고 → 쏘는 순간 반동, 화살은 그림 속 화살촉 자리에서 떠난다
const SHOOT_ART := [1]          # 활 쏘기 그림이 있는 요괴 그림 번호(yokai_walk.png: 1 늑대 궁수)
const DRAW_T := 0.22            # 시위를 당기고 겨누는 시간
## 당기기 그림(16×16 안, 열 순서 아래·위·왼·오른)의 화살촉 도트
const ARROW_TIP := [Vector2i(6, 14), Vector2i(9, 0), Vector2i(0, 10), Vector2i(15, 10)]
const NO := Vector2i(-999, -999)
const DIRS := [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]   # 그림 열 순서
const SPARK := ["7...7", ".7.7.", "..4..", ".7.7.", "7...7"]
const BANG := ["7", "7", "7", ".", "7"]
## 발밑 기절 표시: 작은 금빛 별 아이콘과 남은 턴 숫자(금빛), 0번 테두리.
## 남은 턴은 턴이 바뀔 때마다 하나씩 준다: 요괴는 막 기절하면 2(다음 자기 차례를 쉬고 손오공의 다음 턴까지), 쉬고 나면 1(다음 자기 차례에 깨어난다).
## 손오공은 1(다음 턴을 쉰다)
const STUN_ICON := ["..7..", "..7..", "77477", ".777.", ".7.7."]   # 금빛 별(가운데 흰 점): 기절해 머리 위에 도는 별
const STUN_DY := 3              # 발 자리에서 표시 가운데까지(아래로, 픽셀. 도트 격자에 맞춘 값)
## 깊은 물·낭떠러지(밀려서): 빠지면 몸 아래 SINK_PX(그림 도트)가 물에 잠기고(SINK_T) 둘레에 물결 고리(RoomDesign.Wade)·물방울·'풍덩!'.
## 낭떠러지로 밀리면 '추락!'과 함께 FALL_T 동안 FALL_DY 픽셀 떨어지며(ease in) 사라진다
const SINK_PX := 7
const SINK_T := 0.18
const FALL_T := 0.45
const FALL_DY := 48.0
const RISE_T := 0.18            # 떨어진 손오공이 밀리기 전 칸에 위에서 내려서는 시간
const RISE_DY := 40.0
## 발밑 젖음 표시: 청록 물방울(흰 빛 하나)과 남은 차례(청록). 물 밖에서만(물속은 물결 고리로 보인다)
const WET_ICON := ["..2..", ".222.", "24222", "22222", ".222."]
## 발밑 추격 표시: 붉은 >>(빨라진다)와 추격 수(붉게) = 늘어난 이동
const CHASE_ICON := ["6.6..", ".6.6.", "..6.6", ".6.6.", "6.6.."]
const BLEED_ICON := ["..6..", ".666.", "66666", "66766", ".666."]   # 출혈: 붉은 핏방울
const BURN_ICON := ["..7..", ".7.7.", ".767.", "76667", ".666."]    # 화상: 불꽃
const TORN_ICON := ["6...6", ".6.6.", "..6..", ".6.6.", "6...6"]    # 찢어진 상처
const READY_ICON := ["..7..", ".777.", "77477", ".777.", "..7.."]   # 기술 준비: 금빛 마름모(가운데 흰 점). 다음 자기 차례에 기술을 쓸 수 있다
const ROLL_T := 0.07            # 구르기: 한 칸 굴러가는 시간
const POUNCE_T := 0.24          # 덮치기: 뛰어넘는 시간
const POUNCE_LIFT := 14.0       # 덮치기: 가장 높이 뜬 도트
const WEAK_ICON := ["..4..", "..4..", "4.4.4", ".444.", "..4.."]
const FRAIL_ICON := ["..5..", ".55..", "..55.", ".55..", "..5.."]   # 취약: 금 간 자국
const ROCK_ICON := [".555.", "55555", "55455", "55555", ".555."]    # 바위 둔갑
const CHASE_HOPS := 2           # 추격이 붙을 때 제자리 콩콩 수
const BADGE_T := 0.25           # 발밑 기절 표시가 나타나고 사라지는 데 걸리는 시간: 옅게 아래에서 두 도트 올라오며 짙어진다(사라질 땐 거꾸로)
## 피해 숫자: '부딪힘!'처럼 곧게 떠오르며(ease out) 절반부터 옅어져 NUM_T에 사라진다
const NUM_T := 0.6
const NUM_RISE := 16.0
const KILL := [
	".44444.",
	"4444444",
	"4004004",
	"4004004",
	"4440444",
	".44444.",
	".4.4.4.",
]
## 눈높이 바닥과 나란한 화살(비스듬히 내려다본 납작한 모양, 가까울수록 크게): 아래(앞쪽, 넓게)·위(안쪽, 작게)·
## 왼·오른(안쪽 날개는 짧게, 앞쪽 날개는 길게)
const CHEVRON := [["44....44", "..4444.."], [".44.", "4..4"], ["..44.", "44...", "..444"], [".44..", "...44", "444.."]]
const HOLD_DELAY := 0.22      # 방향키를 이만큼 넘게 누르고 있어야 계속 걷는다(짧게 누르면 한 칸)
const VAULT_REPEAT := 0.09    # 착지점 선택 중 첫 대기 이후 한 칸씩 이동하는 간격
const UP := RoomDesign.STAND_UP * 2   # 캐릭터를 발 자리에서 올려 그린 만큼(픽셀): 머리 위 표시·여의봉·화살도 같이 올린다
const HEAD := -38 - UP        # 머리 위 체력 칸 맨 아래 줄(발 자리에서)
const BAR_H := 64             # 스킬 칸 줄 높이(픽셀): 칸 44 + 키 16 + 틈
const BAR_UP := BAR_H + 8     # 전투 동안 알림 글을 이만큼 올린다(스킬 칸 위로)
## 스킬 칸(1 기본 공격 · 2 고유 기술 · 3번부터 배운 액티브). 설명은 두 줄, %d는 skill_info가 채운다
## 스킬 기호(7×7 도트): art/glyph/skill_icons.png(SKILL_ICON_ORDER 차례로 가로로 7칸씩, 회색 8단계 = 팔레트 번호, 투명 = 빈 도트).
## 아직 없는 액티브(휘두르기 · 분신술 · 장대 내려꽂기 · 발구르기, 기획서 1·2단계)의 기호도 미리 그려 둔다
const SKILL_ICONS_PNG := "res://art/glyph/skill_icons.png"
const SKILL_ICON_ORDER := ["poke", "stretch", "swing", "clone", "plant", "stomp"]
static var _skill_icons := {}
const ICON_ALIAS := {"hair": "clone", "slam": "plant"}   # 스킬 id → 기호 그림 이름(그림이 아직 없는 스킬은 이름 첫 글자)
const SKILLS := [
	{"id": "poke", "name": "찌르기", "tag": "기본 공격", "desc": "붙은 요괴 하나 %d 피해,\n1칸 민다"},
	{"id": "stretch", "name": "늘어나라 여의봉!", "desc": "일직선 %d칸, 처음 맞은 요괴\n%d 피해, %d칸째까지 민다"},
]

var room                       # RoomDesign
var fight: Fight
var area := Rect2i()
var marks: Marks               # 바닥 표시
var top: Top                   # 위 표시(숫자·별·여의봉)
var arts := {}                 # 요괴 id → FoeArt
var ghosts := {}               # 요괴 id → Ghost(겨눔 미리보기: 밀려나 설 자리의 반투명 요괴)
var hero_halo: Array[Halo] = []   # 손오공 기절 고리(뒤 · 앞): room.player 아래, 그림 앞뒤에
var wait_ring: Array[WaitRing] = []   # 대기 방향 고리(뒤 · 앞): 같은 자리
var busy := true               # 보여 주는 중(조작을 받지 않는다)
var walking := false           # 손오공이 고른 칸으로 걷는 중(조작은 막고, 바닥 표시·안내 글은 그대로)
var _shown_picks := 0          # 규칙이 주운 장비(fight.picked) 가운데 이미 주머니에 넣고 보인 수
var aim := ""                  # "" · poke · wait(대기: 바라볼 쪽을 고른다) · 스킬 id(Skills.DEFS)
var cur := -1                  # 지금 조작하는 아군 id(손오공 · 털 분신). me()
var aim_opts: Array = []       # 겨눈 스킬이 고를 수 있는 것(방향 스킬은 방향, 아니면 칸: Fight.skill_opts)
var aim_arg = null             # 칸을 고르는 스킬이 지금 고른 칸
var aim_sel: Array = []        # 분신술: 이미 고른 칸들
var hero_at := NO              # 미리보기에서 손오공이 옮겨 갈 칸(Fight.preview_hero)
var face0 := 0                 # 겨누기 전에 보던 쪽(스킬 겨눔을 취소하면 돌아간다. 대기 방향 고르기는 취소해도 고른 쪽 그대로)
var aim_t := -1                # 찌르기가 맞힐 요괴 id(겨눈 쪽에 붙은 요괴, 없으면 -1)
var aim_dir := Vector2i.ZERO
var staff_dir := Vector2i.ZERO   # 늘어나라 여의봉!이 뻗는 쪽(그리는 동안)
var hit_kind := ""             # 지금 보여 주는 공격(_strike가 정한다): poke · stretch · 요괴 공격
var hit_from := Vector2.ZERO   # 그 공격을 한 쪽 몸 가운데(월드)
var kick_dir := Vector2.ZERO   # 화면 툭: 방향 · 세기(픽셀) · 남은 시간
var kick_px := 0.0
var kick_t := 0.0
var hero_tex: Texture2D        # 손오공 그림(흰 실루엣에서 되돌릴 것)
var shine: Shine               # 더하기 빛(섬광·불티 빛무리·여의봉 빛)
var word_layer: Words          # 떠오르는 글('부딪힘!')
var _dying := {}               # 보여 주는 중인 사건들에서 쓰러질 쪽 id(닿는 순간 세기를 정하려고)
var _evs: Array = []            # 지금 보여 주는 일(_play)
var _done := {}                # 닿거나 칸을 밟은 순간에 앞당겨 보인 사건 번호
var _at := 0                   # 지금 보여 주는 사건 번호
var _struck := {}              # 이 행동에서 이미 타격감(닿음·부딪힘)을 보인 쪽 id: 그 뒤 피해 사건은 숫자·깜빡임만
var hover := NO
var preview := {}              # 미리보기(Fight.preview)
var flee_t := 0.0              # F를 한 번 누르고 남은 시간(다시 누르면 도망)
var info: Label               # 마우스를 올린 요괴의 체력·공격·이동(스킬 칸 바로 위)
var bar: SkillBar
var keys: KeyCaps
var done := ""                 # won · lost · fled (끝나면 room.end_fight로 알린다)
var held: Array[Vector2i] = [] # 누르고 있는 방향(나중에 누른 것이 끝)
var held_t := 0.0              # 마지막으로 누른 방향을 누르고 있은 시간
var queued := Vector2i.ZERO    # 걷는 동안 새로 누른 방향(짧게 눌렀다 놓아도 다 걸은 뒤 한 칸 더)
var intro_on := false          # 시작 장면 중(스킬 칸·키 칸은 아래로 숨어 있다)
var intro_skip := false        # 시작 장면 중 키를 눌렀다: 남은 장면을 건너뛴다
var intro_fx: IntroFX          # 화면 위 층: 번쩍 · 위아래 검은 띠 · 이름 띠
var ring := -1.0               # 칸 물결: 손오공에게서 이만큼(칸 걸음 수) 퍼졌다. 음수면 없음
var ui_rise := 0.0             # 스킬 칸·키 칸이 아래로 내려가 있는 몫(1 다 숨음 → 0 제자리)
var _ui_rise_at := 0.0         # 마지막으로 칸 자리를 잡은 ui_rise
var _intro_tw: Array = []      # 시작 장면 트윈(건너뛰면 멈춘다)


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
	shine = Shine.new(room.light_tex)
	shine.view = self
	room.add_child(shine)
	word_layer = Words.new()
	word_layer.view = self
	room.add_child(word_layer)
	for front in [false, true]:
		var hl := Halo.new()
		hl.front = front
		room.player.add_child(hl)
		room.player.move_child(hl, room.wk_sprite.get_index() + (1 if front else 0))
		hero_halo.append(hl)
		var wr := WaitRing.new()
		wr.front = front
		wr.view = self
		room.player.add_child(wr)
		room.player.move_child(wr, room.wk_sprite.get_index() + (1 if front else 0))
		wait_ring.append(wr)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	info = _label(layer, -BAR_H - 4 - 18, -BAR_H - 4)
	bar = SkillBar.new()
	bar.view = self
	layer.add_child(bar)
	keys = KeyCaps.new()
	keys.view = self
	layer.add_child(keys)
	var fx_layer := CanvasLayer.new()   # 시작 장면은 작은 지도·알림 글까지 덮는다
	fx_layer.layer = 4
	add_child(fx_layer)
	intro_fx = IntroFX.new()
	intro_fx.view = self
	fx_layer.add_child(intro_fx)
	hero_tex = room.wk_sprite.texture
	white_tex(hero_tex)          # 흰 실루엣 그림을 미리 만들어 둔다(첫 타격에 걸리지 않게)
	white_tex(load(FoeArt.TEX))
	cur = fight.hero().id
	for u in fight.allies():   # 털 한 가닥: 처음부터 선 분신
		if u.is_clone():
			_foe_art(u)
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
	Engine.time_scale = 1.0
	room.position = Vector2.ZERO
	room.flash_lights = []
	if is_instance_valid(room.wk_sprite) and hero_tex != null:
		room.wk_sprite.texture = hero_tex
		room.wk_sprite.visible = true
		room.wk_refl.visible = true
		room.wk_sprite.position = Vector2.ZERO
	for n in [marks, top, shine, word_layer] + hero_halo + wait_ring:
		if is_instance_valid(n):
			n.queue_free()
	for a in arts.values() + ghosts.values():
		if is_instance_valid(a):
			a.queue_free()


# ---------- 시작 ----------
## 조우: 번쩍·큰 '!'·멈칫 → 검은 띠·칸 물결 → 이름 띠 → 요괴가 하나씩 쿵 → 띠가 걷히고 스킬 칸이 올라온다 → 손오공 차례.
## 장면 중에 Space·Enter·Esc나 클릭이면 남은 장면을 건너뛴다(_intro_end가 끝 상태로 맞춘다). 방향키는 삼키기만 한다
func _intro() -> void:
	busy = true
	intro_on = true
	ui_rise = 1.0
	_ui_rise_at = ui_rise
	bar.layout()
	keys.layout()
	var foes := fight.foes()
	var elite := foes.any(func(u): return u.elite)
	# 굴에서는 전투 직전까지 같은 칸에 있던 요괴를 첫 프레임부터 이어 그린다.
	var in_lair: bool = room.lair != null and fight.map == room.lair
	intro_fx.elite = elite
	intro_fx.title = foes[0].name if elite else "요괴 %d마리가 나타났다!" % foes.size()
	if foes[0].kind in Fight.BOSSES:
		intro_fx.title = foes[0].name
	intro_fx.sub = foe_names(foes)
	if elite:
		var trait_data: Dictionary = Fight.ELITES[foes[0].kind]
		intro_fx.sub = "%s · %s" % [trait_data.title, trait_data.desc]
	if in_lair:
		for u in foes:
			_foe_art(u)
	else:
		# ① 필드 기습: 번쩍 · 머리 위 큰 '!' · 화면 툭 · 멈칫
		intro_fx.flash = 1.0
		_itw(intro_fx, "flash", 0.0, INTRO_FLASH_T).set_ease(Tween.EASE_OUT)
		_intro_tw[-1].set_ignore_time_scale(true)
		top.bang = INTRO_BANG_T
		_kick(Vector2.DOWN, 3.0)
		await _hit_stop(INTRO_STOP)
	# ② 위아래 검은 띠 · 손오공에게서 칸 물결
	_itw(intro_fx, "bars", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ring = 0.0
	_itw(self, "ring", _ring_end() + RING_TRAIL, (_ring_end() + RING_TRAIL) / RING_SPEED)
	await _iwait(0.2)
	# ③ 이름 띠: 오른쪽에서 들어와 읽히고 왼쪽으로 빠진다
	intro_fx.slide = 1.0
	_itw(intro_fx, "band", 1.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_itw(intro_fx, "slide", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await _iwait(0.22 + (1.5 if elite else INTRO_HOLD))
	_itw(intro_fx, "slide", -1.0, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_itw(intro_fx, "band", 0.0, 0.12).set_delay(0.04)
	await _iwait(0.16)
	if not in_lair:
		# ④ 요괴가 하나씩 높이서 떨어져 쿵(먼지 · 화면 툭, 정예는 멈칫까지)
		for u in foes:
			var a := _foe_art(u)
			a.drop = 1.0
			_itw(a, "drop", 0.0, INTRO_DROP_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await _iwait(INTRO_DROP_T)
			if intro_skip:
				continue
			top.dust(room.foot(u.cell), u.elite)
			_kick(Vector2.DOWN, 4.0 if u.elite else 2.0)
			if u.elite:
				await _hit_stop(0.06)
			await _iwait(0.06)
		await _iwait(0.15)
	# ⑤ 띠가 걷히고 스킬 칸·키 칸이 아래에서 올라온다
	_itw(intro_fx, "bars", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_itw(self, "ui_rise", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _iwait(0.22)
	_intro_end()
	_player_turn()


## 시작 장면 트윈 하나(건너뛰면 _intro_end가 멈춘다)
func _itw(obj: Object, prop: String, to, t: float) -> PropertyTweener:
	var tw := create_tween()
	_intro_tw.append(tw)
	return tw.tween_property(obj, prop, to, t)


## 시작 장면에서 t초(게임 시간) 기다리기. 건너뛰면 바로 돌아온다
func _iwait(t: float) -> void:
	var left := t
	while left > 0.0 and not intro_skip:
		await get_tree().process_frame
		left -= get_process_delta_time()


## 시작 장면을 끝 상태로: 트윈을 멈추고 번쩍·띠·이름·물결을 걷고, 요괴는 모두 제자리에, 스킬 칸·키 칸도 제자리에
func _intro_end() -> void:
	for tw in _intro_tw:
		if tw.is_valid():
			tw.kill()
	_intro_tw.clear()
	for u in fight.foes():
		_foe_art(u).drop = 0.0
	intro_fx.flash = 0.0
	intro_fx.bars = 0.0
	intro_fx.band = 0.0
	ring = -1.0
	ui_rise = 0.0
	intro_on = false
	intro_skip = false
	if not held.is_empty():   # 장면 동안 누르고 있던 방향은 놓았다 다시 눌러야 걷는다(손오공 차례가 되자마자 저절로 걷지 않게)
		held_t = -1.0e9


## 요괴 그림(없으면 만들어 그 칸에 세운다)
func _foe_art(u: Fight.Unit) -> FoeArt:
	if arts.has(u.id):
		return arts[u.id]
	var a := FoeArt.new()
	a.view = self
	a.art = u.art
	if u.is_clone():   # 털 분신: 손오공 그림을 옅게
		a.art = -1
		a.hero_tex = hero_tex
	a.max_hp = u.max_hp
	a.hp = u.hp
	a.elite = u.elite
	a.inspired = fight.inspired(u, u.cell)
	a.hunting = fight.scent(u)
	a.cell = u.cell
	a.facing = DIRS.find(u.face)
	a.position = room.foot(u.cell)
	arts[u.id] = a
	room.world.add_child(a)
	return a


## 칸 물결이 가는 끝 걸음 수: 판 끝(_ring_max) + RING_OUT
func _ring_end() -> float:
	return _ring_max() + RING_OUT


## 스킬 기호 줄(PartyUI.icon 꼴: 글자 = 팔레트 번호, '.' 빈 도트). 없는 id면 빈 배열
static func skill_rows(id: String) -> Array:
	if _skill_icons.is_empty():
		var img: Image = (load(SKILL_ICONS_PNG) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		var n := img.get_height()
		for i in SKILL_ICON_ORDER.size():
			var rows := []
			for y in n:
				var r := ""
				for x in n:
					var c := img.get_pixel(i * n + x, y)
					r += "." if c.a < 0.5 else str(int(round(c.r * 7.0)))
				rows.append(r)
			_skill_icons[SKILL_ICON_ORDER[i]] = rows
		_skill_icons["flame"] = ["...6...", "...76..", ".6.776.", ".67776.", "6774776", "6744476", ".67776."]
		_skill_icons["ride"] = [".......", "...44..", "..4224.", ".424424", "4422242", "..222..", "22....."]
		_skill_icons["wind"] = [".44444.", "4.....2", "..2222.", ".2...4.", "..442..", "...2...", "..2...."]
		_skill_icons["fly"] = [".4...4.", "444.444", "24.7.42", "..757..", ".4.5.4.", "2..7..2", "......."]
		_skill_icons["swap"] = ["....7..", ".77777.", "7...7..", "7.....2", "..2...2", ".22222.", "..2...."]
		_skill_icons["rock"] = [".......", "..444..", ".44555.", ".455515", "4555115", "5511155", ".11111."]
		_skill_icons["cloud"] = [".44442.", "4422222", "2227722", "..77...", ".77777.", "...77..", "..7...."]
		_skill_icons["flurry"] = ["..7..7.", ".75.75.", "75.75.7", "5.75.75", "..5.75.", "....5..", "......."]
		_skill_icons["pull"] = ["....77.", "...7..7", "......7", ".7...75", "755555.", ".7.....", "......."]
		_skill_icons["vault"] = ["..777..", ".7...7.", "7....57", "7...555", ".......", ".55..7.", ".55.777"]
	return _skill_icons.get(ICON_ALIAS.get(id, id), [])


## 판 끝까지 가는 걸음 수(손오공 칸에서 판 네 귀퉁이까지 중 가장 먼 것)
func _ring_max() -> float:
	var h := fight.hero().cell
	var m := 0
	for c in [area.position, Vector2i(area.end.x - 1, area.position.y), Vector2i(area.position.x, area.end.y - 1), area.end - Vector2i.ONE]:
		m = maxi(m, absi(c.x - h.x) + absi(c.y - h.y))
	return float(m)


## 이름 띠 아래 줄: 요괴 이름을 나온 차례대로, 같은 이름은 ×수
static func foe_names(foes: Array) -> String:
	var cnt := {}
	for u in foes:
		cnt[u.name] = cnt.get(u.name, 0) + 1
	return " · ".join(cnt.keys().map(func(k): return k if cnt[k] == 1 else "%s ×%d" % [k, cnt[k]]))


# ---------- 차례 ----------
func _player_turn() -> void:
	aim = ""
	aim_t = -1
	preview = {}
	var h := fight.hero()
	cur = h.id
	if h.repeat_swap == fight.turn and fight.skill_ready(h, "swap"):
		room.show_toast("천변만화! 이번 턴에 몸 바꾸기를 한 번 더 쓸 수 있다")
	if h.acted:   # 기절해서 이번 턴을 쉰다(움직일 털 분신이 있으면 분신 차례)
		room.show_toast("손오공이 기절해 이번 턴을 쉰다")
		_refresh()
		await _wait(0.7)
		if not _next_unit():
			_foe_turn()
			return
	busy = false
	_refresh()


## 지금 조작하는 아군(손오공 · 털 분신)
func me() -> Fight.Unit:
	var u := fight.by_id(cur)
	return u if u != null and u.alive() and u.ally else fight.hero()


## 지금 아군이 끝났으면 아직 안 움직인 다음 아군(손오공 먼저, 분신은 나온 차례로)으로. 없으면 false
func _next_unit() -> bool:
	var u := me()
	if u.alive() and not u.acted:
		cur = u.id
		return true
	for a in fight.allies():
		if not a.acted:
			cur = a.id
			return true
	return false


## X: 아직 안 움직인 다음 아군으로 바꾼다
func _cycle() -> void:
	var ls: Array = fight.allies().filter(func(a): return not a.acted)
	if ls.size() < 2:
		return
	if aim != "":
		_cancel()
	var i := ls.find(me())
	cur = ls[(i + 1) % ls.size()].id
	room.show_toast("%s 차례" % me().name)
	_refresh()


## E: 남은 아군 모두 대기하고 턴을 넘긴다
func _end_turn() -> void:
	if not can_act():
		return
	if aim != "":
		_cancel()
	for a in fight.allies():
		if not a.acted:
			fight.wait(a)
	room.show_toast("턴을 넘긴다")
	_foe_turn()


## 털 분신 자리 바꾸기(R): 고른 분신과 손오공 자리를 바꾼다(행동을 쓰지 않는다)
func _swap_clone() -> void:
	var k := me()
	if not k.is_clone():
		for a in fight.allies():
			if a.is_clone() and fight.can_swap_clone(a):
				k = a
				break
	if not fight.can_swap_clone(k):
		room.show_toast("자리를 바꿀 분신이 없다")
		return
	if aim != "":
		_cancel()
	fight.swap_clone(k)
	busy = true
	await _play(fight.events.duplicate())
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
	if fight.phase == "player" and _next_unit():   # 아직 움직일 아군(치고 빠지기 · 털 분신)
		busy = false
		var u := me()
		if u.is_clone():
			room.show_toast("털 분신 차례: 방향키로 2칸 · Space 대기 · E 턴 끝")
		elif u.extra > 0:
			room.show_toast("치고 빠지기: %d칸 더 걷는다(Space로 끝)" % u.extra)
		_refresh()
		return
	_foe_turn()


func _check_over() -> bool:
	if fight.phase == "won":
		var survivors := fight.foes()
		if room.lair != null and not survivors.is_empty():
			await _scatter(survivors)
		else:
			await _wait(0.35)
		_finish("won")
		return true
	if fight.phase == "lost":
		await _wait(0.6)
		_finish("lost")
		return true
	return false


## 보스가 쓰러지면 잔당은 흩어진다. 그림만 움직여 추가 공격·불바닥·처치 보상을 발생시키지 않는다.
func _scatter(survivors: Array) -> void:
	word_layer.add(_head(survivors[0]), "도망쳐!", "", 4)
	var taken := {}
	var tw := create_tween().set_parallel()
	for i in survivors.size():
		var u: Fight.Unit = survivors[i]
		var a: FoeArt = arts[u.id]
		a.gone = true
		a.stun = 0
		var at := u.cell
		var delay := 0.22 + i * 0.08
		for step in 2:
			var dest := at
			var best := -1
			for d in DIRS:
				var c: Vector2i = at + d
				if taken.has(c) or not fight.free_at(c) or fight.fire.has(c):
					continue
				var dist := Fight.man(c, fight.hero().cell)
				if dist > best:
					best = dist
					dest = c
			if dest == at and step > 0:
				break
			taken[dest] = true
			var start := delay + step * 0.16
			tw.tween_callback(top.dust.bind(room.foot(at), false)).set_delay(start)
			tw.tween_method(a.retreat_step.bind(at, dest, step), 0.0, 1.0, 0.16).set_delay(start)
			at = dest
		tw.tween_property(a, "modulate:a", 0.0, 0.26).set_delay(delay + 0.14)
	await tw.finished


func _finish(how: String) -> void:
	done = how
	busy = true
	_refresh()
	room.end_fight(how)


func flee() -> void:
	busy = true
	if room.lair != null:
		room.cross_lair(_finish.bind("fled"))
		return
	for a in arts.values():
		if is_instance_valid(a):
			a.vanish()
	await _wait(0.35)
	_finish("fled")


# ---------- 일 보여 주기 ----------
func _play(evs: Array) -> void:
	hit_kind = ""
	hit_from = _body(fight.hero())
	var casting := false
	_dying = {}
	_struck = {}
	_evs = evs
	_done = {}
	for ev in evs:
		if String(ev.e) == "die":
			_dying[ev.u] = true
	for i in evs.size():
		_at = i
		var ev: Dictionary = evs[i]
		if _done.has(i) and ev.get("step") != null:
			continue
		var u: Fight.Unit = fight.by_id(int(ev.get("u", -1)))
		if String(ev.e) in ["roll", "orb", "pounce", "stomp", "boss_cast"] and arts.has(u.id):
			arts[u.id].ab_on = false   # 기술을 쓰는 순간 발밑 준비 표시가 사라진다
		if top.staff_on and String(ev.e) != "slide":
			top.staff_in()   # 닿고 밀어낸 데까지 늘어났으면 서지 않고 곧바로 줄어든다(부딪힘·쓰러짐과 함께)
		match String(ev.e):
			"move":
				await _walk_foe(u, ev.path, _floor_steps(evs, i + 1, u.id))
			"strike":
				await _strike(u, ev)
			"slide":
				await _slide(u, ev.from, ev.to)
			"roll":   # 구르기: '구르기!' · 곧은 줄로 흔들리며 굴러가 멈추면 먼지 · 화면 툭(뒤따르는 strike가 친다)
				word_layer.add(_head(u) + Vector2(0, -6), "구르기!", "", 7)
				await _roll(u, ev)
			"boss_cast":
				word_layer.add(_head(u) + Vector2(0, -6), PartyUI.ABILITY_NAME[ev.kind] + "!", "", 7)
				marks.wind = ev.cells
				marks.queue_redraw()
				await _wait(0.35)
				marks.wind = []
				marks.queue_redraw()
			"gust":
				word_layer.add(_head(u) + Vector2(0, -6), "바람이 거세진다!", "", 7)
				await _wait(0.25)
			"poison":
				word_layer.add(_head(u) + Vector2(0, -6), "독 +%d" % ev.n + (" · 이동 -1" if ev.slow else ""), "", 3)
				await _wait(0.1)
			"orb":   # 여우 구슬: 금빛 구슬이 다친 요괴에게 날아간다(뒤따르는 heal이 초록 숫자)
				word_layer.add(_head(u) + Vector2(0, -6), "여우 구슬!", "", 7)
				var oa: FoeArt = arts.get(u.id)
				var ot: Fight.Unit = fight.by_id(int(ev.t))
				if oa != null and ot != null:
					if ot.cell != u.cell:
						oa.facing = DIRS.find(Fight.away(u.cell, ot.cell)) if DIRS.has(Fight.away(u.cell, ot.cell)) else oa.facing
					await top.arrow(oa.position + Vector2(0, -16 - UP), room.foot(ot.cell) + Vector2(0, -16 - UP), false, true)
			"pounce":   # 덮치기: '덮치기!' · 아군을 뛰어넘어 너머 칸에 내려선다(뒤따르는 strike가 친다)
				if u.ability != "moon":
					word_layer.add(_head(u) + Vector2(0, -6), "덮치기!", "", 6)
				await _pounce(u, ev)
			"stomp":   # 땅 구르기: 몸을 들었다 내리쳐 먼지 · 화면 쿵. 밀려나는 것은 뒤따르는 slide · bump · fall
				word_layer.add(_head(u) + Vector2(0, -6), "땅 구르기!", "", 7)
				await _stomp(u)
			"bump":
				top.sparks.append({"p": _mid(ev.at, ev.u), "t": 0.35})
				word_layer.add(_mid(ev.at, ev.u), "부딪힘!", str(ev.n) if ev.has("n") else "")   # 충돌 피해도 이 글에(따로 숫자를 띄우지 않는다)
				_shake(u)
				if ev.o >= 0:
					_shake(fight.by_id(ev.o))
				for w in [u, fight.by_id(ev.o) if ev.o >= 0 else null]:
					if w != null:
						_struck[w.id] = true
						_whiten(w)
						var ci := _next_dmg(w.id, true)   # 충돌 피해(체력 칸)도 부딪히는 순간에
						if ci >= 0:
							_apply_dmg(ci)
				_kick(Vector2(ev.at - u.cell), 2.0)
				await _hit_stop(STOP_BUMP)
				await _wait(0.12)
			"sink":   # 깊은 물에 빠진다: 물방울·'풍덩!', 몸 아래가 잠기고 물결 고리
				if arts.has(u.id):
					arts[u.id].deep = true
					arts[u.id].wet = Fight.WET
				top.splash(room.foot(ev.at) + Vector2(0, -UP))
				word_layer.add(room.foot(ev.at) + Vector2(0, -12 - UP), "풍덩!", "", 4)
				await _wait(0.3)
			"fall":   # 낭떠러지로 떨어진다(뒤따르는 die는 그림이 이미 없어 건너뛴다). 손오공은 밀리기 전 칸(rise)에 다시 내려선다
				word_layer.add(room.foot(ev.at) + Vector2(0, -12 - UP), "추락!")
				if ev.has("rise"):
					await _hero_fall(ev.rise)
					for j in range(_at + 1, _evs.size()):   # 떨어져 잃은 체력은 다시 내려선 뒤에
						var fe: Dictionary = _evs[j]
						if String(fe.e) == "dmg" and int(fe.u) == u.id and fe.get("fall", false):
							_apply_dmg(j)
							_whiten(u)
							await _wait(0.2)
							break
				elif arts.has(u.id):
					var fa: FoeArt = arts[u.id]
					arts.erase(u.id)
					await fa.fall()
			"stun":
				if arts.has(u.id):
					arts[u.id].stun = 2
				elif u.ally:
					top.hero_stun = maxi(1, u.stun)
				if String(ev.get("how", "")) == "shock":
					word_layer.add(_head(u) + Vector2(0, -6), "감전!", "", 7)
				elif int(ev.get("n", 1)) >= 2:
					word_layer.add(_head(u) + Vector2(0, -6), "혼절!", "", 7)
				await _wait(0.05)
			"dmg":
				if not _done.has(i):   # 닿거나 부딪힌 순간에 앞당겨 보인 피해는 건너뛴다(규칙은 밀고 나서 피해)
					_apply_dmg(i)
					if not _struck.has(u.id):
						_struck[u.id] = true
						await _impact(u, _dying.has(u.id))
					await _wait(0.12)
			"die":
				if arts.has(u.id):
					var a: FoeArt = arts[u.id]
					arts.erase(u.id)
					await a.die()
			"loot":   # 지니던 장비가 쓰러진 자리에서 튀어 떨어진다
				room.loot_fall(u.cell, ev.at)
				await _wait(RoomDesign.LootArt.FALL_T)
				top.dust(room.foot(ev.at), false)
			"skip":
				if arts.has(u.id):
					arts[u.id].wobble = 0.3
				await _wait(0.3)
			"wake":
				if arts.has(u.id):
					arts[u.id].stun = 0
				await _wait(0.1)
			"chase":   # 추격이 붙으면(못 쳤다) 붉은 '추격!' · 발밑 먼지 · 제자리에서 두 번 콩콩(발 구르기)하며 발밑 >>가 올라온다. 풀리면(쳤다 · 맞았다) 표시만 사라진다
				if arts.has(u.id):
					var ca: FoeArt = arts[u.id]
					var up := int(ev.n) > ca.chase
					ca.chase = int(ev.n)
					if up:
						word_layer.add(_head(u) + Vector2(0, -6), "추격!", "", 6)
						top.dust(ca.position, false)
						for k in CHASE_HOPS:
							await ca.hop(ca.position, ca.position)
						await _wait(0.1)
			"heal":   # 장비 효과로 회복: 초록 숫자
				top.float_num(_head(u), "+%d" % ev.n, 3)
				if u.ally:
					room.party[0]["hp"] = mini(u.max_hp, int(room.party[0]["hp"]) + int(ev.n))
				await _wait(0.15)
			"item":
				if ev.key == "revive":
					room.unseen_items.erase("revive")
				word_layer.add(_head(u) + Vector2(0, -6), Items.CONS[ev.key].name, "", 7)
				top.motion.emit("puff", _body(u), 0.21, Vector2.ZERO, 7)
				await _wait(0.2)
			"blink":
				top.motion.emit("swap", _body(u), 0.22, room.foot(ev.to) - Vector2(0, 14 + UP), 1)
				await _wait(0.1)
				room.place_player(ev.to)
				top.motion.emit("puff", _body(u), 0.21, Vector2.ZERO, 3)
				await _wait(0.12)
			"elite":
				word_layer.add(_head(u) + Vector2(0, -14), ev.text, "", 7)
			"endure":   # 장비 효과로 쓰러질 피해를 체력 1로 버틴다
				word_layer.add(_head(u) + Vector2(0, -6), "버텼다!", "", 7)
				await _wait(0.2)
			"flame":
				casting = true
				var face := DIRS.find(ev.dir)
				_stance(1, face, Vector2.UP * 2)
				await _wait(0.06)
				_stance(RoomDesign.ROW_THRUST, face)
				for c in ev.cells:
					top.motion.emit("flame", _staff_tip(), 0.3, room.foot(c) - Vector2(0, 10))
				await _wait(0.23)
			"wind":
				if not casting and not ev.get("repeat", false):
					casting = true
					var dir := Fight.away(room.player_cell, ev.at)
					var face: int = DIRS.find(dir) if DIRS.has(dir) else room.facing
					_stance(1, face, Vector2.UP * 2)
					await _wait(0.06)
					_stance(RoomDesign.ROW_THRUST, face)
					top.motion.emit("sweep", _body(fight.hero()), 0.21, Vector2(DIRS[face]), -21)
				top.motion.emit(ev.e, room.foot(ev.at) - Vector2(0, 16), 0.35, Vector2(ev.get("axis", Vector2i.ZERO)))
				await _wait(0.22)
			"shield":
				word_layer.add(_head(u), "보호막 %+d" % ev.n, "", 4)
			"return":
				word_layer.add(_head(u), "여의봉 대기 -1", "", 7)
			"insect", "ride", "leap", "fly", "throw", "swap":
				await _jump(u, ev)
			"launch":   # 날려 보내기: 쓰러진 요괴가 날아간다
				var la: FoeArt = arts.get(u.id)
				if la != null:
					var tw := create_tween()
					tw.tween_property(la, "position", room.foot(ev.to), SLIDE_T * Fight.man(ev.from, ev.to))
					await tw.finished
					la.cell = ev.to
				word_layer.add(_head(u) + Vector2(0, -6), "날려 보내기!", "", 7)
			"clone":   # 털 한 가닥이 날아가 터지는 자리에서 분신이 선다.
				var landing: Vector2 = room.foot(ev.at) - Vector2(0, 14 + UP)
				if hit_kind == "hair":
					top.motion.emit("hair", _body(fight.hero()), 0.16, landing, 1)
					await _wait(0.12)
				top.motion.emit("puff", landing, 0.21, Vector2.ZERO, 7)
				var ca2 := _foe_art(u)
				ca2.cell = ev.at
				ca2.position = room.foot(ev.at)
				ca2.drop = 0.24
				var tw := create_tween()
				tw.tween_property(ca2, "drop", 0.0, INTRO_DROP_T)
				await tw.finished
				top.dust(ca2.position, false)
			"vanish":   # 털 분신이 사라진다
				if arts.has(u.id):
					var va: FoeArt = arts[u.id]
					arts.erase(u.id)
					va.vanish()
				await _wait(0.1)
			"rock":
				top.motion.stone = true
				top.dust(room.player.position, true)
				_kick(Vector2.DOWN, 2)
				word_layer.add(_head(u) + Vector2(0, -6), "바위 둔갑!", "", 5)
				await _wait(0.2)
			"bleed":
				word_layer.add(_head(u) + Vector2(0, -6), "출혈 +%d" % ev.n, "", 6)
				if arts.has(u.id):
					arts[u.id].bleed = u.bleed
				await _wait(0.1)
			"burn":
				word_layer.add(_head(u) + Vector2(0, -6), "화상 +%d" % ev.n, "", 7)
				if arts.has(u.id):
					arts[u.id].burn = u.burn
				await _wait(0.1)
			"weak", "weak_out":
				if arts.has(u.id):
					arts[u.id].weak = u.weak
				if ev.e == "weak":
					word_layer.add(_head(u) + Vector2(0, -6), "약화 %d" % ev.n, "", 4)
					await _wait(0.1)
			"frail":
				word_layer.add(_head(u) + Vector2(0, -6), "취약 %d" % ev.n, "", 5)
				if arts.has(u.id):
					arts[u.id].frail = u.frail
				await _wait(0.1)
			"frail_out":
				if arts.has(u.id):
					arts[u.id].frail = u.frail
			"trick":
				word_layer.add(_head(u) + Vector2(0, -6), "눈속임!", "", 7)
			"quick":
				var quick_name := "신출귀몰" if ev.kind == "swap" else "단숨에"
				word_layer.add(_head(u) + Vector2(0, -6), quick_name + "!", "", 7)
				room.show_toast(quick_name + "! 아직 행동이 남았다")
				await _wait(0.2)
			"dry":
				word_layer.add(_head(u) + Vector2(0, -6), "치익", "", 4)
			"cloud":
				top.motion.emit("cloud", room.foot(ev.at) - Vector2(0, 16), 0.45)
				word_layer.add(room.foot(ev.at) + Vector2(0, -12 - UP), "먹구름", "", 2)
				marks.queue_redraw()
				await _wait(0.15)
			"bolt":
				var impact: Vector2 = room.foot(ev.at) - Vector2(0, 14 + UP)
				top.motion.emit("bolt", impact, 0.29)
				await _wait(0.05)
				top.sparks.append({"p": room.foot(ev.at) + Vector2(0, -14 - UP), "t": 0.35})
				word_layer.add(room.foot(ev.at) + Vector2(0, -12 - UP), "벼락!", "", 7)
				_kick(Vector2.DOWN, 3.0)
				marks.queue_redraw()
				await _wait(0.2)
			"unrock":
				top.motion.stone = false
				top.motion.emit("puff", _body(u), 0.21, Vector2.ZERO, 5)
				await _wait(0.10)
			"fire", "fire_out", "post", "post_out", "cloud_move", "stay":
				marks.queue_redraw()
			"rush":
				word_layer.add(_head(u) + Vector2(0, -6), "파죽지세 -1", "", 7)
				await _wait(0.2)
			"hitrun":
				word_layer.add(_head(u) + Vector2(0, -6), "치고 빠지기!", "", 7)
				await _wait(0.2)
	if top.staff_on:
		await top.staff_in()
	if room.pose_row >= 0:
		room.wk_sprite.position = Vector2.ZERO
		room.pose_row = -1
		room.step_row = 0
		room.facing = DIRS.find(fight.hero().face) if DIRS.has(fight.hero().face) else room.facing
		room._show_frame()
	_take_picks()
	_sync()


## 화면을 계산 결과에 맞춘다(체력·기절·자리·방향)
func _sync() -> void:
	for u in fight.units:
		if u.is_clone() and u.alive() and not arts.has(u.id):
			_foe_art(u)
		if (u.ally and not u.is_clone()) or not arts.has(u.id):
			continue
		var a: FoeArt = arts[u.id]
		if not u.alive():
			arts.erase(u.id)
			a.vanish()
			continue
		a.inspired = fight.inspired(u, u.cell)
		a.hunting = fight.scent(u)
		a.bleed = u.bleed
		a.burn = u.burn
		a.torn = u.torn
		a.weak = u.weak
		a.frail = u.frail
		a.hp = u.hp
		a.stun = 2 if u.stun > 0 else (1 if u.hold > 0 else 0)
		a.wet = u.wet
		a.chase = u.chase
		a.ab_on = fight.ability_ready(u)
		a.deep = fight.deep_at(u.cell)
		a.cell = u.cell
		a.position = room.foot(u.cell)
		a.facing = DIRS.find(u.face)
	room.party[0]["hp"] = fight.hero().hp
	top.hero_stun = fight.hero().stun
	room._refresh_hud()


## 몸 가운데(월드)
func _body(u: Fight.Unit) -> Vector2:
	var p: Vector2 = arts[u.id].position if arts.has(u.id) else room.player.position
	return p + Vector2(0, -14 - UP)


## 맞는 순간: 흰 실루엣 · 닿은 자리 불꽃 · 화면 툭 · 멈칫. 세기는 공격 종류와 쓰러뜨리는지에 따라
func _impact(u: Fight.Unit, kill: bool) -> void:
	var big := kill or hit_kind == "stretch"
	var tgt := _body(u)
	var d := tgt - hit_from
	var dir := Vector2(signf(d.x), 0.0) if absf(d.x) >= absf(d.y) else Vector2(0.0, signf(d.y))
	var at: Vector2 = top.staff_from + Vector2(staff_dir) * floorf((top.staff_end - top.staff_from).dot(Vector2(staff_dir)) / 2.0) * 2.0 \
		if top.staff_on and not top.staff_back else tgt - dir * 8.0
	top.bursts.append({"p": at.round(), "t": 0.0, "big": big})
	top.spray(at.round(), dir, big)
	shine.flashes.append({"p": at.round(), "t": 0.0, "big": big})
	_whiten(u)
	_kick(dir, 4.0 if kill else (3.0 if big else 2.0))
	var stop := STOP_KILL if kill else (STOP_STRETCH if hit_kind == "stretch" else (STOP_FOE if hit_kind == "foe" else STOP_POKE))
	await _hit_stop(stop)


func _whiten(u: Fight.Unit) -> void:
	if arts.has(u.id):
		arts[u.id].white = WHITE_T
	elif u.ally:
		top.hero_white = WHITE_T


## 멈칫: 시간 흐름을 0으로 두었다가(그림·트윈·화면 툭이 모두 그 자리에 선다) 진짜 시간으로 t초 뒤 되돌린다
func _hit_stop(t: float) -> void:
	await hit_stop(get_tree(), t)


## 멈칫(전투 밖 필드에서도 쓴다): 시간 흐름을 0으로 두었다가 진짜 시간으로 t초 뒤 되돌린다
static func hit_stop(tree: SceneTree, t: float) -> void:
	Engine.time_scale = 0.0
	await tree.create_timer(t, true, false, true).timeout
	Engine.time_scale = 1.0


## 화면 툭: 방 그림 전체(방 노드)를 dir 쪽으로 px픽셀 밀었다가 KICK_T 동안 정수 픽셀로 되돌린다(카메라는 그대로)
func _kick(dir: Vector2, px: float) -> void:
	kick_dir = dir
	kick_px = px
	kick_t = KICK_T
	room.position = (kick_dir * kick_px).round()


## 흰 실루엣 그림: 그림판에서 윤곽·눈(0번) 말고 모든 칠한 점을 4번(밝은 빛)으로. 그림판마다 한 번 만들어 둔다
static var _whites := {}

static func white_tex(t: Texture2D) -> Texture2D:
	if _whites.has(t):
		return _whites[t]
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w4 := RoomDesign.ix(4)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and roundi(c.r * 7.0) != 0:
				img.set_pixel(x, y, w4)
	var out := ImageTexture.create_from_image(img)
	_whites[t] = out
	return out


func _head(u: Fight.Unit) -> Vector2:
	var p: Vector2 = arts[u.id].position if arts.has(u.id) else room.player.position
	return p + Vector2(0, -36 - UP)


func _mid(at: Vector2i, uid: int) -> Vector2:
	var u: Fight.Unit = fight.by_id(uid)
	return (room.foot(u.cell) + room.foot(at)) / 2.0 + Vector2(0, -12 - UP)


func _shake(u: Fight.Unit) -> void:
	if u != null and arts.has(u.id):
		arts[u.id].wobble = 0.2


## 규칙은 이동을 먼저 끝낸 뒤 사건을 넘긴다. 실제로 화상이 쌓이거나 젖음이 마른 칸만 이동에 맞춰 보여 준다.
func _floor_steps(events: Array, start: int, uid: int) -> Dictionary:
	var steps := {}
	for i in range(start, events.size()):
		var ev: Dictionary = events[i]
		if ev.get("u") != uid:
			break
		if ev.e in ["pick", "sink"]:
			continue
		if ev.get("step") == null:
			break
		steps[ev.step] = ev
		if start > 0:   # _play가 따로 재생하지 않도록 한다. 직접 걷기는 이동 사건 없이 0부터 시작한다.
			_done[i] = true
	return steps


func _show_step(ev: Dictionary) -> void:
	var head: Vector2 = room.foot(ev.step) + Vector2(0, -42 - UP)
	if ev.e == "dry":
		word_layer.add(head, "치익", "", 4)
		return
	word_layer.add(head, "화상 +%d" % ev.n, "", 7)
	if arts.has(ev.u):
		arts[ev.u].burn = ev.total


func _walk_foe(u: Fight.Unit, path: Array, steps: Dictionary) -> void:
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	for i in range(1, path.size()):
		var d: Vector2i = path[i] - path[i - 1]
		a.facing = DIRS.find(d)
		a.deep = fight.deep_at(path[i])   # 물 밖으로 나오면 뛰는 동안 몸이 올라온다
		await a.hop(room.foot(path[i - 1]), room.foot(path[i]))
		a.cell = path[i]
		if steps.has(a.cell):
			_show_step(steps[a.cell])
	await _wait(0.05)


# 주인공 그림의 제자리·걸음·숨 내쉬기·봉 내밀기를 이어서 준비와 회수를 만든다.
func _stance(row: int, facing: int, offset := Vector2.ZERO) -> void:
	room.facing = facing
	room.pose_row = row
	room.step_row = row
	room.wk_sprite.position = offset.round()
	room._show_frame()


func _staff_action(ev: Dictionary, d: Vector2i) -> void:
	var face := DIRS.find(d)
	var reach: bool = ev.kind == "stretch"
	var v := Vector2(d)
	_stance(RoomDesign.ROW_BREATH, face, -v * 4)
	await _wait(0.07 if reach else 0.05)
	_stance(RoomDesign.ROW_THRUST, face)
	staff_dir = d
	var start := _staff_tip()
	var target := _staff_reach(start, ev.at)
	if reach and ev.t < 0:
		target = start + v * 32.0 * maxf(0.5, float(ev.len))
	top.motion.emit("jab", hit_from, 0.14, v)
	await top.staff_out(start, target)
	if reach:
		await _contact(ev)
	else:
		# 봉 끝으로 걸고, 끌려온 뒤의 박치기 피해는 dmg 사건에서 보여 준다.
		top.bursts.append({"p":target, "t":0.0, "big":false})
		_shake(fight.by_id(ev.t))
		await _wait(0.05)


func _hero_action(u: Fight.Unit, ev: Dictionary) -> void:
	var d: Vector2i = ev.dir
	var face: int = DIRS.find(d) if DIRS.has(d) else room.facing
	var v := Vector2(DIRS[face])
	var fx = top.motion
	match ev.kind:
		"stretch", "pull":
			await _staff_action(ev, d)
		"swing":
			var r := 68 if u.up("swing", 3) == "A" else 38
			_stance(RoomDesign.ROW_BREATH, face, -v*4)
			await _wait(0.05)
			fx.emit("sweep", hit_from, 0.30, v, -r)
			for i in 4:
				var dir := DIRS.find(Vector2i(v.rotated(PI * 0.5 * i).round()))
				_stance(RoomDesign.ROW_THRUST, dir, Vector2(DIRS[dir]) * 2)
				await _wait(0.055)
			_stance(0, face)
		"flurry":
			var beat := int(ev.beat)
			var side := v.orthogonal() * (1 if beat == 0 else -1)
			_stance(1 if beat == 0 else 3, face, -v * 4 + side * 2)
			await _wait(0.06 if beat == 2 else 0.035)
			if beat < 2:
				fx.emit("sweep", hit_from, 0.14, v, beat)
			else:
				fx.emit("jab", hit_from, 0.16, v)
			_stance(RoomDesign.ROW_THRUST, face, v * (10 if beat == 2 else 6))
			await _wait(0.045)
			await _contact(ev)
			_stance(0, face)
		"vault":
			_stance(RoomDesign.ROW_BREATH, face, Vector2.DOWN * 4)
			await _wait(0.06)
			_stance(RoomDesign.ROW_THRUST, face, v * 4)
			await _contact(ev)
			_stance(1, face)
		"hair":
			_stance(RoomDesign.ROW_BLINK, face, Vector2.DOWN * 2)
			await _wait(0.08)
			_stance(3, face, Vector2.UP * 4)
			fx.emit("puff", hit_from - Vector2(0, 10), 0.24, Vector2.ZERO, 7)
			await _wait(0.07)
			_stance(0, face)
		"swap":
			if ev.get("drop", false):
				_stance(RoomDesign.ROW_BREATH, face, Vector2.DOWN * 4)
				await _wait(0.07)
				top.dust(room.player.position, false)
				_stance(1, face)
				var rise := create_tween()
				rise.tween_property(room.wk_sprite, "position:y", -SWAP_HEIGHT, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await rise.finished
				await _wait(0.05)
				return
			_stance(1, face)
			fx.emit("puff", hit_from, 0.22, Vector2.ZERO, 7)
			await _wait(0.06)
		"rock":
			_stance(RoomDesign.ROW_BREATH, face, Vector2.DOWN * 4)
			await _wait(0.08)
			_stance(0, face)
			fx.emit("puff", hit_from, 0.26, Vector2.ZERO, 5)
		"cloud":
			_stance(1, face, Vector2.UP * 4)
			fx.emit("call", hit_from + Vector2(10, 2), 0.24)
			await _wait(0.18)
			_stance(0, face)
		"fly":
			_stance(RoomDesign.ROW_THRUST, face)
			fx.emit("sweep", hit_from, 0.16, (Vector2(ev.at) - Vector2(room.player_cell)).normalized(), 0)
			await _lunge(room.wk_sprite, d, ev)
		_:
			_stance(RoomDesign.ROW_THRUST, face)
			if ev.kind == "poke":
				fx.emit("jab", hit_from, 0.13, v)
			await _lunge(room.wk_sprite, d, ev)


func _strike(u: Fight.Unit, ev: Dictionary) -> void:
	var d: Vector2i = ev.dir
	if ev.kind in ["flurry", "swing"]:
		_struck.clear()   # 연타는 타격마다 닿는 순간을 따로 보여 준다
	hit_kind = String(ev.kind) if u.ally else "foe"
	hit_from = _body(u)
	if u.ally and not u.is_clone():
		await _hero_action(u, ev)
		return
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	if d != Vector2i.ZERO:
		a.facing = DIRS.find(d)
	if ev.kind == "shoot" and a.art in SHOOT_ART and d != Vector2i.ZERO:
		await _shoot(a, d, ev)
	elif ev.kind == "shoot":   # 쏘는 그림이 없는 요괴(여우 술사는 불덩이)
		var t: Fight.Unit = fight.by_id(ev.t)
		await top.arrow(a.position + Vector2(0, -16 - UP), room.foot(t.cell) + Vector2(0, -16 - UP), String(ev.get("fx", "")) == "fire")
		await _contact(ev)
	elif a.art in SWING_ART and d != Vector2i.ZERO:
		await _swing(a, d, ev)
	else:
		await _lunge(a.sprite, d, ev)


## 활 쏘기: 당기기(행 6, 뒤로 2픽셀 젖혀 겨눔) → 쏜 뒤(행 7, 반동으로 1픽셀 더 젖혔다 돌아옴), 화살은 화살촉 자리에서 떠난다 → 닿으면 제자리
func _shoot(a: FoeArt, d: Vector2i, ev: Dictionary) -> void:
	var t: Fight.Unit = fight.by_id(ev.t)
	a.row = ROW_WINDUP
	var tw := create_tween()
	tw.tween_property(a.sprite, "position", Vector2(-d) * 2.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await _wait(DRAW_T)
	var from: Vector2 = a.position + a.sprite.position + (a.sprite.offset + Vector2(ARROW_TIP[a.facing]) + Vector2(0.5, 0.5)) * RoomDesign.K
	a.row = ROW_SLASH
	tw = create_tween()
	tw.tween_property(a.sprite, "position", Vector2(-d) * 4.0, 0.04)
	tw.tween_property(a.sprite, "position", Vector2(-d) * 2.0, 0.08)
	await top.arrow(from, room.foot(ev.get("end", t.cell)) + Vector2(0, -16 - UP))
	await _contact(ev)
	await _wait(0.08)
	tw = create_tween()
	tw.tween_property(a.sprite, "position", Vector2.ZERO, 0.09)
	await tw.finished
	a.row = 0


## 칼 휘두르기: 들기(행 6, 뒤로 2픽셀) → 베기(행 7, 앞으로 내밀며 벤 빛 호) → 호가 가운데쯤 지날 때 닿는다 → 제자리
func _swing(a: FoeArt, d: Vector2i, ev: Dictionary) -> void:
	a.row = ROW_WINDUP
	var tw := create_tween()
	tw.tween_property(a.sprite, "position", Vector2(-d) * 2.0, 0.06)
	await _wait(WINDUP_T)
	a.row = ROW_SLASH
	tw = create_tween()
	tw.tween_property(a.sprite, "position", Vector2(d) * LUNGE, 0.04)
	top.slash(a.position + Vector2(0, -14 - UP) + Vector2(d) * 4.0, d)
	await _wait(SLASH_T * 0.5)
	await _contact(ev)
	await _wait(SLASH_T * 0.5 + 0.1)
	tw = create_tween()
	tw.tween_property(a.sprite, "position", Vector2.ZERO, 0.09)
	await tw.finished
	a.row = 0


## 공격이 맞는 쪽에 닿은 순간 타격감(규칙에서 피해가 밀린 뒤에 오더라도 화면은 닿을 때 친다)
func _contact(ev: Dictionary) -> void:
	var t: Fight.Unit = fight.by_id(int(ev.get("t", -1)))
	if t == null or _struck.has(t.id):
		return
	_struck[t.id] = true
	var di := _next_dmg(t.id, false)   # 공격 피해 숫자는 닿는 순간에(밀려 부딪히기 전)
	if di >= 0:
		_apply_dmg(di)
	await _impact(t, _dying.has(t.id))


## 지금 공격(다음 strike 전까지)에서 아직 안 보인 uid의 피해 사건 번호(충돌 피해인지 crash가 같은 것), 없으면 -1
func _next_dmg(uid: int, crash: bool) -> int:
	for i in range(_at + 1, _evs.size()):
		var e: Dictionary = _evs[i]
		if String(e.e) == "strike":
			break
		if not _done.has(i) and String(e.e) == "dmg" and int(e.u) == uid and bool(e.get("crash", false)) == crash and not e.get("fall", false):
			return i
	return -1


## 피해 사건 i를 보인다: 숫자(충돌 피해는 '부딪힘! n'으로 이미 보여 없음) · 체력 칸 · 깜빡임
func _apply_dmg(i: int) -> void:
	_done[i] = true
	var ev: Dictionary = _evs[i]
	var u: Fight.Unit = fight.by_id(ev.u)
	if u == null:
		return
	if not ev.get("crash", false):
		top.float_num(_head(u), str(ev.n), 6)
	if ev.get("back", false):   # 뒷치기(+1)
		word_layer.add(_head(u) + Vector2(0, -6), "뒷치기!", "", 6)
	if arts.has(u.id):
		arts[u.id].hp = maxi(0, arts[u.id].hp - int(ev.n))
		arts[u.id].flash = 0.24
	elif u.ally:
		room.party[0]["hp"] = maxi(0, int(room.party[0]["hp"]) - int(ev.n))
		room._refresh_hud()
		top.hero_flash = 0.24


## 스킬 자세에서 여의봉 끝 금빛 도트의 왼쪽 위(월드, 그림 도트 격자 위)
func _staff_tip() -> Vector2:
	var ws: Sprite2D = room.wk_sprite
	return room.player.position + ws.position + (ws.offset + Vector2(STAFF_TIP[room.facing])) * RoomDesign.K


## 늘어난 여의봉 끝: from에서 staff_dir로 곧게, cell 요괴 몸 가운데 10픽셀 앞까지(도트 격자에 맞춰)
func _staff_reach(from: Vector2, cell: Vector2i) -> Vector2:
	var c: Vector2 = room.foot(cell) + Vector2(0, -14 - UP)
	var dd := Vector2(staff_dir)
	return from + dd * maxf(2.0, floorf(((c - from).dot(dd) - 10.0) / 2.0) * 2.0)


## 내밀었다 돌아온다. 가장 멀리 내민 순간 맞는 쪽에 닿는다(타격감, ev가 있으면)
func _lunge(s: Node2D, d: Vector2i, ev := {}) -> void:
	var tw := create_tween()
	tw.tween_property(s, "position", Vector2(d) * LUNGE, 0.06)
	tw.tween_property(s, "position", Vector2.ZERO, 0.09)
	if not ev.is_empty():
		await _wait(0.06)
		await _contact(ev)
	if tw.is_running():
		await tw.finished


## 밀림은 등속, 구르기는 가속이므로 칸에 도착할 시간을 각각 계산한다.
func _slide_steps(tw: Tween, u: Fight.Unit, from: Vector2i, to: Vector2i, duration: float, rolling := false) -> void:
	var steps := _floor_steps(_evs, _at + 1, u.id)
	for c in steps:
		var ratio := float(Fight.man(from, c)) / Fight.man(from, to)
		tw.parallel().tween_callback(_show_step.bind(steps[c])).set_delay(duration * (sqrt(ratio) if rolling else ratio))


func _slide(u: Fight.Unit, from: Vector2i, to: Vector2i) -> void:
	var n := Fight.man(from, to)
	if u.ally and not u.is_clone():
		top.motion.flight = "slide"
		var tw := create_tween()
		tw.tween_property(room.player, "position", room.foot(to), SLIDE_T * n)
		_slide_steps(tw, u, from, to, SLIDE_T * n)
		await tw.finished
		top.motion.flight = ""
		room.place_player(to)
		return
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	var tw2 := create_tween()
	tw2.tween_property(a, "position", room.foot(to), SLIDE_T * n)
	_slide_steps(tw2, u, from, to, SLIDE_T * n)
	if top.staff_on:
		top.staff_follow(_staff_reach(top.staff_from, to), SLIDE_T * n)
	await tw2.finished
	a.cell = to


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


## 구르기: 곧게 굴러간다(칸마다 ROLL_T, 굴러가는 동안 흔들림) → 멈추면 먼지 · 화면 툭
func _roll(u: Fight.Unit, ev: Dictionary) -> void:
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	var d: Vector2i = ev.dir
	a.facing = DIRS.find(d) if DIRS.has(d) else a.facing
	var n := Fight.man(ev.from, ev.to)
	a.wobble = ROLL_T * n + 0.05
	var tw := create_tween()
	tw.tween_property(a, "position", room.foot(ev.to), ROLL_T * n).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_slide_steps(tw, u, ev.from, ev.to, ROLL_T * n, true)
	await tw.finished
	a.cell = ev.to
	a.wobble = 0.0
	top.dust(room.foot(ev.to), false)
	_kick(Vector2(d), 2.0)
	await _wait(0.05)


## 덮치기: 너머 칸으로 높이 뛰어(POUNCE_LIFT 도트) 내려선다 → 먼지
func _pounce(u: Fight.Unit, ev: Dictionary) -> void:
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	var d: Vector2i = Fight.away(ev.from, ev.to)
	a.facing = DIRS.find(d) if DIRS.has(d) else a.facing
	var tw := create_tween().set_parallel()
	tw.tween_property(a, "position", room.foot(ev.to), POUNCE_T)
	tw.tween_method(func(t: float): a.lift = POUNCE_LIFT * 4.0 * t * (1.0 - t), 0.0, 1.0, POUNCE_T)
	await tw.finished
	a.lift = 0.0
	a.cell = ev.to
	top.dust(room.foot(ev.to), false)
	await _wait(0.05)


## 땅 구르기: 몸을 들었다(6도트) 내리친다 → 큰 먼지 · 화면 쿵
func _stomp(u: Fight.Unit) -> void:
	var a: FoeArt = arts.get(u.id)
	if a == null:
		return
	var tw := create_tween()
	tw.tween_property(a, "lift", 6.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(a, "lift", 0.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	top.dust(a.position, true)
	_kick(Vector2.DOWN, 4.0)
	await _hit_stop(0.05)
	await _wait(0.1)


const SWAP_HEIGHT := 64.0


## 오공이 정점에 닿은 순간 교환한다. 그림자는 출발지에 두고 대상만 잠깐 허공에 매단다.
func _drop_swap(ev: Dictionary) -> void:
	var art: FoeArt = arts[ev.o]
	var floor_at: Vector2 = room.foot(ev.from)
	var apex: Vector2 = floor_at - Vector2(0, 14 + UP + SWAP_HEIGHT)
	var landing: Vector2 = room.foot(ev.to) - Vector2(0, 14 + UP)
	top.motion.emit("puff", apex, 0.21, Vector2.ZERO, 7)
	top.motion.emit("puff", landing, 0.21, Vector2.ZERO, 2)
	room.place_player(ev.to)
	_stance(0, room.facing)
	art.cell = ev.from
	art.position = floor_at
	art.lift = SWAP_HEIGHT / RoomDesign.K
	art.wobble = 0.16
	await _wait(0.16)
	var fall := create_tween()
	fall.tween_property(art, "lift", 0.0, 0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await fall.finished
	top.dust(floor_at, true)
	top.motion.emit("landing", floor_at - Vector2(0, UP), 0.23)
	_kick(Vector2.DOWN, 3.0)
	await _wait(0.05)


## 날벌레와 근두운은 호를 따라 움직인다. 자리 바꾸기면 ev.o는 거꾸로 이동한다.
func _jump(u: Fight.Unit, ev: Dictionary) -> void:
	if ev.get("drop", false) and arts.has(ev.o):
		await _drop_swap(ev)
		return
	var flight: String = ev.get("flight", ev.e)
	var movers := [[u, ev.to]]
	var motion = top.motion
	var lift := Vector2(0, 14 + UP)
	var swap := flight == "swap"
	if swap:
		var p: Vector2 = room.foot(ev.from) - lift
		var q: Vector2 = room.foot(ev.to) - lift
		motion.emit("swap", p, 0.22, q, 1)
		motion.emit("swap", q, 0.22, p, -1)
		room.wk_sprite.hide()
		if arts.has(ev.o):
			arts[ev.o].hide()
		motion.flight = "swap"
		await _wait(0.17)
		motion.emit("puff", q, 0.20, Vector2.ZERO, 7)
		motion.emit("puff", p, 0.20, Vector2.ZERO, 2)
	if String(ev.e) == "swap":
		movers.append([fight.by_id(int(ev.o)), ev.from])
	var tw := create_tween().set_parallel()
	for mv in movers:
		var w: Fight.Unit = mv[0]
		if w == null:
			continue
		if w.ally and not w.is_clone():
			motion.flight = flight
			if flight in ["ride", "insect"]:
				_stance(1, room.facing)
				var start: Vector2 = room.player.position
				var dst: Vector2 = room.foot(mv[1])
				var last := [start]
				var arc := func(t: float):
					room.player.position = (start.lerp(dst, t) + Vector2.UP * 96 * t * (1.0 - t)).round()
					if last[0].distance_to(room.player.position) >= 6:
						motion.emit("wake", last[0] - (lift if flight == "insect" else Vector2(0, UP)), 0.12, Vector2.ZERO, 7 if flight == "insect" else 2)
						last[0] = room.player.position
				tw.tween_method(arc, 0.0, 1.0, 0.28)
			else:
				var time := 0.01 if swap else (0.08 if hit_kind == "flurry" else 0.18)
				tw.tween_property(room.player, "position", room.foot(mv[1]), time)
		elif arts.has(w.id):
			if flight == "throw" and hit_kind == "vault":
				var src: Vector2 = room.foot(ev.from)
				var dst: Vector2 = room.foot(ev.to)
				var art: FoeArt = arts[w.id]
				motion.emit("vault", src - lift, 0.24, dst - lift)
				var toss := func(t: float):
					art.position = (src.lerp(dst, t) + Vector2.UP * 160 * t * (1.0 - t)).round()
					var dir := Fight.away(ev.from, ev.to)
					_stance(RoomDesign.ROW_THRUST, DIRS.find(dir if t >= 0.5 else -dir), Vector2.UP * 4 * sin(PI*t))
				tw.tween_method(toss, 0.0, 1.0, 0.24)
			else:
				tw.tween_property(arts[w.id], "position", room.foot(mv[1]), 0.01 if swap else 0.18)
	await tw.finished
	motion.flight = ""
	if swap and arts.has(ev.o):
		arts[ev.o].show()
	if flight == "insect":
		motion.emit("puff", room.foot(ev.to) - lift, 0.15, Vector2.ZERO, 7)
	if flight == "ride":
		top.dust(room.foot(ev.to), true)
		_kick(Vector2.DOWN, 2.0)
	for mv in movers:
		var w: Fight.Unit = mv[0]
		if w == null:
			continue
		if w.ally and not w.is_clone():
			room.place_player(mv[1])
			room.facing = DIRS.find(w.face) if DIRS.has(w.face) else room.facing
			room._show_frame()
		elif arts.has(w.id):
			arts[w.id].cell = mv[1]
	if String(ev.e) == "leap":
		top.dust(room.foot(ev.to), false)


## 손오공이 낭떠러지로 떨어진다(요괴처럼 아래로 흐려지며) → 칸 c 위에서 내려와 쿵(먼지 · 화면 툭)
func _hero_fall(c: Vector2i) -> void:
	var s: Sprite2D = room.wk_sprite
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position:y", FALL_DY, FALL_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(room.player, "modulate:a", 0.0, FALL_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	await _wait(0.15)
	room.place_player(c)
	s.position.y = -RISE_DY
	var tw2 := create_tween().set_parallel()
	tw2.tween_property(s, "position:y", 0.0, RISE_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw2.tween_property(room.player, "modulate:a", 1.0, RISE_T * 0.5)
	await tw2.finished
	top.dust(room.foot(c), false)
	_kick(Vector2.DOWN, 2.0)
	await _wait(0.1)


# ---------- 손오공 걷기 ----------
func _hero_walk(path: Array, steps: Dictionary) -> void:
	for c in path:
		room._start_hop(c - room.player_cell)
		while room.hop_t >= 0.0:
			await get_tree().process_frame
		if steps.has(c):
			_show_step(steps[c])
		while room.land_t > 0.0:
			await get_tree().process_frame


func physics(delta: float) -> void:
	if top.motion.flight.is_empty():   # 비행 중에는 보행 틱이 발 위치를 출발칸으로 되돌리지 않게 한다.
		room.tick(Vector2i.ZERO, delta)
	if ui_rise != _ui_rise_at and bar != null:   # 시작 장면: 스킬 칸·키 칸이 올라오는 동안 자리를 다시 잡는다
		_ui_rise_at = ui_rise
		bar.layout()
		keys.layout()
	if ring >= 0.0:   # 칸 물결이 퍼지는 동안 바닥 표시를 다시 그린다
		marks.queue_redraw()
	if kick_t > 0.0:
		kick_t = maxf(0.0, kick_t - delta)
		room.position = (kick_dir * kick_px * kick_t / KICK_T).round()
	if flee_t > 0.0:
		flee_t -= delta
	if room.ui_blocking():   # 살펴보거나 창이 떠 있는 동안 방향키는 손오공을 움직이지 않는다
		held.clear()
		queued = Vector2i.ZERO
		held_t = 0.0
		return
	# 방향키를 누르고 있으면 다 걸은 뒤 그쪽으로 한 칸씩 계속 걷는다(첫 칸은 키를 누를 때 handle이).
	# 걷기만 한다: 요괴·이동 범위 끝에 막히면 선다(찌르기를 겨누려면 다시 누른다). 걷는 동안 새로 누른 방향은 다 걸은 뒤 한 번 누른 것처럼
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
	if busy or done != "":
		return
	if aim != "":
		if (aim in ["vault", "ride", "wind"] or aim in Items.TARGET_ITEMS) and not held.is_empty() and held_t >= HOLD_DELAY:
			_pick_step(held.back())
			held_t -= VAULT_REPEAT
		return
	var nxt := queued
	queued = Vector2i.ZERO
	if nxt != Vector2i.ZERO:   # 걷는 동안 새로 누른 방향: 다 걸은 뒤 한 번 누른 것처럼
		_press_dir(nxt)
		return
	if not held.is_empty() and held_t >= HOLD_DELAY:
		_walk_on(held.back())


## 누르고 있는 방향으로 한 칸 더(이번 턴 이동 범위 안의 빈 칸일 때만)
func _walk_on(d: Vector2i) -> void:
	var h := me()
	var to := h.cell + d
	if fight.unit_at(to) == null and fight.reach(h).has(to):
		_move_hero(to)


# ---------- 조작 ----------
## 방(RoomDesign._unhandled_input)이 넘겨준다. 받았으면 true
func handle(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		_set_hover(_mouse_cell())
		return false
	if intro_on:   # 시작 장면: Space·Enter·Esc나 클릭이면 건너뛴다. 방향키 등 다른 키는 그냥 삼킨다(걷다가 만나도 장면이 끊기지 않게)
		if event is InputEventMouseButton and event.pressed:
			intro_skip = true
			return true
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			intro_skip = true
		return event is InputEventKey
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
		if aim == "vault" or aim in Items.TARGET_ITEMS:
			held.erase(d)   # 빠르게 다시 눌러도 새 입력부터 반복 시간을 센다
		if not held.has(d):   # 이 누름은 여기서 한 칸 걸었다: physics가 새 누름으로 다시 세지 않게
			held.append(d)
			held_t = 0.0
		_press_dir(d)
		return true
	match event.keycode:
		KEY_1, KEY_KP_1:
			_toggle_poke()
		KEY_2, KEY_KP_2, KEY_Q:
			_toggle_stretch()
		KEY_3, KEY_KP_3:
			use_skill(2)
		KEY_4, KEY_KP_4:
			use_skill(3)
		KEY_5, KEY_KP_5:
			use_skill(4)
		KEY_6, KEY_KP_6:
			use_skill(5)
		KEY_X:
			_cycle()
		KEY_E:
			_end_turn()
		KEY_R:
			_swap_clone()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			_confirm()
		KEY_ESCAPE, KEY_BACKSPACE:
			_cancel()
		KEY_F:
			_press_flee()
		_:
			return false
	return true


## F: 한 번 누르면 알리고(2초), 그 안에 한 번 더 누르면 도망
func _press_flee() -> void:
	if flee_t > 0.0:
		flee()
	else:
		flee_t = 2.0
		room.show_toast("한 번 더 F를 누르면 도망친다(체력 -3)")
		_refresh()


## 손오공 차례에 조작을 받는 중(걷거나 보여 주는 중이 아니다)
func can_act() -> bool:
	return not busy and done == ""


## 스킬 칸에 놓인 것: 1 찌르기 · 2 고유 기술 · 3~6 켠 액티브(기술창에서 지정한 번호)
func slot_ids() -> Array:
	var out := ["poke", "stretch"]
	var h := fight.hero()
	for id in Skills.bindings(room.party[0]):
		out.append(id if h.sk.has(id) else "")
	return out


## 스킬 칸 i를 눌렀다(숫자 키와 같다)
func use_skill(i: int) -> void:
	if not can_act():
		return
	var ids := slot_ids()
	if i >= ids.size() or ids[i] == "":
		return
	match String(ids[i]):
		"poke":
			_toggle_poke()
		"stretch":
			_toggle_stretch()
		_:
			_toggle_skill(ids[i])


## 스킬 칸에 쓸 것: 이름 · 쿨타임(0이면 tag) · 설명 · 남은 턴
func skill_info(i: int) -> Dictionary:
	var ids := slot_ids()
	var h := fight.hero()
	if i >= SKILLS.size():
		var id: String = ids[i]
		var dd: Dictionary = Skills.DEFS[id]
		var desc: String = dd.what
		if id == "cloud":
			var power := 6 if h.up(id, 3) == "A" else 4
			match h.up(id, 1):
				"A": desc = "요괴 차례 끝에 중심 %d, 둘레 2 피해. 5×5 감전·화상은 3×3" % power
				"B": desc = "즉시 중심 %d, 둘레 2 피해와 화상. 중심만 감전" % power
		return {"id": id, "name": dd.name, "tag": "", "cd": fight.cd_of(h, id), "left": fight.cd_left(h, id), "desc": desc}
	var s: Dictionary = SKILLS[i]
	var out := {"id": s.id, "name": s.name, "tag": s.get("tag", ""), "cd": 0, "left": 0}
	match String(s.id):
		"poke":
			out.desc = String(s.desc) % (h.atk + h.f("dmg"))
		"stretch":
			var length := fight.stretch_len(h)
			out.desc = String(s.desc) % [length, fight.stretch_dmg(h), length + 1]
			if h.up(Skills.SIG, 1) == "B":
				out.desc = "일직선 %d칸, 충돌 피해 +2\n%d 피해, %d칸째까지 민다" % [length, fight.stretch_dmg(h), length + 1]
			if aim == Skills.SIG:
				var target := fight.stretch_target(h, aim_dir)
				if target != null and target.is_clone():
					out.desc = "분신을 직접 피해 없이 %d칸째까지 민다. 부딪힌 요괴는 충돌 피해를 받는다." % (length + 1)
			out.cd = fight.stretch_cd(h)
			out.left = h.cool
	return out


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
	# 겨누는 중이면 마우스 쪽으로 방향을 바꾼다(겨누지 않았을 때 요괴에 올려도 겨누지 않는다: 스킬은 숫자 키·스킬 칸으로만 고른다)
	if not busy and done == "" and aim != "" and c != NO:
		if not is_dir_aim(aim):
			if aim_opts.has(c) and c != aim_arg:
				_set_pick(aim, c)
		else:
			var d := _dir_to(c)
			if d != Vector2i.ZERO and d != aim_dir:
				_set_aim(aim, d)
	_refresh()


## 조작하는 아군에서 c쪽(같은 줄이면 그 방향, 아니면 가로·세로 중 큰 쪽)
func _dir_to(c: Vector2i) -> Vector2i:
	return Fight.away(me().cell, c)


## 방향으로 겨누는 것인가(찌르기 · 대기 · 늘어나라 여의봉! · 바늘 · 근두운 박치기). 아니면 칸을 고른다
func is_dir_aim(kind: String) -> bool:
	return kind in ["poke", "wait"] or (Skills.DEFS.has(kind) and String(Skills.DEFS[kind].aim) == "dir")


## 아군 u가 d쪽을 본다(손오공은 room 그림, 분신은 그 그림)
func _turn(u: Fight.Unit, d: Vector2i) -> void:
	if d == Vector2i.ZERO:
		return
	if u.is_clone():
		if arts.has(u.id):
			arts[u.id].facing = DIRS.find(d)
		return
	room.facing = DIRS.find(d)
	room._show_frame()


func _facing_of(u: Fight.Unit) -> int:
	if u.is_clone():
		return arts[u.id].facing if arts.has(u.id) else 0
	return room.facing


func item_reason(k: String) -> String:
	if not can_act() or me() != fight.hero():
		return "손오공의 차례에만 쓸 수 있다"
	return fight.item_reason(k)


func start_item(k: String) -> void:
	if item_reason(k) != "":
		return
	if aim != "":
		_cancel()
	if k in Items.TARGET_ITEMS:
		aim_opts = fight.item_targets(k)
		aim_sel = []
		var h := fight.hero()
		var start: Vector2i = aim_opts[0]
		for c in aim_opts:
			if Fight.man(c, h.cell) < Fight.man(start, h.cell):
				start = c
		var facing: Vector2i = h.cell + DIRS[room.facing]
		_set_pick(k, facing if aim_opts.has(facing) else start)
	elif fight.use_item(k):
		_after_act()


## 칸을 고르는 스킬 kind의 칸 c를 고른다(손오공은 그쪽을 본다) · 미리보기
func _set_pick(kind: String, c: Vector2i) -> void:
	var h := me()
	if aim == "":
		face0 = _facing_of(h)
	aim = kind
	aim_arg = c
	aim_t = -1
	var d := Fight.away(h.cell, c)
	if d != Vector2i.ZERO:
		aim_dir = d
		_turn(h, d)
	if kind in Items.TARGET_ITEMS:
		preview = {}
		hero_at = c if kind == "blink" else NO
	else:
		preview = {} if kind == "hair" else fight.preview(kind, c)
		hero_at = fight.preview_hero
	_refresh()


## 칸을 고르는 중 방향키: 그쪽에 있는 고를 칸 가운데 가장 가까운 칸(옆으로 벗어난 만큼은 두 배로 친다)
func _pick_step(d: Vector2i) -> void:
	var at: Vector2i = aim_arg
	var best = null
	var bs := 1 << 30
	for c in aim_opts:
		var v: Vector2i = c - at
		var along := v.x * d.x + v.y * d.y
		if along <= 0:
			continue
		var side := absi(v.x * d.y) + absi(v.y * d.x)
		var sc := along + side * 2
		if sc < bs:
			bs = sc
			best = c
	if best != null:
		_set_pick(aim, best)


## 3~6: 배운 액티브 겨눔. 방향 스킬은 바라보는 쪽(맞힐 것이 있는 쪽 먼저), 칸 스킬은 자기 칸 · 가까운 요괴 칸 · 바라보는 쪽 칸 차례로
func _toggle_skill(id: String) -> void:
	if aim == id:
		_cancel()
		return
	var h := fight.hero()
	var nm: String = Skills.DEFS[id].name
	if me() != h:
		room.show_toast("스킬은 손오공만 쓴다(X로 손오공)")
		return
	if not fight.can_act(h):
		room.show_toast("이제는 걷기만 한다(Space로 끝)" if h.extra > 0 else "이번 턴에는 더 못 쓴다")
		return
	var left := fight.cd_left(h, id)
	if left > 0:
		room.show_toast("%s: %d턴 뒤에 다시 쓴다" % [nm, left])
		return
	var opts := fight.skill_opts(h, id)
	if opts.is_empty():
		room.show_toast("%s: 쓸 수 있는 곳이 없다" % nm)
		return
	if aim != "":
		_cancel()
	aim_opts = opts
	aim_sel = []
	if is_dir_aim(id):
		var d: Vector2i = DIRS[room.facing]
		var pick: Vector2i = d if opts.has(d) else opts[0]
		for dd in [d] + DIRS:
			if opts.has(dd) and fight.skill_target(h, id, dd) != null:
				pick = dd
				break
		_set_aim(id, pick)
		return
	var c: Vector2i = opts[0]
	if id == "hair" or opts.has(h.cell):
		c = h.cell
	else:
		var best := 1 << 30
		for o in opts:
			var u := fight.unit_at(o)
			if u != null and not u.ally and Fight.man(h.cell, o) < best:
				best = Fight.man(h.cell, o)
				c = o
		if best == 1 << 30 and opts.has(h.cell + DIRS[room.facing]):
			c = h.cell + DIRS[room.facing]
	_set_pick(id, c)


## 겨눔: kind(poke · stretch)를 d쪽으로. 손오공이 그쪽을 보고, 맞을 요괴와 미리보기를 새로 한다
func _set_aim(kind: String, d: Vector2i) -> void:
	var h := me()
	if aim == "":
		face0 = _facing_of(h)
	aim = kind
	aim_dir = d
	_turn(h, d)
	aim_t = -1
	if kind == "poke":
		var o := fight.unit_at(h.cell + d)
		if o != null and (not o.ally or (o.is_clone() and not h.is_clone())):
			aim_t = o.id
		preview = fight.preview("poke", aim_t, h.id) if aim_t >= 0 else {}
	elif kind == "wait":
		preview = {}
	else:
		preview = fight.preview(kind, d)
	hero_at = fight.preview_hero if kind not in ["poke", "wait"] else NO
	_refresh()


## 방향키. 겨누는 중(대기 포함)이면 방향만 고른다(확정은 Space·클릭). 아니면 그쪽으로 한 칸 걷고, 못 가면(요괴·나무·바위·
## 이동 범위 끝) 그쪽으로 돌아서기만 한다. 요괴 쪽으로 눌러도 찌르지 않는다 — 찌르기는 1로 고른다
func _press_dir(d: Vector2i) -> void:
	if aim != "":
		if not is_dir_aim(aim):
			_pick_step(d)
		elif d != aim_dir:
			_set_aim(aim, d)
		return
	var h := me()
	var to := h.cell + d
	var r := fight.reach(h)
	if fight.unit_at(to) == null and r.has(to):
		_move_hero(to)
		return
	h.face = d
	_turn(h, d)
	_refresh()


## 규칙이 주운 장비(fight.picked)를 아직 안 보였으면: 주머니에 넣고 땅에서 치우고 '이름을 얻었다!'
func _take_picks() -> void:
	while _shown_picks < fight.picked.size():
		var pk: Dictionary = fight.picked[_shown_picks]
		_shown_picks += 1
		room.take_loot(pk.it, pk.at)


func _move_hero(to: Vector2i) -> void:
	var h := me()
	var path := fight.path_to(h, to)
	if path.is_empty():
		return
	var from := h.cell
	busy = true
	walking = true
	if not fight.move_to(h, to):
		walking = false
		busy = false
		return
	var steps := _floor_steps(fight.events, 0, h.id)
	_refresh()
	if h.is_clone():
		await _walk_foe(h, [from] + path, steps)
	else:
		await _hero_walk(path, steps)
	_take_picks()
	walking = false
	busy = false
	_refresh()


## 클릭: 겨누는 중이면 그쪽으로 확정, 아니면 이동 범위 안 빈 칸으로 걷는다(요괴를 눌러도 겨누지 않는다)
func _click(c: Vector2i) -> void:
	var h := me()
	if aim != "":
		if not is_dir_aim(aim):
			if aim_opts.has(c):
				if c != aim_arg:
					_set_pick(aim, c)
				_confirm()
			return
		var d := _dir_to(c)
		if d != Vector2i.ZERO:
			if d != aim_dir:
				_set_aim(aim, d)
			_confirm()
		return
	var o := fight.unit_at(c)
	if o != null and o.ally and o != h and not o.acted:   # 다른 아군(분신)을 누르면 그쪽 차례로
		cur = o.id
		_refresh()
		return
	if c == h.cell or o != null:
		return
	if fight.reach(h).has(c):
		_move_hero(c)


## 1: 찌르기 겨눔. 바라보는 쪽 먼저, 그쪽에 붙은 요괴가 없으면 요괴가 붙은 쪽으로. 겨누는 중에 다시 누르면 푼다
func _toggle_poke() -> void:
	if aim == "poke":
		_cancel()
		return
	var h := me()
	if h.is_clone() and fight._owner_up(h, "hair", 2) != "A":
		room.show_toast("털 분신은 찌르지 못한다(분신술 2레벨 찌르기)")
		return
	if not fight.can_act(h):
		room.show_toast("이제는 걷기만 한다(Space로 끝)" if h.extra > 0 else "이번 턴에는 더 못 친다")
		return
	if aim != "":
		_cancel()
	var d: Vector2i = DIRS[_facing_of(h)]
	for dd in [d] + DIRS:
		var o := fight.unit_at(h.cell + dd)
		if o != null and not o.ally:
			d = dd
			break
	_set_aim("poke", d)


## 2·Q: 늘어나라 여의봉! 겨눔. 바라보는 쪽 먼저, 그쪽에 대상이 없으면 요괴나 분신이 있는 쪽으로
func _toggle_stretch() -> void:
	var h := fight.hero()
	if aim == "stretch":
		_cancel()
		return
	if me() != h:
		room.show_toast("스킬은 손오공만 쓴다(X로 손오공)")
		return
	if not fight.stretch_ready(h):
		if h.cool > 0:
			room.show_toast("늘어나라 여의봉!: %d턴 뒤에 다시 쓴다" % h.cool)
		else:
			room.show_toast("이제는 걷기만 한다(Space로 끝)" if h.extra > 0 else "이번 턴에는 더 못 쓴다")
		return
	if aim != "":
		_cancel()
	aim_opts = fight.skill_opts(h, Skills.SIG)
	var d: Vector2i = DIRS[room.facing]
	for dd in [d] + DIRS:
		if fight.stretch_target(h, dd) != null:
			d = dd
			break
	_set_aim("stretch", d)


func _confirm() -> void:
	var h := me()
	if aim in Items.TARGET_ITEMS:
		if fight.use_item(aim, aim_arg):
			hero_at = NO
			aim_opts = []
			_after_act()
		return
	if aim == "hair":   # 분신술: 칸을 하나씩 고른다. 다 골랐거나(고를 칸이 모자라도) 고른 칸을 다시 누르면 세운다
		if not aim_opts.has(aim_arg):   # 오공의 칸은 커서 시작점으로만 쓴다.
			return
		var cs := aim_sel.duplicate()
		var again := cs.has(aim_arg)
		if not again:
			cs.append(aim_arg)
		if again or cs.size() >= fight.hair_need(h) or cs.size() >= aim_opts.size():
			if fight.use(h, "hair", cs):
				_after_act()
			return
		aim_sel = cs
		_refresh()   # 선택 표시만 갱신하고 같은 칸에서 다음 위치를 고른다.
		return
	if aim != "" and aim not in ["poke", "wait"]:
		var arg = aim_dir if is_dir_aim(aim) else aim_arg
		if fight.use(h, aim, arg):
			_after_act()
		else:
			room.show_toast("거기로는 쓸 수 없다")
		return
	if aim == "poke":
		var t := fight.by_id(aim_t)
		if t == null:
			room.show_toast("그쪽에 붙은 요괴가 없다")
		elif fight.poke(h, t):
			_after_act()
		return
	if aim == "wait":   # 고른 쪽을 보고 턴을 넘긴다
		h.face = aim_dir
		if fight.wait(h):
			room.show_toast("대기")
			_after_act()
		return
	if h.is_clone():   # 분신은 바로 대기
		if fight.wait(h):
			_after_act()
		return
	_set_aim("wait", DIRS[room.facing])   # 겨누지 않았으면 대기: 먼저 바라볼 쪽을 고른다(방향키·마우스), 한 번 더 Space로 넘긴다


## 겨눔을 풀면 겨누기 전에 보던 쪽으로 돌아간다. 대기 방향 고르기를 풀면 마지막으로 고른 쪽을 그대로 본다
## (다시 Space를 누르면 그쪽에서 시작). 겨누지 않았으면 시작 칸으로
func _cancel() -> void:
	if aim != "":
		if (aim in ["vault", "ride", "wind"] or aim in Items.TARGET_ITEMS) and not held.is_empty():
			held_t = -1.0e9   # 취소할 때 누르고 있던 방향으로 걸어 나가지 않는다
		var u := me()
		if aim == "wait":
			u.face = aim_dir
		else:
			_turn(u, DIRS[face0])
		aim = ""
		aim_t = -1
		aim_arg = null
		aim_opts = []
		aim_sel = []
		preview = {}
		hero_at = NO
		_refresh()
		return
	var h := me()
	if h.cell != h.origin:
		_move_hero(h.origin)


# ---------- 표시 ----------
func _refresh() -> void:
	marks.queue_redraw()
	top.queue_redraw()
	_sync_ghosts()
	if bar != null:
		bar.layout()
		keys.layout()
	var o := fight.unit_at(hover)
	if aim in Items.TARGET_ITEMS:
		info.text = Items.CONS[aim].name + " · 방향키로 위치 선택 · Space / Enter 사용 · Esc 취소"
	elif o != null and not o.ally and not room.ui_blocking():
		var st := " · 기절" if o.stun > 0 else (" · 기절(곧 깨어남)" if o.hold > 0 else "")
		if fight.in_deep(o):
			st += " · 수영(이동 +1)" if o.feat == "swim" else " · 깊은 물(행동 못 함, 한 칸만)"
		elif o.wet > 0:
			st += " · 젖음 %d" % o.wet
		if o.chase > 0:
			st += " · 추격 %d" % o.chase
		if o.bleed > 0:
			st += " · 출혈 %d" % o.bleed
		if o.burn > 0:
			st += " · 화상 %d" % o.burn
		if o.torn > 0:
			st += " · 찢어진 상처 %d" % o.torn
		if o.weak > 0:
			st += " · 약화 %d(공격력 -25%%)" % o.weak
		if o.frail > 0:
			st += " · 취약 %d(받는 피해 +25%%)" % o.frail
		info.text = "%s  체력 %d/%d · 공격 %d%s · 이동 %d%s%s%s" % [o.name, o.hp, o.max_hp, o.atk + int(fight.inspired(o, o.cell)), " · 방어 %d" % o.def if o.def > 0 else "", fight.move_of(o), " · 사거리 %d" % o.reach_l if o.reach_l > 1 else "",
			" · %s 준비" % PartyUI.ABILITY_NAME.get(o.ability, "") if fight.ability_ready(o) else "", st]
	elif o != null and o.is_clone() and not room.ui_blocking():
		info.text = "털 분신  체력 %d/%d · 이동 %d · %d턴 남음%s" % [o.hp, o.max_hp, fight.move_of(o), o.life, " · 움직였다" if o.acted else ""]
	elif fight.stones.has(hover) and not room.ui_blocking():
		info.text = "돌원숭이 · 아군 차례가 끝나면 사라진다"
	elif fight.fire.has(hover) and not room.ui_blocking():
		info.text = "불바닥 %d턴 · 들어오면 화상 +1" % fight.fire[hover].t
	elif fight.posts.has(hover) and not room.ui_blocking():
		info.text = "꽂힌 봉 %d턴 · 막힌 칸" % fight.posts[hover]
	else:
		info.text = ""
	info.add_theme_color_override("font_color", room.pcol(4))


## 미리보기에서 밀려나는 요괴마다 설 자리에 반투명 요괴(멈춘 모습, 같은 방향)를 세운다. 미리보기가 없으면 걷는다
func _sync_ghosts() -> void:
	var want := {}
	if not busy:
		for id in preview:
			var u := fight.by_id(id)
			if u != null and not u.ally and arts.has(id) and preview[id].cell != u.cell:
				want[id] = preview[id].cell
	for id in ghosts.keys():
		if not want.has(id):
			ghosts[id].queue_free()
			ghosts.erase(id)
	for id in want:
		var g: Ghost = ghosts.get(id)
		if g == null:
			g = Ghost.new()
			g.art = arts[id].art
			g.elite = arts[id].elite
			ghosts[id] = g
			room.world.add_child(g)
		g.facing = arts[id].facing
		g.sink = preview[id].get("sink", false) or fight.deep_at(want[id])
		g.position = room.foot(want[id])
		g.show_frame()


## 3×5 도트 글자(HUD 글꼴)를 dot 픽셀 크기로, 둘레 0번 테두리
static func pix_text(ci: CanvasItem, at: Vector2, t: String, slot: int, dot := 2.0, a := 1.0) -> void:
	var font: Dictionary = RoomDesign.HudArt.FONT
	var w := t.length() * 4 - 1
	var o := at - Vector2(w * dot / 2.0, 5 * dot)
	var dots := {}
	var x := 0
	for ch in t:
		var g: Array = font.get(ch, [])
		for j in g.size():
			for k in (g[j] as String).length():
				if g[j][k] == "1":
					dots[Vector2i(x + k, j)] = slot
		x += 4
	_draw_dots(ci, o, dots, dot, true, a)


## 도트들(칸 → 팔레트 번호)을 0번 테두리와 함께. 도트마다 한 번만 칠해 옅게 그려도 겹친 곳이 짙어지지 않는다
static func _draw_dots(ci: CanvasItem, o: Vector2, dots: Dictionary, dot: float, outline: bool, a: float) -> void:
	if outline:
		var edge := {}
		for q in dots:
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var e: Vector2i = q + Vector2i(ox, oy)
					if not dots.has(e):
						edge[e] = true
		for e in edge:
			ci.draw_rect(Rect2(o + Vector2(e) * dot, Vector2(dot, dot)), RoomDesign.ix(0, a))
	for q in dots:
		ci.draw_rect(Rect2(o + Vector2(q) * dot, Vector2(dot, dot)), RoomDesign.ix(int(dots[q]), a))


## p에서 시작하면 rect_at(p)가 taken(떠 있는 것들의 지금 자리)과 겹치는가 보고, 겹치면 POP_STEP씩 올린 자리
static func clear_spot(p: Vector2, rect_at: Callable, taken: Array) -> Vector2:
	var q := p
	for i in POP_TRIES:
		var r: Rect2 = rect_at.call(q)
		if not taken.any(func(o: Rect2) -> bool: return r.intersects(o)):
			return q
		q.y -= POP_STEP
	return q


## 발밑 기절 표시(STUN_ICON + 한 도트 띄우고 숫자). foot = 발 자리
## a: 나타난 몫(0~1, BADGE_T 동안). 옅을수록 아래(두 도트까지)
static func draw_stun_badge(ci: CanvasItem, foot: Vector2, turns: int, a := 1.0) -> void:
	var rows := stun_badge_rows(turns)
	if rows.is_empty() or a <= 0.0:
		return
	var dy := roundf((1.0 - a) * 2.0) * 2.0
	pix_pattern(ci, foot.round() + Vector2(1, STUN_DY + dy), rows, 2.0, true, a)   # 너비 9도트(홀수): 1픽셀 밀어 도트 격자에


static func wet_badge_rows(turns: int) -> Array:
	var g: Array = RoomDesign.HudArt.FONT.get(str(turns), [])
	var rows := []
	for j in (5 if not g.is_empty() else 0):
		rows.append(WET_ICON[j] + "." + (g[j] as String).replace("1", "2"))
	return rows


## 발밑 표시들([rows, a] 목록: 기절 ★·젖음 물방울·추격 >>)을 한 줄로, 한 도트씩 띄워 발 자리 가운데에. a = 나타난 몫(옅을수록 두 도트까지 아래)
static func draw_badges(ci: CanvasItem, foot: Vector2, items: Array) -> void:
	var shown := items.filter(func(it): return float(it[1]) > 0.0 and not (it[0] as Array).is_empty())
	if shown.is_empty():
		return
	var total := -1
	for it in shown:
		total += (it[0][0] as String).length() + 1
	var f := foot.round()
	var x := f.x + 1.0 - total   # 왼쪽 끝(픽셀, 도트 2픽셀): 줄 가운데가 발 자리 + 1픽셀(홀수 너비를 도트 격자에)
	for it in shown:
		var w: int = (it[0][0] as String).length()
		var a: float = it[1]
		pix_pattern(ci, Vector2(x + w, f.y + STUN_DY + roundf((1.0 - a) * 2.0) * 2.0), it[0], 2.0, true, a)
		x += (w + 1) * 2.0


## 기호 + 숫자 발밑 표시(출혈 · 화상 · 찢어진 상처 · 바위). n이 0이면 없음. slot: 숫자 색
static func icon_badge_rows(icon: Array, n: int, slot: String) -> Array:
	if n <= 0:
		return []
	var g: Array = RoomDesign.HudArt.FONT.get(str(mini(n, 9)), [])
	var rows := []
	for j in (5 if not g.is_empty() else 0):
		rows.append(icon[j] + "." + (g[j] as String).replace("1", slot))
	return rows


static func chase_badge_rows(n: int) -> Array:
	var g: Array = RoomDesign.HudArt.FONT.get(str(n), [])
	var rows := []
	for j in (5 if n > 0 and not g.is_empty() else 0):
		rows.append(CHASE_ICON[j] + "." + (g[j] as String).replace("1", "6"))
	return rows


static func stun_badge_rows(turns: int) -> Array:
	var g: Array = RoomDesign.HudArt.FONT.get(str(turns), [])
	var rows := []
	for j in (5 if not g.is_empty() else 0):
		rows.append(STUN_ICON[j] + "." + (g[j] as String).replace("1", "7"))
	return rows


static func pix_pattern(ci: CanvasItem, at: Vector2, rows: Array, dot := 2.0, outline := true, a := 1.0) -> void:
	var h := rows.size()
	var w := (rows[0] as String).length()
	var o := at - Vector2(w, h) * dot / 2.0
	var dots := {}
	for j in h:
		for k in w:
			var ch: String = rows[j][k]
			if ch != ".":
				dots[Vector2i(k, j)] = int(ch)
	_draw_dots(ci, o, dots, dot, outline, a)


## 머리 위 체력 칸(반투명: 칸 HP_ALPHA, 둘레 HP_EDGE_ALPHA). 8칸까지 한 줄, 24칸까지 줄마다 8칸씩 여러 줄, 넘으면 칸을 1도트로 줄여 줄마다 12칸(폭은 늘 23도트).
## 남은 칸은 아군·요괴 똑같이 몫에 따라(hp_slot: 많으면 3번 초록 · 중간 7번 금빛 주황 · 적으면 6번 빨강), 잃은 칸 1번.
## y = 맨 아래 줄 위끝, 줄은 위로 쌓는다. 둘레 0번(칸 사이·둘레만 칠해 반투명이 겹쳐 짙어지지 않게). 칸이 차지한 자리(둘레 빼고)를 돌려준다
const HP_ALPHA := 0.85
const HP_EDGE_ALPHA := 0.5

static func draw_hp(ci: CanvasItem, cx: float, y: float, hp: int, mx: int) -> Rect2:
	var slot := hp_slot(hp, mx)
	var per := 8 if mx <= 24 else 12
	var w := 4 if mx <= 24 else 2
	var n := mini(mx, per)
	var width := n * (w + 2) - 2
	var x0 := roundi(cx - width / 2.0)
	x0 -= posmod(x0, 2)
	var rows := ceili(float(mx) / per)
	var top := y - (rows - 1) * 4
	var edge := RoomDesign.ix(0, HP_EDGE_ALPHA)
	for r in rows + 1:   # 줄 사이·위아래 둘레(가로 띠)
		ci.draw_rect(Rect2(x0 - 2, top - 2 + r * 4, width + 4, 2), edge)
	for r in rows:       # 줄마다 왼쪽 둘레 · 칸 사이 · 마지막 칸 뒤
		var yr := top + r * 4
		var c := mini(per, mx - r * per)
		ci.draw_rect(Rect2(x0 - 2, yr, 2, 2), edge)
		for k in c - 1:
			ci.draw_rect(Rect2(x0 + k * (w + 2) + w, yr, 2, 2), edge)
		var end := x0 + c * (w + 2) - 2
		ci.draw_rect(Rect2(end, yr, x0 + width + 2 - end, 2), edge)
	for i in mx:
		ci.draw_rect(Rect2(x0 + (i % per) * (w + 2), top + (i / per) * 4, w, 2), RoomDesign.ix(slot if i < hp else 1, HP_ALPHA))
	return Rect2(x0, top, width, (rows - 1) * 4 + 2)


## 타격 불꽃(도트 = 2픽셀, 둘레 0번). t = 지난 시간: 처음(멈칫 동안 그대로) 흰 마름모 → 작은 금빛 십자 + 여덟 줄기 흰 빛 →
## 더 멀리 금빛 줄기만. big(늘어나라 여의봉!·쓰러뜨림)이면 줄기가 한 도트 더 멀리
const BURST_CORE := ["..4..", ".444.", "44444", ".444.", "..4.."]
const BURST_MID := [".7.", "777", ".7."]
const RAYS := [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]

static func draw_burst(ci: CanvasItem, p: Vector2, t: float, big: bool) -> void:
	var o := p - Vector2(1, 1)
	var far := 1 if big else 0
	if t < 0.05:
		pix_pattern(ci, p, BURST_CORE, 2.0)
		return
	var rs: Array = [3 + far, 4 + far] if t < 0.11 else [5 + far, 6 + far]
	var col := 4 if t < 0.11 else 7
	for pass_i in 2:
		for v in RAYS:
			for r in rs:
				var q: Vector2 = o + v * r * 2.0
				if pass_i == 0:
					ci.draw_rect(Rect2(q - Vector2(2, 2), Vector2(6, 6)), RoomDesign.ix(0))
				else:
					ci.draw_rect(Rect2(q, Vector2(2, 2)), RoomDesign.ix(col))
	if t < 0.11:
		pix_pattern(ci, p, BURST_MID, 2.0)


## 타격 효과를 전투 밖(필드에서 그림자를 찌를 때)에서도 같은 그림으로 쓰도록 모은 것: 불꽃 수명 · 불티 · 섬광
static func burst_life(big: bool) -> float:
	return 0.22 if big else 0.18


## 불티: 친 쪽(dir)으로 부채꼴로 튀어 올랐다가 중력으로 떨어진다 {p, v(픽셀/초), t, life}
static func new_embers(p: Vector2, dir: Vector2, big: bool) -> Array:
	var out := []
	for i in (8 if big else EMBERS):
		var a := dir.angle() + randf_range(-1.1, 1.1)
		var v := Vector2.from_angle(a) * randf_range(70.0, 150.0) * (1.25 if big else 1.0) + Vector2(0, -randf_range(40.0, 100.0))
		out.append({"p": p, "v": v, "t": 0.0, "life": randf_range(0.3, 0.5) * (1.2 if big else 1.0)})
	return out


## 불티를 delta만큼 움직이고 다 산 것을 뺀 목록
static func tick_embers(list: Array, delta: float) -> Array:
	for e in list:
		e.v.y += EMBER_G * delta
		e.p += e.v * delta
		e.t += delta
	return list.filter(func(e): return e.t < e.life)


## 불티: 처음엔 흰빛, 곧 금빛, 끝에는 깜빡이며 사라진다(도트 칸에 맞춰)
static func draw_embers(ci: CanvasItem, list: Array) -> void:
	for e in list:
		var k: float = e.t / e.life
		if k > 0.7 and int(e.t * 30.0) % 2 == 1:
			continue
		ci.draw_rect(Rect2((e.p / 2.0).floor() * 2.0, Vector2(2, 2)), RoomDesign.ix(4 if k < 0.3 else 7))


static func flash_dur(big: bool) -> float:
	return FLASH_T * (1.3 if big else 1.0)


## 섬광 f = {p, t, big}이 어두운 방(요기)에 잠깐 켜는 빛 Vector4(x, y, 반경, 세기)
static func flash_light(f: Dictionary) -> Vector4:
	var k: float = 1.0 - f.t / flash_dur(f.big)
	return Vector4(f.p.x, f.p.y, FLASH_LIGHT_R * (1.4 if f.big else 1.0) * (0.4 + 0.6 * k), k)


## 섬광 빛무리(더하기 빛 그림 위에)
static func draw_flash(ci: CanvasItem, tex: Texture2D, f: Dictionary) -> void:
	var k: float = 1.0 - f.t / flash_dur(f.big)
	var r: float = FLASH_R * (1.5 if f.big else 1.0)
	glow(ci, tex, f.p, r * (0.8 + 0.2 * k), 0.5 * k * k, Shine.WARM)
	glow(ci, tex, f.p, r * 0.35, 0.9 * k * k, Shine.HOT)


## 불티마다 작은 빛무리(더하기 빛 그림 위에)
static func draw_ember_glows(ci: CanvasItem, tex: Texture2D, list: Array) -> void:
	for e in list:
		glow(ci, tex, (e.p / 2.0).floor() * 2.0 + Vector2(1, 1), 7.0, 0.45 * (1.0 - e.t / e.life), Shine.WARM)


static func glow(ci: CanvasItem, tex: Texture2D, p: Vector2, r: float, a: float, c: Color) -> void:
	if a > 0.0:
		ci.draw_texture_rect(tex, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(c.r, c.g, c.b, a))


## 체력 몫 색: 2/3 넘으면 3번(초록), 1/3 넘으면 7번(금빛 주황: 요기 어둠에도 바래지 않는다), 그 아래 6번(빨강)
static func hp_slot(hp: int, mx: int) -> int:
	if hp * 3 > mx * 2:
		return 3
	return 7 if hp * 3 > mx else 6


## 체력 칸이 여러 줄이면 맨 아래 줄보다 이만큼 위로 쌓인다(픽셀)
static func hp_rise(mx: int) -> int:
	return (ceili(float(mx) / (8 if mx <= 24 else 12)) - 1) * 4


## 기절 고리(dot = 2픽셀): 머리 위에 납작한 금빛(7번) 점 고리(가로 반지름 RX도트 · 세로 RY도트), 그 위를 작은 별(4번)이 돈다.
## c = 고리 가운데 도트의 왼쪽 위(그림 도트 격자에 맞춘 자리). front면 앞쪽 반(아래 호와 양옆), 아니면 뒤쪽 반(위 호)만.
## faint면 점을 하나 걸러 찍는다(곧 깨어남·미리보기)
static func draw_halo(ci: CanvasItem, c: Vector2, front: bool, spin: float, stars: int, faint: bool) -> void:
	var seen := {}
	var n := 0
	for k in 48:
		var a := TAU * k / 48.0
		var d := Vector2i(roundi(cos(a) * Halo.RX), roundi(sin(a) * Halo.RY))
		if seen.has(d):
			continue
		seen[d] = true
		n += 1
		if faint and n % 2 == 0:
			continue
		if (d.y >= 0) == front:
			ci.draw_rect(Rect2(c + Vector2(d) * 2.0, Vector2(2, 2)), RoomDesign.ix(7))
	for i in stars:
		var a := spin + TAU * i / stars
		if (sin(a) >= 0.0) != front:
			continue
		var p := c + Vector2(roundi(cos(a) * Halo.RX), roundi(sin(a) * Halo.RY)) * 2.0
		for o in [Vector2.ZERO, Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
			ci.draw_rect(Rect2(p + o, Vector2(2, 2)), RoomDesign.ix(4))


## 창 회색: 장면 팔레트의 크림(4번)을 회색 쪽으로 바래 k만큼 어둡게(0 밝은 회색 … 1 검정). 장면 색을 살짝 따른다
static func gray(room, k: float) -> Color:
	var c: Color = room.pcol(4)
	var g := c.get_luminance()
	return c.lerp(Color(g, g, g), 0.7).darkened(k)


## 창 테두리 회색. dark면 칸 나눔·쿨타임·얼굴 틀 같은 흐린 줄
static func line_col(room, dark := false) -> Color:
	return FightView.gray(room, 0.72 if dark else 0.5)


## 창 안 제목(장비 · 스킬 · 소모품 …) 글 색: 크림 글보다 한 단 흐린 회색
static func head_col(room) -> Color:
	return FightView.gray(room, 0.28)


## 창 안 물건 칸 · 막대 빈 몫 · 고른 줄 바탕: 어두운 회색
static func slot_col(room) -> Color:
	return FightView.gray(room, 0.74)


## 창 안 커서가 있는 줄·칸의 바탕: 물건 칸보다 한 단 밝은 어두운 회색(흐린 글도 읽힌다)
static func sel_col(room) -> Color:
	return FightView.gray(room, 0.68)


## 창 안 커서(고른 칸을 감싸는 꺾쇠) 색: 연한 회색
static func cursor_col(room) -> Color:
	return FightView.gray(room, 0.08)


## 키보드 키 얼굴 색: 밝은 회색(누른 키는 크림)
static func key_col(room) -> Color:
	return FightView.gray(room, 0.12)


## 창: 반투명 바탕 + 실선 테두리(굵기 u픽셀 = 1도트, 보통 2. 두 배로 그리는 작은 지도는 1). 귀퉁이는 각지게
static func draw_box(ci: CanvasItem, r: Rect2, bg: Color, edge: Color, u := 2.0) -> void:
	fill_round(ci, r, bg, u)
	frame_round(ci, r, edge, u)


## 네모 안을 칠한다(UI는 모두 각진 귀퉁이. 예전 이름을 그대로 쓴다, u는 안 쓴다)
static func fill_round(ci: CanvasItem, r: Rect2, col: Color, _u := 2.0) -> void:
	ci.draw_rect(r, col)


## 각진 네모 테두리(굵기 u). 겹쳐 칠하지 않아 반투명 색도 고르다
static func frame_round(ci: CanvasItem, r: Rect2, col: Color, u := 2.0) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	ci.draw_rect(Rect2(x, y, w, u), col)
	ci.draw_rect(Rect2(x, y + h - u, w, u), col)
	ci.draw_rect(Rect2(x, y + u, u, h - u * 2), col)
	ci.draw_rect(Rect2(x + w - u, y + u, u, h - u * 2), col)


## 각진 네모 점선 테두리(굵기 u): 귀퉁이에서 시작해 dash 칠하고 gap 비우기를 되풀이, 네 귀퉁이는 늘 칠한다
static func frame_dash(ci: CanvasItem, r: Rect2, col: Color, u := 1.0, dash := 3.0, gap := 2.0) -> void:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	var t := 0.0
	while t < w:
		var n := minf(dash, w - t)
		ci.draw_rect(Rect2(x + t, y, n, u), col)
		ci.draw_rect(Rect2(x + w - t - n, y + h - u, n, u), col)
		t += dash + gap
	t = 0.0
	while t < h:
		var n := minf(dash, h - t)
		ci.draw_rect(Rect2(x, y + h - t - n, u, n), col)
		ci.draw_rect(Rect2(x + w - u, y + t, u, n), col)
		t += dash + gap
	for c in [Vector2(x, y), Vector2(x + w - u, y), Vector2(x, y + h - u), Vector2(x + w - u, y + h - u)]:
		ci.draw_rect(Rect2(c, Vector2(u, u)), col)


## 채운 칸(고른 스킬 칸·물건 칸): col로 채우고 아래 u픽셀만 어둡게(두께). 귀퉁이는 각지게
static func draw_tile(ci: CanvasItem, r: Rect2, col: Color, u := 2.0) -> void:
	fill_round(ci, r, col, u)
	ci.draw_rect(Rect2(r.position.x, r.end.y - u, r.size.x, u), col.darkened(0.55))


## 키보드 키 하나(1도트 = u픽셀, 각진 귀퉁이): 어두운 몸통 위에 윗면(col, 맨 윗줄은 밝게)이 앉고 아래 2도트는 옆면.
## down이면 눌린 키: 윗면이 1도트 내려앉아 옆면이 1도트만 보인다. 키 이름은 윗면 가운데에 ink 글
static func draw_key(ci: CanvasItem, r: Rect2, col: Color, label: String, font: Font, size: int, ink: Color, down := false, u := 2.0) -> void:
	var sink := u if down else 0.0
	ci.draw_rect(Rect2(r.position.x, r.position.y + sink, r.size.x, r.size.y - sink), col.darkened(0.55))
	var face := Rect2(r.position.x, r.position.y + sink, r.size.x, r.size.y - u * 2)
	ci.draw_rect(face, col)
	ci.draw_rect(Rect2(face.position.x, face.position.y, face.size.x, 1), col.lightened(0.4))
	var base := face.position.y + (face.size.y + font.get_ascent(size) - font.get_descent(size)) / 2.0
	PartyUI.text(ci, font, Vector2(face.get_center().x, base), label, size, ink, 1)


## 검은 테두리를 두른 글(화면 위 HUD용). align 0 왼쪽 · 1 가운데 · 2 오른쪽(x가 그 끝)
static func hud_text(ci: CanvasItem, font: Font, at: Vector2, t: String, size: int, col: Color, align := 0) -> void:
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := at - Vector2(tw * align / 2.0, 0)
	ci.draw_string_outline(font, p.round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0))
	ci.draw_string(font, p.round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## 시작 장면의 화면 위 그림: 번쩍(flash) · 위아래 검은 띠(bars) · 이름 띠(band, 글은 slide로 오른쪽 → 가운데 → 왼쪽).
## 정예가 있으면 띠 선과 제목이 붉은(6번)
class IntroFX extends Control:
	var view
	var flash := 0.0
	var bars := 0.0
	var band := 0.0
	var slide := 1.0
	var elite := false
	var title := ""
	var sub := ""
	var bold: Font

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		bold = UiFont.bold(get_theme_default_font())

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var vs := get_viewport_rect().size
		var room = view.room
		if bars > 0.0:
			var h := roundf(FightView.INTRO_BARS * bars)
			var line := FightView.line_col(room, true)
			draw_rect(Rect2(0, 0, vs.x, h), Color(0, 0, 0))
			draw_rect(Rect2(0, vs.y - h, vs.x, h), Color(0, 0, 0))
			draw_rect(Rect2(0, h - 2, vs.x, 2), line)
			draw_rect(Rect2(0, vs.y - h, vs.x, 2), line)
		if band > 0.0:
			var cy := roundf(vs.y * 0.3)
			var hh := roundf(30.0 * band)
			var edge: Color = room.pcol(7) if elite else FightView.line_col(room, true)
			draw_rect(Rect2(0, cy - hh, vs.x, hh * 2), Color(0, 0, 0, 0.85))
			draw_rect(Rect2(0, cy - hh, vs.x, 2), edge)
			draw_rect(Rect2(0, cy + hh - 2, vs.x, 2), edge)
			if band > 0.6:
				var x := roundf(vs.x / 2.0 + slide * vs.x * 0.6)
				FightView.hud_text(self, bold, Vector2(x, cy + 6), title, 26, room.pcol(7) if elite else room.pcol(4), 1)
				FightView.hud_text(self, get_theme_default_font(), Vector2(x, cy + 22), sub, 11, FightView.head_col(room), 1)
		if flash > 0.0:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(room.pcol(4), 0.6 * flash))


## 화면 아래 왼쪽 스킬 줄(아이콘 칸): 칸 여섯(1 기본 공격 · 2 고유 기술 · 3~6 액티브, 안 배운 칸은 점선 빈 칸과 흐린 키).
## 칸마다 7×7 스킬 기호(네 배), 아래에 숫자 키(필드 오른쪽 아래 버튼처럼 그림 밑에 키), 강화 점(칸 안 아래).
## 쿨타임 중이면 기호가 흐리고 가운데 남은 턴. 겨눈 칸은 밝은 회색 바탕 + 꺾쇠, 키는 눌려 크림으로.
## 설명은 칸마다가 아니라 겨눈(없으면 마우스를 올린) 스킬 하나만, 칸 줄 오른쪽(오른쪽 키 칸 앞까지) 설명 칸에: 번호·이름 · 종류·강화·쿨타임 · 하는 일.
## 판을 가리지 않게 칸 줄과 같은 높이에 둔다
class SkillBar extends Control:
	const N := 6
	const SLOT := 44
	const GAP := 6
	const X0 := 8
	const TIP_GAP := 10     # 칸 줄과 설명 칸 사이
	var view
	var hot := -1           # 마우스를 올린 칸
	var bold: Font

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		anchor_top = 1.0
		anchor_bottom = 1.0
		bold = UiFont.bold(get_theme_default_font())
		mouse_exited.connect(func(): hot = -1; queue_redraw())
		mouse_entered.connect(func(): view._set_hover(FightView.NO))
		layout()

	func layout() -> void:
		offset_left = X0
		offset_right = X0 + N * SLOT + (N - 1) * GAP
		var dy := roundf(view.ui_rise * (FightView.BAR_H + 8))   # 시작 장면 동안은 아래로 숨었다가 올라온다
		offset_top = -FightView.BAR_H - 4 + dy
		offset_bottom = -4 + dy
		visible = view.done == "" and view.room.look == null
		queue_redraw()

	## 칸 i에 그릴 것(배운 스킬이 없으면 null): id · name · kind · desc · cd · left · lv
	func slot(i: int):
		var v = view
		var ids: Array = v.slot_ids()
		if i >= ids.size() or ids[i] == "":
			return null
		var s: Dictionary = v.skill_info(i)
		s.kind = "기본 공격" if i == 0 else ("고유 기술" if i == 1 else "액티브")
		s.lv = 0 if i == 0 else Skills.level(v.room.party[0], String(s.id)) + 1
		s.desc = String(s.desc).replace("\n", " ")
		return s

	func _slot_at(p: Vector2) -> int:
		var i := int(p.x) / (SLOT + GAP)
		if p.x < 0 or p.x - i * (SLOT + GAP) >= SLOT or i >= N or p.y < 0 or p.y >= FightView.BAR_H:
			return -1
		return i

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			var i := _slot_at(e.position)
			if i != hot:
				hot = i
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var i := _slot_at(e.position)
			if i >= 0 and slot(i) != null:
				view.use_skill(i)
			accept_event()

	## 설명 칸에 보일 칸: 겨눈 스킬, 없으면 마우스를 올린 칸
	func tip_i() -> int:
		var v = view
		var ids: Array = v.slot_ids()
		for i in ids.size():
			if v.aim != "" and v.aim == ids[i]:
				return i
		return hot if hot >= 0 and slot(hot) != null else -1

	func _draw() -> void:
		var v = view
		var rm = v.room
		var font := get_theme_default_font()
		var dim: Color = rm.pcol(4).darkened(0.4)
		var act: bool = v.can_act()
		for i in N:
			var s = slot(i)
			var x := float(i * (SLOT + GAP))
			var r := Rect2(x, 0, SLOT, SLOT)
			var kr := Rect2(x + (SLOT - 18) / 2.0, SLOT + 3, 18, PartyUI.KeyCapsH)
			if s == null:   # 안 배운 칸: 점선 빈 칸 · 흐린 키
				FightView.fill_round(self, r, Color(rm.pcol(0), 0.6))
				FightView.frame_dash(self, r, FightView.line_col(rm, true), 1.0, 3.0, 3.0)
				FightView.draw_key(self, kr, FightView.key_col(rm).darkened(0.55), str(i + 1), font, 9, rm.pcol(0))
				continue
			var cool: bool = int(s.left) > 0
			var aimed: bool = act and v.aim == s.id
			var sel: bool = aimed or (act and hot == i)
			FightView.draw_box(self, r, FightView.sel_col(rm) if sel else Color(rm.pcol(0), 0.85), FightView.line_col(rm, cool))
			if sel:
				_bracket(r.grow(2), FightView.cursor_col(rm))
			var rows: Array = FightView.skill_rows(s.id)
			if rows.is_empty():
				FightView.hud_text(self, bold, Vector2(r.get_center().x, r.get_center().y + 6), String(s.name).left(1), 16, rm.pcol(1 if cool else 4), 1)
			else:
				PartyUI.icon(self, r.position + Vector2(8, 6), rows, 4, rm, 7, cool)
			if cool:   # 남은 턴: 가운데 큰 숫자
				FightView.hud_text(self, bold, Vector2(r.get_center().x, r.get_center().y + 7), str(s.left), 18, rm.pcol(4), 1)
			if int(s.lv) > 0:   # 강화 점(칸 안 아래, 셋 중 고른 강화 수만큼 금빛)
				for k in 3:
					var d := Rect2(r.get_center().x - 8 + k * 6, SLOT - 6, 4, 3)
					draw_rect(d, rm.pcol(7) if k < int(s.lv) - 1 else rm.pcol(1))
			FightView.draw_key(self, kr, FightView.key_col(rm) if not aimed else rm.pcol(4), str(i + 1), font, 9, rm.pcol(0), aimed)
		var t := tip_i()
		if t >= 0:
			_tip(slot(t), t, font, dim)

	## 겨눈(마우스를 올린) 스킬 설명 칸: 칸 줄 오른쪽, 칸 줄과 같은 높이(위 칸 줄 + 키). 폭은 오른쪽 키 칸 앞까지
	func _tip(s: Dictionary, i: int, font: Font, dim: Color) -> void:
		var rm = view.room
		var x0 := size.x + TIP_GAP
		var w := get_viewport_rect().size.x - X0 - x0 - maxf(KeyCaps.ROOM, -view.keys.offset_left) - TIP_GAP
		var r := Rect2(x0, 0, w, SLOT + 3 + PartyUI.KeyCapsH)
		FightView.draw_box(self, r, Color(rm.pcol(0), 0.92), FightView.line_col(rm))
		var tx := x0 + 10
		PartyUI.text(self, bold, Vector2(tx, 16), "%d  %s" % [i + 1, s.name], 12, rm.pcol(4))
		var nw := bold.get_string_size("%d  %s" % [i + 1, s.name], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var sub := String(s.kind)
		if int(s.lv) > 0:
			sub += " · " + Skills.tier(int(s.lv) - 1)
		sub += " · " + (("쿨 %d" % s.cd) if int(s.cd) > 0 else "매 턴")
		PartyUI.text(self, font, Vector2(tx + nw + 10, 16), sub, 9, dim)
		if int(s.left) > 0:
			PartyUI.text(self, bold, Vector2(r.end.x - 10, 16), "%d턴 뒤에 쓴다" % s.left, 9, rm.pcol(6).lightened(0.1), 2)
		var lines := PartyUI.wrap_text(font, String(s.desc), 10, w - 20)
		for k in mini(lines.size(), 3):
			PartyUI.text(self, font, Vector2(tx, 34 + k * 14), lines[k], 10, rm.pcol(4))

	func _bracket(r: Rect2, col: Color) -> void:   # 창 안 커서와 같은 꺾쇠(PartyUI._bracket과 같은 모양)
		var L := 7.0
		for p in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
			var sx: bool = p.x == r.position.x
			var sy: bool = p.y == r.position.y
			draw_rect(Rect2(p.x if sx else p.x - L, p.y if sy else p.y - 2, L, 2), col)
			draw_rect(Rect2(p.x if sx else p.x - 2, p.y if sy else p.y - L, 2, L), col)


## 화면 오른쪽 아래 키: 창 안 키와 같은 작은 밝은 회색 키보드 키(FightView.key_col · PartyUI.draw_caps 크기) + 그 아래에 하는 일. 누르면 그 키를 누른 것과 같다
class KeyCaps extends Control:
	const KEY_H := PartyUI.KeyCapsH
	const GAP := 6
	const ROOM := 6 + 40 + GAP + 24 + 8   # 스킬 칸이 남겨 두는 폭(오른쪽 여백 + Space·한 글자 키 + 사이)
	var view
	var caps: Array = []    # [키, 하는 일, Rect2]
	var hot := -1

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		anchor_left = 1.0
		anchor_right = 1.0
		anchor_top = 1.0
		anchor_bottom = 1.0
		mouse_exited.connect(func(): hot = -1; queue_redraw())
		mouse_entered.connect(func(): view._set_hover(FightView.NO))
		layout()

	func layout() -> void:
		var v = view
		var pairs := [["Space", "대기"], ["F", "도망"]]
		if v.fight.allies().filter(func(a): return not a.acted).size() > 1:   # 움직일 털 분신이 있다
			pairs = [["Space", "대기"], ["X", "바꾸기"], ["E", "턴 끝"], ["F", "도망"]]
		if v.aim == "" and v.can_act() and v.me() == v.fight.hero() and v.fight.item_turn != v.fight.turn:
			for k in v.fight.inventory:
				if k != "revive":
					pairs.push_front(["I", "소모품"])
					break
		if v.aim == "hair":
			pairs = [["Space", "세우기"], ["Esc", "취소"]]
		elif v.aim == "wait":
			pairs = [["Space", "대기"], ["Esc", "취소"]]
		elif v.aim != "":
			pairs = [["Space", "확정"], ["Esc", "취소"]]
		var font := get_theme_default_font()
		caps.clear()
		var x := 0.0
		for p in pairs:
			var w := PartyUI._cap_w(font, p[0])
			caps.append([p[0], p[1], Rect2(x, FightView.BAR_H - KEY_H - 16, w, KEY_H)])   # 아래 글이 스킬 칸 바닥에 맞게
			x += w + GAP
		var total := x - GAP
		offset_left = -6 - total
		offset_right = -6
		var dy := roundf(v.ui_rise * (FightView.BAR_H + 8))
		offset_top = -FightView.BAR_H - 4 + dy
		offset_bottom = -4 + dy
		visible = v.done == "" and (not v.busy or v.walking) and v.room.look == null
		queue_redraw()

	func _cap_at(p: Vector2) -> int:
		for i in caps.size():
			var r: Rect2 = caps[i][2]
			if Rect2(r.position.x, 0, r.size.x, FightView.BAR_H).has_point(p):   # 키와 그 아래 글
				return i
		return -1

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			var i := _cap_at(e.position)
			if i != hot:
				hot = i
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var i := _cap_at(e.position)
			if i >= 0 and view.can_act():
				match String(caps[i][0]):
					"Space":
						view._confirm()
					"Esc":
						view._cancel()
					"I":
						view.room.open_window("bag")
					"F":
						view._press_flee()
					"X":
						view._cycle()
					"E":
						view._end_turn()
			accept_event()

	func _draw() -> void:
		var v = view
		var font := get_theme_default_font()
		for i in caps.size():
			var r: Rect2 = caps[i][2]
			var on: bool = (hot == i and v.can_act()) or (caps[i][0] == "F" and v.flee_t > 0.0)   # 마우스를 올렸거나 도망을 한 번 눌렀으면 눌린 밝은 4번 키
			FightView.draw_key(self, r, v.room.pcol(4) if on else FightView.key_col(v.room), caps[i][0], font, 9, v.room.pcol(0), on)
			FightView.hud_text(self, font, Vector2(r.get_center().x, r.end.y + 13), caps[i][1], 9, v.room.pcol(4), 1)


## 바닥 표시: 이동 범위 · 겨눔 · 밀려날 길
class Marks extends Node2D:
	var wind := []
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

	## 칸 모양 영역: 칸마다 fill을 깔고, 경계는 모두 같은 격자선 위에(경계 바로 오른쪽·아래 2픽셀 = 1도트).
	## 바깥과 맞닿은 경계는 이어진 선, 안쪽 칸끼리 맞닿은 경계는 점선(1도트 칠하고 1도트 비움, 옆 칸으로 끊김 없이 이어진다)
	func _area(cells: Dictionary, fill: Color, edge: Color) -> void:
		for c in cells:
			draw_rect(Rect2(Vector2(c) * 32, Vector2(32, 32)), fill)
		for c in cells:
			var o := Vector2(c) * 32
			for side in 4:
				var n: Vector2i = c + [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT][side]
				var inner := cells.has(n)
				if inner and (side == 0 or side == 2):
					continue   # 안쪽 경계는 위·왼쪽 칸이 그린다(한 번만)
				var horiz := side < 2
				var at := o + Vector2(0, 32 if side == 1 else 0) if horiz else o + Vector2(32 if side == 3 else 0, 0)
				if not inner:
					draw_rect(Rect2(at, Vector2(34, 2) if horiz else Vector2(2, 34)), edge)
				else:
					for k in range(0, 32, 4):
						draw_rect(Rect2(at + (Vector2(k, 0) if horiz else Vector2(0, k)), Vector2(2, 2)), edge)

	# 낙뢰 피해가 닿는 3×3과 감전만 닿는 바깥 고리를 구분한다.
	func _cloud_area(cells: Dictionary, center: Vector2i, aiming: bool) -> void:
		var damage := {}
		var shock := {}
		for c in cells:
			if Fight.cheb(c, center) <= 1:
				damage[c] = true
			else:
				shock[c] = true
		_area(shock, RoomDesign.ix(2, 0.23), RoomDesign.ix(3))
		_area(damage, RoomDesign.ix(6, 0.30 if aiming else 0.15), RoomDesign.ix(6))
		if not aiming:
			_corners(center, 4, 8.0, 0.0)

	func _draw() -> void:
		var v = view
		if v == null or v.done != "":
			return
		var f: Fight = v.fight
		var hh := f.hero()
		if v.ring >= 0.0:   # 시작 장면 칸 물결: 손오공에게서 v.ring걸음째 칸에 테두리. 판 밖으로도 RING_OUT걸음 더 가고 끝 RING_FADE걸음은 옅어진다.
			# 빛깔은 거리로(가까우면 흰빛, 멀면 어두운 청록), 지나간 칸은 옅어진다
			var end: float = v._ring_end()
			var far: float = end + 1.0
			var out := int(FightView.RING_OUT)
			for y in range(v.area.position.y - out, v.area.end.y + out):
				for x in range(v.area.position.x - out, v.area.end.x + out):
					var c := Vector2i(x, y)
					var dist := absi(x - hh.cell.x) + absi(y - hh.cell.y)
					var k: float = v.ring - float(dist)
					if k < 0.0 or k >= FightView.RING_TRAIL or dist > end or not f.stand_ok(c):
						continue
					var fade := clampf((end + 1.0 - dist) / FightView.RING_FADE, 0.0, 1.0)
					var slot: int = FightView.RING_SLOTS[mini(int(dist / far * FightView.RING_SLOTS.size()), FightView.RING_SLOTS.size() - 1)]
					var col := RoomDesign.ix(slot, FightView.RING_A * (1.0 - k / FightView.RING_TRAIL) * fade)
					var o := Vector2(c) * 32
					draw_rect(Rect2(o + Vector2(2, 2), Vector2(28, 2)), col)
					draw_rect(Rect2(o + Vector2(2, 28), Vector2(28, 2)), col)
					draw_rect(Rect2(o + Vector2(2, 4), Vector2(2, 24)), col)
					draw_rect(Rect2(o + Vector2(28, 4), Vector2(2, 24)), col)
		for c in wind:
			var w := Vector2(c) * 32
			draw_rect(Rect2(w, Vector2(32,32)), RoomDesign.ix(1,0.8))
			for j in 3:
				draw_rect(Rect2(w + Vector2(4 + j*3, 6 + j*8),Vector2(18,2)), RoomDesign.ix(4 if j == 1 else 2))
		for c in f.fire:   # 불바닥: 옅은 붉은 바탕 + 칸 안 불씨(남은 턴만큼 금빛 점)
			var o := Vector2(c) * 32
			draw_rect(Rect2(o + Vector2(2, 2), Vector2(28, 28)), RoomDesign.ix(6, 0.22))
			for k in int(f.fire[c].t):
				draw_rect(Rect2(o + Vector2(8 + k * 6, 24), Vector2(2, 2)), RoomDesign.ix(7))
				draw_rect(Rect2(o + Vector2(8 + k * 6, 22), Vector2(2, 2)), RoomDesign.ix(6))
		for c in f.ice:
			var origin := Vector2(c) * 32
			draw_rect(Rect2(origin, Vector2(32, 32)), Color(0.38, 0.86, 0.94, 0.68))
			for j in 3:
				draw_rect(Rect2(origin + Vector2(6 + j*5, 20 - j*4), Vector2(6,2)), RoomDesign.ix(4))
		for c in f.stones:
			FightView.pix_pattern(self, Vector2(c) * 32 + Vector2(16, 16), FightView.skill_rows("rock"), 4, true)
		for c in f.posts:   # 꽂힌 봉: 흙빛 대 + 금빛 끝
			var o := Vector2(c) * 32
			draw_rect(Rect2(o + Vector2(14, 6), Vector2(4, 22)), RoomDesign.ix(0))
			draw_rect(Rect2(o + Vector2(15, 8), Vector2(2, 20)), RoomDesign.ix(5))
			draw_rect(Rect2(o + Vector2(15, 6), Vector2(2, 2)), RoomDesign.ix(7))
		for wind in f.winds:
			_corners(wind.at, 4, 6.0, 5.0)
			FightView.pix_pattern(self, Vector2(wind.at) * 32 + Vector2(16, 24), FightView.skill_rows("wind"), 1.0)
		for cl in f.clouds:
			var cells := {}
			for dy in range(-int(cl.r), int(cl.r) + 1):
				for dx in range(-int(cl.r), int(cl.r) + 1):
					var pos := Vector2i(cl.at) + Vector2i(dx, dy)
					if f.on_board(pos):
						cells[pos] = true
			_cloud_area(cells, cl.at, false)
		var h: Fight.Unit = v.me()
		if h.is_clone() and not v.busy:   # 조작하는 털 분신: 금빛 귀퉁이
			_corners(h.cell, 7, 6.0, 2.0)
		if (not v.busy or v.walking) and v.aim == "":   # 걷는 동안에도 이번 턴 이동 범위(시작 칸 기준이라 그대로)를 깔아 둔다
			# 이번 턴에 설 수 있는 칸: 짙은 1번 바탕 + 2번 경계(시작 칸은 따로 표시하지 않는다)
			var r := f.reach(h)
			_area(r, RoomDesign.ix(1, 0.55), RoomDesign.ix(2))
			if r.has(v.hover) and v.hover != h.cell and not v.walking:
				_corners(v.hover, 4, 8.0, 0.0)
		if v.aim != "" and v.aim != "wait" and not v.busy:
			# 겨눈 스킬이 닿는 칸: 붉은(6번) 칸 모양(이동 범위와 같은 경계 규칙), 맞을 요괴는 4번 귀퉁이
			var cells := {}
			var dir_aim: bool = v.is_dir_aim(v.aim)
			if v.aim == "poke":
				if not f.shot_blocked(h.cell + v.aim_dir):
					cells[h.cell + v.aim_dir] = true
			elif v.aim in Items.TARGET_ITEMS:
				for c in f.item_area(v.aim, v.aim_arg):
					cells[c] = true
			elif v.aim != "hair" and (v.aim_arg != null or dir_aim):
				var arg = v.aim_dir if dir_aim else v.aim_arg
				for c in f.skill_area(h, v.aim, arg):
					cells[c] = true
			if v.aim == "flurry":
				for c in f.preview_path:
					cells[c] = true
			# 분신을 세우거나 아군이 이동할 칸은 공격 범위와 구별한다.
			var friendly := {}
			var chosen := {}
			if v.aim in ["hair", "ride", "swap", "rock", "blink"]:
				for c in v.aim_opts:
					if v.aim == "swap":
						var target := f.unit_at(c)
						if target == null or not target.ally:
							continue
					if c == v.aim_arg or v.aim_sel.has(c):
						chosen[c] = true
						cells.erase(c)
					elif not cells.has(c):
						friendly[c] = true
				_area(friendly, RoomDesign.ix(3, 0.30), RoomDesign.ix(3))
				_area(chosen, RoomDesign.ix(3, 0.55), RoomDesign.ix(3))
			if v.aim == "vault":   # 넘길 수 있는 나머지 칸도 붉은 격자로 표시하고, 선택한 경로는 진하게 유지
				var landings := {}
				for c in v.aim_opts:
					if not cells.has(c):
						landings[c] = true
				_area(landings, RoomDesign.ix(6, 0.18), RoomDesign.ix(6))
			if v.aim == "frost_seal":
				_area(cells, RoomDesign.ix(2, 0.5), RoomDesign.ix(4))
			elif v.aim == "cloud" and v.aim_arg != null:
				_cloud_area(cells, v.aim_arg, true)
			else:
				_area(cells, RoomDesign.ix(6, 0.3), RoomDesign.ix(6))
			if not dir_aim:
				if v.aim != "vault":
					for c in v.aim_opts:
						if c != v.aim_arg and not v.aim_sel.has(c) and not friendly.has(c):
							_corners(c, 2, 4.0, 6.0)
				for c in v.aim_sel:
					_corners(c, 7, 8.0, 4.0 if c == v.aim_arg else 0.0)
				if v.aim_arg != null:
					_corners(v.aim_arg, 4, 8.0, 0.0)
			var t: Fight.Unit = f.by_id(v.aim_t) if v.aim == "poke" else (f.skill_target(h, v.aim, v.aim_dir if dir_aim else v.aim_arg) if v.aim_arg != null or dir_aim else null)
			if t != null:
				_corners(t.cell, 4, 8.0, 0.0)
			if v.aim in ["fly", "ride", "wind", Skills.SIG]:
				for c in f.preview_clones:
					_corners(c, 3, 6.0, 6.0)
					FightView.pix_pattern(self, Vector2(c) * 32 + Vector2(16, 16), FightView.skill_rows("hair"), 2, true, 0.8)
			if v.hero_at != FightView.NO and v.hero_at != h.cell:   # 손오공이 옮겨 갈 칸
				_corners(v.hero_at, 7, 8.0, 4.0)
		for id in v.preview:
			var u := f.by_id(id)
			var p: Dictionary = v.preview[id]
			if u == null or p.cell == u.cell:
				continue
			var a := Vector2(u.cell) * 32 + Vector2(16, 16)
			var b := Vector2(p.cell) * 32 + Vector2(16, 16)
			var n := int(a.distance_to(b) / 6.0)
			for k in range(1, n):   # 밀려날 길 점선(설 자리에는 반투명 요괴: FightView.Ghost)
				draw_rect(Rect2((a.lerp(b, float(k) / n) / 2.0).floor() * 2.0, Vector2(2, 2)), RoomDesign.ix(4))


## 위 표시: "!" · 피해 숫자 · 불꽃 · 여의봉 · 화살 · 미리보기 숫자
## 더하기 빛(HD-2D식, 석등 빛무리와 같은 그림·섞기): 팔레트를 거치지 않는 참색이라 검은 땅에도 번진다
## 닿은 자리 섬광(멈칫 동안 가장 밝게 서 있다가 사그라든다) · 어두운 방이면 그 자리가 잠깐 빛(room.flash_lights) ·
## 불티마다 작은 빛무리 · 늘어난 여의봉을 따라 금빛, 줄어들 때 빛 꼬리가 잠깐 남는다
## 떠오르는 글('부딪힘!'): 피해 숫자와 같은 크기 · 꼴. 글은 갈무리9 한 배(WORD_SIZE 10, 한글 높이 10픽셀), 숫자 · + · /는 피해 숫자와 같은
## 3×5 도트 숫자(도트 2픽셀 = 10픽셀, 글과 같은 높이), 둘 다 2픽셀 네모난 검은 테두리(8방향, WORD_EDGE). 떠오르는 높이 · 시간도 피해 숫자와 같다.
## 팔레트 셰이더를 거치지 않고(글꼴 가장자리가 다른 번호 색으로 번지지 않게) 장면 팔레트의 실제 색으로, 요기 어둠과 상관없이 또렷하게.
## 곧게 떠오르다 잦아들고(ease out), 뒤 절반에 사라진다
class Words extends Node2D:
	const DOT := 2.0                 # 도트 하나(픽셀): 피해 숫자(pix_text)와 같다
	const DOT_CH := "0123456789+/"   # 피해 숫자 도트 글자(HudArt.FONT)로 그리는 글자
	const OUTLINE := [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]
	var view
	var words: Array = []   # {p, s, n, t, slot}
	var font: Font

	func _init() -> void:
		material = CanvasItemMaterial.new()   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다
		z_index = 7
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # 글꼴 도트 그대로
		font = UiFont.bold(ThemeDB.fallback_font)

	## n: 글 뒤에 한 칸 띄워 붙이는 피해 숫자(글과 같은 빛깔). slot = 팔레트 번호(금빛 7, 물은 4). 떠 있는 숫자·글과 겹치면 위로 비켜 시작한다
	func add(p: Vector2, s: String, n := "", slot := 7) -> void:
		var full: String = s + (" " + n if n != "" else "")
		var taken: Array = pop_rects() + (view.top.pop_rects() if view != null and view.top != null else [])
		p = FightView.clear_spot(p, func(q: Vector2) -> Rect2: return word_rect(q, full, 0.0), taken)
		words.append({"p": p, "s": s, "n": n, "t": 0.0, "slot": slot})

	## 글을 덩이로 나눈다: [글, 도트 숫자인가]. 숫자 · + · /는 도트 숫자, 나머지(빈칸 포함)는 글꼴
	static func runs(full: String) -> Array:
		var out := []
		for ch in full:
			var d := DOT_CH.contains(ch)
			if out.is_empty() or out[-1][1] != d:
				out.append([ch, d])
			else:
				out[-1][0] += ch
		return out

	## 덩이 하나의 폭(도트 숫자는 글자마다 4도트, 끝 한 도트 틈은 뺀다)
	func run_w(r: Array) -> float:
		if r[1]:
			return ((r[0] as String).length() * 4 - 1) * DOT
		return font.get_string_size(r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, FightView.WORD_SIZE).x

	## 글 전체 폭(도트 숫자 뒤에 글이 이어지면 한 도트 띄운다)
	func full_w(full: String) -> float:
		var rs := runs(full)
		var w := 0.0
		for i in rs.size():
			w += run_w(rs[i]) + (DOT if rs[i][1] and i < rs.size() - 1 else 0.0)
		return w

	## 글의 바탕선 왼쪽 자리(k = 지난 몫): 피해 숫자처럼 곧게 떠오르다 잦아든다(ease out)
	func word_at(p: Vector2, full: String, k: float) -> Vector2:
		return (p + Vector2(-full_w(full) / 2.0, -2.0 - FightView.WORD_RISE * (1.0 - pow(1.0 - minf(k, 1.0), 2.0)))).round()

	func word_rect(p: Vector2, full: String, k: float) -> Rect2:
		var at := word_at(p, full, k)
		var asc := font.get_ascent(FightView.WORD_SIZE)
		return Rect2(at.x - 2.0, at.y - asc - 2.0, full_w(full) + 4.0, asc + font.get_descent(FightView.WORD_SIZE) + 4.0)

	func pop_rects() -> Array:
		return words.map(func(w): return word_rect(w.p, _full(w), w.t / FightView.WORD_T))

	func _full(w: Dictionary) -> String:
		return w.s + (" " + w.n if w.n != "" else "")

	func _process(delta: float) -> void:
		for w in words:
			w.t += delta
		words = words.filter(func(w): return w.t < FightView.WORD_T)
		queue_redraw()

	## 도트 숫자 덩이의 도트들(칸 → true). 왼쪽 위 = (0, 0)
	static func dot_cells(t: String) -> Dictionary:
		var cells := {}
		var x := 0
		for ch in t:
			var g: Array = RoomDesign.HudArt.FONT.get(ch, [])
			for j in g.size():
				for k in (g[j] as String).length():
					if g[j][k] == "1":
						cells[Vector2i(x + k, j)] = true
			x += 4
		return cells

	## 테두리를 먼저 모두, 그 위에 글을 모두(옆 덩이 테두리가 글을 덮지 않게). 도트 숫자는 글 가운데 높이(바탕선에서 DOT_LIFT 위)
	func _draw() -> void:
		for w in words:
			var k: float = w.t / FightView.WORD_T
			var a := clampf(2.0 - 2.0 * k, 0.0, 1.0)
			var full := _full(w)
			var at := word_at(w.p, full, k)
			var ink: Color = view.room.pcol(0)
			ink.a = a
			var gold: Color = view.room.pcol(int(w.get("slot", 7)))
			gold.a = a
			var rs := runs(full)
			for pass_i in 2:
				var x := at.x
				for i in rs.size():
					var r: Array = rs[i]
					if r[1]:
						var o := Vector2(x, at.y - FightView.WORD_DOT_LIFT - 5 * DOT)
						var cells := dot_cells(r[0])
						if pass_i == 0:
							var edge := {}
							for q in cells:
								for oy in range(-1, 2):
									for ox in range(-1, 2):
										var e: Vector2i = q + Vector2i(ox, oy)
										if not cells.has(e):
											edge[e] = true
							for e in edge:
								draw_rect(Rect2(o + Vector2(e) * DOT, Vector2(DOT, DOT)), ink)
						else:
							for q in cells:
								draw_rect(Rect2(o + Vector2(q) * DOT, Vector2(DOT, DOT)), gold)
					elif pass_i == 0:
						for e in range(1, int(FightView.WORD_EDGE) + 1):
							for d in OUTLINE:
								draw_string(font, Vector2(x, at.y) + d * e, r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, FightView.WORD_SIZE, ink)
					else:
						draw_string(font, Vector2(x, at.y), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, FightView.WORD_SIZE, gold)
					x += run_w(r) + (DOT if r[1] and i < rs.size() - 1 else 0.0)


class Shine extends Node2D:
	var view
	var tex: Texture2D
	var flashes: Array = []       # {p, t, big}
	var trail_from := Vector2.ZERO   # 여의봉 빛 꼬리: 가장 멀리 뻗었던 끝까지, 줄어들면 옅어진다
	var trail_far := Vector2.ZERO
	var trail_a := 0.0
	var was_on := false
	const WARM := Color(1.0, 0.72, 0.4)
	const HOT := Color(1.0, 0.92, 0.75)

	func _init(t: Texture2D) -> void:
		tex = t
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m   # 붙이기 전에 정해 두면 팔레트 셰이더를 물려받지 않는다
		z_index = 6
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _process(delta: float) -> void:
		var lights := []
		for f in flashes:
			f.t += delta
		flashes = flashes.filter(func(f): return f.t < FightView.flash_dur(f.big))
		for f in flashes:
			lights.append(FightView.flash_light(f))
		view.room.flash_lights = lights
		var top = view.top
		if top.staff_on and not was_on:   # 새로 뻗기 시작
			trail_from = top.staff_from
			trail_far = top.staff_end
		was_on = top.staff_on
		if top.staff_on and (top.staff_end - trail_from).length() >= (trail_far - trail_from).length():
			trail_far = top.staff_end   # 뻗는 중(밀리는 요괴를 따라가는 것까지)
			trail_a = 1.0
		else:
			trail_a = maxf(0.0, trail_a - delta / 0.25)
		queue_redraw()

	func _draw() -> void:
		for f in flashes:
			FightView.draw_flash(self, tex, f)
		FightView.draw_ember_glows(self, tex, view.top.embers)
		for sl in view.top.slashes:   # 벤 빛 호를 따라 번지는 빛, 머리 쪽이 밝다
			var dots: Array = FightView.Top.slash_dots(sl)
			for i in range(0, dots.size(), 3):
				_blob(dots[i][0] + Vector2(1, 1), 9.0, 0.08 + 0.22 * dots[i][1], HOT if dots[i][1] > 0.7 else WARM)
		var top = view.top
		if top.staff_on:   # 늘어난 여의봉을 따라 은은한 금빛, 끝은 더 밝게
			_line(top.staff_from, top.staff_end, 9.0, 0.16)
			_blob(top.staff_end, 16.0, 0.4, WARM)
		if trail_a > 0.0:   # 줄어든 자리에 남는 빛 꼬리
			var cur: Vector2 = top.staff_end if top.staff_on else trail_from
			_line(cur, trail_far, 8.0, 0.2 * trail_a)

	func _line(a: Vector2, b: Vector2, r: float, al: float) -> void:
		var n := maxi(1, int(a.distance_to(b) / 6.0))
		for i in n + 1:
			_blob(a.lerp(b, float(i) / n), r, al, WARM)

	func _blob(p: Vector2, r: float, a: float, c: Color) -> void:
		FightView.glow(self, tex, p, r, a, c)


class Top extends Node2D:
	var view
	var motion := preload("res://scripts/skill_motion.gd").new()
	var bang := 0.0
	var nums: Array = []          # {p, s, slot, t}
	var sparks: Array = []        # {p, t}
	var staff_end := Vector2.ZERO
	var staff_from := Vector2.ZERO
	var staff_on := false
	var staff_back := false       # 줄어드는 중(밀림 따라가기는 그만)
	var staff_tw: Tween
	var arrow_p := Vector2.ZERO
	var arrow_dir := Vector2.RIGHT   # 날아가는 쪽(화살촉 · 대 두 도트로 그린다)
	var arrow_on := false
	var arrow_fire := false          # 여우불: 화살 대신 불덩이(금빛 머리 · 붉은 꼬리)
	var arrow_orb := false           # 여우 구슬: 화살 대신 금빛 구슬(흰 빛, 옅은 꼬리)
	var hero_stun := 0         # 화면의 손오공 기절(기절 사건을 보일 때 켜고, 다 보이면 규칙에 맞춘다: 맞기 전에 미리 뜨지 않게)
	var hero_badge_a := 0.0
	var hero_badge_n := 0
	var hero_flash := 0.0
	var hero_white := 0.0
	var bursts: Array = []        # 타격 불꽃 {p, t(지난 시간), big}
	var dusts: Array = []         # 착지 먼지 {p(발 자리), t, big}
	var embers: Array = []        # 튀는 불티 {p, v(픽셀/초), t, life}: 도트 칸에 맞춰 그리고, 빛무리는 Shine이 더한다
	var slashes: Array = []       # 벤 빛 호 {c, a0, a1(라디안), t}
	var drops: Array = []         # 물방울 {p, v, t, life}: 깊은 물에 빠질 때 위로 튀었다 떨어진다(흰빛 → 청록)

	## 물방울: 빠진 자리(p, 물 위)에서 위로 부채꼴로 튀어 올랐다가 떨어진다
	func splash(p: Vector2) -> void:
		for i in 9:
			var a := -PI / 2.0 + randf_range(-1.0, 1.0)
			drops.append({"p": p + Vector2(randf_range(-8.0, 8.0), 0), "v": Vector2.from_angle(a) * randf_range(90.0, 160.0), "t": 0.0, "life": randf_range(0.35, 0.55)})

	## 불티: 친 쪽(dir)으로 부채꼴로 튀어 올랐다가 중력으로 떨어진다
	func dust(p: Vector2, big: bool) -> void:
		dusts.append({"p": p, "t": 0.0, "big": big})

	func spray(p: Vector2, dir: Vector2, big: bool) -> void:
		embers.append_array(FightView.new_embers(p, dir, big))

	## 벤 빛 호: c를 가운데로 보는 쪽(d) 앞을 한쪽 옆에서 다른 쪽 옆으로 쓴다(그림의 들기 → 벤 뒤 방향과 같게.
	## 아래·위·왼은 각도가 줄어드는 쪽, 오른쪽은 왼쪽을 뒤집은 그림이라 늘어나는 쪽)
	func slash(c: Vector2, d: Vector2i) -> void:
		var th := Vector2(d).angle()
		var sg := -1.0 if d == Vector2i.RIGHT else 1.0
		var w := deg_to_rad(FightView.SLASH_ARC)
		slashes.append({"c": c, "a0": th + sg * w, "a1": th - sg * w, "t": 0.0})

	## 호 위 도트들 [자리(도트 칸 왼쪽 위), 머리 쪽 몫 0~1(1 = 머리)]: 머리는 빨리 쓸고(감속), 꼬리는 늦게 따라온다. 머리 쪽이 두껍다
	static func slash_dots(sl: Dictionary) -> Array:
		var h := 1.0 - pow(1.0 - clampf(sl.t / FightView.SLASH_T, 0.0, 1.0), 2.0)
		var tl := clampf((sl.t - FightView.SLASH_T * 0.35) / (FightView.SLASH_T * 0.65 + FightView.SLASH_FADE), 0.0, 1.0)
		var out := []
		var seen := {}
		var n := 28
		for i in n + 1:
			var u := lerpf(tl, h, float(i) / n)
			if h - tl <= 0.001:
				break
			var k := (u - tl) / (h - tl)
			var a: float = lerpf(sl.a0, sl.a1, u)
			var rs := [0.0] if k < 0.4 else ([0.0, 2.0] if k < 0.8 else [-2.0, 0.0, 2.0])
			for dr in rs:
				var p: Vector2 = sl.c + Vector2.from_angle(a) * (FightView.SLASH_R + dr)
				var q := (p / 2.0).floor() * 2.0
				if not seen.has(q):
					seen[q] = true
					out.append([q, k])
		return out

	## 떠 있는 숫자·글과 겹치면 위로 비켜 시작한다(FightView.clear_spot)
	func float_num(p: Vector2, s: String, slot: int) -> void:
		var taken: Array = pop_rects() + (view.word_layer.pop_rects() if view != null and view.word_layer != null else [])
		p = FightView.clear_spot(p, func(q: Vector2) -> Rect2: return num_rect(q, s, 0.0), taken)
		nums.append({"p": p, "s": s, "slot": slot, "t": 0.0})

	## 피해 숫자 자리(k = 지난 몫, NUM_T): 곧게 NUM_RISE 떠오르며 잦아든다(ease out, '부딪힘!'과 같은 꼴)
	static func num_at(p: Vector2, k: float) -> Vector2:
		return (p + Vector2(0, -FightView.NUM_RISE * (1.0 - pow(1.0 - minf(k, 1.0), 2.0)))).round()

	static func num_rect(p: Vector2, s: String, k: float) -> Rect2:
		var at := num_at(p, k)
		var w := (s.length() * 4 - 1) * 2.0
		return Rect2(at.x - w / 2.0 - 2.0, at.y - 12.0, w + 4.0, 14.0)

	func pop_rects() -> Array:
		return nums.map(func(n): return num_rect(n.p, n.s, n.t / FightView.NUM_T))

	## 여의봉이 스킬 자세의 여의봉 끝(from)에서 to까지 늘어난다(밀리는 요괴를 따라 더 늘어나고, staff_in으로 줄어든다)
	func staff_out(from: Vector2, to: Vector2) -> void:
		staff_from = from
		staff_end = from
		staff_on = true
		staff_back = false
		staff_tw = create_tween()
		staff_tw.tween_property(self, "staff_end", to, STAFF_OUT_T).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await staff_tw.finished

	func staff_follow(to: Vector2, t: float) -> void:
		if staff_back:
			return
		staff_tw = create_tween()
		staff_tw.tween_property(self, "staff_end", to, t)

	## 곧바로 줄어든다(먼저 부른 쪽이 시작하고, 다시 부르면 다 줄어들 때까지 기다린다)
	func staff_in() -> void:
		if not staff_on:
			return
		if not staff_back:
			staff_back = true
			if staff_tw != null and staff_tw.is_valid():
				staff_tw.kill()
			staff_tw = create_tween()
			staff_tw.tween_property(self, "staff_end", staff_from, STAFF_IN_T).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			staff_tw.tween_callback(_staff_off)
		if staff_tw.is_valid() and staff_tw.is_running():
			await staff_tw.finished

	func _staff_off() -> void:
		staff_on = false
		staff_back = false

	func arrow(from: Vector2, to: Vector2, fire := false, orb := false) -> void:
		arrow_on = true
		arrow_fire = fire
		arrow_orb = orb
		arrow_p = from
		arrow_dir = (to - from).normalized() if to != from else Vector2.RIGHT
		var tw := create_tween()
		tw.tween_property(self, "arrow_p", to, from.distance_to(to) / 520.0)
		await tw.finished
		arrow_on = false

	func _process(delta: float) -> void:
		motion.tick(delta)
		bang = maxf(0.0, bang - delta)
		hero_flash = maxf(0.0, hero_flash - delta)
		for n in nums:
			n.t += delta
		nums = nums.filter(func(n): return n.t < FightView.NUM_T)
		var hs := 0 if view == null or view.done != "" else hero_stun
		if hs > 0:
			hero_badge_n = hs
		hero_badge_a = move_toward(hero_badge_a, 1.0 if hs > 0 else 0.0, delta / FightView.BADGE_T)
		for s in sparks:
			s.t -= delta
		sparks = sparks.filter(func(s): return s.t > 0.0)
		hero_white = maxf(0.0, hero_white - delta)
		for b in bursts:
			b.t += delta
		bursts = bursts.filter(func(b): return b.t < FightView.burst_life(b.big))
		embers = FightView.tick_embers(embers, delta)
		for d in dusts:
			d.t += delta
		dusts = dusts.filter(func(d): return d.t < FightView.DUST_T)
		for e in drops:
			e.v.y += FightView.EMBER_G * delta
			e.p += e.v * delta
			e.t += delta
		drops = drops.filter(func(e): return e.t < e.life)
		for sl in slashes:
			sl.t += delta
		slashes = slashes.filter(func(sl): return sl.t < FightView.SLASH_T + FightView.SLASH_FADE)
		if view != null and is_instance_valid(view.room.wk_sprite):
			var ws: Sprite2D = view.room.wk_sprite
			var transformed := motion.stone or motion.flight in ["insect", "swap"]
			view.room.wk_refl.visible = not transformed and motion.flight != "ride"
			ws.visible = not transformed and (hero_white > 0.0 or int(hero_flash * 25) % 2 == 0)
			ws.texture = FightView.white_tex(view.hero_tex) if hero_white > 0.0 and view.hero_tex != null else view.hero_tex
			var h: Fight.Unit = view.fight.hero()
			for hl in view.hero_halo:
				hl.stun = 0 if view.done != "" else (2 if hero_stun > 0 else (1 if h.hold > 0 else 0))
				hl.position = Vector2(ws.position.x, ws.offset.y * ws.scale.y)
			for wr in view.wait_ring:
				wr.position = Vector2(ws.position.x, ws.offset.y * ws.scale.y)
				wr.queue_redraw()
		queue_redraw()

	const BOOST := {
		"atk": ["...66", "..666", "6.66.", ".6...", "6.6.."],
		"def": ["22222", "22422", "22422", ".222.", "..2.."],
		"move": ["3.3..", ".3.3.", "..3.3", ".3.3.", "3.3.."],
	}

	func _draw() -> void:
		var v = view
		if v == null:
			return
		var room = v.room
		var hp: Vector2 = room.player.position
		motion.draw(self, hp)
		var head_top := hp.y + FightView.HEAD
		if v.done == "":   # 손오공 체력 칸(요괴와 같은 규칙, 몫에 따라 색). 대기 방향을 고르는 동안은 고리 안쪽 화살 위로 올린다. 맞는 동안 줄어드는 몫은 파티 체력을 따른다(기절은 머리 위 고리: Halo)
			var m: Dictionary = room.party[0]
			var lift := WaitRing.BAR_LIFT if v.aim == "wait" and not v.busy else 0
			head_top = FightView.draw_hp(self, hp.x, hp.y + FightView.HEAD - lift, int(m["hp"]), Items.max_hp(m)).position.y
			var f: Fight = v.fight
			var bx := hp.x - (f.item_buffs.size() - 1) * 11.0
			for key in f.item_buffs:
				var stat: String = Items.CONS[key].stat
				var badge := FightView.icon_badge_rows(BOOST[stat], f.buff_left(key), "4")
				FightView.pix_pattern(self, Vector2(bx, head_top - 9), badge)
				bx += 22
		if bang > 0.0:   # 조우 '!': 처음엔 크게 튀어나왔다가(4배 → 3배) 제 크기로
			var dot := 4.0 if bang > FightView.INTRO_BANG_T - 0.06 else (3.0 if bang > FightView.INTRO_BANG_T - 0.12 else 2.0)
			FightView.pix_pattern(self, Vector2(hp.x, head_top - 8 - (dot - 2.0) * 3.0), FightView.BANG, dot)
		for d in dusts:   # 착지 먼지: 발밑에서 양옆으로 퍼지며 조금 오르고 옅어진다(도트 칸에 맞춰)
			var e: float = 1.0 - pow(1.0 - d.t / FightView.DUST_T, 2.0)
			var al: float = 1.0 - d.t / FightView.DUST_T
			var reach: float = 34.0 if d.big else 26.0
			for sd in [-1.0, 1.0]:
				for k in 4:
					var q: Vector2 = d.p + Vector2(sd * (4.0 + reach * e * (0.4 + 0.2 * k)), -2.0 - (k % 2 + 1) * 4.0 * e)
					var sz := 4.0 if k < 2 and e < 0.6 else 2.0
					draw_rect(Rect2((q / 2.0).floor() * 2.0, Vector2(sz, sz)), RoomDesign.ix(4, al))
		# 기절: 발밑에 기절 표시와 남은 턴(요괴 2·1, 손오공 1)
		if hero_badge_a > 0.0:
			FightView.draw_stun_badge(self, hp, hero_badge_n, hero_badge_a)
		for a in v.arts.values():
			a.draw_health(self)
			FightView.draw_badges(self, a.position, a.badges())
		var wk: Fight.Unit = v.fight.hero()
		if v.done == "" and hero_badge_a <= 0.0:   # 손오공 출혈 · 화상 · 바위 둔갑(기절 표시가 없을 때)
			FightView.draw_badges(self, hp, [[FightView.icon_badge_rows(["44444", "42224", "42224", ".424.", "..4.."], wk.shield, "4"), 1.0],
				[FightView.icon_badge_rows(FightView.ROCK_ICON, 1 if wk.rock else 0, "5"), 1.0],
				[FightView.icon_badge_rows([".333.", "3.3.3", "33333", ".333.", ".3.3."], wk.poison, "3"), 1.0],
				[FightView.icon_badge_rows(FightView.BLEED_ICON, wk.bleed, "6"), 1.0], [FightView.icon_badge_rows(FightView.BURN_ICON, wk.burn, "7"), 1.0]])
		if staff_on:   # 늘어난 여의봉: 스킬 자세의 끝 도트에서 곧게, 그림과 같은 1도트 굵기(대 5번 · 끝 금빛 7번 · 양옆과 끝 둘레 0번)
			var u := Vector2(v.staff_dir)
			var n := maxi(0, int(floorf((staff_end - staff_from).dot(u) / 2.0)))
			var side := Vector2(-u.y, u.x)
			for k in n + 1:
				var p := staff_from + u * k * 2.0
				draw_rect(Rect2(p + side * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
				draw_rect(Rect2(p - side * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
			draw_rect(Rect2(staff_from + u * (n + 1) * 2.0, Vector2(2, 2)), RoomDesign.ix(0))
			for k in n + 1:
				draw_rect(Rect2(staff_from + u * k * 2.0, Vector2(2, 2)), RoomDesign.ix(7 if k == n else 5))
		if arrow_on and arrow_orb:   # 여우 구슬: 금빛 구슬(6×6, 귀퉁이 깎음)과 흰 빛 한 점, 꼬리 두 도트, 0번 윤곽
			var op: Vector2 = arrow_p.round()
			var otail: Array = [(arrow_p - arrow_dir * 5.0).round(), (arrow_p - arrow_dir * 8.0).round()]
			for q in otail:
				draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), RoomDesign.ix(0))
			draw_rect(Rect2(op - Vector2(3, 4), Vector2(6, 8)), RoomDesign.ix(0))
			draw_rect(Rect2(op - Vector2(4, 3), Vector2(8, 6)), RoomDesign.ix(0))
			for q in otail:
				draw_rect(Rect2(q - Vector2(1, 1), Vector2(2, 2)), RoomDesign.ix(7))
			draw_rect(Rect2(op - Vector2(2, 3), Vector2(4, 6)), RoomDesign.ix(7))
			draw_rect(Rect2(op - Vector2(3, 2), Vector2(6, 4)), RoomDesign.ix(7))
			draw_rect(Rect2(op - Vector2(1, 2), Vector2(2, 2)), RoomDesign.ix(4))
		elif arrow_on and arrow_fire:   # 여우불: 금빛 불덩이 머리(4×4)와 붉은 꼬리 두 도트, 0번 윤곽
			var hp_: Vector2 = arrow_p.round()
			var tail: Array = [(arrow_p - arrow_dir * 4.0).round(), (arrow_p - arrow_dir * 6.0).round()]
			draw_rect(Rect2(hp_ - Vector2(3, 3), Vector2(6, 6)), RoomDesign.ix(0))
			for q in tail:
				draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), RoomDesign.ix(0))
			for q in tail:
				draw_rect(Rect2(q - Vector2(1, 1), Vector2(2, 2)), RoomDesign.ix(6))
			draw_rect(Rect2(hp_ - Vector2(2, 2), Vector2(4, 4)), RoomDesign.ix(7))
		elif arrow_on:   # 화살촉과 대 두 도트(날아가는 쪽으로), 0번 윤곽
			var ap: Array = [arrow_p.round(), (arrow_p - arrow_dir * 2.0).round(), (arrow_p - arrow_dir * 4.0).round()]
			for q in ap:
				draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), RoomDesign.ix(0))
			for q in ap:
				draw_rect(Rect2(q - Vector2(1, 1), Vector2(2, 2)), RoomDesign.ix(4))
		for s in sparks:
			FightView.pix_pattern(self, s.p, FightView.SPARK, 2.0)
		for b in bursts:
			FightView.draw_burst(self, b.p, b.t, b.big)
		for sl in slashes:   # 벤 빛 호: 머리 쪽은 흰빛(4번), 꼬리 쪽은 금빛(7번)
			for dd in FightView.Top.slash_dots(sl):
				draw_rect(Rect2(dd[0], Vector2(2, 2)), RoomDesign.ix(4 if dd[1] > 0.45 else 7))
		for e in drops:   # 처음엔 흰빛, 곧 청록, 끝에는 깜빡이며 사라진다
			var k: float = e.t / e.life
			if k > 0.7 and int(e.t * 30.0) % 2 == 1:
				continue
			draw_rect(Rect2((e.p / 2.0).floor() * 2.0, Vector2(2, 2)), RoomDesign.ix(4 if k < 0.4 else 2))
		FightView.draw_embers(self, embers)
		for n in nums:   # 절반부터 옅어진다
			var k: float = n.t / FightView.NUM_T
			FightView.pix_text(self, num_at(n.p, k), n.s, n.slot, 2.0, clampf(2.0 - 2.0 * k, 0.0, 1.0))
		# 미리보기: 들어갈 피해(쓰러지면 해골), 기절할 요괴는 옅은 고리
		for id in v.preview:
			var u: Fight.Unit = v.fight.by_id(id)
			var p: Dictionary = v.preview[id]
			if u == null:
				continue
			var at: Vector2 = room.foot(p.cell) + Vector2(0, FightView.HEAD - FightView.hp_rise(u.max_hp) - 2)
			var dmg: int = u.hp - int(p.hp)
			if int(p.hp) <= 0:
				FightView.pix_pattern(self, at + Vector2.UP * 2, FightView.KILL, 2.0)
			elif dmg > 0:
				FightView.pix_text(self, at, str(dmg), 7, 2.0)
			if p.stun and int(p.hp) > 0:   # 기절할 요괴: 설 자리 머리 위에 점을 하나 걸러 찍은 고리(별 없이)
				var c: Vector2 = room.foot(p.cell) + Vector2(0, -(15 + RoomDesign.STAND_UP) * 2)
				FightView.draw_halo(self, c, false, 0.0, 0, true)
				FightView.draw_halo(self, c, true, 0.0, 0, true)


## 기절 고리 반쪽(draw_halo). 캐릭터 그림 앞뒤에 하나씩 두어(뒤 = 위쪽 호, 앞 = 아래쪽 호) 고리가 머리에 걸린 것처럼.
## position = 그림 맨 위 도트(주인이 매 프레임 맞춘다). stun 2 기절(별 둘이 돈다) · 1 쉬고 난 뒤 아직 기절(점 하나 걸러, 별 없이) · 0 없음
class Halo extends Node2D:
	const RX := 6
	const RY := 2
	const SPIN := 3.0     # 별이 도는 빠르기(라디안/초)
	var front := false
	var stun := 0
	var t := 0.0

	func _process(delta: float) -> void:
		visible = stun > 0
		if visible:
			t += delta
			queue_redraw()

	func _draw() -> void:
		if stun > 0:
			FightView.draw_halo(self, Vector2.ZERO, front, t * SPIN, 2 if stun == 2 else 0, stun == 1)


## 대기 방향 고리: 손오공 눈높이에 바닥과 나란한 납작한 점 고리(가로 반지름 14도트 · 세로 7도트, 2번)와 네 방향 화살(고른 쪽 4번,
## 나머지 2번). 고리 뒤쪽 반과 안쪽(위) 화살은 그림 뒤, 앞쪽 반과 나머지 화살은 그림 앞. 고르는 동안 손오공 체력 칸은 안쪽 화살 위로 올린다.
## position = 그림 맨 위 도트(Top이 맞춘다)
class WaitRing extends Node2D:
	const EYE := 10        # 그림 맨 위에서 눈높이까지(픽셀)
	const RX := 14
	const RY := 7
	const BAR_LIFT := 6    # 고르는 동안 손오공 체력 칸을 이만큼 올린다(안쪽 화살과 안 겹치게)
	var view
	var front := false

	func _draw() -> void:
		var v = view
		if v == null or v.aim != "wait" or v.busy:
			return
		var c := Vector2(0, EYE)
		var seen := {}
		var n := 0
		for k in 64:
			var a := TAU * k / 64.0
			var d := Vector2i(roundi(cos(a) * RX), roundi(sin(a) * RY))
			if seen.has(d):
				continue
			seen[d] = true
			n += 1
			if n % 2 == 0 or (d.y >= 0) != front:
				continue
			draw_rect(Rect2(c + Vector2(d) * 2.0, Vector2(2, 2)), RoomDesign.ix(2))
		# 화살: 아래(앞) · 위(안쪽) · 왼 · 오른, 고리 위 네 점에(도트 격자에 맞춘 자리). 안쪽 화살만 그림 뒤에
		var at := [c + Vector2(0, 2 * RY), c + Vector2(0, -2 * RY), c + Vector2(-2 * RX - 1, 1), c + Vector2(2 * RX + 1, 1)]
		for i in 4:
			if (i == 1) == front:
				continue
			var on: bool = FightView.DIRS[i] == v.aim_dir
			var pat: Array = FightView.CHEVRON[i] if on else FightView.CHEVRON[i].map(func(r): return r.replace("4", "2"))
			FightView.pix_pattern(self, at[i], pat, 2.0)


## 밀려나 설 자리의 반투명 요괴: 숨쉬기 없이 멈춘 모습(행 0), 천천히 옅어졌다 짙어진다(진짜 요괴와 헷갈리지 않게)
class Ghost extends Node2D:
	var elite := false
	var art := 0
	var facing := 0
	var sink := false          # 깊은 물에 빠질 자리: 아래가 잠긴 모습
	var sprite: Sprite2D
	var t := 0.0

	func _ready() -> void:
		sprite = Sprite2D.new()
		sprite.texture = FoeArt.sheet(art, elite)
		sprite.centered = false
		sprite.region_enabled = true
		sprite.scale = Vector2(2, 2)
		sprite.offset = Vector2(-8, -15 - RoomDesign.STAND_UP)
		add_child(sprite)
		show_frame()

	func show_frame() -> void:
		if sprite != null:
			var cut := FightView.SINK_PX if sink else 0
			sprite.region_rect = Rect2((art % 8) * 64 + facing * 16, 0, 16, 16 - cut)
			sprite.offset.y = -15 - RoomDesign.STAND_UP + cut

	func _process(delta: float) -> void:
		t += delta
		modulate.a = 0.42 + 0.12 * sin(t * TAU / 1.2)


## 요괴 그림 하나: 칸칸이 뛰기, 숨쉬기·깜빡임, 체력 칸, 기절 별
class FoeArt extends Node2D:
	const TEX := "res://art/glyph/yokai_walk.png"

	static func sheet(id: int, is_elite := false, red := false) -> Texture2D:
		if is_elite:
			return preload("res://scripts/elite_art.gd").sheet(red)
		return preload("res://art/lairs/bosses.png") if id >= 8 else preload(TEX)

	var view
	var sprite: Sprite2D
	var art := 0
	var facing := 0
	var cell := Vector2i.ZERO
	var hp := 1
	var max_hp := 1
	var elite := false
	var inspired := false
	var hunting := false
	var stun := 0              # 2 기절 · 1 쉬고 난 뒤 아직 기절 · 0
	var badge_a := 0.0         # 발밑 기절 표시가 나타난 몫(BADGE_T 동안 0 ↔ 1)
	var badge_n := 0           # 발밑에 보이는 남은 턴(사라지는 동안은 마지막 숫자)
	var wet := 0               # 젖음 남은 차례
	var wet_a := 0.0
	var wet_n := 0
	var chase := 0             # 추격(이동 +chase)
	var chase_a := 0.0
	var chase_n := 0
	var ab_on := false         # 다음 자기 차례에 기술을 쓸 수 있다(발밑 금빛 마름모)
	var ab_a := 0.0
	var deep := false          # 깊은 물에 있다
	var bleed := 0             # 출혈 · 화상 · 찢어진 상처(발밑 표시)
	var burn := 0
	var torn := 0
	var weak := 0
	var frail := 0             # 취약 남은 차례(발밑 표시)
	var hero_tex: Texture2D    # 털 분신이면 손오공 그림(옅게)
	var sink := 0.0            # 물에 잠긴 몫(SINK_T 동안 0 ↔ 1)
	var shadow: Node2D
	var wade: Node2D
	var lift := 0.0
	var drop := 0.0            # 나타날 때 위에서 떨어지는 몫(1 → 0)
	var row := 0
	var idle_t := 0.0
	var flash := 0.0
	var white := 0.0           # 흰 실루엣 남은 시간(맞는 순간)
	var wobble := 0.0
	var hop_n := 0
	var gone := false
	var halo_back: Halo
	var halo_front: Halo

	func _ready() -> void:
		idle_t = randf() * 3.0
		shadow = RoomDesign.FootShadow.new()
		shadow.position.y = -FightView.UP
		add_child(shadow)
		sprite = Sprite2D.new()
		sprite.texture = hero_tex if hero_tex != null else sheet(art, elite, hunting)
		sprite.centered = false
		sprite.region_enabled = true
		sprite.scale = Vector2(2, 2)
		sprite.offset = Vector2(-8, -15 - RoomDesign.STAND_UP)
		halo_back = Halo.new()
		add_child(halo_back)
		add_child(sprite)
		halo_front = Halo.new()
		halo_front.front = true
		add_child(halo_front)
		wade = RoomDesign.Wade.new()   # 물에 잠기면 둘레 물결 고리(손오공이 얕은 물에 설 때와 같은 그림)
		wade.visible = false
		wade.position.y = -FightView.UP
		add_child(wade)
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

	func retreat_step(k: float, from: Vector2i, to: Vector2i, step: int) -> void:
		if from != to:
			facing = FightView.DIRS.find(to - from)
		row = 1 if step == 0 else 3
		position = view.room.foot(from).lerp(view.room.foot(to), k).round()
		lift = FightView.LIFT * 4.0 * k * (1.0 - k)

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

	## 낭떠러지로 떨어진다: 그림자·물결 없이 아래로(ease in) 떨어지며 사라진다
	func fall() -> void:
		gone = true
		shadow.visible = false
		deep = false
		var tw := create_tween().set_parallel()
		tw.tween_property(sprite, "position:y", FightView.FALL_DY, FightView.FALL_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(self, "modulate:a", 0.0, FightView.FALL_T).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw.finished
		queue_free()

	## 발밑 표시: 기절 ★, 젖음 물방울, 추격 >>
	func badges() -> Array:
		var on := 0.0 if gone or drop > 0.5 else 1.0
		return [[FightView.READY_ICON, ab_a], [FightView.stun_badge_rows(badge_n), badge_a], [FightView.wet_badge_rows(wet_n), wet_a], [FightView.chase_badge_rows(chase_n), chase_a],
			[FightView.icon_badge_rows(FightView.BLEED_ICON, bleed, "6"), on], [FightView.icon_badge_rows(FightView.BURN_ICON, burn, "7"), on],
			[FightView.icon_badge_rows(FightView.TORN_ICON, torn, "6"), on], [FightView.icon_badge_rows(FightView.FRAIL_ICON, frail, "5"), on],
			[FightView.icon_badge_rows(FightView.WEAK_ICON, weak, "4"), on]]

	func _process(delta: float) -> void:
		idle_t += delta
		flash = maxf(0.0, flash - delta)
		white = maxf(0.0, white - delta)
		wobble = maxf(0.0, wobble - delta)
		if lift == 0.0 and row in [0, 4, 5]:
			if stun > 0:
				row = 0
			elif fmod(idle_t, 3.7) < 0.12 and idle_t > 1.0:
				row = 5
			else:
				row = 4 if int(idle_t / 0.6) % 2 == 1 else 0
		var on := stun > 0 and not gone and drop <= 0.5
		if on:
			badge_n = stun
		badge_a = move_toward(badge_a, 1.0 if on else 0.0, delta / FightView.BADGE_T)
		var w_on := wet > 0 and not deep and not gone and drop <= 0.5
		if w_on:
			wet_n = wet
		wet_a = move_toward(wet_a, 1.0 if w_on else 0.0, delta / FightView.BADGE_T)
		var c_on := chase > 0 and not gone and drop <= 0.5
		if c_on:
			chase_n = chase
		chase_a = move_toward(chase_a, 1.0 if c_on else 0.0, delta / FightView.BADGE_T)
		ab_a = move_toward(ab_a, 1.0 if ab_on and not gone and drop <= 0.5 else 0.0, delta / FightView.BADGE_T)
		sink = move_toward(sink, 1.0 if deep and not gone else 0.0, delta / FightView.SINK_T)
		_frame()
		queue_redraw()

	func _frame() -> void:
		if sprite == null:
			return
		var cut := roundi(sink * FightView.SINK_PX)   # 물에 잠긴 아래 도트(몸이 그만큼 내려가고 물 밑은 안 보인다)
		sprite.region_rect = Rect2(facing * 16, 0, 16, 16 - cut) if hero_tex != null else Rect2((art % 8) * 64 + facing * 16, (int(row == 4) if art >= 8 else row) * 16, 16, 16 - cut)
		var wob := (1.0 if int(wobble * 40) % 2 == 0 else -1.0) * 2.0 if wobble > 0.0 else 0.0
		sprite.position.x = wob if sprite.position.y == 0.0 else sprite.position.x
		sprite.offset.y = -15 - RoomDesign.STAND_UP - roundi(lift) - roundi(drop * FightView.INTRO_DROP_PX) + cut
		if shadow != null and not gone:
			shadow.visible = cut == 0
		if wade != null:
			wade.visible = cut > 0 and not gone
		sprite.visible = white > 0.0 or int(flash * 25) % 2 == 0
		var base: Texture2D = hero_tex if hero_tex != null else sheet(art, elite, hunting)
		sprite.texture = FightView.white_tex(base) if white > 0.0 else base
		modulate.a = minf(modulate.a, 1.0) if gone else (1.0 - drop * 0.6) * (0.65 if hero_tex != null else 1.0)
		for hl in [halo_back, halo_front]:
			hl.stun = 0 if gone or drop > 0.5 else stun
			hl.position = Vector2(sprite.position.x, sprite.offset.y * 2.0)

	# 앞쪽 수풀에 가리지 않도록 체력과 특성 표시는 Top에서 그린다.
	func draw_health(layer: CanvasItem) -> void:
		if gone or not visible or drop > 0.5:
			return
		var y := position.y + FightView.HEAD - roundi(lift) * 2 + roundi(sink * FightView.SINK_PX) * 2
		var r := FightView.draw_hp(layer, position.x, y, hp, max_hp)
		if elite:
			FightView.pix_pattern(layer, Vector2(r.position.x - 9, y - 1), ["7.4.7", "77777", ".555."], 2.0)
		elif inspired:
			FightView.pix_pattern(layer, Vector2(r.position.x - 6, y), [".7.","777",".7."], 2.0)

	func _draw() -> void:
		if gone or drop > 0.5 or not elite:
			return
		var foot_y := -FightView.UP - roundi(lift) * 2
		for i in 4:
			draw_circle(Vector2(0, foot_y - 4), 17.0 - 3*i, RoomDesign.ix(7, 0.055))
		draw_rect(Rect2(-9, foot_y, 18, 2), RoomDesign.ix(7, 0.72))
