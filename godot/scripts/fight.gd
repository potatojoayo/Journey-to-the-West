class_name Fight
extends RefCounted
## 전투 규칙(화면 없이 계산만): M6 프로토타입(prototype/m6-rooms.html)과 공용 규칙.html을 손오공 혼자 싸우는 판으로 줄여 옮겼다.
## 화면(fight_view.gd)은 행동을 부르고, 그 행동이 남긴 일(events)을 차례로 보여 준다. 계산은 그 자리에서 다 끝난다.
## - 판: 방 칸 그대로(map.fight_stand(칸)이 설 수 있는 칸, map.fight_shot(칸)이 화살·여의봉을 막는 칸). 판 밖·나무·바위·깊은 물·석등·물건은 막힌다.
##   map.fight_deep(칸)은 깊은 물, map.fight_drop(칸)은 낭떠러지(방보다 낮은 아래 변 절벽). 둘 다 걸어서는 못 들어간다
## - 아군 차례: 이번 턴 시작 칸에서 걸음 수(이동력) 안이면 몇 번이든 옮기고, 행동 하나(찌르기·늘어나라 여의봉!·배운 액티브·대기)로 끝낸다.
##   털 분신도 아군이다(2칸 걷고 대기, 2레벨 찌르기면 찌르기). 아군이 다 움직였거나 화면이 턴을 넘기면 요괴 차례
##   찌르기: 상하좌우로 붙은 요괴 하나에 공격(2) 피해, 1칸 민다. 늘어나라 여의봉!(쿨타임 3): 일직선 4칸(나무·바위에서 멈춤)에서
##   처음 맞은 요괴 하나에 2 피해, 손오공에게서 5칸째까지 밀어낸다
## - 밀기: 먼저 밀고(충돌·기절은 그때), 충돌 피해, 그다음 직접 피해(죽을 요괴도 밀리고 부딪힌다). 막히면 부딪힌 둘 다 충돌 피해와 기절.
##   충돌 피해 = 민 쪽의 기술(요괴는 1). 아군이 민 것은 장비 bump를 더한다
##   밀린 요괴가 다른 요괴에 부딪히면 거기서 멈추고, 부딪힌 요괴는 밀리지 않는다(충돌 피해·기절만). 손오공 쪽으로 밀리면 그 앞에서 그냥 멈춘다.
##   깊은 물로 밀리면 부딪히지 않고 빠져 그 칸에 멈추고 젖는다. 낭떠러지로 밀리면 떨어져 바로 쓰러진다(뒤따르는 피해는 없다).
##   손오공은 떨어져도 쓰러지지 않고 밀리기 전 칸에 다시 서며, 지금 체력의 절반(올림, 1은 남는다)을 잃는다
## - 깊은 물: 그 안에서 차례를 시작하면 행동(공격·스킬)은 못 하고, 상하좌우 한 칸(물 밖 땅이나 다른 깊은 물)만 옮길 수 있다.
##   젖음(WET): 빠지면 2, 깊은 물에 있는 동안은 계속 2. 물에서 나온 뒤 자기 차례마다 하나씩 줄고, 젖어 있는 동안 이동 -1
## - 뒷치기: 요괴가 바라보는 반대쪽(대각선까지 90도 부채꼴)에서 직접 피해를 주면 +1. 행동을 시작할 때의 방향으로 본다.
##   요괴는 늑대 요괴만 아군의 등을 노린다(아군이 차례를 마칠 때 바라보는 쪽)
## - 기절: 요괴는 다음 자기 차례를 쉬고, 손오공의 다음 턴에도 기절해 있다가(hold) 그다음 자기 차례가 시작될 때 깨어나 바로 움직인다.
##   기절해 있는 동안 다시 기절해도 늘지 않는다. 손오공은 다음 차례를 쉬고, 깨어난 차례에는 다시 기절하지 않는다
## - 요괴 차례: 칸마다 점수를 매겨(해치울 수 있는 아군·피해 큰 칸, 원거리 요괴는 붙지 않는 칸) 다가가 친다. 못 치면 다가가기만 한다.
##   요괴는 불바닥에 서지 않고, 같은 걸음이면 불바닥을 덜 밟는 길로 간다
## - 요괴 특징(흑풍산 요괴.html): 방어(바위 요괴 def: 요괴는 맞는 피해 -def, 충돌·화상·출혈은 그대로, 최소 1) · 등을 노린다(늑대 요괴 feat back: 아군의 등 뒤에서 치면 +1) ·
##   후려치기(곰 문지기 feat bash: 친 아군을 곰이 바라보는 쪽으로 먼저 1칸 민다) · 여우불(여우 술사 feat fire: 2칸에서 쏘아 화상 1, 그 칸 불바닥)
## - 요괴 기술(FOES의 ability, 흑풍산 요괴.html의 요괴 기술): 구르기(바위 요괴 roll: 곧은 줄로 최대 ROLL_MAX칸 굴러가 막은 아군을 친다) ·
##   여우 구슬(여우 술사 orb: 걸어간 뒤 2칸 안의 가장 다친 요괴를 2 회복, 자기는 못 고친다) · 덮치기(늑대 요괴 pounce: 걸어간 뒤 붙은 아군을 뛰어넘어
##   그 너머 칸에 내려서며 친다) · 땅 구르기(곰 문지기 stomp: 걸어간 뒤 둘레 8칸 아군을 모두 1칸 밀어낸다). 무엇을 어디에 쓸지는 예고하지 않고
##   쓸 수 있는지만 보인다(ab_cd 0). 싸움 첫 차례에는 쓰지 않고(AB_START), 쓰면 자기 차례 두 번을 쉰다(AB_CD). 기술을 쓴 차례에는 평소 공격을 하지 않는다.
##   기술 값이 평소 수보다 크고 AB_MIN 이상일 때만 쓴다. 무리에 여우 술사는 하나만
## - 손오공과 분신은 충돌에 기절하지 않는다(충돌 피해는 받는다). 아래 변 낭떠러지로 밀리면 떨어져 지금 체력의 절반을 잃고 밀리기 전 칸에 다시 선다(털 분신은 요괴처럼 쓰러진다)
## - 추격(상태, 발밑에 붉은 >> 와 숫자): 제 차례에 아무도 못 친 요괴는 추격 +1, 추격 n이면 이동 +n. 턴마다 쌓일 수 있는 데까지만(chase_cap:
##   첫 턴 0 · 둘째 턴부터 1 · 넷째 턴부터 2, CHASE_AT).
##   치면 0으로, 피해를 받으면 모두 사라진다. 기절해 쉬거나 깊은 물에 있는 차례는 그대로. 원거리 요괴는 사거리에서 쏘고, 아군이 둘레 8칸에 붙어 있으면 못 쏘며 상하좌우로 붙은 아군만
##   근접으로 친다(공격 절반, 최소 1). 나무·바위가 화살을 막는다
## - 장비·부적(Items): 손오공의 fx(효과 이름 → 크기)를 읽는다. 공격·이동·방어는 만들 때 넣고(atk·move·def), 나머지는 그때그때:
##   dmg(부적, 직접 피해 +) · vs(이미 기절해 있던 요괴 +) · push_stun(찌르기가 기절해 있던 요괴를 더 민다) · stretch_dmg · stretch_cd ·
##   first_dmg·first_cd(전투 첫 스킬) · lowhp(체력 절반 이하 스킬 피해 +) · bump(민 충돌 피해 +) · kill(쓰러뜨리면 회복) ·
##   kill_cd(첫 처치에 쿨타임 -) · deep(첫 기절은 한 턴 더) · two_stun(한 행동에 둘 이상 기절이면 회복) · open(시작 때 가장 가까운 요괴 기절) ·
##   first_move(첫 턴 이동 +) · ranged(쏜 피해 -) · last(한 번 체력 1로 버틴다) · sd(능력치 점 공격: 스킬 직접 피해 +)
## - 손오공 스킬(Skills · 손오공 스킬.html, 규칙은 M6 프로토타입 wn_*): u.sk(스킬 id → 고른 강화 글자 "A"·"AB"…) · u.pas(패시브 id).
##   use(u, id, arg)가 액티브 열둘을 부른다(arg: skill_opts의 하나 — 방향 · 칸, 분신술은 칸 배열). 쿨타임은 맞힌 것이 없어도 돈다(u.cds,
##   고유 기술은 u.cool).
##   먼저 밀고 때리기: 밀기·충돌·기절은 그때, 직접 피해와 요괴가 받는 충돌 피해는 Act.later에 모았다가 행동 끝(_flush)에.
##   특성 주체할 수 없는 힘(_force): 스킬에 맞고 밀리지도 부딪히지도 않은(keep도 아닌) 요괴는 1칸 밀린다 — 방향 스킬은 그 방향, 아니면 손오공 반대쪽 8방향.
##   손오공의 공격은 털 분신을 피해 없이 민다. 밀려 분신에 부딪히면 충돌(손오공에게 밀리면 그 앞에서 그냥 멈춘다)
## - 상태: 출혈·화상(자기 차례 시작에 그만큼 피해, 1씩 준다. 화상 → 출혈 차례, 기절해도) · 찢어진 상처(다음 충돌에 출혈 +) ·
##   불바닥(3턴, 들어오면 화상 +1, 젖었으면 마르기만) · 꽂힌 봉(2턴 막힌 칸) · 먹구름(요괴 차례 끝에 벼락: 가운데 4 피해 · 감전 · 물은 이어진 곳 모두 감전 ·
##   마른 칸 불바닥) · 바위 둔갑(다음 아군 턴까지 피해·밀림·기절 없음, 친 요괴를 튕겨 낸다). 아군이 거는 출혈·화상은 기술 - 1을 더한다
##   취약(요괴만, 공용 규칙): 받는 피해 25% 증가(올림). 직접 피해·충돌은 덤을 다 더한 뒤 맞을 때마다, 화상·출혈은 차례 시작에 함께 터지는 양을 합쳐 한 번.
##   n턴 = 그 요괴 자신의 차례 n번(기절로 쉬는 차례도 센다), 다시 걸면 긴 쪽. 행동 중에 건 취약은 그 행동의 피해가 다 들어간 뒤에 붙는다

const D4 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const BACK := 1            # 뒷치기
const CHASE_AT := [2, 4]   # 추격 n+1이 열리는 턴(그 턴의 요괴 차례부터): 2턴에 1까지, 4턴에 2까지. 추격 n = 이동 +n
const STRETCH_LEN := 4     # 늘어나라 여의봉! 사거리
const STRETCH_DMG := 2
const STRETCH_CD := 3      # 1턴에 쓰면 4턴에 다시
const WET := 2             # 젖음: 깊은 물에 빠지면(그 안에 있는 동안 계속) 2. 물에서 나온 뒤 자기 차례 두 번 이동 -1
const AREA := Vector2i(11, 9)   # 요괴가 나타나는 판(손오공 둘레)
const FIRE_T := 3          # 불바닥 남은 턴
const FIRE_BURN := 1       # 불바닥에 들어오면 화상
const POST_T := 2          # 꽂힌 여의봉 남은 턴
const PULL_LEN := 5        # 이리오너라 사거리(2칸부터)
const FRAIL_T := 2         # 넋 빼기 취약 턴
const AB_START := 1        # 요괴 기술: 싸움 첫 차례에는 쓰지 않는다(ab_cd 시작값, 자기 차례 끝마다 1 준다)
const WIND_PHASE_HP := 8
const AB_CD := 3           # 쓰면 자기 차례 두 번을 쉰다(쓴 차례 끝에 2, 두 차례 뒤 0)
const AB_MIN := 1.0        # 이보다 값이 작은 기술은 쓰지 않는다
const ROLL_MAX := 5        # 구르기: 굴러가는 칸(2칸 이상 굴러갈 때만)
const ORB_HEAL := 2        # 여우 구슬 회복
const ORB_RANGE := 2

## 잡요괴(M6 프로토타입 ENEMIES, 역할은 흑풍산 요괴.html). art = 요괴 그림 칸(yokai_walk.png의 atlas_order: 0 늑대 졸개 · 1 늑대 궁수 · 2 독사 ·
## 3 여우 술사 · 4 곰 문지기 · 5 바위 요괴 · 6 잿불 요괴 · 7 늑대 요괴). def 방어 · feat 특징(back 등을 노린다 · bash 후려치기 · fire 여우불)
## ability 기술(roll 구르기 · orb 여우 구슬 · pounce 덮치기 · stomp 땅 구르기)
const BOSSES := ["wolf_lord", "white_snake", "elder", "black_bear"]
const FOES := {
	"wolf_lord": {"name":"능허자", "hp":10, "atk":3, "move":4, "range":1, "art":8, "ability":"moon"},
	"white_snake": {"name":"백의수사", "hp":10, "atk":2, "move":2, "range":3, "art":9, "feat":"swim", "ability":"venom"},
	"elder": {"name":"금지장로", "hp":14, "atk":2, "move":2, "range":3, "art":10, "feat":"greed", "ability":"ignite"},
	"black_bear": {"name":"흑풍대왕", "hp":16, "atk":3, "move":2, "range":1, "art":11, "def":1, "ability":"wind"},
	"viper": {"name":"독사", "hp":2, "atk":1, "move":3, "range":1, "art":2},
	"ember": {"name":"잿불 요괴", "hp":2, "atk":1, "move":2, "range":1, "art":6},
	"grunt": {"name": "늑대 졸개", "hp": 3, "atk": 1, "move": 3, "range": 1, "art": 0},
	"archer": {"name": "늑대 궁수", "hp": 2, "atk": 1, "move": 2, "range": 3, "art": 1},
	"rock": {"name": "바위 요괴", "hp": 4, "atk": 2, "move": 2, "range": 1, "art": 5, "def": 1, "ability": "roll"},
	"fox": {"name": "여우 술사", "hp": 2, "atk": 1, "move": 4, "range": 2, "art": 3, "feat": "fire", "ability": "orb"},
	"wolfkin": {"name": "늑대 요괴", "hp": 4, "atk": 3, "move": 4, "range": 1, "art": 7, "feat": "back", "ability": "pounce"},
	"bearkin": {"name": "곰 문지기", "hp": 7, "atk": 3, "move": 2, "range": 1, "art": 4, "feat": "bash", "ability": "stomp"},
}
## 요기 단계별 무리(1~5단계). 5단계를 넘으면(폭주) 단계마다 한 마리 더
const LEVELS := [
	{"count": 3, "pool": ["grunt", "archer"]},
	{"count": 4, "pool": ["grunt", "archer", "rock"]},
	{"count": 4, "pool": ["grunt", "archer", "rock", "fox", "wolfkin"]},
	{"count": 5, "pool": ["grunt", "archer", "rock", "fox", "wolfkin", "bearkin"]},
	{"count": 6, "pool": ["grunt", "archer", "rock", "wolfkin", "bearkin"], "strong": 1},
]
const CH_ATK := -1   # 흑풍산 챕터: 공격 -1 뒤 +1(최소 1) → 대부분 2
const CH_UP := 1


class Unit:
	var id := 0
	var ally := false
	var kind := ""
	var name := ""
	var art := 0
	var cell := Vector2i.ZERO
	var hp := 1
	var max_hp := 1
	var atk := 1
	var move := 3
	var reach_l := 1          # 사거리(range)
	var face := Vector2i.DOWN
	var stun := 0             # 쉬어야 할 자기 차례 수
	var hold := 0             # 요괴: 쉬고 난 뒤 아직 기절(다음 자기 차례가 시작될 때 깨어난다)
	var imm := 0              # 아군: 막 깨어나 이번 차례에는 기절하지 않는다
	var chase := 0            # 요괴: 추격(이동 +chase). 못 친 차례마다 +1, 치거나 피해를 받으면 0
	var cool := 0             # 손오공: 늘어나라 여의봉! 남은 쿨타임
	var acted := false
	var origin := Vector2i.ZERO   # 아군: 이번 턴 시작 칸
	var elite := false
	var wet := 0              # 젖음 남은 차례(이동 -1)
	var soak := false         # 이번 차례를 깊은 물에서 시작했다(행동 못 하고 한 칸만)
	var def := 0              # 방어: 아군은 요괴가 직접 친 피해 -def(est_dmg), 요괴는 맞는 피해 -def(충돌·화상·출혈은 그대로). 최소 1
	var feat := ""           # 요괴 특징: back 등을 노린다 · bash 후려치기 · fire 여우불(FOES)
	var ability := ""        # 요괴 기술: roll 구르기 · orb 여우 구슬 · pounce 덮치기 · stomp 땅 구르기(FOES)
	var ab_cd := 0            # 요괴 기술: 0이면 다음 자기 차례에 쓸 수 있다(자기 차례 끝마다 1 준다)
	var tech := 1             # 기술: 이 유닛이 밀어 부딪히게 한 충돌 피해(요괴는 1)
	var gear := {}            # 전투 한정 장비 발동 기록과 다음 턴 효과
	var fx := {}              # 아군: 장비·부적 효과(Items.fx 이름 → 크기)
	var used_skill := false   # 이 전투에서 스킬(늘어나라 여의봉!)을 썼다
	var killed := false       # 이 전투에서 요괴를 쓰러뜨렸다
	var stunned_one := false  # 이 전투에서 요괴를 기절시켰다
	var lasted := false       # 쓰러질 피해를 버텼다(전투마다 한 번)
	var poison := 0
	var venom_turn := -1  # 독니 일섬으로 이동력이 줄어드는 아군 차례
	var bleed := 0            # 출혈: 자기 차례가 시작될 때 bleed 피해, 1 준다
	var burn := 0             # 화상: 출혈과 같다(출혈보다 먼저). 젖어 있으면 걸리지 않고 젖음만 마른다
	var torn := 0             # 찢어진 상처(여의봉 바늘): 다음에 부딪힐 때 출혈 +torn
	var weak := 0             # 약화 남은 턴
	var frail := 0            # 취약(요괴): 남은 자기 차례 수. 받는 피해 25% 증가(올림)
	var shield := 0           # 구름 다리: 전투 중 소진할 때까지 다음 피해를 흡수한다
	var returned_turn := -1   # 돌아오는 여의봉을 쓴 라운드
	var rock := false         # 손오공: 바위 둔갑(다음 아군 턴이 올 때까지 피해·밀림·끌림·기절 없음)
	var life := 0             # 털 분신: 남은 턴(아군 턴이 새로 올 때마다 1 준다, 0이면 사라진다)
	var owner := -1           # 털 분신: 부른 아군 id
	var sk := {}              # 손오공: 스킬 id → 고른 강화 글자들("" ~ "ABA", Skills)
	var pas: Array = []       # 손오공: 패시브 id
	var cds := {}             # 손오공: 액티브 id → 남은 쿨타임(고유 기술은 cool)
	var extra := 0            # 치고 빠지기: 행동 뒤에 더 걸을 수 있는 칸
	var trick_target := -1    # 눈속임에 걸린 요괴가 이번 차례에 먼저 노릴 유닛
	var repeat_swap := -1     # 천변만화로 다시 쓸 수 있는 턴
	var swap_steps := -1      # 신출귀몰로 옮긴 뒤 남은 이동 거리
	var swapped := false      # 털 분신 자리 바꾸기: 이번 아군 차례에 썼다
	var seen := {}            # 이번 차례에 걸어 들어간 칸(불바닥 화상은 한 번만)

	func f(k: String) -> int:
		return int(fx.get(k, 0))

	func alive() -> bool:
		return hp > 0

	func stunned() -> bool:
		return stun > 0 or hold > 0

	func copy() -> Unit:
		var u := Unit.new()
		for p in ["id", "ally", "kind", "name", "art", "cell", "hp", "max_hp", "atk", "move", "reach_l", "face", "stun", "hold", "imm", "chase", "cool", "acted", "origin", "elite", "wet", "soak", "def", "feat", "ability", "ab_cd", "tech", "used_skill", "killed", "stunned_one", "lasted",
				"poison", "venom_turn", "bleed", "burn", "torn", "weak", "frail", "rock", "life", "owner", "extra", "swapped", "shield", "returned_turn", "trick_target", "repeat_swap", "swap_steps"]:
			u.set(p, get(p))
		u.gear = gear.duplicate()
		u.fx = fx.duplicate()
		u.sk = sk.duplicate()
		u.pas = pas.duplicate()
		u.cds = cds.duplicate()
		u.seen = seen.duplicate()
		return u

	## 고른 강화: 레벨 lv(1~3)에서 고른 글자("A" · "B" · 없으면 "")
	func up(id: String, lv: int) -> String:
		var s := String(sk.get(id, ""))
		return s.substr(lv - 1, 1) if s.length() >= lv else ""

	func has_pas(id: String) -> bool:
		return pas.has(id)

	func is_clone() -> bool:
		return kind == "clone"


var map: Object               # fight_stand(칸) · fight_shot(칸)
var units: Array = []         # Unit(맨 앞이 손오공)
var turn := 1
var phase := "player"         # player · foe · won · lost
var events: Array = []        # 화면이 차례로 보여 줄 일: {e: move|face|strike|slide|bump|dmg|stun|skip|wake|die, u: id, …}
var rng := RandomNumberGenerator.new()
var next_id := 0
var foe_shattered := false    # 요괴 행동에는 Act가 없다. 요괴마다 초기화한다.
# 떨어진 장비: 요괴 하나가 장비를 지니고 있다가(loot_of) 쓰러지면 그 칸(설 수 없으면 가장 가까운 빈 땅)에 떨어뜨린다(ground, 'loot' 일).
# 아군이 그 칸을 밟거나 지나가면 줍는다(picked, 'pick' 일. 주머니 남은 칸 bag_free만큼). ground는 방이 넘겨준 그 방의 땅 장비와 같은 것이라
# 전투가 끝나도 안 주운 장비는 그 방에 남는다. 그 방 첫 승리의 주재료({mat: id})도 마지막으로 쓰러진 요괴가 똑같이 떨어뜨린다(last_drop)
var ground := {}              # 칸 → 아이템
var loot_of := {}             # 요괴 id → 쓰러지면 떨어뜨릴 아이템
var bag_free := 999           # 주울 수 있는 남은 주머니 칸
var picked: Array = []        # 이 전투에서 주운 것 [{it, at}] (화면이 차례로 보인다)
var last_drop := {}           # 마지막으로 쓰러지는 요괴가 떨어뜨릴 것(그 방 첫 승리의 주재료 {mat: id}). 재료는 주머니 칸을 쓰지 않는다
# 바닥과 판 위의 것(손오공 스킬이 만든다). 라운드가 끝날 때(요괴 차례 뒤) 남은 턴이 1씩 준다
var fire := {}                # 불바닥: 칸 → {t: 남은 턴, owner: 잔불을 남긴 여우 id 또는 -1}
var inventory := {}          # 실제 전투는 파티와 공유하고 미리보기는 복사한다
var item_turn := -1
var item_buffs := {}         # 소모품 ID → 효과가 적용되는 마지막 턴
var ice := {}
var stones := {}             # 돌원숭이 두건: 칸 → 마지막으로 막는 아군 턴
var posts := {}               # 꽂힌 여의봉: 칸 → 남은 턴. 바위처럼 이동·화살을 막고 부딪힌다
var wildfires: Array = []   # 화염산: 다음 아군 턴에 한 번만 번질 불씨
var winds: Array = []        # 되감는 바람: {at, turn, owner}
var clouds: Array = []        # 먹구름: {at, r, tech, follow(따라갈 요괴 id, -1), left(남은 횟수), pull, frail, power, center, owner} 요괴 차례가 끝나면 벼락


