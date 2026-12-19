class_name Skills
extends RefCounted
## 손오공 스킬 데이터: 고유 기술 늘어나라 여의봉! · 액티브 12종 · 패시브 11종과 강화(손오공 스킬.html의 게임 글 그대로).
## 이리오너라만 손오공 스킬 개편안 2.html을 따른다(스킬을 하나씩 써 보며 옮기는 중). 늘어나라 여의봉!의 강화는 아직 손오공 스킬.html 그대로.
## 규칙(무엇이 어떻게 맞나)은 Fight에, 여기는 이름 · 쿨타임 · 겨누는 법 · 설명 · 강화 글과 파티원 딕셔너리에 붙는 배운 것들만.
## - 파티원 m: "sk" {스킬 id → 고른 강화 글자들("" · "A" · "AB" · "ABA")} · "acts" [배운 액티브 id, 배운 차례(수 제한 없음)] ·
##   "on" [켠 액티브 id, 전투 스킬 칸 3~6 차례(ACTIVE_SLOTS까지)] · "pas" [패시브 id]
##   고유 기술은 처음부터 sk에 있고 acts에는 없다. 전투에서는 켠 액티브만 쓴다(전투 유닛 sk에도 켠 것만 넘긴다)
## - 강화: 스킬마다 3레벨, 레벨마다 A·B 중 하나(고르면 못 바꾼다). up(m, id, 레벨)이 그 레벨에서 고른 글자
## - 깨달음과 재료(깨달음과 스킬 조합.html): 레벨이 오르면 깨달음 1(파티원 "wis"), 재료는 파티 공용 주머니(RoomDesign.mats).
##   기술창에서 깨달음 1 + 재료로 배운다: 액티브 = 주재료(계통) + 부재료(쓰임) 각 1(GRID), 패시브 = PAS_COST,
##   강화 = 처음 배울 때 쓴 주재료 1·2·3개(늘어나라 여의봉!은 현철). 조합표에 있어도 게임에 아직 없는 기술은 이름만(준비 중)
## - aim(겨누는 법): dir 네 방향 · self 자기 둘레(자신·Enter) · cell 노란 칸 하나 · unit 요괴(분신) 하나 · cells2 빈 칸 둘(하나씩)

const ACTIVE_SLOTS := 4   # 켤 수 있는 액티브 수(전투 스킬 칸 3~6). 배우는 수는 제한 없다
const SIG := "stretch"

