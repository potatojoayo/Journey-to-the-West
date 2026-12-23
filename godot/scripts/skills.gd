class_name Skills
extends RefCounted
## 손오공 스킬 데이터. 손오공 스킬 개편안 2와 조작 간소화안 기준.
## 규칙(무엇이 어떻게 맞나)은 Fight에, 여기는 이름 · 쿨타임 · 겨누는 법 · 설명 · 강화 글과 파티원 딕셔너리에 붙는 배운 것들만.
## - 파티원 m: "sk" {스킬 id → 고른 강화 글자들("" · "A" · "AB" · "ABA")} · "acts" [배운 액티브 id, 배운 차례(수 제한 없음)] ·
##   "on" [켠 액티브 id, 전투 스킬 칸 3~6 차례(ACTIVE_SLOTS까지)] · "pas" [패시브 id]
##   고유 기술은 처음부터 sk에 있고 acts에는 없다. 전투에서는 켠 액티브만 쓴다(전투 유닛 sk에도 켠 것만 넘긴다)
## - 강화: 스킬마다 3레벨, 레벨마다 A·B 중 하나(고르면 못 바꾼다). up(m, id, 레벨)이 그 레벨에서 고른 글자.
##   화면에서는 강화를 '연마', 레벨을 경지 이름으로 쓴다(TIERS: 배우기만 함 입문 → 소성 → 대성 → 극의, tier(레벨)), 연마 갈래는 A · B(BRANCHES)
## - 깨달음과 재료(깨달음과 스킬 조합.html): 레벨이 오르면 깨달음 1(파티원 "wis"), 재료는 파티 공용 주머니(RoomDesign.mats).
##   기술창에서 깨달음 1 + 재료로 배운다: 액티브 = 주재료(계통) + 부재료(쓰임) 각 1(GRID), 패시브 = PAS_COST,
##   강화 = 처음 배울 때 쓴 주재료 1·2·3개(늘어나라 여의봉!은 현철).
## - aim(겨누는 법): dir 네 방향 · self 자기 둘레(자신·Enter) · cell 노란 칸 하나 · unit 요괴(분신) 하나 · cells2 빈 칸 둘(하나씩)

const ACTIVE_SLOTS := 4   # 켤 수 있는 액티브 수(전투 스킬 칸 3~6). 배우는 수는 제한 없다
const SIG := "stretch"