func _init(m: Object = null, seed_ := 0) -> void:
	map = m
	rng.seed = seed_


func add_unit(u: Unit) -> Unit:
	u.id = next_id
	next_id += 1
	units.append(u)
	return u


static func make_hero(hp: int, max_hp: int, cell: Vector2i) -> Unit:
	var u := Unit.new()
	u.ally = true
	u.kind = "wukong"
	u.name = "손오공"
	u.hp = hp
	u.max_hp = max_hp
	u.atk = 2
	u.move = 3
	u.cell = cell
	u.origin = cell
	return u


const ELITES := {
	"grunt": {"hp":6, "title":"무리의 기세", "desc":"주변 8칸의 다른 요괴 공격 +1. 기절하면 해제"},
	"archer": {"hp":4, "title":"관통 사격", "desc":"직선 5칸의 적과 아군을 모두 관통"},
	"rock": {"hp":6, "title":"파쇄", "desc":"충돌하면 주변 8칸에 피해 1. 행동당 한 번"},
	"fox": {"hp":4, "title":"잔불", "desc":"걸음을 시작한 칸에 2턴 동안 불을 남김"},
	"wolfkin": {"hp":6, "title":"피 냄새", "desc":"체력이 절반 이하인 상대를 쫓을 때 이동 +2"},
	"bearkin": {"hp":9, "title":"괴력", "desc":"후려치기와 땅 구르기로 2칸 밀어냄"},
}


static func elite_pool(stage: int) -> Array:
	var pool := ["grunt", "archer", "rock"]
	if stage >= 2:
		pool.append_array(["fox", "wolfkin"])
	if stage >= 3:
		pool.append("bearkin")
	return pool


func elite_pack(stage: int, leader: String) -> Array:
	var pack := [leader]
	# 정예 한 마리에 같은 요기 단계의 일반 무리 수만큼 호위가 붙는다.
	var count: int = 1 + LEVELS[clampi(stage, 1, 5) - 1].count + maxi(0, stage - 5)
	var guards := ["grunt", "grunt", "archer", "archer", "rock", "wolfkin"]
	if stage == 2 or stage >= 4:
		# 2단계에는 강한 호위를 섞고 3단계에는 곰과 회복이 겹치지 않게 한다.
		guards = ["grunt", "archer", "rock", "wolfkin", "bearkin"]
		if leader != "fox":
			guards.append("fox")
		if stage >= 4:
			guards.append("bearkin" if leader != "bearkin" else "grunt")
	while pack.size() < count:
		if guards.is_empty():
			guards = ["grunt", "archer"]
		pack.append(guards.pop_at(rng.randi_range(0, guards.size() - 1)))
	if not pack.any(func(k): return FOES[k].range == 1):
		pack[-1] = "grunt"
	return pack


static func make_foe(kind: String, cell: Vector2i, elite := false) -> Unit:
	var d: Dictionary = FOES[kind]
	var u := Unit.new()
	u.kind = kind
	u.name = ("정예 " if elite else "") + String(d.name)
	u.art = d.art
	u.hp = ELITES[kind].hp if elite else d.hp
	u.max_hp = u.hp
	u.atk = maxi(1, int(d.atk) + CH_ATK) + CH_UP
	u.move = d.move
	u.reach_l = 5 if elite and kind == "archer" else d.range
	u.def = int(d.get("def", 0))
	u.feat = String(d.get("feat", ""))
	u.ability = String(d.get("ability", ""))
	u.ab_cd = AB_START
	if kind in BOSSES or kind in ["viper", "ember"]:
		u.atk = d.atk
		u.ab_cd = 0
	u.cell = cell
	u.elite = elite
	return u


## 요기 단계 st(1부터)의 무리 종류 목록. 근접 요괴가 하나도 없으면 마지막을 졸개로
func pick_foes(st: int) -> Array:
	var L: Dictionary = LEVELS[clampi(st, 1, 5) - 1]
	var pool: Array = L.pool
	var n: int = L.count + maxi(0, st - 5)
	var out := []
	for i in n:
		out.append(pool[rng.randi_range(0, pool.size() - 1)])
	for k in int(L.get("strong", 0)):
		out[k] = "bearkin"
	var others: Array = pool.filter(func(t): return t != "fox")
	var fox := false
	for i in out.size():   # 여우 술사는 무리에 하나만(둘이면 번갈아 매 턴 회복한다)
		if out[i] == "fox":
			if fox:
				out[i] = others[rng.randi_range(0, others.size() - 1)]
			fox = true
	if st == 2:
		var rocks := 0
		for i in out.size():
			if out[i] == "rock":
				rocks += 1
				if rocks > 2:
					out[i] = "grunt"
	if not out.any(func(t): return int(FOES[t].range) == 1):
		out[out.size() - 1] = "grunt"
	return out


# ---------- 판 ----------
func stand_ok(p: Vector2i) -> bool:
	return (ice.has(p) or map.fight_stand(p)) and not posts.has(p) and not stones.has(p)


func shot_blocked(p: Vector2i) -> bool:
	return (not ice.has(p) and map.fight_shot(p)) or posts.has(p) or stones.has(p)


## 물 칸(얕은 물·깊은 물): 불이 붙지 않는다
func water_at(p: Vector2i) -> bool:
	if ice.has(p):
		return false
	return deep_at(p) or (map != null and map.has_method("fight_water") and map.fight_water(p))


## 판 안 칸(설 수 없어도: 나무·바위·물 포함). 벼락·뛰어넘기가 고를 수 있는 칸
func on_board(p: Vector2i) -> bool:
	return map != null and (not map.has_method("fight_in") or map.fight_in(p))


## 깊은 물 칸(밀리면 빠진다)
func deep_at(p: Vector2i) -> bool:
	return not ice.has(p) and map != null and map.has_method("fight_deep") and map.fight_deep(p)


## 낭떠러지 칸(밀리면 떨어져 쓰러진다)
func drop_at(p: Vector2i) -> bool:
	return map != null and map.has_method("fight_drop") and map.fight_drop(p)


func in_deep(u: Unit) -> bool:
	return deep_at(u.cell)


## 깊은 물에서 c 둘레로 옮길 수 있는 칸: 상하좌우 빈 칸 가운데 설 수 있는 땅이나 다른 깊은 물
func swim_cells(u: Unit, c: Vector2i) -> Array:
	var out := []
	for d in D4:
		var n: Vector2i = c + d
		var o := unit_at(n)
		if (stand_ok(n) or deep_at(n)) and (o == null or o == u):
			out.append(n)
	return out


## 수영은 물에 젖어도 차례와 이동력을 잃지 않는다. 화상과 감전은 일반 물 판정을 따른다.
func water_bound(u: Unit) -> bool:
	return u.feat != "swim" and in_deep(u)


func water_status(u: Unit) -> String:
	if in_deep(u):
		return "수영 · 이동 +1, 공격 가능" if u.feat == "swim" else "깊은 물: 행동 못 하고 한 칸만 옮긴다"
	if u.wet > 0:
		var slow := u.feat != "swim" and u.f("water_walk") == 0
		return "젖음 %d: 이동 -1" % u.wet if slow else "젖음 %d · 이동 감소 없음" % u.wet
	return ""


func inspired(u: Unit, at: Vector2i) -> bool:
	if u.ally or u.elite:
		return false
	for e in units:
		if e.elite and e.kind == "grunt" and e.alive() and not e.stunned() and cheb(at, e.cell) == 1:
			return true
	return false


func scent(u: Unit, target: Unit = null) -> bool:
	if not u.elite or u.kind != "wolfkin":
		return false
	if target != null:
		return target.ally and target.alive() and target.hp * 2 <= target.max_hp
	return allies().any(func(a): return scent(u, a))


func signal_trait(u: Unit) -> void:
	events.append({"e":"elite", "u":u.id, "text":ELITES[u.kind].title})


## 피 냄새는 실제 추격 대상을 기준으로 적용한다. 살펴보기에는 가능한 최대 이동을 표시한다.
func move_of(u: Unit, target: Unit = null) -> int:
	var n := u.move + (2 if scent(u, target) else 0) + u.chase - int(u.venom_turn == turn)
	if u.gear.get("kill_move", -1) == turn:
		n += u.f("kill_move")
	if u.gear.get("stun_move", -1) == turn:
		n += u.f("stun_move")
	if u.gear.get("cloud_step", -1) == turn:
		n += 2
	if u.wet > 0:
		n += u.f("wet_move")
	if u.f("lone_move") and foes().size() == 1:
		n += u.f("lone_move")
	if u.feat == "swim":
		n += int(water_at(u.cell))
	elif u.wet > 0 and u.f("water_walk") == 0:
		n -= 1
	if u.hp * 2 <= u.max_hp:
		n += u.f("low_move")
	return maxi(0, n + (u.f("first_move") if turn == 1 else 0))


func unit_at(p: Vector2i) -> Unit:
	for u in units:
		if u.alive() and u.cell == p:
			return u
	return null


func hero() -> Unit:
	return units[0]


func foes() -> Array:
	return units.filter(func(u): return not u.ally and u.alive())


func allies() -> Array:
	return units.filter(func(u): return u.ally and u.alive())


func by_id(i: int) -> Unit:
	for u in units:
		if u.id == i:
			return u
	return null


static func man(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func cheb(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


## f에서 t 쪽(가로·세로 중 큰 쪽)
static func away(f: Vector2i, t: Vector2i) -> Vector2i:
	var d := t - f
	if d == Vector2i.ZERO:
		return Vector2i.ZERO
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))


## (x)가 t의 등 뒤인가: 바라보는 반대쪽, 대각선까지 90도 부채꼴
static func back_of(t_cell: Vector2i, face: Vector2i, x: Vector2i) -> bool:
	var d := x - t_cell
	var al := d.x * face.x + d.y * face.y
	var pp := absi(d.x * face.y - d.y * face.x)
	return al < 0 and -al >= pp


## 화살이 a에서 b로 지나가나: 선 위 점마다 막는 칸에 걸리면(반 칸 걸친 곳은 양쪽 다 막혀야) 막힌다
func los(a: Vector2i, b: Vector2i) -> bool:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y)) * 8
	for i in range(1, n):
		var px := a.x + (b.x - a.x) * float(i) / n
		var py := a.y + (b.y - a.y) * float(i) / n
		var all := true
		for cx in _opts(px):
			for cy in _opts(py):
				var c := Vector2i(cx, cy)
				if c == a or c == b or not shot_blocked(c):
					all = false
		if all:
			return false
	return true


static func _opts(v: float) -> Array:
	if absf(fposmod(v, 1.0) - 0.5) < 1e-9:
		return [floori(v), ceili(v)]
	return [roundi(v)]


# ---------- 움직임 ----------
## 걸음 거리(from에서, max 걸음까지): 설 수 있는 칸, 다른 편 칸은 못 지나간다(같은 편은 지나가되 서지는 못한다).
## 같은 걸음이면 불바닥을 덜 밟는 길(f: 밟는 불바닥 수)
func bfs(u: Unit, from: Vector2i, max_d: int) -> Dictionary:
	var m := {from: {"d": 0, "prev": null, "f": 0}}
	var q: Array = [from]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		var cd: int = m[c].d
		if cd >= max_d:
			continue
		for d in D4:
			var n: Vector2i = c + d
			if not stand_ok(n) and not (u.feat == "swim" and deep_at(n)):
				continue
			var o := unit_at(n)
			if o != null and o != u and o.ally != u.ally:
				continue
			var nf: int = m[c].f + (1 if fire.has(n) and u.feat != "greed" else 0)
			if m.has(n):
				if m[n].d == cd + 1 and nf < m[n].f:
					m[n].prev = c
					m[n].f = nf
				continue
			m[n] = {"d": cd + 1, "prev": c, "f": nf}
			q.append(n)
	return m


## 아군이 이번 턴에 설 수 있는 칸(시작 칸에서 이동력 안, 빈 칸) → 걸음 수
func reach(u: Unit) -> Dictionary:
	var out := {}
	if u.acted:
		return out
	if u.soak:   # 깊은 물에서 시작한 차례: 한 칸만
		out[u.origin] = 0
		for c in swim_cells(u, u.origin):
			out[c] = 1
		return out
	var steps := u.swap_steps if u.swap_steps >= 0 else move_of(u)
	var m := bfs(u, u.origin, u.extra if u.extra > 0 else steps)
	for c in m:
		var o := unit_at(c)
		if o == null or o == u:
			out[c] = m[c].d
	out[u.cell] = out.get(u.cell, 0)
	return out


## 지금 칸에서 to까지 이번 턴에 설 수 있는 칸만 밟는 가장 짧은 길(지금 칸 빼고). 못 가면 []
func path_to(u: Unit, to: Vector2i) -> Array:
	var r := reach(u)
	if not r.has(to):
		return []
	var m := {u.cell: null}
	var q: Array = [u.cell]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if c == to:
			break
		for d in D4:
			var n: Vector2i = c + d
			if m.has(n) or not r.has(n):
				continue
			m[n] = c
			q.append(n)
	if not m.has(to):
		return []
	var out := []
	var c = to
	while c != u.cell:
		out.push_front(c)
		c = m[c]
	return out


## 걷는다. 지나는 칸마다 불바닥(이번 차례에 처음 들어간 칸만)·장비 줍기. 일어난 일(화상 등)은 events에
func move_to(u: Unit, to: Vector2i) -> bool:
	var p := path_to(u, to)
	if p.is_empty() or phase != "player":
		return false
	events.clear()
	u.face = away(p[p.size() - 2] if p.size() > 1 else u.cell, to)
	if u.f("flask"):
		var prev := u.cell
		for c in p:
			if fire.has(prev) and not fire.has(c):
				u.gear.flask = turn
			prev = c
	u.cell = to
	for c in p:
		_enter(u, c, true)
	if u.ally and not u.is_clone():
		_pick_at(u, p)   # 지나가는 칸의 장비도 줍는다
	_check_end()
	return true


## 털 분신 자리 바꾸기(2레벨 B): 아군 차례마다 한 번, 아직 안 움직인 분신과 손오공의 자리를 바꾼다(행동을 쓰지 않는다)
func can_swap_clone(k: Unit) -> bool:
	var w := hero()
	return phase == "player" and k != null and k.is_clone() and k.alive() and not k.acted and _owner_up(k, "hair", 2) == "B" \
		and not w.swapped and w.alive() and not w.rock


func swap_clone(k: Unit) -> bool:
	if not can_swap_clone(k):
		return false
	events.clear()
	var w := hero()
	w.swapped = true
	var f := w.cell
	w.cell = k.cell
	k.cell = f
	k.origin = k.cell
	events.append({"e": "swap", "u": w.id, "o": k.id, "from": f, "to": w.cell})
	return true


# ---------- 아군 행동 ----------
## 아군 행동 하나(찌르기 · 스킬)의 기록. 먼저 밀고(충돌·기절은 그때), 피해(직접·충돌)는 later에 모았다가 한꺼번에(_flush).
## 스킬이면 그 사이에 특성(주체할 수 없는 힘)으로 직접 맞힌 것 중 아직 안 밀린 것을 1칸 민다
class Act:
	var u: Unit
	var id := ""
	var dir := Vector2i.ZERO      # 방향 스킬의 방향(특성 밀기도 그쪽으로). 없으면 손오공에게서 멀어지는 쪽(대각선 포함)
	var later: Array = []         # [대상, 피해, 뒷치기, 충돌]
	var struck := {}              # 스킬이 직접 친 유닛 id(특성 밀기 후보, 분신 포함)
	var shoved := {}              # 이 행동에서 손오공 쪽이 민(끈) 유닛 id
	var weaken := {}              # 행동 뒤 약화를 걸 요괴
	var crashed := {}             # 충돌 양쪽 모두 기록(땅울림 중복 방지)
	var bumped := {}              # 밀려가다 부딪힌(움직인) 쪽 id
	var keep := {}                # 특성으로 밀지 않을 유닛 id(그 스킬이 일부러 그 자리에 둔다)
	var before := {}              # 요괴 id → [살았나, 기절했나, 체력] (행동을 시작할 때)
	var exposed := {}            # 화안금정: 행동 직전 옆구리가 열린 요괴
	var face0 := {}               # 요괴 id → 행동을 시작할 때 바라보던 쪽(뒷치기)
	var newstun := {}             # 이 행동에서 새로 기절한 유닛 id(나가떨어지기는 이 요괴를 날리지 않는다)
	var push_dir := {}            # 날려 보내기: 손오공 쪽이 민(부딪힌) 요괴 id → 방향
	var corpse_hit := {}          # 날려 보내기: 날아온 몸에 이미 부딪힌 요괴 id
	var stun_n := 1               # 이 스킬로 생긴 기절의 턴(혼절시키기 2)
	var rupture := 0              # 내장파열: 이 스킬로 부딪힌 요괴 출혈 +n
	var impact := 0               # 충돌 강화: 이 스킬로 생긴 충돌 피해 +n
	var rup_done := {}            # 내장파열을 이미 받은 요괴 id(행동마다 한 번)
	var frail := {}               # 이 행동이 걸 취약: 요괴 id → 턴(피해가 다 들어간 뒤 _end에서 건다)
	var skill := false            # 스킬(특성 밀기 · 장비의 스킬 피해)


var act: Act = null           # 지금 하는 아군 행동(밀기·충돌·피해가 기록을 남긴다)


## 아군 u가 행동할 수 있나(이번 차례에 아직, 치고 빠지기로 더 걷는 중이 아니고, 깊은 물이 아니다)
func can_act(u: Unit) -> bool:
	return phase == "player" and u != null and u.alive() and not u.acted and u.extra == 0 and not u.soak


# 전투 소모품은 손오공이 행동하기 전에 턴마다 하나. 겨누는 동안에는 소모하지 않는다.
func item_area(k: String, center: Vector2i) -> Array:
	if k not in ["flame_seal", "frost_seal"]:
		return [center]
	var cells := []
	for d in [Vector2i.ZERO] + D4:
		var c: Vector2i = center + d
		if not on_board(c):
			continue
		if k == "frost_seal":
			if water_at(c):
				cells.append(c)
		elif stand_ok(c) and not water_at(c) and not ice.has(c):
			cells.append(c)
	return cells


func item_targets(k: String) -> Array:
	var at := hero().cell
	if k == "blink":
		return leap_cells(at, 4)
	var cells := []
	if k in ["flame_seal", "frost_seal"]:
		for radius in range(1, 5):
			for dx in range(-radius, radius + 1):
				var dy := radius - absi(dx)
				for y in ([dy] if dy == 0 else [dy, -dy]):
					var c := at + Vector2i(dx, y)
					if item_area(k, c).has(c):
						cells.append(c)
	return cells


func active_charm() -> String:
	for k in item_buffs:
		if k in Items.CHARMS:
			return k
	return ""


func buff_left(k: String) -> int:
	return maxi(0, int(item_buffs.get(k, -1)) - turn + 1)


func _change_item_bonus(k: String, sign_: int) -> void:
	var h := hero()
	var amount := int(Items.CONS[k].bonus) * sign_
	match Items.CONS[k].stat:
		"atk":
			h.fx.dmg = h.f("dmg") + amount
			if h.fx.dmg == 0:
				h.fx.erase("dmg")
		"def":
			h.def += amount
		"move":
			h.move += amount
			if h.swap_steps >= 0:
				h.swap_steps = maxi(0, h.swap_steps + amount)


func item_reason(k: String) -> String:
	if not Items.CONS.has(k) or inventory.get(k, 0) <= 0:
		return "남은 수량이 없다"
	if k == "revive":
		return "쓰러질 때 자동으로 쓴다"
	var h := hero()
	if not can_act(h):
		return "손오공이 행동할 수 있을 때만 쓴다"
	if item_turn == turn:
		return "이번 턴에는 이미 소모품을 썼다"
	if Items.CONS[k].has("heal") and h.hp >= h.max_hp:
		return "체력이 가득하다"
	if k == "antidote" and h.poison == 0 and h.burn == 0:
		return "독과 화상이 없다"
	if Items.CONS[k].has("stat") and not Items.CHARMS.has(k):
		for active in item_buffs:
			if Items.CONS[active].stat == Items.CONS[k].stat:
				return "%s 효과가 %d턴 남았다" % [Items.CONS[active].name, buff_left(active)]
	if k == "reset" and h.cool <= 0 and not h.cds.values().any(func(n): return n > 0):
		return "대기 중인 기술이 없다"
	if k in Items.TARGET_ITEMS and item_targets(k).is_empty():
		return "대상으로 고를 수 있는 칸이 없다"
	return ""


