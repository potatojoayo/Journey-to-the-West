class_name Items
extends RefCounted
## 장비·소모품(기획서 '아이템'과 M6 프로토타입 AFX·makeGear·gearOpts·shopStock·CONS를 옮겼다). 화면 없이 데이터와 계산만.
## - 장비 여섯 칸: 무기(캐릭터 전용) · 머리 · 갑옷 · 장갑 · 신발 · 장신구
## - 등급: 일반(줄 하나) · 희귀(줄 둘, 희귀 전용 줄이 하나 이상). 일반 이름은 '줄의 앞말 + 바탕', 희귀는 '고장 이름 + 바탕'
## - 효과는 끼고 있는 동안만. 바꾸면 바로 바뀌고 잃는 것은 없다(잃은 체력은 그대로: 최대 체력이 바뀌면 지금 체력도 같은 만큼)
## - 장비 주머니 BAG_N칸(파티 공용) · 소모품 ITEM_N개(필드·전투에서 사용): 약초와 반도는 필드에서도 사용 가능
## - 얻는 곳: 무리 처치 DROP%(정예는 꼭), 붉은 궤짝 셋 중 하나, 떠돌이 상인 장비·소모품·재료, 작은 함(엽전·약초·부적)
## - 고유 장비는 고정 효과 한 줄과 같은 부위의 일반 효과 한 줄을 쓴다.

const BAG_N := 20
const ITEM_N := 5
const HERB := 5            # 약초: 고른 동료 하나 체력 +5
const DROP := 35           # 무리 처치: 장비가 떨어질 몫(%)
const DROP_RARE := 3       # 무리 처치 장비가 희귀일 몫(%): 3 + 요기 단계마다 +RARE_YOGI
const RARE_YOGI := 4
const ELITE_RARE := 50     # 정예: 장비가 꼭 떨어지고 절반은 희귀
const BOX_RARE := 25       # 붉은 궤짝: 셋 다 희귀일 몫(%)
const SHOP_N := 14         # 장비 6줄 · 소모품 5줄(약초 2개) · 재료 3줄
const DROP_UNIQUE := 2
const ELITE_UNIQUE := 10
const BOX_UNIQUE := 10
const PRICE := {"m": 30, "r": 70, "u": 180}
const SELL := {"m": 10, "r": 25, "u": 40}
const SMALL_COIN := 50     # 작은 함: 엽전 50% · 약초 12% · 그 외 소모품 38%
const SMALL_HERB := 12

const SLOTS := ["w", "h", "b", "g", "s", "a"]
const SLOT_NAME := {"w": "무기", "h": "머리", "b": "갑옷", "g": "장갑", "s": "신발", "a": "장신구"}
const RAR_NAME := {"m": "일반", "r": "희귀", "u": "고유"}
## 캐릭터 바탕 능력치(체력은 RoomDesign.CHAR_HP와 레벨). 기술은 충돌 피해이자 전투 중 회복의 '기술'(출혈·독·화상에 더하는 몫은 그 규칙이 생기면 쓴다)
const CHARS := {"wukong": {"name": "손오공", "atk": 2, "move": 3, "def": 0, "tech": 1}}
## 고비 레벨에 능력치 점으로 올리는 넷(캐릭터 창 능력치 줄 순서)
const STAT_KEYS := ["atk", "def", "move", "tech"]
const STAT_NAME := {"atk": "공격", "def": "방어", "move": "이동", "tech": "기술"}
const STAT_DESC := {
	"atk": "공격에 1점을 쓰면 찌르기와 스킬의 직접 피해가 각각 1씩 늘어난다.",
	"def": "요괴에게 직접 맞는 피해를 이만큼 줄인다(최소 1은 들어간다)",
	"move": "전투에서 한 턴에 걸을 수 있는 걸음 수",
	"tech": "요괴를 밀어 나무·바위·다른 요괴에 부딪히게 하면 주는 피해(충돌). 장비의 충돌 줄은 따로 더한다. 전투 중 스킬·장비로 '체력 기술'만큼 회복할 때도 이 값을 쓴다",
}
const BASE := {
	"w": {"wukong": ["무쇠봉", "박달봉", "쇠테봉", "흑풍동 소나무봉", "대나무봉", "쇠몽둥이"]},
	"h": ["두건", "쇠 머리띠", "관음원 승모", "늑대 이빨 머리띠", "삿갓", "가죽 두건"],
	"b": ["베옷", "관음원 승복", "늑대 가죽 조끼", "뱀가죽 옷", "누비옷", "짚 도롱이"],
	"g": ["가죽 장갑", "쇠장갑", "삼베 장갑", "늑대 가죽 장갑", "비단 장갑", "권갑"],
	"s": ["짚신", "구름신", "가죽신", "행전", "비단신", "호랑이 가죽신"],
	"a": ["염주", "옥패", "청동 방울", "호리병", "백사 비늘", "송곳니 목걸이"],
}
const PREFIX := ["검은 바람", "늑대 송곳니", "흰 꽃뱀", "관음", "흑풍", "금테", "바위", "달빛", "서리", "불탄 절"]