## id → {name, cd, aim, what(한 줄), desc, q[3](레벨마다 묻는 것), up[3] = [A 이름, A 글, B 이름, B 글]}
const DEFS := {
	"stretch": {"name": "늘어나라 여의봉!", "cd": 3, "aim": "dir", "what": "일직선의 첫 요괴나 분신을 봉 끝까지 민다",
		"desc": "일직선 4칸의 첫 대상을 봉 끝까지 민다. 요괴는 피해 2를 받고 분신은 밀리기만 한다.",
		"q": ["사거리와 충돌", "내장파열이냐 정수리 깨기냐", "마무리"],
		"up": [["늘어나라!", "사거리 +2칸", "천근봉", "충돌 피해 +2"],
			["내장파열", "부딪힌 요괴에게 출혈 +2", "정수리 깨기", "기절한 요괴에게 피해 +4"],
			["몰아붙이기", "부딪힌 요괴도 봉 끝까지 함께 민다.", "눌러 두기", "부딪히지 않아도 기절시킨다."]]},
	"swing": {"name": "휘두르기", "cd": 3, "aim": "self", "what": "둘레 8칸 2 피해, 바깥으로 민다",
		"desc": "둘레 8칸의 요괴에게 2 피해를 주고 바깥으로 1칸 민다.",
		"q": ["날릴까 칠까", "균형 깨기", "마무리"],
		"up": [["멀리 날리기", "바깥으로 2칸 민다.", "눌러 치기", "밀지 않고 피해 +1."],
			["골병", "맞은 요괴는 2턴 취약해진다.", "깨진 균형", "이미 기절하거나 약해진 요괴에게 피해 +2."],
			["큰 원", "5×5로 넓혀 바깥부터 친다.", "한 바퀴 더", "범위에 남은 요괴에게 2 피해를 한 번 더 준다."]]},
	"flurry": {"name": "난타", "cd": 3, "aim": "unit", "what": "붙은 요괴를 세 번 치며 따라붙는다",
		"desc": "붙은 요괴를 세 번 친다. 매번 1 피해를 주고 1칸 밀며 따라붙는다. 막히면 매번 충돌한다.",
		"q": ["몰아치는 법", "세 번의 타격", "마무리"],
		"up": [["본보기", "쓰러뜨리면 그 둘레 8칸의 요괴가 2턴 취약해진다.", "끌며 치기", "물러나며 당긴다. 등 뒤 요괴를 밀고 막히면 오공과 충돌한다."],
			["잔상", "처음 비는 칸에 털 분신을 남긴다.", "혼쭐", "세 번 다 맞으면 기절한다. 충돌로 기절했다면 2턴."],
			["모진 매", "이미 기절했거나 취약한 요괴에게 매번 피해 +1.", "늘려 치기", "마지막은 당기지 않고 오공 앞 5칸째까지 민다."]]},
	"hair": {"name": "분신술", "cd": 5, "aim": "cells2", "what": "분신 둘을 세워 벽과 미끼로 쓴다",
		"desc": "3칸 안에 털 분신 둘을 세운다. 요괴는 분신을 먼저 노린다.",
		"q": ["버티기", "분신이 할 일", "수와 터뜨리기"],
		"up": [["오래 버티기", "분신이 1턴 더 남는다.", "가시털", "분신을 친 요괴에게 출혈 +1"],
			["찌르기", "분신도 찌른다. 대신 분신 -1", "자리 바꾸기", "차례마다 한 번, 분신과 자리를 바꾼다."],
			["분신 +1", "분신이 하나 더 선다.", "펑!", "분신을 쓰러뜨린 요괴는 기절한다."]]},
	"slam": {"name": "장대 내려꽂기", "cd": 3, "aim": "cell", "what": "뛰어내려 앞줄 한 줄을 기절시킨다",
		"desc": "3칸 안으로 뛰어내려 앞쪽 4칸의 요괴에게 2 피해를 주고 기절시킨다.",
		"q": ["무엇을 치나", "뛰는 길", "마무리"],
		"up": [["긴 장대", "앞쪽 6칸을 친다.", "넓은 장대", "앞쪽 2칸을 세 줄 너비로 친다."],
			["넘으며 걷어차기", "뛰어넘은 요괴도 2 피해 + 기절", "착지 충격", "내린 자리 둘레의 요괴를 1칸 민다."],
			["불타는 장대", "내리친 칸이 3턴 동안 불바닥이 된다.", "혼절시키기", "기절이 2턴 이어진다."]]},
	"stomp": {"name": "발구르기", "cd": 4, "aim": "self", "what": "둘레 8칸을 기절시킨다",
		"desc": "주변 8칸의 요괴를 모두 기절시킨다.",
		"q": ["칠까 밀까", "들어갈까 빠질까", "마무리"],
		"up": [["묵직한 발", "2 피해도 준다.", "밀쳐내기", "기절한 요괴를 1칸 민다."],
			["뛰어 찍기", "2칸 안으로 뛰어든 뒤 구른다.", "찍고 뛰기", "구른 뒤 2칸 안으로 뛰어 나간다."],
			["땅울림", "범위가 5×5로 넓어진다.", "혼절시키기", "기절이 2턴 이어진다."]]},
	"vault": {"name": "여의봉 넘기기", "cd": 3, "aim": "cell", "what": "붙은 요괴를 너머로 던져 패대기친다",
		"desc": "붙은 요괴에게 2 피해를 주고, 너머 4칸 안에 패대기쳐 기절시킨다.",
		"q": ["던지는 법", "착지 충격", "마무리"],
		"up": [["구슬치기", "부딪힌 요괴가 고른 칸까지 대신 날아간다.", "멀리 던지기", "6칸까지 던진다. 4칸 이상 떨어져 착지하면 피해 +2."],
			["땅울림", "기절하거나 취약한 적을 던지면 착지칸 상하좌우 적도 충돌한다.", "바닥에 갈기", "던진 적이 충돌하면 출혈 +2. 이미 기절했다면 +3."],
			["한곳에 모아", "착지칸 중심 5×5 바깥 고리의 적을 1칸 당긴다.", "대자로 뻗기", "던진 적과 부딪힌 적이 2턴 기절한다."]]},
	"ram": {"name": "근두운 박치기", "cd": 3, "aim": "dir", "what": "날아가 들이받아 2칸 민다",
		"desc": "일직선 6칸까지 날아가 처음 부딪힌 요괴에게 2 피해를 주고 2칸 민다.",
		"q": ["멀리 밀까 세게 칠까", "기절이냐 가속이냐", "마무리"],
		"up": [["몰아붙이기", "요괴를 밀며 끝까지 함께 날아간다.", "묵직한 박치기", "피해 +2"],
			["들이받아 기절", "들이받은 요괴는 늘 기절한다.", "가속", "날아온 칸 수만큼 피해 +1"],
			["혼절시키기", "기절이 2턴 이어진다.", "충돌 강화", "이 기술로 생긴 충돌 피해 +2"]]},
	"pull": {"name": "이리오너라", "cd": 3, "aim": "unit", "what": "옷깃을 걸어 끌어와 박치기, 기절",
		"desc": "직선 2~5칸의 요괴를 끌어와 박치기한다. 2 피해 + 기절",
		"q": ["몰아올까 넋을 뺄까", "버틸까 박살 낼까", "남겨 둘까 이어 갈까"],
		"up": [["몰아오기", "사이의 요괴까지 함께 끌려온다.", "넋 빼기", "박치기를 맞은 요괴는 2턴 취약해진다."],
			["빼앗은 기운", "박치기를 맞히면 체력을 기술만큼 회복한다.", "박살 내기", "기절한 요괴에게 박치기 피해 +3"],
			["허수아비", "끌려 나간 자리에 털 분신이 선다.", "단숨에", "쓰고 나서도 행동이 남는다."]]},
	"throw": {"name": "여의봉 던지기", "cd": 3, "aim": "unit", "what": "먼 요괴의 머리를 맞혀 기절",
		"desc": "직선 2~7칸의 첫 요괴에게 여의봉을 던져 기절시킨다.",
		"q": ["칠까 꽂을까", "밀까 따라갈까", "마무리"],
		"up": [["묵직한 봉", "2 피해도 준다.", "꽂히는 봉", "봉이 요괴 뒤에 꽂혀 2턴 동안 길을 막는다."],
			["튕겨 내기", "맞은 요괴를 1칸 민다.", "봉 따라가기", "던진 뒤 그 요괴 앞까지 날아간다."],
			["손에 익다", "쿨타임 -1", "혼절시키기", "기절이 2턴 이어진다."]]},
	"swap": {"name": "몸 바꾸기", "cd": 3, "aim": "unit", "what": "4칸 안 요괴·분신과 교환. 요괴는 2 피해와 기절",
		"desc": "4칸 안의 요괴나 분신과 자리를 바꾼다. 바뀐 요괴에게 2 피해를 주고 기절시킨다.",
		"q": ["속일까 떨어뜨릴까", "바꾼 뒤의 변신", "극의"],
		"up": [["눈속임", "출발지 둘레 8칸의 적들이 다음 차례에 바뀐 대상을 먼저 노린다.", "곤두박질", "뛰어올라 바꾼다. 낙하 충돌 피해 2, 둘레 8칸에 1. 분신은 안전하다."],
			["분신백변", "도착지 둘레에 분신 둘을 세운다. 분신술 연마도 적용된다.", "석원숭이", "도착 즉시 바위로 둔갑한다. 바위 둔갑 연마도 적용된다."],
			["신출귀몰", "몸 바꾸기가 행동을 소모하지 않는다.", "천변만화", "다음 턴 한 번 더 쓸 수 있다. 다시 쓰면 그때부터 쿨타임이 돈다."]]},
	"rock": {"name": "바위 둔갑", "cd": 4, "aim": "self", "what": "바위가 되어 버티고, 친 요괴를 튕겨 낸다",
		"desc": "다음 턴까지 바위가 되어 피해를 받지 않는다. 손오공을 친 요괴는 튕겨 나간다.",
		"q": ["찌를까 울릴까", "밀어낼까 터뜨릴까", "마무리"],
		"up": [["가시 바위", "튕겨 낼 때 2 피해도 준다.", "울리는 바위", "튕겨 나간 요괴는 기절한다."],
			["굴러 내리기", "둔갑할 때 둘레의 요괴를 1칸씩 민다.", "내장파열", "튕겨 나가 부딪힌 요괴에게 출혈 +2"],
			["손에 익다", "쿨타임 -1", "혼절시키기", "기절이 2턴 이어진다."]]},
	"needle": {"name": "여의봉 바늘", "cd": 3, "aim": "dir", "what": "한 줄을 꿰뚫어 출혈을 건다",
		"desc": "일직선 4칸을 꿰뚫어 줄 위의 요괴 모두에게 출혈 +2",
		"q": ["당길까 깊이 찌를까", "터뜨릴까 찢을까", "마무리"],
		"up": [["꿰어 당기기", "맨 끝 요괴를 바로 앞까지 끌어온다.", "깊이 찌르기", "출혈 +3, 사거리 6칸"],
			["터뜨리기", "쌓인 출혈만큼 바로 피해를 준다.", "찢어진 상처", "꿰뚫린 요괴는 다음에 부딪힐 때 출혈 +2"],
			["급소 찌르기", "기절한 요괴는 출혈을 두 배로 받는다.", "꿰미", "꿰뚫은 요괴 수만큼 출혈 +1"]]},
	"fly": {"name": "날벌레 둔갑", "cd": 3, "aim": "unit", "what": "등 뒤로 날아가 기습한다",
		"desc": "4칸 안 요괴의 등 뒤 빈칸에 내려 2 피해(뒷치기 +1). 이미 기절했다면 출혈 +2.",
		"q": ["날갯짓", "기습", "마무리"],
		"up": [["모기", "이미 출혈 중인 적을 치면 기술+1만큼 회복한다.", "나비", "사거리 5칸. 뒤가 막히면 뒤쪽 대각선에 내린다."],
			["귓속 윙윙", "적이 오공을 등지고 2턴 약해진다.", "벗어 놓은 털", "출발칸에 털 분신을 남긴다."],
			["벌 떼", "표적에 붙은 다른 적에게 출혈 +2. 이미 출혈 중이면 2 피해도 준다.", "쏘고 빠지기", "기습 후 출발칸으로 돌아간다. 남긴 분신과는 자리를 바꾼다."]]},
	"ride": {"name": "근두운", "cd": 3, "aim": "cell", "what": "날아가 착지하며 붙은 적을 약화한다",
		"desc": "5칸 안 빈 땅에 내려 상하좌우 요괴에게 2 피해와 약화 2턴을 준다.",
		"q": ["나는 법", "착지", "마무리"],
		"up": [["넓은 구름", "대각선을 포함해 둘레 8칸을 친다.", "구름 다리", "사거리 7칸. 4칸 이상 날면 보호막 2를 얻는다."],
			["구름 꼬리", "출발칸에 털 분신을 남긴다.", "천근 착지", "이미 기절하거나 약해진 적에게 피해 +2."],
			["구름 골짜기", "착지 공격 전에 5×5 바깥 고리의 적을 1칸 당긴다.", "한 바퀴 돌아", "공격 후 출발칸으로 돌아간다. 남긴 분신과는 자리를 바꾼다."]]},
	"flame": {"name": "불길 돋우기", "cd": 3, "aim": "dir", "what": "전방 3칸에 불길을 일으켜 화상 +1",
		"desc": "앞 3칸에 1 피해와 화상 +1. 2턴간 불바닥을 남긴다. 기존 불바닥에서는 양옆 1칸까지 번진다.",
		"q": ["불길의 모양", "바람과 불", "마무리"],
		"up": [["길게 불기", "사거리 5칸. 4~5칸 거리의 적에게 피해 +2.", "활활 타올라라", "폭 3칸, 깊이 2칸으로 불길을 넓힌다."],
			["불어 날리기", "불바닥을 만든 뒤 맞은 적을 진행 방향으로 1칸 민다.", "꺼지지 않는 불씨", "불바닥이 3턴 지속된다. 이미 화상 중인 적에게 피해 +2."],
			["화염산", "다음 아군 턴 시작에 오공의 칸을 빼고 불이 상하좌우로 한 칸 번진다. 새 불바닥의 적에게 화상 +1.", "불난 데 부채질", "이미 쌓인 화상만큼 즉시 추가 피해를 준다. 기존 화상은 유지한다."]]},
	"wind": {"name": "회오리바람", "cd": 4, "aim": "cell", "what": "바깥의 적을 끌어모아 약화한다",
		"desc": "4칸 안 한 곳을 중심으로 5×5 바깥 고리의 적을 1칸 당기고 안쪽 3×3에 약화 2턴.",
		"q": ["바람길", "몰아치기", "마무리"],
		"up": [["되감는 바람", "다음 라운드 적 행동 후 벼락 전에 한 번 더 당긴다.", "좁은 골짜기", "오공과 중심을 잇는 방향의 5칸 줄로 양옆 적을 당기고 그 줄을 약화한다."],
			["모래바람", "서로 충돌한 요괴에게 각각 출혈 +2. 한 번씩만 적용한다.", "거센 바람", "모인 적 중 다른 요괴와 붙은 적에게 2 피해."],
			["눈 속의 원숭이", "첫 바람 직전 중심에 분신을 세운다. 막히면 바로 곁에 세운다.", "거꾸로 부는 바람", "첫 바람으로 모은 뒤 중심에 가장 가까운 적 하나를 기절시킨다."]]},
	"cloud": {"name": "벼락 부르기", "cd": 4, "aim": "cell", "what": "요괴 차례 끝에 중심 4, 둘레 2 피해와 감전·화상",
		"desc": "5칸 안에 먹구름을 띄운다. 요괴 차례 끝에 중심에 4, 둘레 8칸에 2 피해를 주고 감전시킨다. 마른 칸에 불을 붙여 화상 +1.",
		"q": ["덫이냐 저격이냐", "모을까 취약하게 할까", "마무리"],
		"up": [["먹구름 키우기", "감전 범위만 5×5로 넓어진다.", "마른하늘에 날벼락", "즉시 떨어진다. 피해 범위는 그대로, 감전은 중심만."],
			["휘몰아치는 구름", "벼락 전에 바로 바깥의 요괴를 끌어들인다.", "뇌진탕", "벼락으로 감전된 요괴에게 취약 2턴."],
			["천벌", "중심 피해가 6으로 늘고 중심 요괴를 추적한다.", "머무는 구름", "다음 요괴 차례에 한 번 더 떨어진다."]]},
}
const ACTIVE_ORDER := ["swing", "flurry", "hair", "slam", "stomp", "vault", "ram", "pull", "throw", "swap", "rock", "needle", "cloud", "fly", "ride", "flame", "wind"]