func use_item(k: String, target = null) -> bool:
	if item_reason(k) != "" or (k in Items.TARGET_ITEMS and not item_targets(k).has(target)):
		return false
	var h := hero()
	events.clear()
	events.append({"e":"item", "u":h.id, "key":k})
	match k:
		"peach", "herb":
			_heal(h, Items.CONS[k].heal)
		"antidote":
			h.poison = 0
			h.burn = 0
		"geumgang", "cheolgap", "chukji", "might", "diamond", "stride":
			if k in Items.CHARMS:
				var previous := active_charm()
				if previous != "":
					_change_item_bonus(previous, -1)
					item_buffs.erase(previous)
			item_buffs[k] = turn + int(Items.CONS[k].turns) - 1
			_change_item_bonus(k, 1)
		"reset":
			h.cool = maxi(0, h.cool - 2)
			for id in h.cds:
				h.cds[id] = maxi(0, h.cds[id] - 2)
		"flame_seal":
			for c in item_area(k, target):
				_set_fire(c)
				var victim := unit_at(c)
				if victim != null and not victim.ally:
					_burn(victim, 1)
		"frost_seal":
			for c in item_area(k, target):
				ice[c] = true
				var u := unit_at(c)
				if u != null:
					u.soak = false
		"blink":
			var steps := h.swap_steps if h.swap_steps >= 0 else move_of(h)
			h.swap_steps = maxi(0, steps - int(reach(h).get(h.cell, 0)))
			_place(h, target, "blink")
			h.origin = target
			h.seen[target] = true
			_pick_at(h, [target])
		_:
			return false
	item_turn = turn
	Items.spend(inventory, k)
	return true


func _begin(u: Unit, id: String, skill := false) -> Act:
	events.clear()
	var a := Act.new()
	a.u = u
	a.id = id
	a.skill = skill
	for e in units:
		if not e.ally:
			a.before[e.id] = [e.alive(), e.stunned(), e.hp]
			a.face0[e.id] = e.face
			if u.has_pas("eyes"):
				a.exposed[e.id] = e.weak > 0 or e.frail > 0 or allies().any(func(k): return k.owner == u.id and man(k.cell, e.cell) == 1)
	act = a
	return a


## src(손오공이나 그 분신)의 주인이 패시브 id를 가졌나
func _wk_pas(src: Unit, id: String) -> bool:
	if src == null or not src.ally:
		return false
	if src.is_clone():
		var o := by_id(src.owner)
		return o != null and o.has_pas(id)
	return src.has_pas(id)


## 아군이 거는 것의 기술(분신은 주인 것)
func _tech_of(src: Unit) -> int:
	if src == null or not src.ally:
		return 1
	return maxi(1, src.tech)


func _back_hit(a: Act, t: Unit) -> bool:
	var face: Vector2i = a.face0.get(t.id, t.face)
	var d := a.u.cell - t.cell
	return back_of(t.cell, face, a.u.cell) or (a.exposed.get(t.id, false) and d.x * face.x + d.y * face.y == 0)


## 스킬이 t를 직접 친다: base 피해(공격 점·부적·체력 절반 이하·전투 첫 스킬·이미 기절한 요괴(장비)·뒷치기 더함)를 모아 둔다.
## 분신은 피해 없이 맞기만 한다(특성 밀기 후보)
func _strike(a: Act, t: Unit, base: int, bonus := 0) -> void:
	if t == null or not t.alive():
		return
	a.struck[t.id] = true
	if t.ally:
		return
	var u := a.u
	var back := _back_hit(a, t)
	var n := base + bonus + u.f("dmg") + u.f("sd") + (u.f("vs") if a.before.has(t.id) and a.before[t.id][1] else 0) + (BACK if back else 0)
	if a.skill:
		if u.hp * 2 <= u.max_hp:
			n += u.f("lowhp")
		if not u.used_skill:
			n += u.f("first_dmg")
	a.later.append([t, n, back, false])


## 행동을 시작할 때 기절해 있던 요괴인가(정수리 깨기 등)
func was_stunned(a: Act, t: Unit) -> bool:
	return a.before.has(t.id) and a.before[t.id][1]


## 기본 공격과 기술의 직접 타격에만 적용한다. 추가 피해로 같은 장비가 다시 발동하지 않는다.
func _gear_hit(a: Act, t: Unit, back: bool) -> int:
	var u := a.u
	var bonus := 0
	if t.weak > 0:
		bonus += u.f("weak_hit")
	if t.wet > 0:
		bonus += u.f("wet_hit")
	if t.hp == t.max_hp:
		bonus += u.f("full_hit")
	if t.hp <= 3:
		bonus += u.f("finish")
	if t.frail > 0:
		bonus += u.f("frail_hit")
	if u.shield > 0:
		bonus += u.f("guard_hit")
	if u.cell == u.origin:
		bonus += u.f("still")
	if turn == 1 and man(u.cell, u.origin) >= 3:
		bonus += u.f("first_step")
	if u.f("shock_heal") and was_stunned(a, t) and t.gear.get("shocked", false):
		_heal(u, u.f("shock_heal"))
	if u.f("pin") and was_stunned(a, t):
		_bleed(t, u.f("pin"))
	if back and u.f("back_cut"):
		_bleed(t, u.f("back_cut"))
	return bonus


## 모아 둔 피해를 차례로(쓰러진 것은 건너뛴다). 상처를 노린다: 출혈 중인 요괴 +1
func _flush(a: Act) -> void:
	var q := a.later
	a.later = []
	for p in q:
		var t: Unit = p[0]
		if not t.alive():
			continue
		var n: int = p[1]
		if not t.ally and not p[3]:
			if p[2]:
				n += a.u.f("back")
			if t.bleed > 0:
				n += a.u.f("vs_bleed")
			if t.burn > 0:
				n += a.u.f("vs_burn")
		if not t.ally and t.bleed > 0 and _wk_pas(a.u, "wound"):
			n += 1
		if not p[3] and not t.ally and not a.u.fx.is_empty():
			n += _gear_hit(a, t, p[2])
		_hit(t, n, p[2], p[3])
		var u := a.u
		if p[2] and u.has_pas("return") and a.id != Skills.SIG and u.cool > 0 and u.returned_turn != turn:
			u.returned_turn = turn
			u.cool -= 1
			events.append({"e":"return", "u":u.id})


## 특성 주체할 수 없는 힘: 스킬이 직접 친 것 가운데 이 행동에서 밀리지도 부딪히지도 않았고 그 스킬이 그 자리에 두지 않은 것을 1칸(먼 것부터)
func _force(a: Act) -> void:
	var ts := []
	for id in a.struck:
		var t := by_id(id)
		if t != null and t.alive() and not a.shoved.has(id) and not a.bumped.has(id) and not a.keep.has(id):
			ts.append(t)
	var c := a.u.cell
	ts.sort_custom(func(x, y): return man(x.cell, c) > man(y.cell, c))
	for t in ts:
		var d := a.dir if a.dir != Vector2i.ZERO else away8(c, t.cell)
		if d != Vector2i.ZERO:
			_push(t, d, 1, a.u, a)


## f에서 t 쪽 여덟 방향(대각선 포함)
static func away8(f: Vector2i, t: Vector2i) -> Vector2i:
	return Vector2i(signi(t.x - f.x), signi(t.y - f.y))


## 행동 끝: 스킬이면 특성 밀기 → 피해 → 장비 효과 · 기세 · 파죽지세 · 치고 빠지기 → 차례 끝(또는 더 한다)
func _end(a: Act) -> void:
	var u := a.u
	if a.skill:
		_force(a)
	_flush(a)
	_apply_weak(a)
	for id in a.frail:
		var ft := by_id(id)
		if ft != null:
			_frail(ft, int(a.frail[id]))
	var hits := 0
	var kills := 0
	for e in units:
		if e.ally or not a.before.has(e.id) or not a.before[e.id][0]:
			continue
		if not e.alive():
			kills += 1
			hits += 1
		elif e.hp < int(a.before[e.id][2]) or (e.stunned() and not a.before[e.id][1]):
			hits += 1
	act = null
	if a.skill:
		u.used_skill = true
	if u.is_clone():
		_act_done(u)
		return
	_after_hit(u, a.before)
	if a.skill and kills > 0 and u.has_pas("rush"):
		var left := u.cool if a.id == Skills.SIG else int(u.cds[a.id])
		if left > 0:
			if a.id == Skills.SIG:
				u.cool -= 1
			else:
				u.cds[a.id] -= 1
			events.append({"e": "rush", "u": u.id})
	if hits >= 3:
		_heal(u, u.f("triple_heal"))
		if u.f("multi_cd"):
			_hasten(u, u.f("multi_cd"))
	if kills >= 2 and u.f("jade") and not u.gear.has("jade"):
		u.gear.jade = true
		_heal(u, 5)
	if hits >= 2 and u.has_pas("momentum"):   # 기세: 둘이면 체력 기술+1, 하나 더 맞힐 때마다 +1
		_heal(u, _tech_of(u) + hits - 1)
	if (a.id == "pull" and u.up("pull", 3) == "B") or (a.id == "swap" and u.up("swap", 3) == "A"):
		events.append({"e": "quick", "u": u.id, "kind": a.id})
		_check_end()
		return
	_act_done(u, kills > 0 and u.has_pas("hitrun") and u.alive() and not foes().is_empty())


## 늘어나라 여의봉!가 닿는 칸(나무·바위 앞에서 멈춘다). n: 사거리(기본 4칸)
func stretch_line(from: Vector2i, d: Vector2i, n := STRETCH_LEN) -> Array:
	var out := []
	for i in range(1, n + 1):
		var c := from + d * i
		if shot_blocked(c):
			break
		out.append(c)
	return out


func stretch_len(u: Unit) -> int:
	return STRETCH_LEN + (2 if u.up(Skills.SIG, 1) == "A" else 0)


func stretch_ready(u: Unit) -> bool:
	return u.cool <= 0 and can_act(u)


## 늘어나라 여의봉!이 처음 맞히는 요괴 또는 분신
func stretch_target(u: Unit, d: Vector2i) -> Unit:
	return first_staff_target(stretch_line(u.cell, d, stretch_len(u)))


## 분신도 밀 수 있다. 다른 아군이 앞을 가리면 뒤의 대상은 맞지 않는다.
func first_staff_target(cells: Array) -> Unit:
	for c in cells:
		var o := unit_at(c)
		if o != null:
			return o if not o.ally or o.is_clone() else null
	return null


## from에서 d쪽 n칸 줄(옆으로 k칸 비킨 줄은 대각선 앞 칸부터). 나무·바위·꽂힌 봉·판 밖에서 멈추고, 유닛은 뚫고 지나간다
func lane(from: Vector2i, d: Vector2i, n: int, k := 0) -> Array:
	return stretch_line(from + Vector2i(-d.y, d.x) * k, d, n)


## 찌르기: 상하좌우로 붙은 요괴(분신도 밀 수 있다) 하나를 1칸 밀고(힘껏 찌르기 2칸, 노려 찌르기는 뒤 요괴 쪽으로) 공격 피해.
## 분신이 찌르면(찌르기 강화) 피해 없이 1칸
func poke(u: Unit, t: Unit) -> bool:
	if not can_act(u) or t == null or t == u or not t.alive() or man(u.cell, t.cell) != 1 or t.rock:
		return false
	if u.is_clone() and String(_owner_up(u, "hair", 2)) != "A":
		return false
	var a := _begin(u, "poke")
	var stun0 := t.stunned()
	var d := away(u.cell, t.cell)
	var back := not t.ally and _back_hit(a, t)
	u.face = d
	events.append({"e": "strike", "u": u.id, "t": t.id, "kind": "poke", "dir": d, "at": t.cell})
	var n := 1
	var pd := d
	if not u.is_clone():
		if u.f("tiger") and man(u.cell, u.origin) >= 3 and (u.cell.x == u.origin.x or u.cell.y == u.origin.y):
			n += 2
		if not t.ally and ((u.f("brand") and t.burn > 0) or u.gear.get("flask", -1) == turn):
			_set_fire(t.cell, 2)
		n += u.f("push_stun") if stun0 else 0
		if u.has_pas("hardpoke"):
			n += 1
		if u.has_pas("aimpoke") and not t.ally:
			pd = _aim_dir(t, d)
	_push(t, pd, n, u, a)
	_flush(a)
	if t.alive() and not t.ally and not u.is_clone():
		a.later.append([t, u.atk + u.f("dmg") + (u.f("vs") if stun0 else 0) + (BACK if back else 0), back, false])
	_end(a)
	return true


## 노려 찌르기: 민 요괴 바로 뒤, 그다음 대각선 뒤 둘에 다른 요괴가 있으면 그쪽(대각선이면 대각선으로 민다)
func _aim_dir(t: Unit, f: Vector2i) -> Vector2i:
	var s := Vector2i(-f.y, f.x)
	for dd in [f, f + s, f - s]:
		var o := unit_at(t.cell + dd)
		if o != null and not o.ally and o != t:
			return dd
	return f


## 분신 o의 주인이 고른 분신술 강화(레벨 lv)
func _owner_up(o: Unit, id: String, lv: int) -> String:
	var w := by_id(o.owner) if o.is_clone() else o
	return w.up(id, lv) if w != null else ""


## 늘어나라 여의봉!: d쪽 일직선(4칸, 늘어나라! 6)에서 처음 맞은 요괴에 2 피해, 봉 끝(사거리+1칸)까지 민다.
## 천근봉(충돌 피해 +2) · 내장파열(부딪힌 요괴 출혈 +2) · 정수리 깨기(기절한 요괴 +4) · 몰아붙이기 · 눌러 두기
func stretch(u: Unit, d: Vector2i) -> bool:
	if not stretch_ready(u) or not D4.has(d):
		return false
	var a := _begin(u, Skills.SIG, true)
	a.dir = d
	u.face = d
	var L := stretch_len(u)
	var line := stretch_line(u.cell, d, L)
	var t := first_staff_target(line)
	if u.up(Skills.SIG, 1) == "B":
		a.impact = 2
	u.cool = stretch_cd(u)
	events.append({"e": "strike", "u": u.id, "t": t.id if t != null else -1, "kind": "stretch", "dir": d, "len": line.size(), "at": t.cell if t != null else u.cell})
	if u.up(Skills.SIG, 2) == "A":
		a.rupture = 2
	if t != null:
		var n := L + 1 - man(u.cell, t.cell)
		var bonus := u.f("stretch_dmg") + (4 if u.up(Skills.SIG, 2) == "B" and was_stunned(a, t) else 0)
		if u.f("fork"):
			var side := Vector2i(-d.y, d.x)
			for cell in [t.cell + side, t.cell - side]:
				var other := unit_at(cell)
				if other != null and not other.ally:
					_hit(other, 1, false)
		_strike(a, t, STRETCH_DMG, bonus)
		a.keep[t.id] = true
		if u.up(Skills.SIG, 3) == "A":
			_move_line(a, t, d, n, false)
		else:
			_push(t, d, n, u, a)
			if u.up(Skills.SIG, 3) == "B" and not t.ally:
				_stun(t)
	_end(a)
	return true


## 늘어나라 여의봉! 피해(장비·부적 더함, 뒷치기·기절 요괴 몫은 빼고)
func stretch_dmg(u: Unit) -> int:
	var n := STRETCH_DMG + u.f("stretch_dmg") + u.f("dmg") + u.f("sd")
	if u.hp * 2 <= u.max_hp:
		n += u.f("lowhp")
	if not u.used_skill:
		n += u.f("first_dmg")
	return n


## 늘어나라 여의봉! 쿨타임(장비 줄은 2 아래로 안 내려가고, 전투 첫 스킬은 거기서 더 짧게)
func stretch_cd(u: Unit) -> int:
	var c := skill_cd(Skills.SIG, String(u.sk.get(Skills.SIG, "")), u.fx)
	if not u.used_skill:
		c = maxi(1, c - u.f("first_cd"))
	return c


## '손에 익다'(쿨타임 -1)가 있는 스킬과 그 레벨·글자
const KNACK := {"throw": "A", "rock": "A"}


## 스킬 쿨타임: 바탕(Skills.DEFS) · 고유 기술은 장비 stretch_cd 줄(2 아래로는 안 내려간다) · 3레벨 손에 익다 -1(최소 1)
static func skill_cd(id: String, ups: String, fx := {}) -> int:
	var c: int = Skills.DEFS[id].cd
	if id == Skills.SIG:
		c = maxi(mini(2, c), c - int(fx.get("stretch_cd", 0)))
	if KNACK.has(id) and ups.length() >= 3 and ups[2] == KNACK[id]:
		c -= 1
	return maxi(1, c)


# ---------- 손오공 액티브(Skills.DEFS · 손오공 스킬.html, 규칙은 M6 프로토타입 wn_*) ----------
## 배운 액티브의 남은 쿨타임(고유 기술은 cool)
func cd_left(u: Unit, id: String) -> int:
	if id == "swap" and u.repeat_swap == turn:
		return 0
	return u.cool if id == Skills.SIG else int(u.cds.get(id, 0))


## 이번에 쓰면 걸릴 쿨타임(손에 익다 · 전투 첫 스킬 장비)
func cd_of(u: Unit, id: String) -> int:
	if id == Skills.SIG:
		return stretch_cd(u)
	var c := skill_cd(id, String(u.sk.get(id, "")), u.fx)
	if not u.used_skill:
		c = maxi(1, c - u.f("first_cd"))
	return c


## 스킬 id를 지금 쓸 수 있나(배웠고 쿨타임이 돌았고 행동할 수 있다)
func skill_ready(u: Unit, id: String) -> bool:
	return u != null and not u.is_clone() and u.sk.has(id) and cd_left(u, id) <= 0 and can_act(u)


## 칸 c가 판 위 빈 땅인가(뛰어 내리거나 세울 수 있는 칸)
func free_at(c: Vector2i) -> bool:
	return stand_ok(c) and unit_at(c) == null


## 맨해튼 1~n 안의 빈 땅(사이는 보지 않는다: 요괴·나무·바위·물을 넘는다)
func leap_cells(from: Vector2i, n: int) -> Array:
	var out := []
	for dy in range(-n, n + 1):
		for dx in range(-n, n + 1):
			var k := absi(dx) + absi(dy)
			var c := from + Vector2i(dx, dy)
			if k >= 1 and k <= n and free_at(c):
				out.append(c)
	return out


## 체비쇼프 r 고리(정확히 r칸 떨어진 칸들)
static func ring(c: Vector2i, r: int) -> Array:
	var out := []
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if maxi(absi(dx), absi(dy)) == r:
				out.append(c + Vector2i(dx, dy))
	return out


## 칸들 위의 요괴(clone이면 털 분신도), 손오공에게서 먼 것부터
func foes_on(cells: Array, from: Vector2i, clone := true) -> Array:
	var out := []
	for c in cells:
		var o := unit_at(c)
		if o != null and (not o.ally or (clone and o.is_clone())) and not out.has(o):
			out.append(o)
	out.sort_custom(func(x, y): return man(x.cell, from) > man(y.cell, from))
	return out


## 네 방향 n칸 안에서 처음 보이는 유닛이 요괴면 그 요괴(나무·바위·꽂힌 봉에서 멈추고, 분신·아군도 막는다). 맨해튼 lo 이상만
func first_in_lines(u: Unit, n: int, lo := 1) -> Array:
	var out := []
	for d in D4:
		for i in range(1, n + 1):
			var c: Vector2i = u.cell + d * i
			if shot_blocked(c) or not on_board(c):
				break
			var o := unit_at(c)
			if o != null:
				if not o.ally and i >= lo:
					out.append(o)
				break
	return out


## 아군 u가 c로 뛰거나 날아간다(사이는 보지 않는다). 내린 칸의 불바닥·장비
func _leap(u: Unit, c: Vector2i, how := "leap") -> void:
	if c == u.cell:
		return
	var f := u.cell
	u.face = away(f, c) if away(f, c) != Vector2i.ZERO else u.face
	u.cell = c
	events.append({"e": how, "u": u.id, "from": f, "to": c})
	_enter(u, c, false)
	_pick_at(u, [c])


## 유닛 t를 c에 옮겨 놓는다(던지기·자리 바꾸기). 깊은 물이면 빠지고 낭떠러지면 떨어진다. 빠지거나 떨어졌으면 false
func _place(t: Unit, c: Vector2i, how := "throw") -> bool:
	var f := t.cell
	t.cell = c
	events.append({"e": how, "u": t.id, "from": f, "to": c})
	if drop_at(c):
		events.append({"e": "fall", "u": t.id, "at": c, "dir": away(f, c)})
		t.hp = 0
		events.append({"e": "die", "u": t.id})
		_drop_loot(t)
		return false
	if deep_at(c):
		t.wet = WET
		t.burn = 0
		events.append({"e": "sink", "u": t.id, "at": c})
		return false
	_enter(t, c, false)
	return true


## 손오공 쪽 피해를 바로(스킬 보너스 없이, 상처를 노린다만): 바늘 터뜨리기 · 벼락 · 가시 바위
func _wk_hit(a: Act, t: Unit, n: int, pierce := false) -> void:
	if not t.alive() or t.ally:
		return
	if t.bleed > 0 and _wk_pas(a.u, "wound"):
		n += 1
	_hit(t, n, false, false, "", pierce)