## 장비 줄: s 칸 · r 등급(m 일반부터 · r 희귀만) · a 일반 이름 앞말 · t 설명 · fx 효과 이름(Fight가 읽는다) · v 크기(없으면 1)
## · ch 주인(무기 스킬 줄) · no 함께 나오지 않는 줄
const AFX := {
	"w_vs": {"s": "w", "r": "m", "a": "매서운", "t": "이미 기절해 있던 요괴에게 피해 +{n}", "fx": "vs"},
	"w_kill": {"s": "w", "r": "m", "a": "피 마시는", "t": "한 행동으로 요괴를 쓰러뜨리면 체력 기술{extra} 회복(추가 처치마다 +{n})", "fx": "kill"},
	"w_first": {"s": "w", "r": "m", "a": "첫수 좋은", "t": "전투마다 처음 쓴 스킬 피해 +{n}", "fx": "first_dmg", "v": 2},
	"w_push": {"s": "w", "r": "m", "a": "묵직한", "t": "찌르기가 기절해 있던 요괴를 {n}칸 더 민다", "fx": "push_stun", "ch": "wukong"},
	"w_stretch": {"s": "w", "r": "m", "a": "늘리기용", "t": "늘어나라 여의봉! 피해 +{n}", "fx": "stretch_dmg", "ch": "wukong"},
	"w_atk": {"s": "w", "r": "r", "t": "기본 공격 피해 +{n}", "fx": "atk"},
	"w_bump": {"s": "w", "r": "r", "t": "충돌 피해 +{n}(손오공이 밀어 부딪힐 때)", "fx": "bump"},
	"w_stretch_cd": {"s": "w", "r": "r", "t": "늘어나라 여의봉! 쿨타임 -{n}(2 아래로는 안 내려간다)", "fx": "stretch_cd", "ch": "wukong"},
	"h_first": {"s": "h", "r": "m", "a": "재빠른", "t": "전투마다 처음 쓴 스킬은 쿨타임 {n} 짧게", "fx": "first_cd"},
	"h_xp": {"s": "h", "r": "m", "a": "지혜로운", "t": "경험치 +{n}%", "fx": "xp", "v": 10},
	"h_lowhp": {"s": "h", "r": "m", "a": "독기 오른", "t": "체력이 절반 이하면 스킬 피해 +{n}", "fx": "lowhp"},
	"h_move": {"s": "h", "r": "m", "a": "날쌘", "t": "전투 첫 턴 이동 +{n}", "fx": "first_move", "v": 2},
	"h_killcd": {"s": "h", "r": "m", "a": "눈치 빠른", "t": "전투마다 처음 요괴를 쓰러뜨리면 쿨타임이 가장 많이 남은 스킬 -{n}", "fx": "kill_cd"},
	"h_lvheal": {"s": "h", "r": "m", "a": "자라는", "t": "레벨업하면 체력 {n} 회복", "fx": "lv_heal", "v": 3},
	"h_deep": {"s": "h", "r": "r", "t": "전투마다 처음 기절시킨 요괴는 한 턴 더 기절해 있다", "fx": "deep"},
	"h_open": {"s": "h", "r": "r", "t": "전투 시작 때 가장 가까운 요괴 하나 기절", "fx": "open"},
	"h_two": {"s": "h", "r": "r", "t": "한 행동으로 둘 이상 기절시키면 체력 기술{extra} 회복", "fx": "two_stun", "v": 2},
	"b_hp": {"s": "b", "r": "m", "a": "튼튼한", "t": "최대 체력 +{n}", "fx": "hp", "v": 3},
	"b_rest": {"s": "b", "r": "m", "a": "숨 고르는", "t": "전투가 끝나면 체력 {n} 회복", "fx": "rest", "v": 2},
	"b_ranged": {"s": "b", "r": "m", "a": "화살 막는", "t": "원거리 공격으로 받는 피해 -{n}(최소 1)", "fx": "ranged"},
	"b_hp6": {"s": "b", "r": "r", "t": "최대 체력 +{n}", "fx": "hp", "v": 6, "no": "b_hp"},
	"b_def": {"s": "b", "r": "r", "t": "방어 +{n}(직접 피해 감소, 최소 1)", "fx": "def"},
	"b_move": {"s": "b", "r": "r", "t": "이동 +{n}", "fx": "move"},
	"b_last": {"s": "b", "r": "r", "t": "전투마다 한 번, 쓰러질 피해를 체력 1로 버틴다", "fx": "last"},
	"g_back": {"s": "g", "r": "m", "a": "기습의", "t": "뒷치기 피해 +{n}", "fx": "back"},
	"g_blood": {"s": "g", "r": "m", "a": "핏빛", "t": "출혈 중인 요괴에게 직접 피해 +{n}", "fx": "vs_bleed"},
	"g_first": {"s": "g", "r": "m", "a": "선봉의", "t": "전투마다 처음 쓴 스킬 피해 +{n}", "fx": "first_dmg"},
	"g_atk": {"s": "g", "r": "r", "t": "기본 공격 피해 +{n}", "fx": "atk"},
	"g_bump": {"s": "g", "r": "r", "t": "충돌 피해 +{n}", "fx": "bump"},
	"g_skill": {"s": "g", "r": "r", "t": "스킬 직접 피해 +{n}", "fx": "sd"},
	"s_first": {"s": "s", "r": "m", "a": "날랜", "t": "전투 첫 턴 이동 +{n}", "fx": "first_move", "v": 2},
	"s_water": {"s": "s", "r": "m", "a": "물 위를 걷는", "t": "젖어도 이동력이 줄지 않는다", "fx": "water_walk"},
	"s_low": {"s": "s", "r": "m", "a": "필사의", "t": "체력이 절반 이하면 이동 +{n}", "fx": "low_move"},
	"s_move": {"s": "s", "r": "r", "t": "이동 +{n}", "fx": "move"},
	"s_fire": {"s": "s", "r": "r", "t": "불바닥을 밟아도 화상을 입지 않는다", "fx": "fire_walk"},
	"s_ranged": {"s": "s", "r": "r", "t": "원거리 공격으로 받는 피해 -{n}(최소 1)", "fx": "ranged"},
	"a_xp": {"s": "a", "r": "m", "a": "지혜의", "t": "경험치 +{n}%", "fx": "xp", "v": 10},
	"a_clone": {"s": "a", "r": "m", "a": "분신의", "t": "분신의 최대 체력과 시작 체력 +{n}", "fx": "clone_hp", "v": 2},
	"a_ember": {"s": "a", "r": "m", "a": "잿불의", "t": "화상 중인 요괴에게 직접 피해 +{n}", "fx": "vs_burn"},
	"a_tech": {"s": "a", "r": "r", "t": "기술 +{n}", "fx": "tech"},
	"a_poison": {"s": "a", "r": "r", "t": "독과 독니 일섬의 이동 감소에 면역", "fx": "antidote"},
	"a_cd": {"s": "a", "r": "r", "t": "전투마다 처음 쓴 스킬 쿨타임 -{n}", "fx": "first_cd"},

	"w_weak_hit": {"s": "w", "r": "m", "a": "빈틈을 노리는", "t": "약화된 요괴에게 직접 피해 +{n}", "fx": "weak_hit"},
	"w_wet_hit": {"s": "w", "r": "m", "a": "물살을 가르는", "t": "젖은 요괴에게 직접 피해 +{n}", "fx": "wet_hit"},
	"w_full_hit": {"s": "w", "r": "m", "a": "날이 선", "t": "체력이 가득 찬 요괴에게 직접 피해 +{n}", "fx": "full_hit"},
	"w_wall_cut": {"s": "w", "r": "r", "t": "밀어 벽에 부딪힌 요괴에게 출혈 +{n}", "fx": "wall_cut"},
	"w_triple_heal": {"s": "w", "r": "r", "t": "한 행동으로 요괴 셋 이상을 맞히면 체력 {n} 회복", "fx": "triple_heal", "v": 2},
	"w_finish": {"s": "w", "r": "r", "t": "남은 체력이 3 이하인 요괴에게 직접 피해 +{n}", "fx": "finish", "v": 2},
	"w_rebound": {"s": "w", "r": "u", "name": "반탄봉", "base": "쇠테봉", "t": "늘어나라 여의봉!으로 벽에 부딪힌 적이 오공 쪽으로 최대 2칸 튕겨 온다", "fx": "rebound"},
	"w_fork": {"s": "w", "r": "u", "name": "갈래죽", "base": "대나무봉", "t": "늘어나라 여의봉!의 첫 표적 양옆 적에게도 피해 1", "fx": "fork"},
	"w_crack": {"s": "w", "r": "u", "name": "벽력봉", "base": "무쇠봉", "t": "찌르기로 벽에 부딪힌 적을 중심으로 인접한 다른 적에게 피해 2", "fx": "crack"},

	"h_open_guard": {"s": "h", "r": "m", "a": "호신의", "t": "전투 시작 시 보호막 {n}", "fx": "open_guard", "v": 2},
	"h_clone_cd": {"s": "h", "r": "m", "a": "잔상의", "t": "분신이 사라지면 대기 중인 무작위 기술 하나의 쿨타임 -{n}", "fx": "clone_cd"},
	"h_stun_guard": {"s": "h", "r": "m", "a": "냉철한", "t": "한 행동으로 적을 기절시키면 보호막 {n}", "fx": "stun_guard"},
	"h_wait_cd": {"s": "h", "r": "r", "t": "대기하면 남은 시간이 가장 긴 기술 하나의 쿨타임 -{n}", "fx": "wait_cd"},
	"h_low_guard": {"s": "h", "r": "r", "t": "체력이 절반 이하로 턴을 시작하면 보호막 {n}", "fx": "low_guard", "v": 2},
	"h_multi_cd": {"s": "h", "r": "r", "t": "한 행동으로 적 셋 이상을 맞히면 남은 시간이 가장 긴 기술 하나의 쿨타임 -{n}", "fx": "multi_cd"},
	"h_stone_clone": {"s": "h", "r": "u", "name": "돌원숭이 두건", "base": "두건", "t": "분신이 사라지면 그 자리에 다음 아군 차례가 끝날 때까지 바위가 남는다", "fx": "stone_clone"},
	"h_wait_push": {"s": "h", "r": "u", "name": "장로의 승모", "base": "관음원 승모", "t": "대기한 다음 턴에 처음 미는 적을 1칸 더 민다", "fx": "wait_push"},
	"h_eye": {"s": "h", "r": "u", "name": "화안금테", "base": "쇠 머리띠", "t": "전투 시작 시 가장 가까운 요괴에게 취약 3턴", "fx": "eye"},

	"b_wait_guard": {"s": "b", "r": "m", "a": "명상하는", "t": "대기하면 보호막 {n}", "fx": "wait_guard"},
	"b_burn_armor": {"s": "b", "r": "m", "a": "불에 그을린", "t": "화상 중 받는 직접 피해 -{n}(최소 1)", "fx": "burn_armor"},
	"b_melee_guard": {"s": "b", "r": "m", "a": "촘촘한", "t": "근접 공격으로 받는 피해 -{n}(최소 1)", "fx": "melee_guard"},
	"b_thorn": {"s": "b", "r": "r", "t": "근접 공격을 받으면 공격자에게 출혈 +{n}", "fx": "thorn"},
	"b_kill_guard": {"s": "b", "r": "r", "t": "한 행동으로 적을 쓰러뜨리면 보호막 {n}", "fx": "kill_guard", "v": 2},
	"b_cleanse": {"s": "b", "r": "r", "t": "전투 중 처음 대기하면 화상·출혈·독 해제", "fx": "cleanse"},
	"b_briar": {"s": "b", "r": "u", "name": "가시 도롱이", "base": "짚 도롱이", "t": "매 턴 처음 근접 공격을 받으면 공격자를 1칸 밀어낸다", "fx": "briar"},
	"b_shed": {"s": "b", "r": "u", "name": "허물옷", "base": "뱀가죽 옷", "t": "전투 중 처음 요괴와 몸을 바꾸면 내 독과 화상을 상대에게 옮긴다", "fx": "shed"},
	"b_cinder": {"s": "b", "r": "u", "name": "재가사", "base": "관음원 승복", "t": "전투 중 처음 화상을 입으면 화상을 모두 지우고 보호막 4", "fx": "cinder"},

	"g_pin": {"s": "g", "r": "m", "a": "결박의", "t": "기절해 있던 적에게 직접 공격 시 출혈 +{n}", "fx": "pin", "v": 2},
	"g_far_push": {"s": "g", "r": "m", "a": "힘센", "t": "적을 한 번에 3칸 이상 밀면 추가 피해 {n}", "fx": "far_push"},
	"g_back_cut": {"s": "g", "r": "m", "a": "암습의", "t": "뒷치기에 출혈 +{n}", "fx": "back_cut"},
	"g_frail_hit": {"s": "g", "r": "r", "t": "취약한 적에게 직접 피해 +{n}", "fx": "frail_hit"},
	"g_drag_cut": {"s": "g", "r": "r", "t": "적을 끌어오면 출혈 +{n}", "fx": "drag_cut", "v": 2},
	"g_guard_hit": {"s": "g", "r": "r", "t": "보호막이 있을 때 직접 피해 +{n}", "fx": "guard_hit"},
	"g_hook": {"s": "g", "r": "u", "name": "낚아채는 손", "base": "가죽 장갑", "t": "이리오너라로 앞까지 당긴 적을 등 뒤 빈칸으로 넘긴다", "fx": "hook"},
	"g_claw": {"s": "g", "r": "u", "name": "늑대발톱", "base": "늑대 가죽 장갑", "t": "요괴끼리 부딪히게 하면 양쪽 모두 출혈 +1", "fx": "claw"},
	"g_brand": {"s": "g", "r": "u", "name": "화인권갑", "base": "권갑", "t": "화상 중인 적을 찌르면 맞은 자리에 2턴 불바닥", "fx": "brand"},

	"s_kill_move": {"s": "s", "r": "m", "a": "추격의", "t": "적을 쓰러뜨리면 다음 턴 이동 +{n}", "fx": "kill_move"},
	"s_still": {"s": "s", "r": "m", "a": "굳건한", "t": "턴을 시작한 자리에서 공격하면 피해 +{n}", "fx": "still"},
	"s_wet_move": {"s": "s", "r": "m", "a": "물결의", "t": "젖어 있을 때 이동 +{n}", "fx": "wet_move"},
	"s_first_step": {"s": "s", "r": "r", "t": "첫 턴에 3칸 이상 떨어진 곳에서 직접 공격하면 피해 +{n}", "fx": "first_step", "v": 2},
	"s_lone_move": {"s": "s", "r": "r", "t": "혼자 남은 요괴를 상대할 때 이동 +{n}", "fx": "lone_move"},
	"s_stun_move": {"s": "s", "r": "r", "t": "한 행동으로 적을 기절시키면 다음 턴 이동 +{n}", "fx": "stun_move", "v": 2},
	"s_cloud_step": {"s": "s", "r": "u", "name": "구름밟이", "base": "구름신", "t": "분신 옆에서 턴을 시작하면 그 턴 이동 +2", "fx": "cloud_step"},
	"s_tiger": {"s": "s", "r": "u", "name": "범걸음", "base": "호랑이 가죽신", "t": "출발 칸에서 직선 3칸 이상 떨어져 찌르면 2칸 더 민다", "fx": "tiger"},
	"s_lotus": {"s": "s", "r": "u", "name": "연화신", "base": "비단신", "t": "불바닥에서 턴을 시작하면 체력 2 회복", "fx": "lotus"},

	"a_shock_heal": {"s": "a", "r": "m", "a": "뇌광의", "t": "감전된 적을 직접 타격하면 체력 {n} 회복", "fx": "shock_heal"},
	"a_clone_guard": {"s": "a", "r": "m", "a": "수호의", "t": "분신이 사라지면 보호막 {n}", "fx": "clone_guard"},
	"a_wait_heal": {"s": "a", "r": "m", "a": "양생의", "t": "전투 중 처음 대기하면 체력 {n} 회복", "fx": "wait_heal", "v": 2},
	"a_ember_out": {"s": "a", "r": "r", "t": "불바닥이 꺼질 때 인접한 요괴에게 화상 +{n}", "fx": "ember_out"},
	"a_pair_heal": {"s": "a", "r": "r", "t": "요괴끼리 부딪히게 하면 체력 {n} 회복", "fx": "pair_heal"},
	"a_round_guard": {"s": "a", "r": "r", "t": "짝수 턴 시작 시 보호막 {n}", "fx": "round_guard", "v": 2},
	"a_echo": {"s": "a", "r": "u", "name": "메아리 방울", "base": "청동 방울", "t": "전투 중 첫 요괴 간 충돌 때 충돌 칸에 인접한 다른 적도 1턴 기절", "fx": "echo"},
	"a_flask": {"s": "a", "r": "u", "name": "불씨병", "base": "호리병", "t": "불바닥에서 걸어 나온 턴에 찌르면 맞은 자리에 2턴 불바닥", "fx": "flask"},
	"a_jade": {"s": "a", "r": "u", "name": "환생옥", "base": "옥패", "t": "전투 중 처음 두 요괴 이상을 한 행동에 쓰러뜨리면 체력 5 회복", "fx": "jade"},
}