## id → {name, cd, aim, what(한 줄), desc, q[3](레벨마다 묻는 것), up[3] = [A 이름, A 글, B 이름, B 글]}
const DEFS := {
	"stretch": {"name": "늘어나라 여의봉!", "cd": 3, "aim": "dir", "what": "일직선 처음 맞은 요괴를 봉 끝까지 날린다",
		"desc": "일직선 4칸에서 처음 맞은 요괴 하나에게 2 피해, 봉 끝(최대 범위 + 1칸)까지 밀어낸다. 가다가 요괴에 부딪히면 둘 다 충돌 피해와 기절을 받고 거기서 멈춘다(부딪힌 요괴는 밀리지 않는다)",
		"q": ["누구를 맞히나", "내장파열이냐 정수리 깨기냐", "마무리"],
		"up": [["늘어나라!", "사거리와 봉 끝 +2칸", "굵은 봉", "사거리와 봉 끝 -1칸, 대신 양옆 줄의 첫 요괴도 똑같이 맞고 밀린다"],
			["내장파열", "이 스킬로 부딪힌 요괴는 출혈 +2(자기 턴이 시작될 때 출혈만큼 피해, 1씩 준다)", "정수리 깨기", "기절 상태인 요괴에게 이 스킬의 피해 +4"],
			["손에 익다", "쿨타임 -1", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"swing": {"name": "휘두르기", "cd": 3, "aim": "self", "what": "둘레 8칸 2 피해, 바깥으로 민다",
		"desc": "주변 8칸의 요괴 모두에게 2 피해",
		"q": ["날릴까 칠까", "둘러싸이는 법", "마무리"],
		"up": [["날려 버리기", "맞은 요괴를 2칸 민다", "묵직하게 휘두르기", "피해 +2, 대신 요괴를 밀지 않는다"],
			["뛰어들어 휘두르기", "2칸 안의 빈 칸으로 뛰어든 뒤 휘두른다(요괴·나무·바위·물을 넘는다)", "휘감아 치기", "휘두르기 전에 범위 바로 바깥 한 바퀴의 요괴를 모두 1칸 끌어온다. 끌려오다 막히면 충돌"],
			["큰 바퀴", "범위가 둘레 2칸(5×5)으로 넓어진다", "피바람", "이 스킬로 요괴를 둘 이상 쓰러뜨리면 다음 턴에 바로 다시 쓸 수 있다"]]},
	"hair": {"name": "털 분신", "cd": 5, "aim": "cells2", "what": "분신 둘을 세워 벽과 미끼로 쓴다",
		"desc": "털을 뽑아 3칸 안의 빈 칸 둘에 분신을 세운다(체력은 손오공 최대 체력의 1/4, 다음 턴이 지나면 사라진다). 분신은 벽처럼 서 있고, 다음 아군 차례부터 2칸씩 직접 움직일 수 있다. 요괴는 분신을 먼저 노린다. 밀린 요괴가 분신에 부딪히면 충돌 피해와 기절을 받고, 분신도 충돌 피해를 받는다. 손오공의 공격에 맞으면 피해 없이 밀린다",
		"q": ["버티기", "분신이 할 일", "수와 터뜨리기"],
		"up": [["오래 버티기", "분신이 1턴 더 남는다", "가시털", "분신을 공격한 요괴는 출혈 +1"],
			["찌르기", "분신도 찌른다(피해 없이 1칸 밀기, 부딪히면 충돌은 그대로). 대신 분신 -1", "자리 바꾸기", "아군 차례마다 한 번, 행동을 쓰지 않고 손오공과 분신의 자리를 바꾼다"],
			["분신 +1", "분신이 하나 더 선다", "펑!", "분신을 공격해 쓰러뜨린 요괴는 기절한다"]]},
	"slam": {"name": "장대 내려꽂기", "cd": 3, "aim": "cell", "what": "뛰어내려 앞줄 한 줄을 기절시킨다",
		"desc": "봉을 짚고 상하좌우로 3칸 안의 빈 칸에 뛰어내려(요괴·나무·바위·물을 넘는다), 뛴 방향 앞쪽 직선 4칸을 내리친다. 맞은 요괴 모두 2 피해 + 기절, 밀지 않는다(특성의 밀림도). 앞줄에 요괴가 있어야 한다",
		"q": ["무엇을 치나", "뛰는 길", "마무리"],
		"up": [["긴 장대", "앞쪽 직선 6칸", "넓은 장대", "앞쪽 2칸을 너비 3줄로 친다(6칸)"],
			["넘으며 걷어차기", "뛰어넘은 칸의 요괴도 2 피해 + 기절", "착지 충격", "내린 칸 둘레 8칸의 요괴를 바깥으로 1칸 민다(내리친 칸은 빼고). 막히면 충돌"],
			["불타는 장대", "내리친 칸이 3턴 동안 불바닥이 된다(들어올 때마다 화상 +2, 젖은 요괴는 젖음만 마른다)", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"stomp": {"name": "발구르기", "cd": 4, "aim": "self", "what": "둘레 8칸을 기절시킨다",
		"desc": "발을 굴러 땅을 울린다. 주변 8칸의 요괴 모두 기절. 피해는 없고 밀지 않는다(특성의 밀림도)",
		"q": ["칠까 밀까", "들어갈까 빠질까", "마무리"],
		"up": [["묵직한 발", "피해 2", "밀쳐내기", "기절한 요괴를 바깥으로 1칸 민다. 막히면 충돌"],
			["뛰어 찍기", "2칸 안의 빈 칸으로 뛰어든 뒤 구른다(요괴·나무·바위·물을 넘는다)", "찍고 뛰기", "구른 뒤 2칸 안의 빈 칸으로 뛰어 나간다(요괴·나무·바위·물을 넘는다)"],
			["땅울림", "범위가 둘레 2칸(5×5)으로 넓어진다", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"vault": {"name": "여의봉 넘기기", "cd": 3, "aim": "cell", "what": "붙은 요괴를 너머로 던져 패대기친다",
		"desc": "상하좌우로 붙은 요괴에게 2 피해, 손오공 너머로 넘겨 반대편 직선 4칸 중 고른 칸까지 날려 보낸다. 날아가다 막히면 거기서 부딪히고, 빈 칸에 떨어져도 땅에 패대기쳐져 부딪힌다(충돌 피해 + 기절)",
		"q": ["멀리냐 세게냐", "기절이냐 출혈이냐", "마무리"],
		"up": [["멀리 던지기", "반대편 직선 6칸까지 던질 수 있다", "묵직하게 넘기기", "붙은 요괴에게 주는 피해 +2(4 피해)"],
			["충격파", "떨어지거나 부딪힌 요괴의 상하좌우 요괴도 기절한다", "내장파열", "이 스킬로 부딪힌 요괴는 출혈 +3(자기 턴이 시작될 때 출혈만큼 피해, 1씩 준다)"],
			["혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다", "여파", "떨어지거나 부딪힌 요괴의 상하좌우 요괴에게 2 피해"]]},
	"ram": {"name": "근두운 박치기", "cd": 3, "aim": "dir", "what": "날아가 들이받아 2칸 민다",
		"desc": "일직선으로 6칸까지 날아가 처음 부딪힌 요괴에게 2 피해, 2칸 민다",
		"q": ["멀리 밀까 세게 칠까", "기절이냐 가속이냐", "마무리"],
		"up": [["몰아붙이기", "들이받은 요괴를 밀며 6칸 끝까지 함께 날아간다(적어도 2칸, 막히면 거기서 부딪힌다)", "묵직한 박치기", "피해 +2(4 피해)"],
			["들이받아 기절", "들이받은 요괴는 밀리다 부딪히지 않아도 기절한다", "가속", "날아온 칸 수만큼 피해 +1"],
			["혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다", "충돌 강화", "이 스킬로 생긴 충돌은 피해 +2(기술 1이면 3 피해)"]]},
	"pull": {"name": "이리오너라", "cd": 3, "aim": "unit", "what": "옷깃을 걸어 끌어와 박치기, 기절",
		"desc": "여의봉을 옷깃에 걸어 손오공 쪽으로 당긴다. 상하좌우 직선 2~5칸의 요괴 하나(사이의 요괴 너머도 걸고, 바로 앞에 요괴가 붙어 있어도 된다). 코앞까지 오면 박치기로 2 피해 + 기절. 사이에 다른 요괴가 있으면 그 앞에서 멎어 둘이 부딪힌다(둘 다 충돌 피해 + 기절)",
		"q": ["몰아올까 넋을 뺄까", "버틸까 박살 낼까", "남겨 둘까 이어 갈까"],
		"up": [["몰아오기", "사이의 요괴와 부딪혀도 멎지 않고 함께 코앞까지 밀려온다. 앞놈은 박치기도 맞는다", "넋 빼기", "박치기를 맞은 요괴는 2턴 취약해진다(받는 피해 25% 증가, 올림)"],
			["빼앗은 기운", "박치기를 맞히면 체력을 기술만큼 회복한다", "박살 내기", "이미 기절해 있던 요괴에게 박치기하면 피해 +3"],
			["허수아비", "걸린 요괴가 끌려 나간 칸에 털 분신 하나가 선다", "단숨에", "이동처럼 쓴다. 쓰고 나서도 행동이 남는다"]]},
	"throw": {"name": "여의봉 던지기", "cd": 3, "aim": "unit", "what": "먼 요괴의 머리를 맞혀 기절",
		"desc": "상하좌우 직선 2~7칸에서 처음 보이는 요괴 하나의 머리에 여의봉을 던져 기절시킨다. 피해는 없고 밀지 않는다(특성의 밀림도). 바로 앞 칸에는 던질 수 없다",
		"q": ["칠까 꽂을까", "밀까 따라갈까", "마무리"],
		"up": [["묵직한 봉", "2 피해도 준다", "꽂히는 봉", "튄 봉이 그 요괴 바로 뒤 칸에 꽂혀 2턴 동안 바위처럼 막는다(빈 칸일 때)"],
			["튕겨 내기", "맞은 요괴를 손오공에게서 멀어지는 쪽으로 1칸 민다. 막히면 충돌", "봉 따라가기", "던진 뒤 손오공이 그 요괴 바로 앞까지 날아간다"],
			["손에 익다", "쿨타임 -1", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"swap": {"name": "몸 바꾸기", "cd": 3, "aim": "unit", "what": "요괴·분신과 자리를 바꾼다. 바뀐 요괴는 기절",
		"desc": "칠십이변. 4칸 안의 요괴나 털 분신 하나와 자리를 바꾼다(사이가 막혀 있어도 된다). 바뀐 요괴는 기절한다. 피해는 없고 밀지 않는다(특성의 밀림도)",
		"q": ["칠까 밀까", "흩을까 깰까", "마무리"],
		"up": [["바꾸며 치기", "바뀐 요괴에게 2 피해", "내던지기", "바뀐 요괴를 손오공에게서 멀어지는 쪽으로 1칸 민다. 막히면 충돌"],
			["흩어 놓기", "바꾼 자리에서 손오공 둘레 8칸의 다른 요괴를 바깥으로 1칸씩 민다. 막히면 충돌", "정수리 깨기", "기절 상태인 요괴와 바꾸면 그 요괴에게 4 피해"],
			["손에 익다", "쿨타임 -1", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"rock": {"name": "바위 둔갑", "cd": 4, "aim": "self", "what": "바위가 되어 버티고, 친 요괴를 튕겨 낸다",
		"desc": "칠십이변. 다음 턴이 올 때까지 바위로 변한다. 피해를 받지 않고, 밀리거나 끌려가거나 기절하지 않는다. 손오공을 공격한 요괴는 그 공격이 끝나면 1칸 튕겨 나간다(막히면 충돌 피해와 기절). 동두철액이 있으면 2칸",
		"q": ["찌를까 울릴까", "밀어낼까 터뜨릴까", "마무리"],
		"up": [["가시 바위", "튕겨 낼 때 2 피해도 준다", "울리는 바위", "튕겨 나간 요괴는 부딪히지 않아도 기절한다"],
			["굴러 내리기", "둔갑할 때 둘레 8칸 요괴를 바깥으로 1칸씩 민다. 막히면 충돌", "내장파열", "튕겨 나가 부딪힌 요괴는 출혈 +2(자기 턴이 시작될 때 출혈만큼 피해, 1씩 준다)"],
			["손에 익다", "쿨타임 -1", "혼절시키기", "이 스킬로 기절한 요괴는 2턴 동안 깨어나지 못한다"]]},
	"needle": {"name": "여의봉 바늘", "cd": 3, "aim": "dir", "what": "한 줄을 꿰뚫어 출혈을 건다",
		"desc": "여의봉을 바늘만 하게 줄여 상하좌우 일직선 4칸을 꿰뚫는다. 줄 위의 요괴 모두 출혈 +2(자기 턴이 시작될 때 출혈만큼 피해, 1씩 준다). 요괴는 뚫고 지나가고 나무·바위에서 멈춘다. 피해는 없고 밀지 않는다(특성의 밀림도)",
		"q": ["당길까 깊이 찌를까", "터뜨릴까 찢을까", "마무리"],
		"up": [["꿰어 당기기", "맨 끝에 꿰인 요괴를 손오공 바로 앞까지 끌어온다. 오는 길에 다른 요괴에 막히면 거기서 부딪혀 멈춘다(둘 다 충돌 피해 + 기절)", "깊이 찌르기", "출혈 +3, 사거리 6칸"],
			["터뜨리기", "이미 출혈이 있는 요괴는 꿰뚫리면 쌓인 출혈만큼 바로 피해를 받는다(출혈은 그대로 남는다)", "찢어진 상처", "이 스킬로 꿰뚫린 요괴는 다음에 부딪힐 때 출혈 +2를 더 받는다"],
			["급소 찌르기", "기절한 요괴는 출혈을 두 배로 받는다", "꿰미", "꿰뚫은 요괴 하나마다 줄 위 요괴 모두의 출혈 +1"]]},
	"cloud": {"name": "벼락 부르기", "cd": 4, "aim": "cell", "what": "먹구름을 띄워 요괴 차례 끝에 벼락(감전·불)",
		"desc": "여의봉으로 하늘을 가리켜 5칸 안의 칸 하나에 먹구름(3×3)을 띄운다. 요괴 차례가 끝나면 벼락이 떨어진다: 가운데 칸 요괴 4 피해, 범위의 요괴 모두 감전(기절과 같다), 마른 칸은 3턴 불바닥. 젖은 요괴가 감전되면 상하좌우로 이어진 젖은 요괴도 감전된다. 아군은 맞지 않는다",
		"q": ["덫이냐 저격이냐", "모을까 태울까", "마무리"],
		"up": [["먹구름 키우기", "범위가 둘레 2칸(5×5)으로 넓어진다", "마른하늘에 날벼락", "기다리지 않고 바로 떨어진다. 대신 감전은 가운데 한 칸만"],
			["휘몰아치는 구름", "벼락 직전에 범위 바로 바깥 한 바퀴의 요괴를 1칸 안으로 끌어들인다. 막히면 부딪힌다", "불벼락", "감전된 요괴는 화상 +2"],
			["쫓는 구름", "구름 가운데 칸의 요괴가 움직이면 구름이 따라가 그 요괴 위에 떨어진다", "머무는 구름", "다음 요괴 차례가 끝날 때 같은 자리에 한 번 더 떨어진다"]]},
}
const ACTIVE_ORDER := ["swing", "hair", "slam", "stomp", "vault", "ram", "pull", "throw", "swap", "rock", "needle", "cloud"]

## 패시브(각각 한 번씩). legend: 전설(액티브 SAGE_ACTS개를 배운 뒤에 익힌다)
const PASSIVES := {
	"hitrun": {"name": "치고 빠지기", "desc": "요괴를 쓰러뜨린 행동 뒤에 2칸까지 더 움직일 수 있다(다 움직였으면 대기)"},
	"hardpoke": {"name": "힘껏 찌르기", "desc": "찌르기가 요괴를 2칸 민다. 첫 칸에서 막히면 거기서 바로 부딪힌다"},
	"aimpoke": {"name": "노려 찌르기", "desc": "찌르기로 미는 요괴 바로 뒤나 대각선 뒤에 다른 요괴가 있으면 그쪽으로 민다(바로 뒤가 먼저). 그 요괴와 바로 부딪힌다"},
	"onehair": {"name": "털 한 가닥", "desc": "전투가 시작되면 손오공 곁 요괴 쪽에 털 분신 하나가 선다. 털 분신 스킬의 강화가 그대로 걸린다(3레벨 분신 +1이면 둘)"},
	"momentum": {"name": "기세", "desc": "한 번의 행동으로 요괴 둘 이상을 맞히면(충돌·기절 포함) 체력 회복: 둘이면 기술+1, 하나 더 맞힐 때마다 +1"},
	"slump": {"name": "나가떨어지기", "desc": "손오공이 기절한 요괴를 밀면, 축 늘어진 몸이 밀리던 쪽으로 4칸 안에서 처음 닿는 것까지 날아가 부딪힌다(충돌 피해, 맞은 요괴는 기절). 이 행동에서 막 기절한 요괴는 날아가지 않는다. 끌어오기는 아니다"},
	"iron": {"name": "동두철액", "desc": "요괴가 붙어서 손오공을 치면(기본 공격이든 스킬이든) 그 요괴를 1칸 튕겨 낸다. 막히면 충돌 피해와 기절. 멀리서 쏜 공격은 튕겨 내지 않는다"},
	"sage": {"name": "제천대성", "legend": true, "desc": "전설. 한 번의 행동으로 요괴 셋 이상을 맞히면(충돌·기절 포함) 그 차례를 처음부터 다시 한다: 그 자리에서 이동력만큼 움직이고 한 번 더 행동한다. 전투마다 한 번. 액티브 둘을 배운 뒤에 익힌다"},
	"wound": {"name": "상처를 노린다", "desc": "출혈이나 독에 걸린 요괴에게 주는 피해 +1(찌르기·스킬·충돌 모두)"},
	"furnace": {"name": "팔괘로 단련", "desc": "팔괘로에서 49일을 버틴 몸. 화상에 걸리지 않고 불바닥을 걸어도 타지 않는다. 불바닥 위에 선 요괴를 손오공이 밀면 화상 +2"},
	"launch": {"name": "날려 보내기", "desc": "손오공이 민 요괴가 그 행동으로 쓰러지면 밀리던 쪽으로 날아가, 4칸 안에서 처음 닿은 요괴와 부딪힌다(충돌 피해 + 기절). 밀지 않은 공격으로 쓰러지면 날아가지 않는다"},
}
const PASSIVE_ORDER := ["hitrun", "hardpoke", "aimpoke", "onehair", "momentum", "slump", "iron", "sage", "wound", "furnace", "launch"]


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
## 액티브 조합표: 부재료(줄) × 주재료(칸, MAINS 차례). 게임에 아직 없는 기술은 이름 그대로(준비 중)
const GRID := {
	"seal": ["pull", "rock", "정신법"],
	"feather": ["vault", "swap", "근두운"],
	"leaf": ["swing", "hair", "회오리바람"],
	"fang": ["난타", "날벌레 둔갑", "cloud"],
}
## 패시브 조합(깨달음 1 + 재료), 조합표 차례. 게임에 아직 없는 것은 이름 그대로
const PAS_COST := [
	["hardpoke", ["seal", "fang"]], ["aimpoke", ["seal", "feather"]], ["뒤엉키기", ["seal", "leaf"]],
	["iron", ["iron", "iron"]], ["onehair", ["stone", "stone"]], ["화안금정", ["stone", "pill"]],
	["돌아오는 여의봉", ["iron", "pill"]], ["hitrun", ["feather", "fang"]], ["wound", ["fang", "fang"]],
	["furnace", ["pill", "pill"]], ["momentum", ["leaf", "leaf"]], ["sage", ["iron", "stone", "pill"]],
]
const SAGE_ACTS := 2         # 전설 패시브: 액티브 둘을 배운 뒤에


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
## nowis 재료는 있는데 깨달음이 없다 · lock 조건이 남았다 · done 배웠다/다 올렸다 · soon 게임에 아직 없다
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
				return {"state": "done", "why": "다 올렸다"}
			if main_of(id) == "":
				return {"state": "soon", "why": "조합표에 없는 기술이라 강화할 수 없다"}
		"pas":
			if has_pas(m, id):
				return {"state": "done", "why": "이미 익혔다"}
			if PASSIVES[id].get("legend", false) and m.get("acts", []).size() < SAGE_ACTS:
				return {"state": "lock", "why": "액티브 %d개를 배운 뒤에 익힌다(지금 %d개)" % [SAGE_ACTS, m.get("acts", []).size()]}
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


## 지금 배울 수 있는 것의 수(기술 탭 뱃지 · 말풍선 알림)
static func ready_count(m: Dictionary, mats: Dictionary) -> int:
	var n := 0
	for g in train_groups(m):
		for o in g[1]:
			if String(check(m, mats, o).state) == "ok":
				n += 1
	return n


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


## 배운 액티브를 켜고 끈다. "on" 켰다(맨 뒤 칸에) · "off" 껐다(뒤 칸이 당겨진다) · "full" 켤 칸이 다 찼다 · "" 배운 액티브가 아니다
static func toggle(m: Dictionary, id: String) -> String:
	start(m)
	if id == SIG or not (m.acts as Array).has(id):
		return ""
	if (m.on as Array).has(id):
		m.on.erase(id)
		return "off"
	if on_full(m):
		return "full"
	m.on.append(id)
	return "on"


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
				m.on.append(id)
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