## 스킬이 겨눌 수 있는 것: dir 방향들 · 아니면 누를 칸들(self는 손오공 칸 + 뛸 칸, unit은 그 유닛 칸, cells는 세울 칸)
func skill_opts(u: Unit, id: String) -> Array:
	var out := []
	match id:
		Skills.SIG, "needle":
			for d in D4:
				if not stretch_line(u.cell, d, 1).is_empty():
					out.append(d)
		"ram":
			for d in D4:
				var c: Vector2i = u.cell + d
				var o := unit_at(c)
				if on_board(c) and (stand_ok(c) or deep_at(c) or (o != null and not o.ally)) and (o == null or not o.ally):
					out.append(d)
		"swing":
			out.append(u.cell)
		"flurry":
			for e in first_in_lines(u, 1):
				out.append(e.cell)
		"stomp":
			out.append(u.cell)
			if u.up("stomp", 2) != "":
				out.append_array(leap_cells(u.cell, 2))
		"rock":
			out.append(u.cell)
		"hair":
			for c in leap_cells(u.cell, 3):
				out.append(c)
		"slam":
			for d in D4:
				for k in range(1, 4):
					var at: Vector2i = u.cell + d * k
					if free_at(at) and not _slam_foes(u, at, false).is_empty():
						out.append(at)
		"vault":
			for d in D4:
				var e := unit_at(u.cell + d)
				if e == null or e.ally or e.rock:
					continue
				for i in range(1, (6 if u.up("vault", 1) == "B" else 4) + 1):
					var c: Vector2i = u.cell - d * i
					if not on_board(c):
						break
					out.append(c)
					if _vault_wall(c):   # 첫 벽은 충돌 지점으로 고를 수 있다
						break
		"pull":   # 네 줄 2~5칸의 요괴(사이의 요괴 너머도). 나무·바위·아군·분신에서 멈춘다
			for d in D4:
				for i in range(1, PULL_LEN + 1):
					var c: Vector2i = u.cell + d * i
					if not on_board(c) or shot_blocked(c):
						break
					var o := unit_at(c)
					if o == null:
						continue
					if o.ally:
						break
					if i >= 2:
						out.append(c)
		"throw":
			for e in first_in_lines(u, 7, 2):
				out.append(e.cell)
		"swap":
			for o in units:
				if o.alive() and o != u and (not o.ally or (o.is_clone() and o.owner == u.id)) and man(u.cell, o.cell) <= 4:
					out.append(o.cell)
		"fly":
			var reach_n := 5 if u.up(id, 1) == "B" else 4
			for e in foes():
				if man(u.cell, e.cell) <= reach_n and _fly_land(u, e) != u.cell:
					out.append(e.cell)
		"ride":
			return leap_cells(u.cell, 7 if u.up(id, 1) == "B" else 5)
		"flame":
			for d in D4:
				if not _flame_area(u, d).is_empty():
					out.append(d)
		"wind":
			for dy in range(-4, 5):
				for dx in range(-4, 5):
					var c := u.cell + Vector2i(dx, dy)
					if man(u.cell, c) <= 4 and on_board(c) and not shot_blocked(c) and los(u.cell, c):
						out.append(c)
		"cloud":
			for dy in range(-5, 6):
				for dx in range(-5, 6):
					var c: Vector2i = u.cell + Vector2i(dx, dy)
					if absi(dx) + absi(dy) <= 5 and on_board(c):
						out.append(c)
	return out


## 분신술: 한 번에 세울 분신 수(찌르기 -1, 분신 +1)
func hair_need(u: Unit) -> int:
	return 2 - (1 if u.up("hair", 2) == "A" else 0) + (1 if u.up("hair", 3) == "A" else 0)


## 겨눈 스킬이 닿는 칸(붉은 표시): arg는 skill_opts의 하나(분신술은 고른 칸들)
func skill_area(u: Unit, id: String, arg) -> Array:
	match id:
		Skills.SIG:
			return stretch_line(u.cell, arg, stretch_len(u))
		"needle":
			return stretch_line(u.cell, arg, 6 if u.up("needle", 1) == "B" else 4)
		"ram":
			var f := _fly_line(u, arg, 6)
			return f.path + ([f.ram.cell] if f.ram != null else [])
		"swing":
			var c: Vector2i = arg
			var out := []
			for r in range(1, (2 if u.up("swing", 3) == "A" else 1) + 1):
				out.append_array(ring(c, r))
			return out
		"stomp":
			var c: Vector2i = arg if u.up("stomp", 2) == "A" else u.cell
			var out := []
			for r in range(1, (2 if u.up("stomp", 3) == "A" else 1) + 1):
				out.append_array(ring(c, r))
			return out
		"rock":
			return ring(u.cell, 1) if u.up("rock", 2) == "A" else [u.cell]
		"hair":
			return arg if arg is Array else [arg]
		"slam":
			var p := _slam_parts(u, arg)
			return p.hit + p.over
		"vault":
			var d := away(u.cell, arg)
			var out := []
			for i in range(1, man(u.cell, arg) + 1):
				out.append(u.cell + d * i)
			return out
		"fly":
			var target := unit_at(arg)
			if target == null:
				return []
			var cells := [arg, _fly_land(u, target)]
			if u.up(id, 3) == "A":
				for d in D4:
					cells.append(arg + d)
			return cells.filter(func(c): return on_board(c))
		"flame":
			return _flame_area(u, arg)
		"ride":
			var cells := [arg]
			for d in D4:
				cells.append(arg + d)
			if u.up(id, 1) == "A":
				cells = [arg] + ring(arg, 1)
			if u.up(id, 3) == "A":
				cells.append_array(ring(arg, 2))
			return cells.filter(func(c): return on_board(c))
		"wind":
			var axis := wind_axis(u, arg)
			var cells := _wind_core(arg, axis)
			if axis == Vector2i.ZERO:
				cells.append_array(ring(arg, 2))
			else:
				var side := Vector2i(axis.y, -axis.x)
				for c in cells.duplicate():
					cells.append(c + side)
					cells.append(c - side)
			return cells.filter(func(c): return on_board(c))
		"swap":
			var area := [arg]
			if u.up(id, 1) != "":
				area.append_array(ring(u.cell, 1))
				area.append(u.cell)
			return area.filter(func(c): return on_board(c))
		"pull", "flurry", "throw":
			return [arg]
		"cloud":
			var r := 2 if u.up("cloud", 1) == "A" else 1
			var out := [arg]
			for k in range(1, r + 1):
				out.append_array(ring(arg, k))
			return out.filter(func(c): return on_board(c))
	return []


## 겨눈 스킬이 맞힐 유닛(노란 귀퉁이): 미리 해 본 판에서 맞거나 밀린 것들은 화면이 따로 본다. 여기는 처음 맞을 것만
func skill_target(u: Unit, id: String, arg) -> Unit:
	match id:
		Skills.SIG:
			return stretch_target(u, arg)
		"ram":
			return _fly_line(u, arg, 6).ram
		"pull", "flurry", "throw", "swap", "fly":
			return unit_at(arg)
		"vault":
			return unit_at(u.cell + away(arg, u.cell))
	return null


## 스킬을 쓴다(쿨타임은 맞힌 것이 없어도 돈다). arg: skill_opts의 하나(분신술은 칸 배열)
func use(u: Unit, id: String, arg) -> bool:
	if id == Skills.SIG:
		return stretch(u, arg)
	if not skill_ready(u, id):
		return false
	var opts := skill_opts(u, id)
	if id == "hair":
		var cs: Array = arg if arg is Array else [arg]
		if cs.is_empty() or cs.size() > hair_need(u) or not cs.all(func(c): return opts.has(c)):
			return false
	elif not opts.has(arg):
		return false
	var a := _begin(u, id, true)
	u.cds[id] = cd_of(u, id)
	match id:
		"swing":
			_do_swing(a, arg)
		"flurry":
			_do_flurry(a, unit_at(arg))
		"hair":
			_do_hair(a, arg if arg is Array else [arg])
		"slam":
			_do_slam(a, arg)
		"stomp":
			_do_stomp(a, arg)
		"vault":
			_do_vault(a, arg)
		"ram":
			_do_ram(a, arg)
		"pull":
			_do_pull(a, unit_at(arg))
		"throw":
			_do_throw(a, unit_at(arg))
		"swap":
			_do_swap(a, unit_at(arg))
		"rock":
			_do_rock(a)
		"needle":
			_do_needle(a, arg)
		"fly":
			_do_fly(a, unit_at(arg))
		"ride":
			_do_ride(a, arg)
		"flame":
			_do_flame(a, arg)
		"wind":
			_do_wind(a, arg)
		"cloud":
			_do_cloud(a, arg)
	_end(a)
	return true


## 바깥 고리를 먼저 처리해 안쪽에서 밀려 나온 적을 두 번 때리지 않는다.
func _do_swing(a: Act, at: Vector2i) -> void:
	var u := a.u
	var heavy: bool = u.up("swing", 1) == "B"
	var radius := 2 if u.up("swing", 3) == "A" else 1
	var ev := {"e": "strike", "u": u.id, "t": -1, "kind": "swing", "dir": u.face, "at": at}
	events.append(ev)
	for r in range(radius, 0, -1):
		for c in ring(at, r):
			var e := unit_at(c)
			if e == null or e.ally or a.struck.has(e.id):
				continue
			var bonus := u.up("swing", 2) == "B" and (was_stunned(a, e) or e.weak > 0)
			_strike(a, e, 3 if heavy else 2, 2 if bonus else 0)
			if u.up("swing", 2) == "A":
				a.frail[e.id] = FRAIL_T
			if heavy:
				a.keep[e.id] = true
			else:
				_push(e, away8(at, c), 2 if u.up("swing", 1) == "A" else 1, u, a)
	if u.up("swing", 3) == "B":
		_flush(a)
		var rest := foes_on(ring(at, 1), at, false)
		if not rest.is_empty():
			events.append(ev.duplicate())
			for e in rest:
				_hit(e, 2, false)


## 난타는 매 타격의 피해를 정산한 뒤 살아 있는 동안만 다음 타격을 잇는다.
func _do_flurry(a: Act, e: Unit) -> void:
	var u := a.u
	var d := away(u.cell, e.cell)
	var bonus := u.up("flurry", 3) == "A" and (was_stunned(a, e) or e.frail > 0)
	var echo := u.up("flurry", 2) == "A"
	var pinned := false
	a.keep[e.id] = true
	for i in 3:
		var extend := i == 2 and u.up("flurry", 3) == "B"
		var pull := not extend and u.up("flurry", 1) == "B"
		var vacant := e.cell if pull else u.cell
		var old := e.cell
		u.face = d
		events.append({"e": "strike", "u": u.id, "t": e.id, "kind": "flurry", "dir": d, "at": old, "beat":i})
		_strike(a, e, 2 if bonus else 1)
		if pull:
			var behind := unit_at(u.cell - d)
			if not pinned and behind != null and not behind.ally:
				_push(behind, -d, 1, u, a)
			if not pinned and free_at(u.cell - d):
				_leap(u, u.cell - d)
				_push(e, -d, 1, u, a, true)
			else:
				pinned = true
				_bump_pair(a, e, u, u.cell, -d)
		else:
			_push(e, d, 4 if extend else 1, u, a)
			if not extend and old != e.cell and free_at(old):
				_leap(u, old)
		u.face = d
		if echo and free_at(vacant):
			spawn_clone(u, vacant, true, true)
			echo = false
		_flush(a)
		if not e.alive():
			if u.up("flurry", 1) == "A":
				for other in foes_on(ring(e.cell, 1), e.cell, false):
					a.frail[other.id] = FRAIL_T
			break
		if i == 2 and u.up("flurry", 2) == "B":
			if a.newstun.has(e.id):
				e.stun = 2
				events.append({"e": "stun", "u": e.id, "n": 2, "how": "stun"})
			else:
				_stun(e)
		if not u.alive() or deep_at(e.cell) or e.cell != u.cell + d:
			break


## 분신술: 고른 빈 칸마다 분신(손오공 최대 체력의 1/6, 다음 턴이 지나면 사라진다, 이번 차례에는 못 움직인다)
func _do_hair(a: Act, cs: Array) -> void:
	events.append({"e": "strike", "u": a.u.id, "t": -1, "kind": "hair", "dir": a.u.face, "at": a.u.cell})
	for c in cs:
		if free_at(c):
			spawn_clone(a.u, c, true)


## 털 분신 하나를 c에 세운다(acted: 이번 아군 차례에는 못 움직인다). plain: 다른 기술이 세운 분신(분신술 강화의 오래 버티기를 받지 않는다)
func spawn_clone(w: Unit, c: Vector2i, acted := true, plain := false) -> Unit:
	var k := Unit.new()
	k.ally = true
	k.kind = "clone"
	k.name = "털 분신"
	k.hp = maxi(1, w.max_hp / 6) + w.f("clone_hp")
	k.max_hp = k.hp
	k.atk = 0
	k.move = 2
	k.cell = c
	k.origin = c
	k.face = w.face
	k.owner = w.id
	k.tech = w.tech
	k.life = 2 + (1 if w.up("hair", 1) == "A" and not plain else 0)
	k.acted = acted
	k.seen = {c: true}
	add_unit(k)
	events.append({"e": "clone", "u": k.id, "at": c, "from": w.cell})
	return k


## 장대 내려꽂기가 at에 내리면 칠 칸들: hit(앞쪽 직선 4 · 긴 장대 6 · 넓은 장대 2×3줄) · over(넘으며 걷어차기면 뛰어넘은 칸)
func _slam_parts(u: Unit, at: Vector2i) -> Dictionary:
	var d := away(u.cell, at)
	var hit := []
	if u.up("slam", 1) == "B":
		for k in [0, -1, 1]:
			hit.append_array(lane(at, d, 2, k))
	else:
		hit = stretch_line(at, d, 6 if u.up("slam", 1) == "A" else 4)
	var over := []
	if u.up("slam", 2) == "A":
		for i in range(1, man(u.cell, at)):
			over.append(u.cell + d * i)
	return {"d": d, "hit": hit, "over": over}


## 장대가 맞힐 요괴(clone: 분신까지). 앞줄에 요괴가 있어야 쓸 수 있다
func _slam_foes(u: Unit, at: Vector2i, clone := true) -> Array:
	var p := _slam_parts(u, at)
	return foes_on(p.hit + p.over, at, clone)


## 장대 내려꽂기: 상하좌우 3칸 안 빈 칸에 뛰어내려 앞줄을 2 피해 + 기절(밀지 않는다). 착지 충격 · 불타는 장대 · 혼절
func _do_slam(a: Act, at: Vector2i) -> void:
	var u := a.u
	var p := _slam_parts(u, at)
	a.dir = p.d
	if u.up("slam", 3) == "B":
		a.stun_n = 2
	var over := foes_on(p.over, u.cell)
	events.append({"e": "strike", "u": u.id, "t": -1, "kind": "slam", "dir": p.d, "at": at})
	_leap(u, at)
	var es := foes_on(p.hit, at) + over
	for e in es:
		a.keep[e.id] = true
		_strike(a, e, 2)
		_stun(e, a.stun_n)
	if u.up("slam", 2) == "B":
		var ring1 := ring(at, 1).filter(func(c): return not p.hit.has(c))
		for e in foes_on(ring1, at):
			_push(e, away8(at, e.cell), 1, u, a)
	if u.up("slam", 3) == "A":
		for c in p.hit:
			_set_fire(c)


## 발구르기: 둘레 8칸(땅울림 5×5) 모두 기절, 피해·밀기 없음. 묵직한 발 2 피해 · 밀쳐내기 · 뛰어 찍기(먼저 뛴다) · 찍고 뛰기(구른 뒤 뛴다) · 혼절
func _do_stomp(a: Act, at: Vector2i) -> void:
	var u := a.u
	if u.up("stomp", 3) == "B":
		a.stun_n = 2
	events.append({"e": "strike", "u": u.id, "t": -1, "kind": "stomp", "dir": u.face, "at": u.cell})
	if u.up("stomp", 2) == "A" and at != u.cell:
		_leap(u, at)
	var R := 2 if u.up("stomp", 3) == "A" else 1
	var cells := []
	for r in range(1, R + 1):
		cells.append_array(ring(u.cell, r))
	var es := foes_on(cells, u.cell)
	for e in es:
		a.keep[e.id] = true
		if u.up("stomp", 1) == "A":
			_strike(a, e, 2)
		_stun(e, a.stun_n)
	if u.up("stomp", 1) == "B":
		for e in es:
			_push(e, away8(u.cell, e.cell), 1, u, a)
	if u.up("stomp", 2) == "B" and at != u.cell:
		if unit_at(at) == null:
			_leap(u, at)
		else:
			events.append({"e": "stay", "u": u.id})


func _vault_wall(c: Vector2i) -> bool:
	return not stand_ok(c) and not deep_at(c) and not drop_at(c)


## 첫 벽도 목표로 고를 수 있다. 구슬치기는 충돌 후 남은 거리만 다음 적에게 넘긴다.
func _do_vault(a: Act, at: Vector2i) -> void:
	var u := a.u
	var d := away(u.cell, at)
	var e := unit_at(u.cell - d)
	var k := man(u.cell, at)
	var quake := u.up("vault", 2) == "A" and (was_stunned(a, e) or e.frail > 0)
	if u.up("vault", 3) == "B":
		a.stun_n = 2
	a.keep[e.id] = true
	u.face = -d
	events.append({"e": "strike", "u": u.id, "t": e.id, "kind": "vault", "dir": -d, "at": e.cell})
	_strike(a, e, 2)
	var direct: Array = a.later.back()
	a.shoved[e.id] = true
	var first := u.cell + d
	var next := unit_at(first)
	if next != null or _vault_wall(first):
		_bump_pair(a, e, next, first, d)
	elif not _place(e, first):
		return
	var moving := e
	while moving.alive():
		if not a.bumped.has(moving.id):
			var left := k - man(u.cell, moving.cell)
			if left > 0:
				_push(moving, d, left, u, a)
			if not moving.alive() or deep_at(moving.cell):
				break
			if not a.bumped.has(moving.id):
				_collision(moving, null, u, a, moving.cell, true)
				break
			next = unit_at(moving.cell + d)
		if u.up("vault", 1) != "A" or next == null or next.ally or man(u.cell, next.cell) >= k:
			break
		moving = next
	if not a.crashed.has(e.id):
		return
	var land := e.cell
	if u.up("vault", 1) == "B" and man(u.cell, land) >= 4:
		direct[1] += 2
	a.stun_n = 1   # 대자로 뻗기는 던진 적과 직접 부딪힌 적까지
	if quake:
		for dd in D4:
			var other := unit_at(land + dd)
			if other != null and not other.ally and not a.crashed.has(other.id):
				_crash(other, u, a)
	elif u.up("vault", 2) == "B":
		_bleed(e, 3 if was_stunned(a, e) else 2, u)
	if u.up("vault", 3) == "A":
		for c in ring(land, 2):
			var other := unit_at(c)
			if other != null and not other.ally:
				_push(other, away8(c, land), 1, u, a, true)


## 그 자리에서 부딪힌다(움직이지 않고): mover t와 b(없으면 벽). 손오공 쪽이 일으킨 충돌
func _bump_pair(a: Act, t: Unit, b: Unit, at: Vector2i, d: Vector2i) -> void:
	a.bumped[t.id] = true
	if b != null and not b.ally:
		a.push_dir[b.id] = d
	_collision(t, b, a.u, a, at)


## 근두운으로 d쪽 n칸: {path: 날아간 칸들, land: 내릴 칸(마지막 빈 땅), ram: 처음 만난 요괴}. 나무·바위·판 끝·아군·분신 앞에서 멈춘다
func _fly_line(u: Unit, d: Vector2i, n: int) -> Dictionary:
	var path := []
	var land := u.cell
	var ram: Unit = null
	for i in range(1, n + 1):
		var c: Vector2i = u.cell + d * i
		if not on_board(c) or shot_blocked(c) or drop_at(c):
			break
		var o := unit_at(c)
		if o != null:
			if not o.ally:
				ram = o
			break
		path.append(c)
		if stand_ok(c):
			land = c
	return {"path": path, "land": land, "ram": ram}


## 근두운 박치기: 6칸까지 날아 처음 부딪힌 요괴 2 피해, 2칸 민다. 몰아붙이기(6칸 끝까지 함께) · 묵직한 +2 · 들이받아 기절 · 가속(날아온 칸 +1) · 혼절 · 충돌 강화 +2
func _do_ram(a: Act, d: Vector2i) -> void:
	var u := a.u
	a.dir = d
	var f := _fly_line(u, d, 6)
	var m: Unit = f.ram
	var flown := man(u.cell, f.land)
	u.face = d
	events.append({"e": "strike", "u": u.id, "t": m.id if m != null else -1, "kind": "ram", "dir": d, "at": m.cell if m != null else f.land})
	_leap(u, f.land, "fly")
	if m == null:
		return
	if u.up("ram", 3) == "A":
		a.stun_n = 2
	if u.up("ram", 3) == "B":
		a.impact = 2
	_strike(a, m, 2 + (2 if u.up("ram", 1) == "B" else 0) + (flown if u.up("ram", 2) == "B" else 0))
	var n := maxi(2, 6 - flown) if u.up("ram", 1) == "A" else 2
	var c0 := m.cell
	_push(m, d, n, u, a)
	if u.up("ram", 1) == "A":   # 민 만큼 뒤따라 날아간다(요괴 바로 뒤까지)
		var go := u.cell
		for i in man(c0, m.cell):
			var c := go + d
			if not free_at(c):
				break
			go = c
		_leap(u, go, "fly")
	if u.up("ram", 2) == "A" and m.alive() and not a.bumped.has(m.id):
		_stun(m, a.stun_n)


## 이리오너라(개편안 2): 네 줄 2~5칸의 요괴 e를 옷깃에 걸어 끌어온다. 코앞에 오면 박치기 2 피해 + 기절.
## 사이의 요괴에 막히면 그 앞에서 멎어 둘이 부딪힌다. 몰아오기(1A): 멎지 않고 함께 코앞까지, 앞놈이 박치기를 맞는다 ·
## 넋 빼기(1B): 박치기 맞은 요괴 취약 2턴 · 빼앗은 기운(2A): 박치기를 맞히면 기술만큼 회복 · 박살 내기(2B): 이미 기절해 있던 요괴 +3 ·
## 허수아비(3A): e가 떠난 칸에 털 분신 · 단숨에(3B, _end): 행동이 남는다
func _do_pull(a: Act, e: Unit) -> void:
	var u := a.u
	var d := away(u.cell, e.cell)
	var from := e.cell
	u.face = d
	events.append({"e": "strike", "u": u.id, "t": e.id, "kind": "pull", "dir": d, "at": e.cell})
	var front := e
	if u.up("pull", 1) == "A":
		front = _move_line(a, e, -d, man(u.cell, e.cell) - 1, true)
	else:
		_push(e, -d, man(u.cell, e.cell) - 1, u, a, true)
	if u.up("pull", 3) == "A" and e.cell != from and free_at(from):
		spawn_clone(u, from, true, true)
	if not front.alive() or man(u.cell, front.cell) != 1:
		return
	a.keep[front.id] = true
	_strike(a, front, 2 + (3 if u.up("pull", 2) == "B" and was_stunned(a, front) else 0))
	_stun(front, a.stun_n)
	if u.up("pull", 1) == "B":
		a.frail[front.id] = FRAIL_T
	if u.f("hook") and front.cell != from and free_at(u.cell - d):
		_place(front, u.cell - d)
	if u.up("pull", 2) == "A":   # 빼앗은 기운: 체력을 기술만큼
		_heal(u, _tech_of(u))