## 패시브(각각 한 번씩).
const PASSIVES := {
	"eyes": {"name": "화안금정", "desc": "약화·취약 상태이거나 내 분신에 붙은 적은 옆에서 직접 쳐도 뒷치기가 된다."},
	"return": {"name": "돌아오는 여의봉", "desc": "다른 공격으로 뒷치기하면 늘어나라 여의봉!의 남은 쿨타임 -1. 라운드마다 한 번."},
	"hitrun": {"name": "치고 빠지기", "desc": "요괴를 쓰러뜨리면 2칸 더 움직일 수 있다."},
	"hardpoke": {"name": "힘껏 찌르기", "desc": "찌르기가 요괴를 2칸 민다."},
	"aimpoke": {"name": "노려 찌르기", "desc": "찌르기로 미는 요괴 뒤에 다른 요괴가 있으면 그쪽으로 민다."},
	"onehair": {"name": "털 한 가닥", "desc": "전투를 시작할 때 곁에 털 분신 하나가 선다."},
	"momentum": {"name": "기세", "desc": "한 행동으로 요괴 둘 이상을 맞히면 체력을 회복한다."},
	"slump": {"name": "나가떨어지기", "desc": "기절한 요괴를 밀면 멀리 날아가 부딪힌다."},
	"iron": {"name": "동두철액", "desc": "붙어서 손오공을 친 요괴를 1칸 튕겨 낸다."},
	"rush": {"name": "파죽지세", "desc": "기술로 요괴를 쓰러뜨리면 그 기술의 남은 쿨타임 -1. 한 행동에 한 번."},
	"wound": {"name": "상처를 노린다", "desc": "출혈이나 독에 걸린 요괴에게 피해 +1"},
	"furnace": {"name": "팔괘로 단련", "desc": "화상에 걸리지 않는다. 불바닥 위의 요괴를 밀면 화상 +2"},
	"tangle": {"name": "뒤엉키기", "desc": "오공이 요괴끼리 부딪히게 하면 둘 다 2턴 동안 공격력이 25% 낮아진다."},
	"launch": {"name": "날려 보내기", "desc": "밀어서 쓰러뜨린 요괴가 날아가 다른 요괴와 부딪힌다."},
}
const PASSIVE_ORDER := ["hitrun", "hardpoke", "aimpoke", "onehair", "momentum", "slump", "iron", "rush", "wound", "furnace", "tangle", "launch", "eyes", "return"]