## 필드에서는 회복약만 쓴다. 전투 소모품은 Fight.use_item에서 처리한다.
const CONS := {
	"herb": {"name": "약초", "desc": "체력 +%d" % HERB, "heal": HERB},
	"peach": {"name":"반도", "desc":"체력 +8", "heal":8},
	"antidote": {"name":"해독단", "desc":"독과 화상을 모두 없앤다."},
	"diamond": {"name":"금강단", "desc":"이번 턴 방어 +3.", "stat":"def", "bonus":3, "turns":1},
	"stride": {"name":"신행부", "desc":"이번 턴 이동 +4.", "stat":"move", "bonus":4, "turns":1},
	"flame_seal": {"name":"화염부", "desc":"4칸 안의 땅과 상하좌우에 3턴간 불을 놓는다. 그 위의 적은 즉시 화상 +1."},
	"frost_seal": {"name":"빙결부", "desc":"4칸 안의 물과 상하좌우 물을 얼린다. 전투가 끝날 때까지 걸을 수 있다."},
	"blink": {"name":"축지부", "desc":"4칸 안의 빈 땅으로 순간이동한다. 이동력은 다시 차지 않는다."},
	"might": {"name":"괴력단", "desc":"이번 턴 공격 +3. 기본 공격과 기술의 직접 피해에 적용된다.", "stat":"atk", "bonus":3, "turns":1},
	"reset": {"name":"환원단", "desc":"모든 기술의 남은 쿨타임을 2턴 줄인다."},
	"revive": {"name":"구명단", "desc":"전투 중 쓰러지면 자동으로 하나를 써서 체력 5로 살아난다."},
	"geumgang": {"name":"역사부", "desc":"3턴 동안 공격 +1. 기본 공격과 기술의 직접 피해에 적용된다.", "stat":"atk", "bonus":1, "turns":3},
	"cheolgap": {"name":"철갑 부적", "desc":"3턴 동안 방어 +1.", "stat":"def", "bonus":1, "turns":3},
	"chukji": {"name":"경신 부적", "desc":"3턴 동안 이동 +1.", "stat":"move", "bonus":1, "turns":3},
}
const CONS_ORDER := ["herb","peach","antidote","diamond","stride","flame_seal","frost_seal","blink","might","reset","revive","geumgang","cheolgap","chukji"]
const TARGET_ITEMS := ["flame_seal","frost_seal","blink"]
const BOX_ITEMS := ["geumgang","cheolgap","chukji","peach","antidote","diamond","stride","flame_seal","frost_seal","blink","might","reset","revive"]
const CHARMS := ["geumgang", "cheolgap", "chukji"]