## 몰아오기와 몰아붙이기. 맨 앞의 요괴만 다음 충돌을 판정하고 나머지는 뒤따른다.
func _move_line(a: Act, front: Unit, d: Vector2i, n: int, pull: bool) -> Unit:
	var tail := []
	var end := front.cell + d * n
	while front.alive() and n > 0:
		_push(front, d, n, a.u, a, pull)
		if not front.alive():
			break
		var at := front.cell
		for t in tail:
			at -= d
			_drag(t, at)
			t.face = d if pull else -d
		if not a.bumped.has(front.id):
			break
		var other := unit_at(front.cell + d)
		if other == null or other.ally:
			break
		tail.push_front(front)
		front = other
		n = man(end, front.cell)
	return front


## t를 to까지 곧게 끌어 옮긴다(몰아오기의 뒤따르는 요괴: 부딪히지 않는다). 지나는 칸의 불바닥
func _drag(t: Unit, to: Vector2i) -> void:
	if not t.alive() or t.cell == to:
		return
	var f := t.cell
	var step := away(f, to)
	var path := []
	var c := f
	while c != to:
		c += step
		path.append(c)
	t.cell = to
	t.face = step   # 끌려오면 끈 쪽을 본다
	events.append({"e": "slide", "u": t.id, "from": f, "to": to})
	if act != null:
		act.shoved[t.id] = true
	for p in path:
		_enter(t, p, false)


## 여의봉 던지기: 네 줄 2~7칸 처음 보이는 요괴를 기절(피해·밀기 없음). 묵직한 봉 2 · 꽂히는 봉(뒤 칸 2턴 막기) · 튕겨 내기 1칸 · 봉 따라가기 · 혼절
func _do_throw(a: Act, e: Unit) -> void:
	var u := a.u
	var d := away(u.cell, e.cell)
	var at := e.cell
	if u.up("throw", 3) == "B":
		a.stun_n = 2
	a.keep[e.id] = true
	u.face = d
	events.append({"e": "strike", "u": u.id, "t": e.id, "kind": "throw", "dir": d, "at": at})
	if u.up("throw", 1) == "A":
		_strike(a, e, 2)
	_stun(e, a.stun_n)
	if u.up("throw", 1) == "B":
		var c := e.cell + d
		if free_at(c) and not deep_at(c):
			posts[c] = POST_T
			events.append({"e": "post", "at": c})
	if u.up("throw", 2) == "A":
		_push(e, d, 1, u, a)
	if u.up("throw", 2) == "B" and free_at(at - d):
		_leap(u, at - d, "fly")


## 몸 바꾸기: 바뀐 대상에게 먼저 효과를 적용한 뒤 도착지에서 변신한다.
func _do_swap(a: Act, o: Unit) -> void:
	var u := a.u
	var start := u.cell
	var dest := o.cell
	var drop := u.up("swap", 1) == "B"
	if u.up("swap", 3) == "A":
		u.swap_steps = maxi(0, move_of(u) - int(reach(u).get(start, 0)))
		u.origin = dest
	elif u.up("swap", 3) == "B":
		u.repeat_swap = -1 if u.repeat_swap == turn else turn + 1
	events.append({"e":"strike", "u":u.id, "t":o.id, "kind":"swap", "dir":u.face, "at":dest, "drop":drop})
	u.cell = dest
	o.cell = start
	events.append({"e":"swap", "u":u.id, "o":o.id, "from":start, "to":dest, "drop":drop})
	if not o.ally and u.f("shed") and not u.gear.has("shed"):
		u.gear.shed = true
		if u.poison > 0:
			_poison(o, u.poison)
		_burn(o, u.burn)
		u.poison = 0
		u.burn = 0
	_enter(o, start, false)
	_enter(u, dest, false)
	_pick_at(u, [dest])
	if o.ally:
		o.origin = start
	else:
		a.keep[o.id] = true
		_strike(a, o, 2)
		if not drop:
			_stun(o)
	if drop:
		if not o.ally:
			_crash(o, u, a, 1)
		for e in foes_on(ring(start, 1), start, false):
			_crash(e, u, a)
	_flush(a)
	if u.up("swap", 1) == "A" and o.alive():
		for e in foes_on(ring(start, 1), start, false):
			e.trick_target = o.id
			events.append({"e":"trick", "u":e.id, "t":o.id})
	if not u.alive():
		return
	match u.up("swap", 2):
		"A":
			var cells := ring(dest, 1).filter(func(c): return free_at(c))
			cells.sort_custom(func(x, y): return _nearer(x, y, dest))
			for i in mini(hair_need(u), cells.size()):
				spawn_clone(u, cells[i])
		"B":
			_do_rock(a)


## 바위 둔갑: 다음 아군 턴까지 피해·밀림·기절 없음, 친 요괴는 그 차례 끝에 튕겨 낸다(_rock_back). 굴러 내리기(둔갑하며 둘레 8칸 1칸씩)
func _do_rock(a: Act) -> void:
	var u := a.u
	if u.up("rock", 3) == "B":
		a.stun_n = 2
	events.append({"e": "strike", "u": u.id, "t": -1, "kind": "rock", "dir": u.face, "at": u.cell})
	if u.up("rock", 2) == "A":
		for e in foes_on(ring(u.cell, 1), u.cell):
			_push(e, away8(u.cell, e.cell), 1, u, a)
	u.rock = true
	events.append({"e": "rock", "u": u.id})


## 요괴 e가 손오공을 친 뒤: 바위 둔갑이면 튕겨 낸다(1칸, 동두철액이면 2. 가시 바위 2 피해 · 울리는 바위 기절 · 내장파열 · 혼절),
## 아니면 동두철액(붙어서 쳤으면 1칸). 손오공이 민 것으로 친다
func _bounce(e: Unit, w: Unit, rock: bool) -> void:
	if not e.alive() or not w.alive():
		return
	var a := Act.new()
	a.u = w
	a.id = "rock" if rock else "iron"
	act = a
	var n := 1
	if rock:
		n += 1 if w.has_pas("iron") else 0
		a.stun_n = 2 if w.up("rock", 3) == "B" else 1
		a.rupture = 2 if w.up("rock", 2) == "B" else 0
		if w.up("rock", 1) == "A":
			_wk_hit(a, e, 2)
	if e.alive():
		_push(e, away(w.cell, e.cell), n, w, a)
	_flush(a)
	_apply_weak(a)
	if rock and w.up("rock", 1) == "B" and e.alive() and not a.bumped.has(e.id):
		_stun(e, a.stun_n)
	act = null


## 여의봉 바늘: 일직선 4칸(깊이 찌르기 6)의 요괴 모두 출혈 +2(+3). 피해·밀기 없음. 꿰어 당기기(맨 끝 요괴를 앞까지) · 터뜨리기(쌓인 출혈만큼 바로) ·
## 찢어진 상처(다음 충돌 출혈 +2) · 급소 찌르기(기절한 요괴 두 배) · 꿰미(꿰뚫은 수만큼 +)
func _do_needle(a: Act, d: Vector2i) -> void:
	var u := a.u
	a.dir = d
	u.face = d
	var line := stretch_line(u.cell, d, 6 if u.up("needle", 1) == "B" else 4)
	var es := []
	for c in line:
		var o := unit_at(c)
		if o != null and not o.ally:
			es.append(o)
	events.append({"e": "strike", "u": u.id, "t": es[0].id if not es.is_empty() else -1, "kind": "needle", "dir": d, "len": line.size(), "at": line.back() if not line.is_empty() else u.cell})
	if es.is_empty():
		return
	var base := (3 if u.up("needle", 1) == "B" else 2) + (es.size() if u.up("needle", 3) == "B" else 0)
	var tech := _tech_of(u)
	for e in es:
		a.keep[e.id] = true
		if u.up("needle", 2) == "A" and e.bleed > 0:
			_wk_hit(a, e, e.bleed, true)   # 터뜨린 출혈은 방어를 무시한다
			if not e.alive():
				continue
		var n := base + tech - 1
		if u.up("needle", 3) == "A" and was_stunned(a, e):
			n *= 2
		_bleed(e, n)
		if u.up("needle", 2) == "B":
			e.torn = 2 + tech - 1
	if u.up("needle", 1) == "A":
		var far: Unit = es.back()
		var k := man(u.cell, far.cell) - 1
		if far.alive() and k > 0:
			_push(far, -d, k, u, a)


# 같은 거리의 자동 표적은 위, 왼쪽 순. 겨눔과 실제 행동이 같은 계산을 쓴다.
static func _nearer(p: Vector2i, q: Vector2i, at: Vector2i) -> bool:
	var dp := man(p, at)
	var dq := man(q, at)
	return dp < dq if dp != dq else (p.y < q.y if p.y != q.y else p.x < q.x)


func _neighbors(at: Vector2i, radius := 1) -> Array:
	var es := foes().filter(func(e): return e.cell != at and man(e.cell, at) <= radius)
	es.sort_custom(func(x, y): return _nearer(x.cell, y.cell, at))
	return es


func _fly_land(u: Unit, e: Unit) -> Vector2i:
	var back := e.cell - e.face
	if free_at(back):
		return back
	if u.up("fly", 1) == "B":
		var side := Vector2i(e.face.y, -e.face.x)
		var choices := [back + side, back - side].filter(free_at)
		choices.sort_custom(func(p, q): return _nearer(p, q, u.cell))
		if not choices.is_empty():
			return choices[0]
	return u.cell # 착지 불가


func _fly_home(u: Unit, start: Vector2i, decoy: Unit, how: String) -> void:
	if free_at(start):
		_leap(u, start, how)
	elif decoy != null and decoy.alive() and decoy.cell == start:
		var dest := u.cell
		decoy.cell = dest
		decoy.origin = dest
		u.cell = start
		events.append({"e":"swap", "u":u.id, "o":decoy.id, "from":dest, "to":start, "flight":how})
		_enter(decoy, dest, false)
		_enter(u, start, false)
		_pick_at(u, [start])


func _do_fly(a: Act, e: Unit) -> void:
	var u := a.u
	var start := u.cell
	var bleeding := e.bleed > 0
	_leap(u, _fly_land(u, e), "insect")
	u.face = away(u.cell, e.cell)
	events.append({"e":"strike", "kind":"fly", "u":u.id, "t":e.id, "at":e.cell, "dir":u.face})
	_strike(a, e, 2)
	a.keep[e.id] = true
	_flush(a)
	if bleeding and u.up("fly", 1) == "A":
		_heal(u, _tech_of(u) + 1)
	if was_stunned(a, e):
		_bleed(e, 2, u)
	var decoy: Unit
	if u.up("fly", 2) == "A":
		e.face = u.face
		a.weaken[e.id] = e
	elif u.up("fly", 2) == "B":
		decoy = spawn_clone(u, start, true, true)
	if u.up("fly", 3) == "A":
		for other in _neighbors(e.cell):
			if other.bleed > 0:
				_strike(a, other, 2)
				a.keep[other.id] = true
			_bleed(other, 2, u)
	elif u.up("fly", 3) == "B":
		_fly_home(u, start, decoy, "insect")


func _do_ride(a: Act, at: Vector2i) -> void:
	var u := a.u
	var start := u.cell
	_leap(u, at, "ride")
	var decoy: Unit
	if u.up("ride", 2) == "A":
		decoy = spawn_clone(u, start, true, true)
	if u.up("ride", 3) == "A":
		_gather_ring(a, at)
	var targets := foes_on(ring(at, 1), at, false) if u.up("ride", 1) == "A" else _neighbors(at)
	for e in targets:
		var heavy: bool = u.up("ride", 2) == "B" and (was_stunned(a, e) or e.weak > 0)
		_strike(a, e, 4 if heavy else 2)
		a.keep[e.id] = true
		a.weaken[e.id] = e
	_flush(a)
	if u.up("ride", 1) == "B" and man(start, at) >= 4:
		u.shield += 2
		events.append({"e":"shield", "u":u.id, "n":2})
	if u.up("ride", 3) == "B":
		_fly_home(u, start, decoy, "ride")


## 각 줄은 첫 벽에서 멈춘다. 시전 전 불바닥에서만 옆으로 번진다.
func _flame_area(u: Unit, d: Vector2i) -> Array:
	var tier := u.up("flame", 1)
	var length := 5 if tier == "A" else (2 if tier == "B" else 3)
	var side := Vector2i(-d.y, d.x)
	var cells := {}
	for offset in ([0, -1, 1] if tier == "B" else [0]):
		for i in range(1, length + 1):
			var c: Vector2i = u.cell + d * i + side * offset
			if not on_board(c) or shot_blocked(c):
				break
			cells[c] = true
	for c in cells.keys():
		if fire.has(c):
			for next in [c + side, c - side]:
				if on_board(next) and not shot_blocked(next) and los(u.cell, next):
					cells[next] = true
	return cells.keys()


func _do_flame(a: Act, d: Vector2i) -> void:
	var u := a.u
	u.face = d
	var cells := _flame_area(u, d)
	var duration := 3 if u.up("flame", 2) == "B" else 2
	var targets := []
	var seeds := []
	events.append({"e":"flame", "u":u.id, "at":u.cell + d, "cells":cells, "dir":d})
	for c in cells:
		if _set_fire(c, duration):
			seeds.append(c)
		var e := unit_at(c)
		if e == null or e.ally:
			continue
		targets.append(e)
		a.keep[e.id] = true
		var bonus := 0
		if u.up("flame", 1) == "A" and Vector2(e.cell - u.cell).dot(Vector2(d)) >= 4:
			bonus += 2
		if u.up("flame", 2) == "B" and e.burn > 0:
			bonus += 2
		if u.up("flame", 3) == "B":
			bonus += e.burn
		_strike(a, e, 1, bonus)
	_flush(a)
	for e in targets:
		_burn(e, 1, _tech_of(u))
	if u.up("flame", 2) == "A":
		targets.sort_custom(func(x, y): return man(x.cell, u.cell) > man(y.cell, u.cell))
		for e in targets:
			_push(e, d, 1, u, a)
	if u.up("flame", 3) == "A":
		wildfires.append({"cells":seeds, "duration":duration, "tech":_tech_of(u), "owner":u.id})


func _spread_flames() -> void:
	for wave in wildfires:
		var owner := by_id(wave.owner)
		for c in wave.cells:
			if not fire.has(c):
				continue
			for d in D4:
				var next: Vector2i = c + d
				if fire.has(next) or (owner != null and owner.cell == next):
					continue
				if not on_board(next) or shot_blocked(next) or not _set_fire(next, wave.duration):
					continue
				var e := unit_at(next)
				if e != null and not e.ally:
					_burn(e, 1, wave.tech)
	wildfires.clear()


func _gather_ring(a: Act, at: Vector2i) -> void:
	var outer := foes_on(ring(at, 2), at, false)
	outer.sort_custom(func(x, y): return _nearer(x.cell, y.cell, at))
	for e in outer:
		_push(e, away8(e.cell, at), 1, a.u, a, true)
	_flush(a)


# 좁은 골짜기의 축은 중심이 자기 칸이면 가로. 기본 바람은 축 없이 사각형으로 처리한다.
static func wind_axis(u: Unit, at: Vector2i) -> Vector2i:
	if u.up("wind", 1) != "B":
		return Vector2i.ZERO
	return Vector2i.RIGHT if at == u.cell else away(u.cell, at)


static func _wind_core(at: Vector2i, axis: Vector2i) -> Array:
	if axis == Vector2i.ZERO:
		return [at] + ring(at, 1)
	return [at - 2*axis, at - axis, at, at + axis, at + 2*axis]


func _wind_clone(at: Vector2i) -> Vector2i:
	if free_at(at):
		return at
	var spots := leap_cells(at, 1)
	var best := at
	var dist := 1 << 30
	for c in spots:
		for e in foes():
			if man(c, e.cell) < dist:
				dist = man(c, e.cell)
				best = c
	return best


func _do_wind(a: Act, at: Vector2i, repeat := false) -> void:
	var u := a.u
	var axis := wind_axis(u, at)
	var core := _wind_core(at, axis)
	if not repeat and u.up("wind", 3) == "A":
		var spot := _wind_clone(at)
		if free_at(spot):
			spawn_clone(u, spot, true, true)
	events.append({"e":"wind", "at":at, "axis":axis, "repeat":repeat})
	if axis == Vector2i.ZERO:
		_gather_ring(a, at)
	else:
		var side := Vector2i(axis.y, -axis.x)
		var lines := []
		for c in core:
			lines.append(c + side)
			lines.append(c - side)
		var outer := foes_on(lines, at, false)
		outer.sort_custom(func(x, y): return _nearer(x.cell, y.cell, at))
		for e in outer:
			_push(e, side if core.has(e.cell + side) else -side, 1, u, a, true)
		_flush(a)
	var inside := foes_on(core, at, false)
	inside.sort_custom(func(x, y): return _nearer(x.cell, y.cell, at))
	for e in inside:
		if not repeat:
			a.weaken[e.id] = e
		if u.up("wind", 2) == "B" and not _neighbors(e.cell).is_empty():
			if repeat:
				a.later.append([e, 2, false, false])
			else:
				_strike(a, e, 2)
				a.keep[e.id] = true
	_flush(a)
	if repeat:
		_apply_weak(a)
		return
	if u.up("wind", 3) == "B":
		for e in inside:
			if e.alive():
				_stun(e)
				break
	if u.up("wind", 1) == "A":
		winds.append({"at":at, "turn":turn + 1, "owner":u.id})


## 벼락 부르기: 5칸 안 칸에 먹구름(3×3, 키우기 5×5). 요괴 차례가 끝나면 벼락(_cloud_strike). 마른하늘에 날벼락이면 바로
func _do_cloud(a: Act, at: Vector2i) -> void:
	var u := a.u
	var c := {"at": at, "r": 2 if u.up("cloud", 1) == "A" else 1, "owner": u.id, "tech": _tech_of(u),
		"pull": u.up("cloud", 2) == "A", "frail": u.up("cloud", 2) == "B", "power": 6 if u.up("cloud", 3) == "A" else 4, "center": u.up("cloud", 1) == "B",
		"left": 2 if u.up("cloud", 3) == "B" else 1, "follow": -1}
	if u.up("cloud", 3) == "A":
		var o := unit_at(at)
		if o != null and not o.ally:
			c.follow = o.id
	events.append({"e": "strike", "u": u.id, "t": -1, "kind": "cloud", "dir": u.face, "at": at})
	events.append({"e": "cloud", "at": at, "r": c.r})
	if c.center:
		_cloud_strike(c, a)
		c.left -= 1
	if c.left > 0:
		clouds.append(c)


## 먹구름 c에 벼락: 휘몰아치는 구름(바깥 한 바퀴 요괴를 1칸 안으로) → 가운데 4(천벌 6) 피해와 둘레 8칸 2 피해 → 범위 요괴 감전(날벼락이면 가운데만, 젖은 요괴를 타고 번진다)
## → 뇌진탕(감전된 요괴 취약 2턴) → 물 칸이면 이어진 물 위 유닛 모두 감전, 중심 3×3의 마른 칸은 3턴 불바닥과 화상 +1. 아군은 직접 맞지 않는다
func _cloud_strike(c: Dictionary, a0: Act = null) -> void:
	var w := by_id(int(c.owner))
	var a := a0
	if a == null:
		a = Act.new()
		a.u = w
		a.id = "cloud"
		act = a
	var fo := by_id(int(c.follow))
	if fo != null and fo.alive():
		c.at = fo.cell
	var ctr: Vector2i = c.at
	var r: int = c.r
	events.append({"e": "bolt", "at": ctr, "r": r})
	if c.pull:
		var outer := foes_on(ring(ctr, r + 1), ctr, false)
		outer.reverse()
		for e in outer:
			_push(e, -away8(ctr, e.cell), 1, w, a)
		_flush(a)
	var mid := unit_at(ctr)
	if mid != null and not mid.ally:
		_wk_hit(a, mid, int(c.power))
	# 즉시 낙뢰도 둘레에 피해를 준다. 먹구름 키우기는 감전 범위만 넓힌다.
	for e in foes_on(ring(ctr, 1), ctr, false):
		_wk_hit(a, e, 2)
	var es := []
	if c.center:
		if mid != null and not mid.ally and mid.alive():
			es.append(mid)
	else:
		for e in foes():
			if cheb(e.cell, ctr) <= r:
				es.append(e)
	var shocked := {}
	for e in es:
		_shock(e, shocked)
	var cells := [ctr]
	for k in range(1, r + 1):
		cells.append_array(ring(ctr, k))
	var zapped := {}
	for p in cells:
		if not on_board(p):
			continue
		if water_at(p):
			if not zapped.has(p):
				_zap_water(p, zapped, shocked)
		elif cheb(p, ctr) <= 1:
			_set_fire(p)
			var target := unit_at(p)
			if fire.has(p) and target != null and not target.ally:
				_burn(target, 1, int(c.tech))
	if c.frail:
		for id in shocked:
			_frail(by_id(id), FRAIL_T)
	if a0 == null:
		_flush(a)
		act = null


## 감전(기절과 같다): 젖은 요괴면 상하좌우로 이어진 젖은 요괴에게 번진다
func _shock(e: Unit, shocked: Dictionary) -> void:
	var q := [e]
	while not q.is_empty():
		var v: Unit = q.pop_front()
		if shocked.has(v.id):
			continue
		shocked[v.id] = true
		_stun(v, 1, "shock")
		if v.wet <= 0:
			continue
		for d in D4:
			var o := unit_at(v.cell + d)
			if o != null and not o.ally and o.wet > 0 and not shocked.has(o.id):
				q.append(o)


## 벼락이 물에 닿으면: 이어진 물(상하좌우) 위의 유닛 모두(아군도) 감전
func _zap_water(p: Vector2i, zapped: Dictionary, shocked: Dictionary) -> void:
	var q := [p]
	zapped[p] = true
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		var o := unit_at(c)
		if o != null:
			_stun(o, 1, "shock")
			if not o.ally:
				shocked[o.id] = true
		for d in D4:
			var n: Vector2i = c + d
			if not zapped.has(n) and water_at(n):
				zapped[n] = true
				q.append(n)