# ---------- 파티원이 배운 것 ----------
## 처음 배운 것: 고유 기술만(강화 없음)
static func start(m: Dictionary) -> void:
	if not m.has("sk"):
		m["sk"] = {SIG: ""}
	if not m.has("acts"):
		m["acts"] = []
	if not m.has("on"):   # 켠 액티브가 없던 파티원: 배운 차례로 넷까지 켠다
		m["on"] = (m.acts as Array).slice(0, ACTIVE_SLOTS)
	if not m.has("pas"):
		m["pas"] = []


static func has(m: Dictionary, id: String) -> bool:
	return m.get("sk", {}).has(id)


## 고른 강화 글자들("" ~ "ABA")
static func ups(m: Dictionary, id: String) -> String:
	return String(m.get("sk", {}).get(id, ""))


## 강화 레벨(0~3)
static func level(m: Dictionary, id: String) -> int:
	return ups(m, id).length()


## 강화 레벨(0~3)의 화면 이름(경지)
const TIERS := ["입문", "소성", "대성", "극의"]


static func tier(lv: int) -> String:
	return TIERS[clampi(lv, 0, TIERS.size() - 1)]


## 연마 두 갈래("A" · "B")의 화면 이름
const BRANCHES := ["A", "B"]


## 레벨 lv(1~3)에서 고른 것("A" · "B" · 안 골랐으면 "")
static func up(m: Dictionary, id: String, lv: int) -> String:
	var s := ups(m, id)
	return s.substr(lv - 1, 1) if s.length() >= lv else ""