# ---------- 장비 만들기 ----------
## 장비 하나: {lv 착용 레벨, s 칸, rar 등급, ch 주인(무기만, 아니면 ""), base 바탕, name, lines: [AFX 키]}. slot이 ""면 칸도 무작위
static func make(rng: RandomNumberGenerator, rar: String, slot := "", ch := "wukong", level := 1) -> Dictionary:
	var s: String = slot if slot != "" else String(SLOTS[rng.randi_range(0, SLOTS.size() - 1)])
	var pool := []
	var uniques := []
	for k in AFX:
		var a: Dictionary = AFX[k]
		if a.s != s or not _for(a, ch):
			continue
		if a.r == "u":
			uniques.append(k)
		elif a.r == "m" or rar == "r":
			pool.append(k)
	if rar == "u":
		var key: String = uniques[rng.randi_range(0, uniques.size() - 1)]
		var item: Dictionary = AFX[key]
		var extra: String = pool[rng.randi_range(0, pool.size() - 1)]
		return {"lv": tier(level), "s": s, "rar": rar, "ch": ch if s == "w" else "", "base": item.base,
			"name": item.name, "lines": [key, extra]}
	var lines := []
	var want := 2 if rar == "r" else 1
	while lines.size() < want and not pool.is_empty():
		var k: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		if not lines.any(func(l): return _clash(l, k)):
			lines.append(k)
	if rar == "r" and not lines.any(func(l): return AFX[l].r == "r"):   # 희귀는 희귀 전용 줄을 하나 이상
		var rr := []
		for k in AFX:
			var a: Dictionary = AFX[k]
			if a.s == s and a.r == "r" and _for(a, ch) and not _clash(lines[0], k):
				rr.append(k)
		if not rr.is_empty():
			var pick: String = rr[rng.randi_range(0, rr.size() - 1)]
			if lines.size() > 1:
				lines[1] = pick
			else:
				lines.append(pick)
	var bases: Array = BASE.w[ch] if s == "w" else BASE[s]
	var base: String = bases[rng.randi_range(0, bases.size() - 1)]
	var name := "%s %s" % [PREFIX[rng.randi_range(0, PREFIX.size() - 1)], base] if rar == "r" else ("%s %s" % [AFX[lines[0]].get("a", ""), base]).strip_edges()
	return {"lv": tier(level), "s": s, "rar": rar, "ch": ch if s == "w" else "", "base": base, "name": name, "lines": lines}