## 요괴마다 [살았나, 기절했나](아군 행동 앞뒤를 견준다)
func _foe_state() -> Dictionary:
	var out := {}
	for e in units:
		if not e.ally:
			out[e.id] = [e.alive(), e.stunned()]
	return out


## 아군 행동 뒤 장비 효과: 쓰러뜨린 수만큼 회복(kill)·첫 처치 쿨타임(kill_cd), 처음 기절시킨 요괴는 한 턴 더(deep), 둘 이상 기절이면 회복(two_stun)
func _after_hit(u: Unit, before: Dictionary) -> void:
	var kills := 0
	var stuns := []
	for e in units:
		if e.ally or not before.has(e.id):
			continue
		var b: Array = before[e.id]
		if b[0] and not e.alive():
			kills += 1
		elif e.alive() and e.stunned() and not b[1]:
			stuns.append(e)
	if kills > 0:
		if u.f("kill_move"):
			u.gear.kill_move = turn + 1
		_guard(u, u.f("kill_guard"))
		if not u.killed and u.f("kill_cd") > 0:
			_hasten(u, u.f("kill_cd"))
		u.killed = true
		if u.f("kill") > 0:   # 쓰러뜨린 수를 세어 한 번에: 하나면 체력 기술, 하나 더마다 +1
			_heal(u, _tech_of(u) + kills * u.f("kill") - 1)
	if not stuns.is_empty():
		if u.f("stun_move"):
			u.gear.stun_move = turn + 1
		_guard(u, u.f("stun_guard"))
		if not u.stunned_one and u.f("deep") > 0:
			stuns[0].stun += u.f("deep")
		u.stunned_one = true
		if stuns.size() >= 2 and u.f("two_stun") > 0:   # 체력 기술+1(줄의 2가 기술+1)
			_heal(u, _tech_of(u) + u.f("two_stun") - 1)


func _guard(u: Unit, amount: int) -> void:
	if amount > 0 and u.alive():
		u.shield += amount
		events.append({"e":"shield", "u":u.id, "n":amount})


## 동률이면 고유 기술, 그 뒤에는 먼저 사용한 기술을 우선한다.
func _hasten(u: Unit, amount: int) -> void:
	var best := Skills.SIG
	var left := u.cool
	for id in u.cds:
		if u.cds[id] > left:
			left = u.cds[id]
			best = id
	if left <= 0:
		return
	_reduce_cd(u, best, amount)


func _reduce_cd(u: Unit, skill: String, amount: int) -> void:
	if skill == Skills.SIG:
		u.cool = maxi(0, u.cool - amount)
	else:
		u.cds[skill] = maxi(0, u.cds[skill] - amount)


func _gear_turn(u: Unit) -> void:
	if u.hp * 2 <= u.max_hp:
		_guard(u, u.f("low_guard"))
	if turn % 2 == 0:
		_guard(u, u.f("round_guard"))
	if fire.has(u.cell) and u.f("lotus"):
		_heal(u, 2)
	if u.f("cloud_step") and allies().any(func(k): return k.owner == u.id and k.is_clone() and man(k.cell, u.cell) == 1):
		u.gear.cloud_step = turn


func _clone_gone(k: Unit, expired := false) -> void:
	var u := by_id(k.owner)
	if u == null or not u.alive():
		return
	if u.f("clone_cd"):
		var cooling := u.cds.keys().filter(func(id): return u.cds[id] > 0)
		if u.cool > 0:
			cooling.append(Skills.SIG)
		if not cooling.is_empty():
			var skill: String = cooling[rng.randi_range(0, cooling.size() - 1)]
			_reduce_cd(u, skill, u.f("clone_cd"))
	_guard(u, u.f("clone_guard"))
	if u.f("stone_clone") and free_at(k.cell) and not ground.has(k.cell):
		stones[k.cell] = turn if expired else turn + 1


## 체력 n 회복(최대 체력까지). 전투 중 스킬·패시브·장비 회복은 n을 기술로 적어 넘긴다(체력 1이면 기술, 2면 기술+1).
## 한 행동 뒤 수를 세어 한 번에 채우는 회복(기세·쓰러뜨리면)은 합계에 기술을 한 번만 넣는다(공용 규칙)
func _heal(u: Unit, n: int) -> void:
	var g := mini(n, u.max_hp - u.hp)
	if g <= 0 or not u.alive():
		return
	u.hp += g
	events.append({"e": "heal", "u": u.id, "n": g})


## 대기: 행동 없이 이 아군의 차례를 끝낸다(치고 빠지기로 더 걷는 중이면 그것도 끝)
func wait(u: Unit) -> bool:
	if phase != "player" or u.acted:
		return false
	events.clear()
	_guard(u, u.f("wait_guard"))
	if u.f("wait_push"):
		u.gear.wait_push = turn + 1
	if u.f("wait_cd"):
		_hasten(u, u.f("wait_cd"))
	if not u.gear.has("waited"):
		u.gear.waited = true
		_heal(u, u.f("wait_heal"))
		if u.f("cleanse"):
			u.poison = 0
			u.bleed = 0
			u.burn = 0
	u.extra = 0
	_act_done(u)
	return true


## 치고 빠지기는 처치 뒤 2칸 더 걷기만 허용한다.
func _act_done(u: Unit, hitrun := false) -> void:
	u.origin = u.cell
	u.seen = {u.cell: true}
	if hitrun:
		u.acted = false
		u.extra = 2
		events.append({"e": "hitrun", "u": u.id})
	else:
		_wet_tick(u)
		u.acted = true
		u.extra = 0
	_check_end()


## 이번 아군 차례에 아직 할 것이 남은 아군이 있나(분신 포함. 없으면 요괴 차례로)
func allies_left() -> bool:
	for a in allies():
		if not a.acted:
			return true
	return false


# ---------- 밀기·충돌·피해 ----------
## t를 d쪽(대각선도 된다)으로 n칸. 막히면 거기서 멈추고 부딪힌다(둘 다 충돌 피해와 기절, 부딪힌 요괴는 밀리지 않는다).
## 손오공 쪽이 밀다 손오공에게 막히면 그냥 멈춘다(분신에는 부딪힌다). 깊은 물이면 빠져 그 칸에 멈추고(sink, 젖음), 낭떠러지면 떨어져 쓰러진다.
## 지나는 칸마다 불바닥. 아군이 민 충돌 피해는 a.later에 모아 둔다. pull: 끌어오기(끈 쪽을 보고, 나가떨어지기 없음)
## 손오공 쪽이 밀면: 팔괘로 단련(불바닥 위에서 밀리기 시작하면 화상 +2), 나가떨어지기(행동 전부터 기절해 있던 요괴는 4칸), 날려 보내기 표시.
## 손오공은 낭떠러지로 떨어지면 _fall_back: 밀리기 전 칸에 다시 서고 체력 절반을 잃는다
func _push(t: Unit, d: Vector2i, n: int, src: Unit, a: Act = null, pull := false) -> void:
	if t == null or not t.alive() or n <= 0 or t.rock or d == Vector2i.ZERO:
		return
	var wk := src != null and src.ally
	if a != null and wk:
		a.shoved[t.id] = true
	if wk and not t.ally:
		if not pull and src.gear.get("wait_push", -1) == turn:
			n += 1
			src.gear.erase("wait_push")
		if fire.has(t.cell) and _wk_pas(src, "furnace"):
			_burn(t, 2, _tech_of(src))
		if not pull and n < 4 and t.stunned() and _wk_pas(src, "slump") and (a == null or not a.newstun.has(t.id)):
			n = 4
		if a != null:
			a.push_dir[t.id] = d
	var start := t.cell
	var hit_u: Unit = null
	var hit_wall := false
	var sank := false
	var fell := false
	var path := []
	for i in n:
		var nx := t.cell + d
		var b := unit_at(nx)
		if b != null:
			if not (wk and b.ally and not b.is_clone()):
				hit_u = b
			break
		if drop_at(nx):
			t.cell = nx
			fell = true
			break
		if deep_at(nx):
			t.cell = nx
			sank = not deep_at(start)   # 이미 물속이면 한 칸 옮겨 멈추기만
			t.wet = WET
			t.burn = 0
			break
		if not stand_ok(nx):
			hit_wall = true
			break
		t.cell = nx
		path.append(nx)
	if t.cell != start:
		events.append({"e": "slide", "u": t.id, "from": start, "to": t.cell})
		if t.ally and not fell and not sank:
			_pick_at(t, [t.cell])
	if not t.ally:
		t.face = d if pull else -d   # 밀리면 민 쪽을, 끌려오면 끈 쪽을 본다
	if fell:
		if t.ally and not t.is_clone():
			_fall_back(t, start, d)
			return
		events.append({"e": "fall", "u": t.id, "at": t.cell, "dir": d})
		t.hp = 0
		events.append({"e": "die", "u": t.id})
		_drop_loot(t)
		return
	if sank:
		events.append({"e": "sink", "u": t.id, "at": t.cell})
	for c in path:
		_enter(t, c, false)
	if wk and not t.ally and t.cell != start:
		if pull and src.f("drag_cut"):
			_bleed(t, src.f("drag_cut"))
		elif not pull and src.f("far_push") and cheb(start, t.cell) >= 3:
			_hit(t, src.f("far_push"), false)
	if hit_wall or hit_u != null:
		if a != null:
			a.bumped[t.id] = true
			if wk and hit_u != null and not hit_u.ally:
				a.push_dir[hit_u.id] = d
		_collision(t, hit_u, src, a, t.cell + d)
		if hit_wall and wk and not t.ally:
			if src.f("wall_cut"):
				_bleed(t, src.f("wall_cut"))
			if a != null and a.id == "poke" and src.f("crack"):
				for e in _neighbors(t.cell):
					_hit(e, 2, false)
			if a != null and a.id == Skills.SIG and src.f("rebound") and t.alive():
				var from := t.cell
				for i in 2:
					if not free_at(t.cell - d):
						break
					t.cell -= d
					_enter(t, t.cell, false)
				if t.cell != from:
					events.append({"e":"slide", "u":t.id, "from":from, "to":t.cell})


func _collision(t: Unit, other: Unit, src: Unit, a: Act, at: Vector2i, slam := false) -> void:
	var damage := bump_of(src) + (a.impact if a != null else 0)
	var ev := {"e":"bump", "u":t.id, "o":other.id if other != null else -1, "at":at, "n":damage}
	if slam:
		ev.slam = true
	events.append(ev)
	_crash(t, src, a)
	if other == null:
		return
	_crash(other, src, a)
	_tangle(a, t, other)
	if src != null and src.ally and not t.ally and not other.ally:
		if src.f("claw"):
			_bleed(t, 1)
			_bleed(other, 1)
		_heal(src, src.f("pair_heal"))
		if src.f("echo") and not src.gear.has("echo"):
			src.gear.echo = true
			for e in _neighbors(at):
				if e != t and e != other:
					_stun(e)
	if a != null and a.id == "wind" and a.u.up("wind", 2) == "A" and not t.ally and not other.ally:
		for e in [t, other]:
			if not a.rup_done.has(e.id):
				a.rup_done[e.id] = true
				_bleed(e, 2, src)


## 오공이 요괴 둘을 부딪히게 했을 때만. 이번에 건 약화가 같은 타격에 적용되지 않게 정산을 미룬다.
func _tangle(a: Act, t: Unit, other: Unit) -> void:
	if a != null and not t.ally and not other.ally and a.u.kind == "wukong" and a.u.has_pas("tangle"):
		a.weaken[t.id] = t
		a.weaken[other.id] = other


func _apply_weak(a: Act) -> void:
	for e in a.weaken.values():
		if e.alive():
			e.weak = maxi(e.weak, 2)
			events.append({"e": "weak", "u": e.id, "n": e.weak})


## 손오공이 낭떠러지로 떨어졌다: 밀리기 전 칸 c에 다시 서고(fall의 rise) 지금 체력의 절반을 잃는다(쓰러지지는 않는다)
func _fall_back(t: Unit, c: Vector2i, d: Vector2i) -> void:
	events.append({"e": "fall", "u": t.id, "at": t.cell, "dir": d, "rise": c})
	t.cell = c
	var k := events.size()
	_hit(t, fall_loss(t.hp), false)
	if events.size() > k and events[k].e == "dmg":
		events[k]["fall"] = true   # 화면은 이 피해를 손오공이 다시 내려선 뒤에 보인다(치는 순간이 아니라)


## 낭떠러지로 떨어진 손오공이 잃을 체력: 지금 체력의 절반(올림). 1은 남는다
static func fall_loss(hp: int) -> int:
	return mini((hp + 1) / 2, hp - 1)


## 부딪힘: 충돌 피해(민 쪽의 기술 + 장비 bump + 충돌 강화)와 기절(혼절시키기면 2턴). 아군이 민 요괴의 피해는 모아 둔다.
## 여의봉술로 일으킨 충돌에는 오공과 털 분신이 피해나 기절을 받지 않는다.
func _crash(v: Unit, src: Unit, a: Act = null, bonus := 0) -> void:
	var repeated := a.crashed.has(v.id) if a != null else foe_shattered
	if a != null:
		if v.ally and a.id in [Skills.SIG, "vault", "swing", "flurry", "pull", "wind", "ride", "flame"]:
			return
		a.crashed[v.id] = true
	if v.elite and v.kind == "rock" and not repeated:
		if a == null:
			foe_shattered = true
		signal_trait(v)
		for other in units:
			if other != v and other.alive() and cheb(v.cell, other.cell) == 1:
				_hit(other, 1, false)
	var n := bump_of(src) + (a.impact if a != null else 0) + (0 if v.ally else bonus)
	if a != null and src != null and src.ally and not v.ally:
		a.later.append([v, n, false, true])
	else:
		_hit(v, n, false, true)
	if not v.ally:
		_stun(v, a.stun_n if a != null else 1)
	if not v.ally and v.alive() and src != null and src.ally:
		if a != null and a.rupture > 0 and not a.rup_done.has(v.id):
			a.rup_done[v.id] = true
			_bleed(v, a.rupture, src)
		if v.torn > 0:
			var k := v.torn
			v.torn = 0
			_bleed(v, k, src)


## src가 밀어 부딪힐 때 충돌 피해 = 민 쪽의 기술(+ 아군은 장비 bump, 분신은 주인 것). 민 쪽이 없으면 1
func bump_of(src: Unit) -> int:
	if src == null:
		return 1
	var w := by_id(src.owner) if src.is_clone() else src
	if w == null:
		w = src
	return maxi(1, w.tech) + (w.f("bump") if w.ally else 0)


## 날려 보내기: 손오공 쪽이 민 요괴가 이 행동에서 쓰러지면 밀리던 쪽으로 4칸 안에서 처음 닿는 요괴와 부딪힌다(충돌 피해 + 기절).
## 나무·바위·판 끝이면 그냥 멈춘다. 몸은 마지막 빈 칸에
func _launch(a: Act, c: Unit, d: Vector2i) -> void:
	var at := c.cell
	var hit: Unit = null
	for i in 4:
		var nx := at + d
		var b := unit_at(nx)
		if b != null:
			if not b.ally and not a.corpse_hit.has(b.id):
				hit = b
			break
		if not stand_ok(nx) or drop_at(nx) or deep_at(nx):
			break
		at = nx
	events.append({"e": "launch", "u": c.id, "from": c.cell, "to": at, "o": hit.id if hit != null else -1})
	c.cell = at
	if hit != null:
		a.corpse_hit[hit.id] = true
		a.push_dir[hit.id] = d
		events.append({"e": "bump", "u": c.id, "o": hit.id, "at": at + d, "n": bump_of(a.u) + a.impact})
		_hit(hit, bump_of(a.u) + a.impact, false, true)
		_stun(hit, a.stun_n)


## crash: 충돌 피해(화면은 따로 숫자를 띄우지 않고 '부딪힘! n'으로 보인다). dot: 차례 시작 피해(burn · bleed)
## 바위 둔갑한 손오공은 피해를 받지 않는다. 요괴의 방어는 충돌·화상·출혈(pierce: 터뜨린 출혈) 말고 맞는 피해를 줄인다(최소 1)
func _hit(t: Unit, n: int, back: bool, crash := false, dot := "", pierce := false) -> void:
	if not t.alive() or n <= 0 or t.rock:
		return
	if not t.ally and t.def > 0 and not crash and dot == "" and not pierce:
		n = maxi(1, n - t.def)
	if t.frail > 0 and not t.ally and dot == "":   # 취약(화상·출혈은 _dot_tick이 합쳐서 한 번)
		n = frail_dmg(n)
	if t.shield > 0:
		var saved := mini(n, t.shield)
		t.shield -= saved
		n -= saved
		events.append({"e":"shield", "u":t.id, "n":-saved})
		if n == 0:
			return
	if n >= t.hp and t.f("last") > 0 and not t.lasted:   # 장비: 전투마다 한 번 쓰러질 피해를 체력 1로 버틴다
		t.lasted = true
		n = t.hp - 1
		events.append({"e": "endure", "u": t.id})
		if n <= 0:
			return
	var turn_wind := t.kind == "black_bear" and t.hp > WIND_PHASE_HP and t.hp - n <= WIND_PHASE_HP
	t.hp = maxi(0, t.hp - n)
	if turn_wind and t.alive():
		t.ab_cd = 0  # 전환 시 바람만 준비한다. 기절과 행동 순서는 유지한다.
		events.append({"e":"gust", "u":t.id})
	events.append({"e": "dmg", "u": t.id, "n": n, "back": back, "crash": crash, "dot": dot})
	if t.hp == 0 and t.ally and not t.is_clone() and inventory.get("revive", 0) > 0:
		Items.spend(inventory, "revive")
		t.hp = mini(5, t.max_hp)
		events.append({"e":"item", "u":t.id, "key":"revive"})
		events.append({"e":"heal", "u":t.id, "n":t.hp})
	if t.alive():
		_set_chase(t, 0)   # 피해를 받으면 추격이 모두 사라진다
	if not t.alive():
		if act != null and not t.ally and dot == "" and act.push_dir.has(t.id) and _wk_pas(act.u, "launch"):
			_launch(act, t, act.push_dir[t.id])
		events.append({"e": "die", "u": t.id})
		_drop_loot(t)


## 이번 턴에 추격이 쌓일 수 있는 데까지(CHASE_AT: 2턴에 1, 4턴에 2)
func chase_cap() -> int:
	var n := 0
	for t in CHASE_AT:
		if turn >= int(t):
			n += 1
	return n


## 추격을 n으로(바뀌면 'chase' 이벤트: 화면이 발밑 표시를 그때 바꾼다)
func _set_chase(u: Unit, n: int) -> void:
	if u.chase == n:
		return
	u.chase = n
	events.append({"e": "chase", "u": u.id, "n": n})


## 기절(n = 쉬는 자기 차례 수, 혼절이면 2). how: stun · shock(감전, 기절과 같다). 바위 둔갑한 손오공은 기절하지 않는다
func _stun(u: Unit, n := 1, how := "stun") -> void:
	if not u.alive() or u.rock:
		return
	if u.ally:
		if u.imm > 0:
			return
		u.stun = maxi(u.stun, n)
	else:
		if u.stunned():
			return   # 이미 기절해 있으면 늘지 않는다
		u.stun = n
		u.gear.shocked = how == "shock"
	if act != null:
		act.newstun[u.id] = true
	events.append({"e": "stun", "u": u.id, "n": n, "how": how})


## 출혈 +n(아군이 걸면 기술-1만큼 더: src). 독과 같은 효과
func _bleed(u: Unit, n: int, src: Unit = null) -> void:
	if not u.alive() or n <= 0 or u.rock:
		return
	if src != null and src.ally:
		n += maxi(0, src.tech - 1)
	u.bleed += n
	events.append({"e": "bleed", "u": u.id, "n": n})


## 화상 +n(아군이 걸면 기술-1만큼 더). 젖어 있으면 걸리지 않고 젖음만 마른다. 팔괘로 단련이면 걸리지 않는다
func _burn(u: Unit, n: int, src_tech := 1, step = null) -> void:
	if not u.alive() or n <= 0 or u.rock or u.has_pas("furnace"):
		return
	if u.wet > 0:
		u.wet = 0
		events.append({"e": "dry", "u": u.id, "step": step})
		return
	n += maxi(0, src_tech - 1)
	if u.f("cinder") and not u.gear.has("cinder"):
		u.gear.cinder = true
		u.burn = 0
		_guard(u, 4)
		return
	u.burn += n
	events.append({"e": "burn", "u": u.id, "n": n, "step": step, "total": u.burn})


## 차례가 시작될 때: 화상 · 출혈 차례로 쌓인 만큼 피해, 1씩 준다. 살아 있으면 true
func _dot_tick(u: Unit) -> bool:
	var ks := ["burn", "bleed", "poison"].filter(func(k): return int(u.get(k)) > 0)
	var extra := 0   # 취약: 함께 터지는 양을 합쳐 25% 늘리고(올림), 늘어난 몫은 마지막 것에 얹는다
	if u.frail > 0 and not u.ally and not ks.is_empty():
		var tot := 0
		for k in ks:
			tot += int(u.get(k))
		extra = frail_dmg(tot) - tot
	for i in ks.size():
		var k: String = ks[i]
		var n: int = u.get(k)
		if n > 0 and u.alive():
			u.set(k, n - 1)
			_hit(u, n + (extra if i == ks.size() - 1 else 0), false, false, k)
	return u.alive()


## 취약일 때 받는 피해: 25% 증가, 올림(1→2, 2→3, 4→5, 6→8)
static func frail_dmg(n: int) -> int:
	return (n * 5 + 3) / 4


## 취약 n턴(요괴만, 다시 걸면 긴 쪽)
func _frail(u: Unit, n: int) -> void:
	if not u.alive() or u.ally or n <= 0:
		return
	u.frail = maxi(u.frail, n)
	events.append({"e": "frail", "u": u.id, "n": n})