static func has_pas(m: Dictionary, id: String) -> bool:
	return m.get("pas", []).has(id)


## 고른 강화의 이름·글: [[이름, 글] …] (레벨 차례)
static func up_lines(m: Dictionary, id: String) -> Array:
	var out := []
	var s := ups(m, id)
	for i in s.length():
		var u: Array = DEFS[id].up[i]
		var k := 0 if s[i] == "A" else 2
		out.append([u[k], u[k + 1]])
	return out


# ---------- 깨달음과 재료 ----------
## 재료: 주재료 셋(계통, 요괴를 처음 이긴 방에서) · 부재료 넷(쓰임, 필드에서 채집). id는 깨달음과 스킬 조합.html과 같다
const MAINS := ["iron", "stone", "pill"]
const SUBS := ["seal", "feather", "leaf", "fang"]
const MAT_NAME := {"iron": "현철", "stone": "선석", "pill": "금단", "seal": "부적", "feather": "깃털", "leaf": "파초잎", "fang": "독니"}
## 액티브 조합표: 부재료(줄) × 주재료(칸, MAINS 차례).
const GRID := {
	"seal": ["pull", "rock", "flame"],
	"feather": ["vault", "swap", "ride"],
	"leaf": ["swing", "hair", "wind"],
	"fang": ["flurry", "fly", "cloud"],
}
## 패시브 조합(깨달음 1 + 재료), 조합표 차례.
const PAS_COST := [
	["hardpoke", ["seal", "fang"]], ["aimpoke", ["seal", "feather"]], ["tangle", ["seal", "leaf"]],
	["iron", ["iron", "iron"]], ["onehair", ["stone", "stone"]], ["eyes", ["stone", "pill"]],
	["return", ["iron", "pill"]], ["hitrun", ["feather", "fang"]], ["wound", ["fang", "fang"]],
	["furnace", ["pill", "pill"]], ["momentum", ["leaf", "leaf"]], ["rush", ["iron", "pill"]],
]