## 착용 장비의 기존 이름과 효과를 남기고 충돌하지 않는 희귀 전용 효과를 더한다.
static func reforge(it: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	if it.rar != "m":
		return {}
	var pool := []
	for k in AFX:
		var a: Dictionary = AFX[k]
		if a.s == it.s and a.r == "r" and _for(a, it.ch) and not _clash(it.lines[0], k):
			pool.append(k)
	if pool.is_empty():
		return {}
	var result := it.duplicate(true)
	result.rar = "r"
	result.lines.append(pool[rng.randi_range(0, pool.size() - 1)])
	return result


static func _for(a: Dictionary, ch: String) -> bool:
	return not a.has("ch") or a.ch == ch


static func _clash(a: String, b: String) -> bool:
	return a == b or AFX[a].get("no", "") == b or AFX[b].get("no", "") == a


## 같은 장비로 본다: 칸이 같고 효과 줄이 같다(이름 바탕·줄 차례가 달라도)
static func same(a: Dictionary, b: Dictionary) -> bool:
	if a.get("rar") == "u" and b.get("rar") == "u":
		return a.name == b.name
	if a.s != b.s or a.lines.size() != b.lines.size():
		return false
	return a.lines.all(func(l): return b.lines.has(l))


## n개를 서로 다르게(칸과 효과 줄이 같으면 다시 뽑는다). rars: 칸마다 등급
static func distinct(rng: RandomNumberGenerator, rars: Array, level := 1) -> Array:
	var out := []
	for rar in rars:
		var it := make(rng, rar)
		for g in 20:
			if not out.any(func(o): return same(o, it)):
				break
			it = make(rng, rar)
		it.lv = tier(level)
		out.append(it)
	return out


## 고유와 희귀 확률은 서로 독립된 구간으로, 나머지는 일반이다.
static func _grade(rng: RandomNumberGenerator, unique: int, rare: int) -> String:
	var roll := rng.randf() * 100.0
	if roll < unique:
		return "u"
	return "r" if roll < unique + rare else "m"


## 붉은 궤짝: 셋 중 하나를 고른다. 등급은 한 번만 굴려 셋이 같다
static func chest_opts(rng: RandomNumberGenerator, level := 1) -> Array:
	var rar := _grade(rng, BOX_UNIQUE, BOX_RARE)
	return distinct(rng, [rar, rar, rar], level)


## 무리를 물리친 뒤 떨어지는 장비({}면 없음). 정예는 꼭, 절반은 희귀. 요기가 짙을수록 희귀가 잘 나온다
static func drop(rng: RandomNumberGenerator, stage: int, elite: bool, hero_lv := 1) -> Dictionary:
	if elite:
		return make(rng, _grade(rng, ELITE_UNIQUE, ELITE_RARE), "", "wukong", roll_level(rng, hero_lv, true))
	if rng.randf() * 100.0 >= DROP:
		return {}
	var rare := DROP_RARE + RARE_YOGI * (maxi(1, stage) - 1)
	return make(rng, _grade(rng, DROP_UNIQUE, rare), "", "wukong", roll_level(rng, hero_lv))


## 첫 방문에 정해진 재고를 그대로 보관한다. left가 없는 장비도 처음에는 한 개다.
static func shop_gear(rng: RandomNumberGenerator, hero_lv := 1) -> Array:
	var out := distinct(rng, ["m", "m", "m", "r", "r", "r"])
	for it in out:
		it.lv = roll_level(rng, hero_lv)
	return out


static func shop_stock(rng: RandomNumberGenerator, hero_lv := 1) -> Array:
	var out := shop_gear(rng, hero_lv)
	out.append({"cons":"herb", "left":2, "price":12})
	out.append({"cons":"peach", "price":20})
	var pool := CONS_ORDER.slice(2)
	for i in 3:
		var k: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		var cost := 25 if k in ["revive", "reset"] else (20 if k in CHARMS or k == "might" else 15)
		out.append({"cons":k, "price":cost})
	var subs := Skills.SUBS.duplicate()
	for i in 2:
		out.append({"mat":subs.pop_at(rng.randi_range(0, subs.size() - 1)), "price":25})
	out.append({"mat":Skills.MAINS[rng.randi_range(0, Skills.MAINS.size() - 1)], "price":40})
	return out


static func price(it: Dictionary) -> int:
	return it.price if it.has("price") else PRICE[it.rar]


static func sell_price(it: Dictionary) -> int:
	return SELL[it.rar]


## 작은 함을 열면: 엽전 또는 소모품 하나
static func small_box(rng: RandomNumberGenerator) -> String:
	var x := rng.randf() * 100.0
	if x < SMALL_COIN:
		return "coin"
	if x < SMALL_COIN + SMALL_HERB:
		return "herb"
	return BOX_ITEMS[rng.randi_range(0, BOX_ITEMS.size() - 1)]


# ---------- 효과·능력치 ----------
const MAX_LEVEL := 30

static func tier(level: int) -> int:
	return clampi(level - level % 5, 1, MAX_LEVEL)


static func level_of(it: Dictionary) -> int:
	return int(it.get("lv", 1))


static func roll_level(rng: RandomNumberGenerator, hero_lv: int, premium := false) -> int:
	var current := tier(hero_lv)
	var upcoming := tier(hero_lv + 1)
	if upcoming > current and rng.randi_range(1, 100) <= (70 if premium else 30):
		return upcoming
	return current


static func level_up(it: Dictionary, hero_lv: int) -> Dictionary:
	var target := tier(hero_lv)
	if level_of(it) >= target:
		return {}
	var upgraded := it.duplicate(true)
	upgraded.lv = target
	return upgraded


## 설명과 실제 효과가 같은 수치를 쓴다. 숫자가 없는 특성과 고유 효과는 고정.
static func power(a: Dictionary, level: int) -> int:
	var base := int(a.get("v", 1))
	if level < 5 or a.r == "u" or a.fx in ["deep", "open", "last", "water_walk", "fire_walk", "antidote", "cleanse"]:
		return base
	var step := floori(level / 5.0)
	match a.fx:
		"xp":
			return base + 5 * step
		"hp", "open_guard":
			return base + 2 * step
		"atk", "def", "tech", "sd", "move", "first_move", "low_move", "kill_move", "stun_move", "lone_move", "wet_move", "push_stun", "melee_guard", "burn_armor", "ranged":
			return base + floori(level / 10.0)
		"first_cd", "stretch_cd", "kill_cd", "clone_cd", "multi_cd", "wait_cd":
			return base + floori(level / 15.0)
	return base + step


static func lines_of(it: Dictionary, previous_level := 0) -> Array:
	var out := []
	for l in it.lines:
		var a: Dictionary = AFX[l]
		var n := power(a, level_of(it))
		var value := str(n)
		var extra := "+%d" % (n - 1) if n > 1 else ""
		if previous_level > 0:
			var before := power(a, previous_level)
			if before != n:
				value = "%d → %d" % [before, n]
				extra = "+%d → +%d" % [before - 1, n - 1]
		out.append(a.t.format({"n": value, "extra": extra}))
	return out


## 줄마다 등급(lines_of와 같은 순서): "m" 일반 줄 · "r" 희귀 전용 줄 · "u" 고유 줄. 글 색을 가른다
static func line_rars(it: Dictionary) -> Array:
	return it.lines.map(func(l): return String(AFX[l].r))


static func who(it: Dictionary) -> String:
	return "%s 전용" % CHARS[it.ch].name if String(it.ch) != "" else "누구나"


static func can_wear(m: Dictionary, it: Dictionary) -> bool:
	return int(m.get("lv", 1)) >= level_of(it) and (String(it.get("ch", "")) == "" or it.ch == m.id)


static func requirement(m: Dictionary, it: Dictionary) -> String:
	if int(m.get("lv", 1)) < level_of(it):
		return "착용 요구 Lv.%d · 현재 Lv.%d" % [level_of(it), m.get("lv", 1)]
	return who(it)


static func label(it: Dictionary) -> String:
	return "Lv.%d %s" % [level_of(it), it.name]


## 끼고 있는 장비의 효과 합: {fx 이름: 크기}
static func fx(m: Dictionary) -> Dictionary:
	var g := {}
	var eq: Dictionary = m.get("eq", {})
	for s in SLOTS:
		var it = eq.get(s)
		if it == null:
			continue
		for l in it.lines:
			var a: Dictionary = AFX[l]
			g[a.fx] = int(g.get(a.fx, 0)) + power(a, level_of(it))
	return g


## 능력치(바탕 + 장비): max 최대 체력 · atk 공격 · def 방어 · move 이동 · tech 기술
static func stats(m: Dictionary) -> Dictionary:
	var c: Dictionary = CHARS.get(m.id, CHARS.wukong)
	var g := fx(m)
	return {"max": int(m.max) + int(g.get("hp", 0)), "atk": int(c.atk) + int(g.get("atk", 0)) + up_of(m, "atk"),
		"def": int(c.def) + int(g.get("def", 0)) + up_of(m, "def"), "move": int(c.move) + int(g.get("move", 0)) + up_of(m, "move"),
		"tech": int(c.tech) + int(g.get("tech", 0)) + up_of(m, "tech")}


## 능력치 점으로 올린 만큼(m.ups)
static func up_of(m: Dictionary, k: String) -> int:
	return int(m.get("ups", {}).get(k, 0))


## 능력치 점 하나로 k를 +1(점이 없으면 false). 되돌리지 않는다
static func raise(m: Dictionary, k: String) -> bool:
	if int(m.get("pts", 0)) <= 0:
		return false
	m["pts"] = int(m.pts) - 1
	if not m.has("ups"):
		m["ups"] = {}
	m.ups[k] = up_of(m, k) + 1
	return true


static func max_hp(m: Dictionary) -> int:
	return int(m.max) + int(fx(m).get("hp", 0))


## m의 s칸에 it(null이면 뺀다)을 끼고 원래 낀 것을 돌려준다. 잃은 체력은 그대로(최대 체력이 바뀌면 지금 체력도 같은 만큼, 1 아래로는 안 간다)
static func wear(m: Dictionary, s: String, it) -> Variant:
	if it != null and (it.get("s", s) != s or not can_wear(m, it)):
		return it
	var lost := max_hp(m) - int(m.hp)
	var old = m.eq.get(s)
	m.eq[s] = it
	var mx := max_hp(m)
	m.hp = clampi(mx - lost, 1, mx)
	return old


## 체력 n 회복(최대 체력까지). 실제로 오른 만큼
static func heal(m: Dictionary, n: int) -> int:
	var b := int(m.hp)
	m.hp = mini(max_hp(m), b + n)
	return int(m.hp) - b


static func count(items: Dictionary) -> int:
	var n := 0
	for k in items:
		n += int(items[k])
	return n


## 필드 사용 가능 여부. 전투에서는 Fight.item_reason을 쓴다.
static func cant_use(m: Dictionary, k: String) -> String:
	if not CONS.has(k):
		return "알 수 없는 물건이다"
	if not CONS[k].has("heal"):
		return "쓰러질 때 자동으로 쓴다" if k == "revive" else "전투 중에만 쓸 수 있다"
	return "체력이 가득하다" if int(m.hp) >= max_hp(m) else ""


static func use(m: Dictionary, items: Dictionary, k: String) -> String:
	if int(items.get(k, 0)) <= 0:
		return "없다"
	var why := cant_use(m, k)
	if why != "":
		return why
	heal(m, CONS[k].heal)
	spend(items, k)
	return ""


static func spend(items: Dictionary, k: String) -> void:
	items[k] = int(items[k]) - 1
	if items[k] <= 0:
		items.erase(k)


static func usage(k: String) -> String:
	if CHARMS.has(k):
		return "전투 부적"
	if CONS[k].has("heal"):
		return "필드 · 전투"
	return "자동 사용" if k == "revive" else "전투 전용"