## 요괴 자기 차례가 끝날 때(기절해 쉰 차례도) 취약·약화 -1
func _debuff_tick(u: Unit) -> void:
	if u.weak > 0:
		u.weak -= 1
		if u.weak == 0:
			events.append({"e": "weak_out", "u": u.id})
	if u.frail > 0:
		u.frail -= 1
		if u.frail == 0:
			events.append({"e": "frail_out", "u": u.id})


## u가 c에 들어왔다(걸어서면 walk: 이번 차례에 들어갔던 칸은 다시 받지 않는다). 불바닥이면 화상
func _enter(u: Unit, c: Vector2i, walk: bool) -> void:
	if walk:
		if u.seen.has(c):
			return
		u.seen[c] = true
	if u.feat == "swim" and deep_at(c):
		u.wet = WET
		u.burn = 0
	if fire.has(c) and fire[c].get("owner", -1) != u.id and u.feat != "greed" and u.f("fire_walk") == 0:
		_burn(u, FIRE_BURN, 1, c)


## 불바닥을 깐다(물·깊은 물·설 수 없는 칸에는 붙지 않는다). 같은 칸이면 남은 턴을 갱신한다
func _set_fire(c: Vector2i, duration := FIRE_T, owner := -1) -> bool:
	if water_at(c) or ice.has(c) or not map.fight_stand(c):
		return false
	fire[c] = {"t": maxi(duration, fire[c].t if fire.has(c) else 0), "owner":owner}
	events.append({"e": "fire", "at": c})
	return true


## 차례 끝 젖음: 깊은 물에서 시작했거나 지금 깊은 물이면 다시 WET, 아니면 하나 준다
func _wet_tick(u: Unit) -> void:
	if u.soak or in_deep(u):
		u.wet = WET
	elif u.wet > 0:
		u.wet -= 1
	u.soak = false


## 깊은 물의 요괴가 옮길 칸: 지금 칸과 둘레 한 칸 가운데 물 밖 땅을 먼저, 그 가운데 가장 가까운 아군에게 가까운 칸
func _swim_to(e: Unit) -> Vector2i:
	var best := e.cell
	var bs := 1e9
	for c in [e.cell] + swim_cells(e, e.cell):
		var dd := 999
		for a in allies():
			dd = mini(dd, man(a.cell, c))
		var sc: float = dd + (3.0 if deep_at(c) else 0.0)   # 물 밖으로 나오는 것을 먼저(붙어 있어도 물속에서는 못 친다)
		if sc < bs:
			bs = sc
			best = c
	return best


## 요괴가 쓰러졌다: 지닌 장비를 그 칸에 떨어뜨린다. 마지막 요괴였으면 last_drop(첫 승리 재료)도 그 곁에
func _drop_loot(t: Unit) -> void:
	if t.is_clone():
		_clone_gone(t)
	if t.kind == "ember":
		_set_fire(t.cell)
	if loot_of.has(t.id):
		var it: Dictionary = loot_of[t.id]
		loot_of.erase(t.id)
		_drop_at(t, it)
	if not t.ally and not last_drop.is_empty() and foes().is_empty():
		var md := last_drop
		last_drop = {}
		_drop_at(t, md)


func _drop_at(t: Unit, it: Dictionary) -> void:
	var at := loot_cell(t.cell)
	ground[at] = it
	events.append({"e": "loot", "u": t.id, "at": at})
	var a := unit_at(at)
	if a != null and a.ally:
		_pick_at(a, [at])


## 장비가 떨어질 칸: 쓰러진 칸이 설 수 있는 빈 땅(장비가 없는)이면 거기, 아니면(낭떠러지·깊은 물·이미 장비) 가장 가까운 그런 칸.
## 유닛이 없는 칸을 먼저 고른다
func loot_cell(c: Vector2i) -> Vector2i:
	var ok := func(p: Vector2i, free: bool) -> bool:
		return stand_ok(p) and (not ice.has(p) or map.fight_stand(p)) and not deep_at(p) and not drop_at(p) and not ground.has(p) and (not free or unit_at(p) == null)
	for free in [true, false]:
		if ok.call(c, free):
			return c
		for r in range(1, 8):
			var ring := []
			for dy in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if absi(dx) + absi(dy) == r:
						ring.append(c + Vector2i(dx, dy))
			for p in ring:
				if ok.call(p, free):
					return p
	return c


## 아군이 cells를 밟았다: 떨어진 장비가 있으면 줍는다(주머니 남은 칸만큼. 재료는 재료 주머니라 늘 줍는다)
func _pick_at(u: Unit, cells: Array) -> void:
	for c in cells:
		var mat: bool = ground.has(c) and ground[c].has("mat")
		if ground.has(c) and (mat or bag_free > 0):
			var it: Dictionary = ground[c]
			ground.erase(c)
			if not mat:
				bag_free -= 1
			picked.append({"it": it, "at": c})
			events.append({"e": "pick", "u": u.id, "at": c})


func _check_end() -> void:
	if not hero().alive():
		phase = "lost"
	elif foes().is_empty() or units.any(func(u): return u.kind in BOSSES and not u.alive()):
		phase = "won"


# ---------- 요괴 차례 ----------
## 아군 차례를 끝내고 요괴들이 차례로 움직이고 친다 → 새 라운드. 일어난 일은 events에
func end_player_turn() -> void:
	if phase != "player":
		return
	events.clear()
	phase = "foe"
	for c in stones.keys():
		if stones[c] <= turn:
			stones.erase(c)
	for e in units.duplicate():
		if e.ally or not e.alive():
			continue
		foe_shattered = false
		e.seen = {e.cell: true}
		if not _dot_tick(e):   # 화상·출혈로 쓰러졌다
			_check_end()
			if phase != "foe":
				return
			continue
		# 탐욕의 불길은 차례 시작 피해를 견디면 기절해 있어도 회복한다.
		if e.feat == "greed" and fire.has(e.cell):
			_heal(e, 2)
		e.soak = water_bound(e)
		if e.stun > 0:
			e.stun -= 1
			if e.stun == 0:
				e.hold = 1
			events.append({"e": "skip", "u": e.id})
			_wet_tick(e)
			_debuff_tick(e)
			_ab_tick(e)
			continue
		if e.hold > 0:
			e.hold = 0
			e.gear.erase("shocked")
			events.append({"e": "wake", "u": e.id})
		if e.soak:   # 깊은 물: 행동 없이 한 칸만(물 밖 땅 쪽, 아군에게 가까운 칸)
			var to := _swim_to(e)
			if to != e.cell:
				e.face = to - e.cell
				events.append({"e": "move", "u": e.id, "path": [e.cell, to]})
				e.cell = to
			_wet_tick(e)
			_debuff_tick(e)
			_ab_tick(e)
			continue
		var plan := plan_of(e)
		var ab := {} if plan.get("tricked", false) else ability_plan(e)
		if not ab.is_empty() and e.kind not in BOSSES and float(ab.v) <= _plan_val(e, plan):
			ab = {}
		var tg: Unit = null
		var struck := false
		var adj := false
		if not ab.is_empty():
			tg = _use_ability(e, ab)
			struck = tg != null
			adj = struck and man(e.cell, tg.cell) == 1
		else:
			_walk_path(e, plan.path)
			tg = plan.target
			struck = e.alive() and tg != null and tg.alive() and can_hit(e, e.cell, tg.cell)
			adj = struck and man(e.cell, tg.cell) == 1   # 친 순간 붙어 있었나(후려치기에 밀리기 전)
			if struck:
				_strike_foe(e, tg)
		if e.alive() and e.kind not in BOSSES:
			_set_chase(e, 0 if struck or not ab.is_empty() else maxi(e.chase, mini(chase_cap(), e.chase + 1)))
		if struck and not tg.is_clone() and tg.ally:   # 바위 둔갑(멀리서 쏜 것도) · 동두철액(붙어서 친 것만)
			_retaliate(e, tg, adj)
		_follow_clouds()
		_wet_tick(e)
		_debuff_tick(e)
		_ab_tick(e)
		_check_end()
		if phase != "foe":
			return
	_round_end()
	_storm()
	_check_end()
	if phase != "foe":
		return
	_new_round()


## 요괴 e가 path를 걷는다(마지막 칸을 보고 선다. 지나는 칸마다 불바닥·장비)
func _walk_path(e: Unit, path: Array) -> void:
	if path.is_empty():
		return
	if e.elite and e.kind == "fox":
		# 다른 불은 덮지 않는다. 이번 요괴 차례 끝에 즉시 1턴 차감된다.
		var own: bool = not fire.has(e.cell) or fire[e.cell].get("owner") == e.id
		if own and _set_fire(e.cell, 3, e.id):
			signal_trait(e)
	if scent(e) and path.size() > move_of(e) - 2:
		signal_trait(e)
	e.face = away(path[path.size() - 2] if path.size() > 1 else e.cell, path[path.size() - 1])
	events.append({"e": "move", "u": e.id, "path": [e.cell] + path})
	e.cell = path[path.size() - 1]
	for c in path:
		_enter(e, c, true)


## 요괴 기술: 자기 차례 끝마다 남은 쉼이 1 준다
func _ab_tick(e: Unit) -> void:
	if e.ab_cd > 0:
		e.ab_cd -= 1


## 다음 자기 차례에 기술을 쓸 수 있다(발밑 표시 · 살펴보기)
func ability_ready(e: Unit) -> bool:
	return e != null and not e.ally and e.alive() and e.ability != "" and e.ab_cd == 0


## 평소 수(plan_of)의 값: 칠 수 있으면 _attack_val - 위험, 아니면 0
func _plan_val(e: Unit, plan: Dictionary) -> float:
	var tg: Unit = plan.target
	if tg == null:
		return 0.0
	var path: Array = plan.path
	var at: Vector2i = path[path.size() - 1] if not path.is_empty() else e.cell
	if not can_hit(e, at, tg.cell):
		return 0.0
	return _attack_val(e, at, tg) - _tile_risk(e, at)


## 요괴 e가 이번 차례에 쓸 기술: {v: 값, …}. 쓸 수 없거나 AB_MIN보다 작으면 {}
## 흑풍산 보스는 걷기 전에만 기술을 쓴다. 직선의 첫 유닛과 장애물에서 멈춘다.
func _boss_line(e: Unit, c: Vector2i, reach_n: int) -> bool:
	var d := away(e.cell, c)
	var n := man(e.cell, c)
	if n < 1 or n > reach_n or e.cell + d * n != c:
		return false
	for i in range(1, n + 1):
		var k := e.cell + d * i
		if shot_blocked(k) or (i < n and unit_at(k) != null):
			return false
	if e.ability == "moon":
		return n >= 2 and free_at(c + d) and not fire.has(c + d)
	return e.ability != "venom" or n >= 2


func _gust_area(e: Unit, d: Vector2i) -> Array:
	var cells := []
	var side := Vector2i(-d.y, d.x)
	for j in [-1, 0, 1]:
		for i in range(1, 6 if e.hp <= WIND_PHASE_HP else 4):
			var c: Vector2i = e.cell + side * j + d * i
			if shot_blocked(c):
				break
			cells.append(c)
	return cells


func _boss_plan(e: Unit) -> Dictionary:
	if e.kind == "white_snake" and allies().any(func(a): return man(e.cell, a.cell) == 1):
		return {}
	var best := {}
	var score := 0
	for d in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		if e.ability == "wind":
			var cells := _gust_area(e, d)
			var hits := allies().filter(func(a): return cells.has(a.cell))
			var weight := hits.size() * 2 + int(hits.has(hero()))
			if weight > score:
				best = {"dir":d, "cells":cells}
				score = weight
			continue
		for n in range(1, int({"moon":3, "venom":5, "ignite":4}[e.ability]) + 1):
			var c: Vector2i = e.cell + d * n
			var t := unit_at(c)
			if t == null or not t.ally or not _boss_line(e, c, n):
				continue
			var weight := 20 - n * 2 + int(t.is_clone())
			if weight > score:
				best = {"dir":d, "t":t, "to":c + d}
				score = weight
	return best


func _poison(t: Unit, n: int, slow := false) -> void:
	if t.alive() and not t.rock and t.f("antidote") == 0:
		t.poison += n
		if slow:
			t.venom_turn = turn + 1
		events.append({"e":"poison", "u":t.id, "n":n, "slow":slow})


func _cast_wind(e: Unit, ab: Dictionary) -> Unit:
	var damage := 2
	if e.hp <= WIND_PHASE_HP:
		damage = 4
		e.ab_cd = 2  # 시전 후 한 차례만 쉰다.
	var targets := units.filter(func(u): return u.alive() and ab.cells.has(u.cell))
	var d: Vector2i = ab.dir
	targets.sort_custom(func(a,b): return Vector2(a.cell).dot(d) > Vector2(b.cell).dot(d))
	var hit: Unit = null
	for t in targets:
		if t.ally:
			_hit(t, maxi(1, damage - t.def - t.f("ranged")), false)
			if not t.is_clone():
				hit = t
		_push(t, d, 2, e)
	return hit


func ability_plan(e: Unit) -> Dictionary:
	if not ability_ready(e) or allies().is_empty():
		return {}
	if e.kind in BOSSES:
		return _boss_plan(e)
	var best := {}
	match e.ability:
		"roll":
			best = _roll_plan(e)
		"orb", "pounce", "stomp":
			var m := bfs(e, e.cell, move_of(e))
			for k in m:
				var o := unit_at(k)
				if o != null and o != e:
					continue
				var base: float = -_tile_risk(e, k) - float(m[k].d) * 0.05
				var c: Dictionary
				match e.ability:
					"orb":
						c = _orb_at(e, k)
					"pounce":
						c = _pounce_at(e, k, m[k].d)
					"stomp":
						c = _stomp_at(e, k)
				if c.is_empty():
					continue
				c.v = float(c.v) + base
				c.path = _path_of(m, k)
				if best.is_empty() or c.v > best.v:
					best = c
	if best.is_empty() or float(best.v) < AB_MIN:
		return {}
	return best


## 구르기: 지금 칸에서 상하좌우로 막힐 때까지(최대 ROLL_MAX칸, 깊은 물·낭떠러지 앞에서 선다). 2칸 이상 굴러가 아군에게 막히면 그 아군을 친다.
## 불바닥은 지나지 않는다
func _roll_plan(e: Unit) -> Dictionary:
	var best := {}
	for d in D4:
		var c := e.cell
		var n := 0
		var hot := false
		while n < ROLL_MAX:
			var nx: Vector2i = c + d
			if unit_at(nx) != null or not stand_ok(nx) or deep_at(nx) or drop_at(nx):
				break
			c = nx
			n += 1
			hot = hot or fire.has(c)
		var b := unit_at(c + d)
		if n < 2 or hot or b == null or not b.ally or not b.alive():
			continue
		var v := _attack_val(e, c, b) - _tile_risk(e, c)
		if best.is_empty() or v > best.v:
			best = {"v": v, "dir": d, "to": c, "t": b}
	return best


## 여우 구슬: k에서 ORB_RANGE칸 안의 가장 많이 다친 요괴(자기 빼고). 값 = 회복량 × 2
func _orb_at(e: Unit, k: Vector2i) -> Dictionary:
	var best := {}
	for o in foes():
		if o == e or man(k, o.cell) > ORB_RANGE:
			continue
		var g := mini(ORB_HEAL, o.max_hp - o.hp)
		if g <= 0:
			continue
		var v: float = 2.0 * g + 0.01 * (o.max_hp - o.hp)
		if best.is_empty() or v > best.v:
			best = {"v": v, "t": o}
	return best


## 덮치기: k에 상하좌우로 붙은 아군을 뛰어넘어 그 너머 빈 칸에 내려서서 친다(너머 칸이 설 수 없거나 불바닥이면 못 쓴다)
func _pounce_at(e: Unit, k: Vector2i, distance := 0) -> Dictionary:
	var best := {}
	for a in allies():
		if man(k, a.cell) != 1 or distance > move_of(e, a):
			continue
		var to: Vector2i = a.cell + (a.cell - k)
		var o := unit_at(to)
		if (o != null and o != e) or not stand_ok(to) or deep_at(to) or drop_at(to) or fire.has(to):
			continue
		var v := _attack_val(e, to, a) - _tile_risk(e, to)
		if best.is_empty() or v > best.v:
			best = {"v": v, "t": a, "to": to}
	return best


## 땅 구르기: k 둘레 8칸의 아군을 모두 k에서 밀어낸다. 값 = 밀린 아군마다 _shove_val
func _stomp_at(e: Unit, k: Vector2i) -> Dictionary:
	var hit := []
	var v := 0.0
	for a in allies():
		if cheb(k, a.cell) != 1:
			continue
		hit.append(a)
		v += _shove_val(e, a, a.cell - k)
	if hit.is_empty():
		return {}
	return {"v": v}


## 아군 a를 d쪽으로 1칸 밀 값: 낭떠러지 = 손오공은 잃을 체력(털 분신은 쓰러짐) · 깊은 물 3 · 막히면 충돌(분신이면 쓰러짐, 요괴에게 막히면 -3) ·
## 불바닥 2 · 빈 땅 0.5. 바위 둔갑이면 0
func _shove_val(e: Unit, a: Unit, d: Vector2i) -> float:
	if a.rock:
		return 0.0
	var nx: Vector2i = a.cell + d
	var kill := 27.0 if a.is_clone() and a.hp <= bump_of(e) else 0.0
	var b := unit_at(nx)
	if b != null and b != e:
		return -3.0 if not b.ally else maxf(kill, 1.0)
	if drop_at(nx):
		return 27.0 if a.is_clone() else float(fall_loss(a.hp))
	if deep_at(nx):
		return 3.0
	if not stand_ok(nx):
		return maxf(kill, 1.0)
	if fire.has(nx) and a.wet == 0 and not a.has_pas("furnace") and a.f("fire_walk") == 0:
		return 2.0
	return 0.5


## 기술을 쓴다(ab: ability_plan). 쓰고 나면 AB_CD. 친 아군을 돌려준다(없으면 null)
func _use_ability(e: Unit, ab: Dictionary) -> Unit:
	e.ab_cd = AB_CD
	var t: Unit = ab.get("t")
	if e.kind in BOSSES:
		e.face = ab.dir
		events.append({"e":"boss_cast", "u":e.id, "kind":e.ability, "cells":ab.get("cells", [])})
	match e.ability:
		"wind":
			return _cast_wind(e, ab)
		"moon":
			events.append({"e":"pounce", "u":e.id, "from":e.cell, "to":ab.to})
			e.cell = ab.to
			_strike_foe(e, t)
			_bleed(t, 1)
			return t
		"venom", "ignite":
			_strike_foe(e, t)
			if e.ability == "venom":
				_poison(t, 2, true)
			else:
				for d in [Vector2i.ZERO] + D4:
					var c: Vector2i = t.cell + d
					if not on_board(c) or not _set_fire(c):
						continue
					var victim := unit_at(c)
					if victim != null and victim.ally:
						_burn(victim, 1)
			return t
		"roll":
			var f := e.cell
			var d: Vector2i = ab.dir
			e.face = d
			e.cell = ab.to
			events.append({"e": "roll", "u": e.id, "from": f, "to": e.cell, "dir": d})
			var c := f
			while c != e.cell:
				c += d
				_enter(e, c, false)
			if e.alive() and t.alive():
				_strike_foe(e, t)
				return t
		"orb":
			_walk_path(e, ab.path)
			if e.alive() and t.alive():
				var f := away(e.cell, t.cell)
				if f != Vector2i.ZERO:
					e.face = f
				events.append({"e": "orb", "u": e.id, "t": t.id})
				_heal(t, ORB_HEAL)
			return null
		"pounce":
			_walk_path(e, ab.path)
			if e.alive() and t.alive():
				var f := e.cell
				e.cell = ab.to
				e.face = away(e.cell, t.cell)
				events.append({"e": "pounce", "u": e.id, "from": f, "to": e.cell})
				_enter(e, e.cell, false)
				if e.alive():
					_strike_foe(e, t)
					return t
		"stomp":
			_walk_path(e, ab.path)
			if e.alive():
				if e.elite:
					signal_trait(e)
				events.append({"e": "stomp", "u": e.id, "at": e.cell})
				for a in allies():
					if cheb(e.cell, a.cell) == 1:
						_push(a, a.cell - e.cell, 2 if e.elite else 1, e)
	return null


## 요괴 차례 끝: 먹구름마다 벼락(벼락 부르기). 머무는 구름은 다음 요괴 차례 끝에 한 번 더
func _storm() -> void:
	for wind in winds.duplicate():
		if turn >= wind.turn:
			winds.erase(wind)
			var a := Act.new()
			a.u = by_id(wind.owner)
			a.id = "wind"
			act = a
			_do_wind(a, wind.at, true)
			act = null
	for c in clouds.duplicate():
		_cloud_strike(c)
		c.left -= 1
		if c.left <= 0:
			clouds.erase(c)


## 천벌: 따라가는 요괴가 살아 있으면 구름 가운데를 그 요괴 칸으로
func _follow_clouds() -> void:
	for c in clouds:
		var o := by_id(int(c.follow))
		if o != null and o.alive() and o.cell != c.at:
			c.at = o.cell
			events.append({"e": "cloud_move", "at": c.at, "r": c.r})


## 라운드 끝(요괴 차례 뒤): 불바닥·꽂힌 봉의 남은 턴이 1씩 준다
func _round_end() -> void:
	for c in fire.keys():
		fire[c].t -= 1
		if fire[c].t <= 0:
			fire.erase(c)
			if hero() != null and hero().f("ember_out"):
				for e in _neighbors(c):
					_burn(e, hero().f("ember_out"))
			events.append({"e": "fire_out", "at": c})
	for c in posts.keys():
		posts[c] -= 1
		if posts[c] <= 0:
			posts.erase(c)
			events.append({"e": "post_out", "at": c})


func _retaliate(e: Unit, tg: Unit, adj: bool) -> void:
	if tg.rock:
		_bounce(e, tg, true)
	elif adj:
		if tg.f("thorn"):
			_bleed(e, tg.f("thorn"))
		var briar: bool = tg.f("briar") > 0 and tg.gear.get("briar", -1) != turn
		if briar:
			tg.gear.briar = turn
		if tg.has_pas("iron") or briar:
			_bounce(e, tg, false)