## 기술창 액티브 차례: 주재료(계통)마다 부재료 차례로 [id 또는 이름, 주재료, 부재료]
static func grid_list() -> Array:
	var out := []
	for k in MAINS.size():
		for sub in SUBS:
			out.append([GRID[sub][k], MAINS[k], sub])
	return out


## 게임에 있는 기술인가(조합표의 이름만 있는 칸은 아니다)
static func ready_in_game(t: String, id: String) -> bool:
	return PASSIVES.has(id) if t == "pas" else DEFS.has(id)


## 액티브(과 고유 기술)의 계통 주재료(강화에 쓴다). 조합표에 없으면 ""
static func main_of(id: String) -> String:
	if id == SIG:
		return "iron"
	for row in grid_list():
		if row[0] == id:
			return row[1]
	return ""


## 배우기·강화 하나({t: "new"|"up"|"pas", id})에 드는 재료(같은 것은 겹쳐 적는다). 깨달음 1은 따로. 정할 수 없으면 []
static func cost_of(m: Dictionary, o: Dictionary) -> Array:
	var id: String = o.id
	match String(o.t):
		"new":
			for row in grid_list():
				if row[0] == id:
					return [row[1], row[2]]
		"up":
			var mat := main_of(id)
			if mat == "":
				return []
			var out := []
			for i in level(m, id) + 1:   # 1강 1개 · 2강 2개 · 3강 3개
				out.append(mat)
			return out
		"pas":
			for pc in PAS_COST:
				if pc[0] == id:
					return (pc[1] as Array).duplicate()
	return []


## 재료 목록 → {재료: 개수}
static func tally(cost: Array) -> Dictionary:
	var out := {}
	for k in cost:
		out[k] = int(out.get(k, 0)) + 1
	return out


## 주머니 mats로 cost를 치르려면 모자란 개수({재료: 모자란 수})
static func missing(mats: Dictionary, cost: Array) -> Dictionary:
	var out := {}
	var need := tally(cost)
	for k in need:
		var n: int = int(need[k]) - int(mats.get(k, 0))
		if n > 0:
			out[k] = n
	return out


## 재료 목록 글: "현철 2 · 부적 1"
static func cost_text(cost: Array) -> String:
	var need := tally(cost)
	var parts := []
	for k in MAINS + SUBS:
		if need.has(k):
			parts.append("%s %d" % [MAT_NAME[k], need[k]])
	return " · ".join(parts)


## 기술창 한 줄이 지금 어떤가: {state, why}. state: ok 배울 수 있다 · near 하나 모자란다 · short 모자란다 ·
## nowis 재료는 있는데 깨달음이 없다 · done 배웠다/다 올렸다 · soon 게임에 아직 없다
static func check(m: Dictionary, mats: Dictionary, o: Dictionary) -> Dictionary:
	var t: String = o.t
	var id: String = o.id
	if not ready_in_game(t, id):
		return {"state": "soon", "why": "게임에 아직 없는 기술이다"}
	match t:
		"new":
			if has(m, id):
				return {"state": "done", "why": "이미 배웠다"}
		"up":
			if level(m, id) >= 3:
				return {"state": "done", "why": "극의에 이르렀다"}
			if main_of(id) == "":
				return {"state": "soon", "why": "조합표에 없는 기술이라 연마할 수 없다"}
		"pas":
			if has_pas(m, id):
				return {"state": "done", "why": "이미 익혔다"}
	var cost := cost_of(m, o)
	if cost.is_empty():
		return {"state": "soon", "why": "조합표에 없는 기술이다"}
	var miss := missing(mats, cost)
	var n := 0
	for k in miss:
		n += int(miss[k])
	if n > 0:
		var parts := []
		for k in MAINS + SUBS:
			if miss.has(k):
				parts.append("%s %d" % [MAT_NAME[k], miss[k]])
		return {"state": "near" if n == 1 else "short", "why": "재료가 모자란다: " + " · ".join(parts)}
	if int(m.get("wis", 0)) < 1:
		return {"state": "nowis", "why": "깨달음이 없다 · 레벨이 오르면 1 얻는다"}
	return {"state": "ok", "why": ""}


## 기술창 줄 차례: [묶음 이름, [{t, id} …]] 셋(고유 기술 · 액티브 · 패시브). 액티브는 조합표 차례(배웠으면 강화 줄),
## 조합표 밖에서 전에 배운 액티브가 있으면 뒤에(강화는 못 한다)
static func train_groups(m: Dictionary) -> Array:
	var acts := []
	for row in grid_list():
		acts.append({"t": "up" if has(m, row[0]) else "new", "id": row[0]})
	for id in m.get("acts", []):
		if main_of(id) == "":
			acts.append({"t": "up", "id": id})
	var pas := []
	for pc in PAS_COST:
		pas.append({"t": "pas", "id": pc[0]})
	return [["고유 기술", [{"t": "up", "id": SIG}]], ["액티브", acts], ["패시브", pas]]