## 후려치기는 밀기부터 처리한다. 관통 사격은 사선 끝까지 한 발로 판정한다.
func _strike_foe(e: Unit, t: Unit) -> void:
	var f := away(e.cell, t.cell)
	if f != Vector2i.ZERO:
		e.face = f
	if inspired(e, e.cell):
		events.append({"e":"elite", "u":e.id, "text":"기세 +1"})
	if e.elite and e.kind == "archer":
		signal_trait(e)
		var end := e.cell
		var victims := []
		for i in e.reach_l:
			if not on_board(end + f) or shot_blocked(end + f):
				break
			end += f
			var victim := unit_at(end)
			if victim != null:
				victims.append(victim)
		events.append({"e":"strike", "u":e.id, "t":t.id, "kind":"shoot", "dir":f, "end":end})
		for victim in victims:
			_hit(victim, est_dmg(e, victim, e.cell), false)
			_clone_reaction(e, victim)
			if victim != t and victim.ally and not victim.is_clone():
				_retaliate(e, victim, man(e.cell, victim.cell) == 1)
		return
	var shot := e.reach_l > 1 and man(e.cell, t.cell) > 1
	var n := est_dmg(e, t, e.cell)
	var back := e.feat == "back" and back_of(t.cell, t.face, e.cell)
	var ev := {"e": "strike", "u": e.id, "t": t.id, "kind": "shoot" if shot else "bite", "dir": f}
	if shot and (e.feat == "fire" or e.kind == "elder"):
		ev["fx"] = "fire"
	events.append(ev)
	if e.feat == "bash" and f != Vector2i.ZERO:
		if e.elite:
			signal_trait(e)
		_push(t, f, 2 if e.elite else 1, e)
	_hit(t, n, back)
	if e.kind == "viper" or (e.kind == "white_snake" and not shot):
		_poison(t, 1)
	if shot and e.feat == "fire":
		_burn(t, 1)
		_set_fire(t.cell)
	_clone_reaction(e, t)


func _clone_reaction(e: Unit, t: Unit) -> void:
	if t.is_clone():
		if _owner_up(t, "hair", 1) == "B":   # 가시털: 분신을 친 요괴 출혈 +1(주인 기술)
			_bleed(e, 1 + _tech_of(by_id(t.owner)) - 1)
		if not t.alive() and _owner_up(t, "hair", 3) == "B":   # 펑!: 분신을 쓰러뜨린 요괴는 기절
			_stun(e, 1)


## 새 아군 턴: 분신은 남은 턴이 다하면 사라진다, 바위 둔갑이 풀린다, 쿨타임 -1, 화상·출혈, 기절이면 쉰다
func _new_round() -> void:
	for e in foes():
		e.trick_target = -1
	turn += 1
	for k in item_buffs.keys():
		if item_buffs[k] < turn:
			_change_item_bonus(k, -1)
			item_buffs.erase(k)
	phase = "player"
	_spread_flames()
	for a in allies():
		if a.is_clone():
			a.life -= 1
			if a.life <= 0:
				a.hp = 0
				_clone_gone(a, true)
				events.append({"e": "vanish", "u": a.id})
				continue
		if a.rock:
			a.rock = false
			events.append({"e": "unrock", "u": a.id})
		if a.cool > 0:
			a.cool -= 1
		for k in a.cds.keys():
			if a.cds[k] > 0:
				a.cds[k] -= 1
		if a.imm > 0:
			a.imm -= 1
		a.acted = false
		a.extra = 0
		a.swapped = false
		a.swap_steps = -1
		a.origin = a.cell
		a.seen = {a.cell: true}
		a.soak = in_deep(a)
		if not _dot_tick(a):
			continue
		if a.stun > 0:
			a.stun -= 1
			if a.stun == 0:
				a.imm = 1
			a.acted = true   # 기절해서 이번 턴을 쉰다
			_wet_tick(a)
			events.append({"e": "skip", "u": a.id})
	for u in allies():
		if not u.is_clone():
			_gear_turn(u)
	_check_end()


## 요괴 e가 다음 차례에 칠 수 있는 칸(걸어서 설 수 있는 칸 어디서든 칠 수 있는 곳, 설 수 있는 칸만). 기절해 쉬거나 깊은 물에 있으면 없다
func threat(e: Unit) -> Dictionary:
	var out := {}
	if e == null or e.ally or not e.alive() or e.stun > 0 or water_bound(e):
		return out
	var m := bfs(e, e.cell, move_of(e))
	for k in m:
		var o := unit_at(k)
		if o != null and o != e:
			continue
		var pin := pinned_at(e, k)
		for y in range(-e.reach_l, e.reach_l + 1):
			for x in range(-e.reach_l, e.reach_l + 1):
				var c: Vector2i = k + Vector2i(x, y)
				var dd := absi(x) + absi(y)
				if dd == 0 or dd > e.reach_l or out.has(c) or c == e.cell or not stand_ok(c):
					continue
				if e.kind in BOSSES or (e.elite and e.kind == "archer"):
					if can_hit(e, k, c):
						out[c] = true
				elif dd == 1 or (not pin and los(k, c)):
					out[c] = true
	if ability_ready(e) and e.kind in BOSSES:
		for d in D4:
			if e.ability == "wind":
				for c in _gust_area(e, d):
					out[c] = true
			else:
				for i in range(1, int({"moon":3, "venom":5, "ignite":4}[e.ability]) + 1):
					var c: Vector2i = e.cell + i * d
					if _boss_line(e, c, i) and stand_ok(c):
						out[c] = true
	if e.ability == "roll" and e.ab_cd == 0:   # 구르기: 곧은 줄로 2칸 넘게 굴러가 닿는 칸(아군은 비켜설 수 있으니 길에서 뺀다)
		for d in D4:
			var c := e.cell
			for n in ROLL_MAX + 1:
				var nx: Vector2i = c + d
				var o := unit_at(nx)
				if not stand_ok(nx) or deep_at(nx) or drop_at(nx) or (o != null and not o.ally):
					break
				if n >= 2:
					out[nx] = true
				c = nx
	return out


## 원거리 요괴가 x에 서면 아군이 둘레 8칸에 붙어 있어 못 쏘는가
func pinned_at(e: Unit, x: Vector2i) -> bool:
	if e.reach_l <= 1:
		return false
	for a in allies():
		if cheb(a.cell, x) == 1:
			return true
	return false


func can_hit(e: Unit, from: Vector2i, to: Vector2i) -> bool:
	var d := man(from, to)
	if d == 0 or d > e.reach_l:
		return false
	if d == 1:
		return true
	var pierce := e.elite and e.kind == "archer"
	if e.kind in BOSSES or pierce:
		var dir := away(from, to)
		if from + dir * d != to:
			return false
		for i in range(1, d):
			var c := from + dir * i
			if shot_blocked(c) or (not pierce and unit_at(c) != null and unit_at(c) != e):
				return false
		return true
	return not pinned_at(e, from) and los(from, to)


## 요괴 e가 x에서 아군 a를 치면 들어갈 피해(원거리 요괴가 붙어서 치면 절반, 최소 1). 늑대 요괴는 등 뒤에서면 +1.
## 아군의 방어와 화살 막는 장비를 뺀다(최소 1)
func est_dmg(e: Unit, a: Unit, x: Vector2i) -> int:
	var d := maxi(1, floori(e.atk * 0.75)) if e.weak > 0 else e.atk
	d += int(inspired(e, x))
	var shot := e.reach_l > 1 and (man(x, a.cell) > 1 or (e.elite and e.kind == "archer"))
	if e.reach_l > 1 and not shot and e.kind != "elder":
		d = maxi(1, d / 2)
	if e.feat == "back" and back_of(a.cell, a.face, x):   # 등을 노린다
		d += BACK
	if a.ally and not a.is_clone():
		d -= a.def + (a.f("ranged") if shot else a.f("melee_guard"))
		if a.burn > 0:
			d -= a.f("burn_armor")
	return maxi(1, d)


func _tile_risk(e: Unit, x: Vector2i) -> float:
	var r := 0.0
	if fire.has(x) and fire[x].get("owner", -1) != e.id and x != e.cell and e.feat != "greed":
		r += 3.0   # 불바닥에는 서지 않는다(밟으면 화상 1)
	if e.reach_l > 1 and not pinned_at(e, e.cell):
		for a in allies():
			if man(a.cell, x) == 1:
				r += 2.0   # 원거리 요괴는 붙으러 가지 않는다(이미 붙어 있으면 그 자리에서 친다)
				break
	return r


## 요괴가 x에서 아군 a를 칠 값: 피해 + 쓰러뜨리면 15 + 털 분신(미끼) 12 + 다친 아군 쪽 + 특징 값. 바위 둔갑한 손오공은 피해가 없다
func _attack_val(e: Unit, x: Vector2i, a: Unit) -> float:
	var loss := 0 if a.rock else est_dmg(e, a, x)
	var v := float(loss) + (15.0 if loss >= a.hp else 0.0)
	if a.is_clone():
		v += 12.0
	else:
		v += 2.0 * (1.0 - float(a.hp) / a.max_hp)
	if not a.rock:
		v += _trait_val(e, x, a)
	return v


## 특징이 더하는 값. 후려치기: 밀려 갈 칸이 낭떠러지면 손오공이 잃을 체력(털 분신 +1) · 깊은 물 +3 · 불바닥 +2 · 막혀 부딪힘 +1 · 다른 요괴 -3(그 요괴가 충돌 피해와 기절).
## 여우불: 쏘아 화상을 걸 수 있으면 +1
func _trait_val(e: Unit, x: Vector2i, a: Unit) -> float:
	var burns := a.wet == 0 and not a.has_pas("furnace")
	match e.feat:
		"bash":
			var nx := a.cell + away(x, a.cell)
			var b := unit_at(nx)
			if b != null and b != e:
				return 1.0 if b.ally else -3.0
			if drop_at(nx):
				return 1.0 if a.is_clone() else float(fall_loss(a.hp))
			if deep_at(nx):
				return 3.0
			if not stand_ok(nx):
				return 1.0
			if fire.has(nx) and burns and a.f("fire_walk") == 0:
				return 2.0
		"fire":
			if man(x, a.cell) > 1 and burns:
				return 1.0
	return 0.0


## 요괴 e의 이번 차례: {path: 걸을 칸들(지금 칸 빼고), target: 칠 아군(없으면 null)}
func plan_of(e: Unit) -> Dictionary:
	# 눈속임은 이번 차례에 닿는 대상만 우선한다. 이미 쓰러졌거나 길이 막혔으면 원래 행동을 한다.
	if e.trick_target >= 0:
		var target := by_id(e.trick_target)
		if target != null and target.alive() and target != e:
			var paths := bfs(e, e.cell, move_of(e, target))
			for c in paths:
				if (c == e.cell or unit_at(c) == null) and can_hit(e, c, target.cell):
					return {"path":_path_of(paths, c), "target":target, "tricked":true}
	var al := allies()
	if al.is_empty():
		return {"path": [], "target": null}
	if e.kind in BOSSES:
		for a in al:
			if man(a.cell, e.cell) == 1:
				return {"path":[], "target":a}
	var mv := move_of(e)
	var hunt := scent(e)
	var m := bfs(e, e.cell, 30)
	var best = null
	var far = null
	for k in m:
		var o := unit_at(k)
		if o != null and o != e:
			continue
		var v: Dictionary = m[k]
		var risk := -1.0
		for a in al:
			if not can_hit(e, k, a.cell):
				continue
			if v.d <= (move_of(e, a) if hunt else mv):
				if risk < 0.0:
					risk = _tile_risk(e, k)
				var sc: float = _attack_val(e, k, a) - risk - float(v.d) * 0.05
				if e.kind == "white_snake":
					sc += man(k, a.cell) * 2.0
				elif e.kind == "wolf_lord" and back_of(a.cell, a.face, k):
					sc += 0.04
				if best == null or sc > best.sc:
					best = {"k": k, "a": a, "sc": sc}
			elif far == null or v.d < far.d:
				far = {"k": k, "d": v.d, "a":a}
	if best != null and best.sc >= 0.0:
		return {"path": _path_of(m, best.k), "target": best.a}
	if best != null:   # 칠 수는 있지만 위험이 더 크다: 안전한 칸으로 다가가기만
		var tg: Unit = best.a
		mv = move_of(e, tg)
		var bk := e.cell
		var bd := 1e9
		for k in m:
			var o := unit_at(k)
			if m[k].d > mv or (o != null and o != e):
				continue
			var dd: float = man(k, tg.cell) + 2.0 * _tile_risk(e, k)
			if dd < bd:
				bd = dd
				bk = k
		return {"path": _path_of(m, bk), "target": tg if can_hit(e, bk, tg.cell) else null}
	var seq: Array
	var stop := 0
	if far != null:   # 이번 턴엔 못 친다: 다가가되 위험한 칸에서는 멈추지 않는다
		mv = move_of(e, far.a)
		seq = [e.cell] + _path_of(m, far.k)
		var bs := 1e9
		for i in seq.size():
			var c: Vector2i = seq[i]
			var v: Dictionary = m[c]
			if v.d > mv:
				break
			var o := unit_at(c)
			if o != null and o != e:
				continue
			var sc: float = (far.d - v.d) + _tile_risk(e, c)
			if sc <= bs:
				bs = sc
				stop = i
	else:   # 길이 없다: 가장 가까운 아군 쪽으로
		var tg: Unit = al[0]
		for a in al:
			if man(e.cell, a.cell) < man(e.cell, tg.cell):
				tg = a
		mv = move_of(e, tg)
		var bk := e.cell
		var bd := 1e9
		for k in m:
			var o := unit_at(k)
			if m[k].d > mv or (o != null and o != e):
				continue
			var dd: float = man(k, tg.cell) + _tile_risk(e, k)
			if dd < bd:
				bd = dd
				bk = k
		seq = [e.cell] + _path_of(m, bk)
		stop = seq.size() - 1
	return {"path": seq.slice(1, stop + 1), "target": null}


static func _path_of(m: Dictionary, k: Vector2i) -> Array:
	var out := []
	var c = k
	while m[c].prev != null:
		out.push_front(c)
		c = m[c].prev
	return out


# ---------- 판 놓기 ----------
## 손오공 둘레 AREA(11×9) 판을 방 안에 잡는다(장애물로 손오공 쪽 빈 땅이 좁게 끊기면 몇 칸 옮겨 가장 넓은 자리로, 손오공은 늘 판 안).
## 요괴는 그 판 안, 손오공에게서 걸어서 닿는 빈 칸 중 손오공과 4~7칸(가로세로 거리) 떨어진 곳에 서로 한 칸 넘게 띄워 놓는다
func setup(h: Unit, kinds: Array, room_size: Vector2i, elite := false) -> Rect2i:
	units.clear()
	next_id = 0
	add_unit(h)
	var area := spawn_area(h.cell, room_size, kinds.size() + 1)
	var R := {h.cell: 0}
	var q: Array = [h.cell]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for d in D4:
			var n: Vector2i = c + d
			if R.has(n) or not stand_ok(n) or not area.has_point(n):
				continue
			R[n] = R[c] + 1
			q.append(n)
	for kind in kinds:
		var free := R.keys().filter(func(c): return unit_at(c) == null)
		var far := func(c: Vector2i) -> int:
			var b := 999
			for a in allies():
				b = mini(b, man(a.cell, c))
			return b
		var spaced := func(c: Vector2i) -> bool:
			for o in foes():
				if cheb(o.cell, c) < 2:
					return false
			return true
		var tries := [func(c): return far.call(c) >= 4 and far.call(c) <= 7, func(c): return far.call(c) >= 3, func(_c): return true]
		var pos = null
		for f in tries:
			var o := _shuffled(free.filter(func(c): return f.call(c) and spaced.call(c)))
			if o.is_empty():
				o = _shuffled(free.filter(f))
			if not o.is_empty():
				pos = o[0]
				break
		if pos == null:
			continue
		var u := add_unit(make_foe(kind, pos, elite and units.size() == 1))
		u.face = away(u.cell, h.cell)
		if u.face == Vector2i.ZERO:
			u.face = Vector2i.DOWN
	prepare_turn_one(h)
	return area


func prepare_turn_one(h: Unit) -> void:
	turn = 1
	phase = "player"
	h.acted = false
	h.origin = h.cell
	h.cool = 0
	h.cds = {}
	h.repeat_swap = -1
	h.swap_steps = -1
	h.seen = {h.cell: true}
	fire.clear()
	stones.clear()
	posts.clear()
	wildfires.clear()
	winds.clear()
	h.gear.clear()
	h.shield = h.f("open_guard")
	h.returned_turn = -1
	clouds.clear()
	if h.has_pas("onehair") and not foes().is_empty():   # 털 한 가닥: 손오공 상하좌우 빈 칸 중 요괴 무리 쪽에 분신(3레벨 분신 +1이면 둘), 첫 턴부터 움직인다
		var mid := Vector2.ZERO
		for o in foes():
			mid += Vector2(o.cell)
		mid /= foes().size()
		var cs := []
		for d in D4:
			if free_at(h.cell + d):
				cs.append(h.cell + d)
		cs.sort_custom(func(x, y): return Vector2(x).distance_to(mid) < Vector2(y).distance_to(mid))
		for i in mini(cs.size(), 2 if h.up("hair", 3) == "A" else 1):
			spawn_clone(h, cs[i], false)
		events.clear()
	_gear_turn(h)
	if (h.f("open") or h.f("eye")) and not foes().is_empty():   # 장비: 전투 시작 때 가장 가까운 요괴 하나 기절
		var near: Unit = foes()[0]
		for o in foes():
			if man(o.cell, h.cell) < man(near.cell, h.cell):
				near = o
		if h.f("open"):
			near.stun = 1
		if h.f("eye"):
			near.frail = 3


func spawn_area(c: Vector2i, room_size: Vector2i, n_units: int) -> Rect2i:
	var aw := mini(AREA.x, room_size.x)
	var ah := mini(AREA.y, room_size.y)
	var x0 := clampi(c.x - (aw >> 1), 0, room_size.x - aw)
	var y0 := clampi(c.y - (ah >> 1), 0, room_size.y - ah)
	var want := n_units * 4
	var best := _room_n(c, Rect2i(x0, y0, aw, ah))
	if best < want:
		var bx := x0
		var by := y0
		for dy in range(-3, 4):
			for dx in range(-4, 5):
				var ax := clampi(bx + dx, 0, room_size.x - aw)
				var ay := clampi(by + dy, 0, room_size.y - ah)
				var r := Rect2i(ax, ay, aw, ah)
				if not r.has_point(c):
					continue
				var n := _room_n(c, r)
				if n > best:
					best = n
					x0 = ax
					y0 = ay
	return Rect2i(x0, y0, aw, ah)


func _room_n(c: Vector2i, r: Rect2i) -> int:
	var seen := {c: true}
	var q: Array = [c]
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		for d in D4:
			var n: Vector2i = p + d
			if seen.has(n) or not r.has_point(n) or not stand_ok(n):
				continue
			seen[n] = true
			q.append(n)
	return seen.size()


func _shuffled(a: Array) -> Array:
	var o := a.duplicate()
	for i in range(o.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = o[i]
		o[i] = o[j]
		o[j] = t
	return o


# ---------- 미리보기 ----------
## 같은 판을 하나 더 만든다(미리보기: 복사본에서 행동해 보고 결과를 비교한다)
func clone() -> Fight:
	var f := Fight.new(map, 0)
	f.rng.state = rng.state
	f.turn = turn
	f.phase = phase
	f.next_id = next_id
	for u in units:
		f.units.append(u.copy())
	f.ground = ground.duplicate()   # 미리 보기가 방의 땅 장비를 건드리지 않게
	f.loot_of = loot_of.duplicate()
	f.last_drop = last_drop.duplicate()
	f.bag_free = bag_free
	f.picked = picked.duplicate()
	f.inventory = inventory.duplicate()
	f.item_turn = item_turn
	f.item_buffs = item_buffs.duplicate()
	f.ice = ice.duplicate()
	f.fire = fire.duplicate(true)
	f.stones = stones.duplicate()
	f.posts = posts.duplicate()
	f.wildfires = wildfires.duplicate(true)
	f.winds = winds.duplicate(true)
	f.clouds = clouds.duplicate(true)
	return f


## 아군 행동 결과 미리 보기: {id: {hp: 뒤 체력, cell: 뒤 칸, stun: 기절하나, back: 뒷치기}}. kind = poke(t id) · 스킬 id(arg: skill_opts의 하나).
## who: 행동하는 아군 id(없으면 손오공). 손오공이 옮겨 갈 칸은 preview_hero에
var preview_hero := Vector2i(-999, -999)
var preview_path := []
var preview_clones := []


func preview(kind: String, arg, who := -1) -> Dictionary:
	preview_path.clear()
	preview_clones.clear()
	preview_hero = Vector2i(-999, -999)
	if kind == "hair":
		return {}
	var f := clone()
	var h := f.by_id(who) if who >= 0 else f.hero()
	var ok := false
	if kind == "poke":
		ok = f.poke(h, f.by_id(arg))
	else:
		ok = f.use(h, kind, arg)
	if not ok:
		return {}
	preview_hero = h.cell
	var out := {}
	for u in f.units:
		var o := by_id(u.id)
		if u.is_clone() and u.alive() and (o == null or (kind == Skills.SIG and o.cell != u.cell)):
			preview_clones.append(u.cell)
		if o == null or o.ally or not o.alive():
			continue
		if u.hp != o.hp or u.cell != o.cell or (u.stun > 0 and o.stun == 0):
			out[u.id] = {"hp": u.hp, "cell": u.cell, "stun": u.stun > 0 and not o.stunned(), "back": false}
	for ev in f.events:
		if kind == "flurry" and ev.e in ["slide", "leap"]:
			var step := away(ev.from, ev.to)
			for i in man(ev.from, ev.to):
				preview_path.append(ev.from + step * (i + 1))
		if ev.e == "dmg" and ev.back and out.has(ev.u):
			out[ev.u].back = true
		if (ev.e == "sink" or ev.e == "fall") and out.has(ev.u):
			out[ev.u][String(ev.e)] = true
	return out