## 필드·책갈피·알림 모두 지금 습득하거나 연마할 수 있는 기술만 센다. A/B는 한 기술이다.
static func ready_count(m: Dictionary, mats: Dictionary) -> int:
	if int(m.get("wis", 0)) <= 0 or mats.is_empty():
		return 0
	var n := 0
	for g in train_groups(m):
		for o in g[1]:
			if String(check(m, mats, o).state) == "ok":
				n += 1
	return n


## 이번 보상으로 바로 습득·연마할 수 있게 된 기술만 추린다. 첫 깨달음은 이미 재료가 있던 기술도 연다.
static func newly_available(m: Dictionary, mats: Dictionary, added: Dictionary, wisdom_gain := 0) -> Array:
	var first_wis := wisdom_gain > 0 and int(m.get("wis", 0)) == wisdom_gain
	if added.is_empty() and not first_wis:
		return []
	var before := mats.duplicate()
	for k in added:
		before[k] = int(mats[k]) - int(added[k])
	var learn := []
	var refine := []
	for g in train_groups(m):
		for o in g[1]:
			if check(m, mats, o).state != "ok":
				continue
			if not first_wis and missing(before, cost_of(m, o)).is_empty():
				continue
			if o.t == "up":
				refine.append(o)
			else:
				learn.append(o)
	return learn + refine


## 기술창에서 배운다: 깨달음 1과 재료를 쓰고 learn(pick = 강화면 "A"|"B"). 못 하면 false
static func train(m: Dictionary, mats: Dictionary, o: Dictionary, pick := "") -> bool:
	if String(check(m, mats, o).state) != "ok":
		return false
	var cost := cost_of(m, o)
	if not learn(m, o, pick):
		return false
	m["wis"] = int(m.wis) - 1
	for k in cost:
		mats[k] = int(mats[k]) - 1
	return true


## 켠 액티브(전투 스킬 칸 3~6 차례, 배운 것만)
static func on_list(m: Dictionary) -> Array:
	return (m.get("on", []) as Array).filter(func(id): return has(m, id))


static func is_on(m: Dictionary, id: String) -> bool:
	return on_list(m).has(id)


## 켤 칸(ACTIVE_SLOTS)이 다 찼나
static func on_full(m: Dictionary) -> bool:
	return on_list(m).size() >= ACTIVE_SLOTS


## 단축키 3~6 순서. 중간 빈 칸은 ""로 남겨 다른 기술의 키를 유지한다.
static func bindings(m: Dictionary) -> Array:
	return (m.get("on", []) as Array).map(func(id): return id if has(m, id) else "")


## 빈 문자열은 해제. 이미 장착한 기술은 이동하거나 대상 칸과 맞바꾼다.
static func bind_slot(m: Dictionary, id: String, slot: int) -> bool:
	start(m)
	if slot < 0 or slot >= ACTIVE_SLOTS:
		return false
	if id != "" and (id == SIG or not m.acts.has(id) or not has(m, id)):
		return false
	var keys := bindings(m)
	while keys.size() <= slot:
		keys.append("")
	var prev := keys.find(id) if id != "" else -1
	if prev >= 0:
		keys[prev] = keys[slot]
	keys[slot] = id
	while not keys.is_empty() and keys.back() == "":
		keys.pop_back()
	m.on = keys
	return true


## 후보 하나를 배운다. pick = 강화면 "A"|"B". 새 액티브는 수 제한 없이 배우고, 켤 칸이 남았으면 바로 켠다
static func learn(m: Dictionary, o: Dictionary, pick := "") -> bool:
	start(m)
	var id: String = o.id
	match String(o.t):
		"new":
			if has(m, id):
				return false
			m.acts.append(id)
			m.sk[id] = ""
			if not on_full(m):
				var free := bindings(m).find("")
				bind_slot(m, id, free if free >= 0 else m.on.size())
		"up":
			if not has(m, id) or level(m, id) >= 3 or not pick in ["A", "B"]:
				return false
			m.sk[id] = ups(m, id) + pick
		"pas":
			if has_pas(m, id):
				return false
			m.pas.append(id)
		_:
			return false
	return true
