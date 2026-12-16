class_name Fight
extends RefCounted
## 전투 규칙(화면 없이 계산만): M6 프로토타입(prototype/m6-rooms.html)과 공용 규칙.html을 손오공 혼자 싸우는 판으로 줄여 옮겼다.
## 화면(fight_view.gd)은 행동을 부르고, 그 행동이 남긴 일(events)을 차례로 보여 준다. 계산은 그 자리에서 다 끝난다.
## - 판: 방 칸 그대로(map.fight_stand(칸)이 설 수 있는 칸, map.fight_shot(칸)이 화살·여의봉을 막는 칸). 판 밖·나무·바위·깊은 물·석등·물건은 막힌다.
##   map.fight_deep(칸)은 깊은 물, map.fight_drop(칸)은 낭떠러지(방보다 낮은 아래 변 절벽). 둘 다 걸어서는 못 들어간다
## - 아군 차례: 이번 턴 시작 칸에서 걸음 수(이동력) 안이면 몇 번이든 옮기고, 행동 하나(찌르기·늘어나라 여의봉!·대기)로 끝낸다
##   찌르기: 상하좌우로 붙은 요괴 하나에 공격(2) 피해, 1칸 민다. 늘어나라 여의봉!(쿨타임 3): 일직선 4칸(나무·바위에서 멈춤)에서
##   처음 맞은 요괴 하나에 2 피해, 손오공에게서 5칸째까지 밀어낸다
## - 밀기: 먼저 밀고(충돌·기절은 그때), 충돌 피해, 그다음 직접 피해(죽을 요괴도 밀리고 부딪힌다). 막히면 부딪힌 둘 다 충돌 피해와 기절.
##   충돌 피해 = 민 쪽의 기술(요괴는 1). 아군이 민 것은 장비 bump를 더한다
##   밀린 요괴가 다른 요괴에 부딪히면 거기서 멈추고, 부딪힌 요괴는 밀리지 않는다(충돌 피해·기절만). 손오공 쪽으로 밀리면 그 앞에서 그냥 멈춘다.
##   깊은 물로 밀리면 부딪히지 않고 빠져 그 칸에 멈추고 젖는다. 낭떠러지로 밀리면 떨어져 바로 쓰러진다(뒤따르는 피해는 없다)
## - 깊은 물: 그 안에서 차례를 시작하면 행동(공격·스킬)은 못 하고, 상하좌우 한 칸(물 밖 땅이나 다른 깊은 물)만 옮길 수 있다.
##   젖음(WET): 빠지면 2, 깊은 물에 있는 동안은 계속 2. 물에서 나온 뒤 자기 차례마다 하나씩 줄고, 젖어 있는 동안 이동 -1
## - 등 치기: 요괴가 바라보는 반대쪽(대각선까지 90도 부채꼴)에서 직접 피해를 주면 +1. 행동을 시작할 때의 방향으로 본다
## - 기절: 요괴는 다음 자기 차례를 쉬고, 손오공의 다음 턴에도 기절해 있다가(hold) 그다음 자기 차례가 시작될 때 깨어나 바로 움직인다.
##   기절해 있는 동안 다시 기절해도 늘지 않는다. 손오공은 다음 차례를 쉬고, 깨어난 차례에는 다시 기절하지 않는다
## - 요괴 차례: 칸마다 점수를 매겨(해치울 수 있는 아군·피해 큰 칸, 원거리 요괴는 붙지 않는 칸) 다가가 친다. 못 치면 다가가기만 한다.
## - 추격(상태, 발밑에 붉은 >> 와 숫자): 제 차례에 아무도 못 친 요괴는 추격 +1, 추격 n이면 이동 +n. 턴마다 쌓일 수 있는 데까지만(chase_cap:
##   첫 턴 0 · 둘째 턴부터 1 · 넷째 턴부터 2, CHASE_AT).
##   치면 0으로, 피해를 받으면 모두 사라진다. 기절해 쉬거나 깊은 물에 있는 차례는 그대로. 원거리 요괴는 사거리에서 쏘고, 아군이 둘레 8칸에 붙어 있으면 못 쏘며 상하좌우로 붙은 아군만
##   근접으로 친다(공격 절반, 최소 1). 나무·바위가 화살을 막는다
## - 장비·부적(Items): 손오공의 fx(효과 이름 → 크기)를 읽는다. 공격·이동·방어는 만들 때 넣고(atk·move·def), 나머지는 그때그때:
##   dmg(부적, 직접 피해 +) · vs(이미 기절해 있던 요괴 +) · push_stun(찌르기가 기절해 있던 요괴를 더 민다) · stretch_dmg · stretch_cd ·
##   first_dmg·first_cd(전투 첫 스킬) · lowhp(체력 절반 이하 스킬 피해 +) · bump(민 충돌 피해 +) · kill(쓰러뜨리면 회복) ·
##   kill_cd(첫 처치에 쿨타임 -) · deep(첫 기절은 한 턴 더) · two_stun(한 행동에 둘 이상 기절이면 회복) · open(시작 때 가장 가까운 요괴 기절) ·
##   first_move(첫 턴 이동 +) · ranged(쏜 피해 -) · last(한 번 체력 1로 버틴다)

const D4 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const BACK := 1            # 등 치기
const CHASE_AT := [2, 4]   # 추격 n+1이 열리는 턴(그 턴의 요괴 차례부터): 2턴에 1까지, 4턴에 2까지. 추격 n = 이동 +n
const STRETCH_LEN := 4     # 늘어나라 여의봉! 사거리
const STRETCH_DMG := 2
const STRETCH_CD := 3      # 1턴에 쓰면 4턴에 다시
const WET := 2             # 젖음: 깊은 물에 빠지면(그 안에 있는 동안 계속) 2. 물에서 나온 뒤 자기 차례 두 번 이동 -1
const AREA := Vector2i(11, 9)   # 요괴가 나타나는 판(손오공 둘레)

## 잡요괴(M6 프로토타입 ENEMIES). art = 요괴 그림 칸(yokai_walk.png의 atlas_order: 0 늑대 졸개 · 1 늑대 궁수 · 2 독사 · 3 여우 술사 · 4 곰 문지기 · 5 바위 요괴 · 6 잿불 요괴)
const FOES := {
	"grunt": {"name": "늑대 졸개", "hp": 3, "atk": 1, "move": 3, "range": 1, "art": 0},
	"archer": {"name": "늑대 궁수", "hp": 2, "atk": 1, "move": 2, "range": 3, "art": 1},
	"rock": {"name": "바위 요괴", "hp": 5, "atk": 2, "move": 2, "range": 1, "art": 5},
	"fox": {"name": "여우 술사", "hp": 2, "atk": 1, "move": 4, "range": 1, "art": 3},
	"wolfkin": {"name": "늑대 요괴", "hp": 4, "atk": 3, "move": 4, "range": 1, "art": 0},
	"bearkin": {"name": "곰 문지기", "hp": 7, "atk": 3, "move": 2, "range": 1, "art": 4},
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
	var def := 0              # 방어: 요괴가 직접 친 피해 -def(최소 1)
	var tech := 1             # 기술: 이 유닛이 밀어 부딪히게 한 충돌 피해(요괴는 1)
	var fx := {}              # 아군: 장비·부적 효과(Items.fx 이름 → 크기)
	var used_skill := false   # 이 전투에서 스킬(늘어나라 여의봉!)을 썼다
	var killed := false       # 이 전투에서 요괴를 쓰러뜨렸다
	var stunned_one := false  # 이 전투에서 요괴를 기절시켰다
	var lasted := false       # 쓰러질 피해를 버텼다(전투마다 한 번)

	func f(k: String) -> int:
		return int(fx.get(k, 0))

	func alive() -> bool:
		return hp > 0

	func stunned() -> bool:
		return stun > 0 or hold > 0

	func copy() -> Unit:
		var u := Unit.new()
		for p in ["id", "ally", "kind", "name", "art", "cell", "hp", "max_hp", "atk", "move", "reach_l", "face", "stun", "hold", "imm", "chase", "cool", "acted", "origin", "elite", "wet", "soak", "def", "used_skill", "killed", "stunned_one", "lasted"]:
			u.set(p, get(p))
		u.fx = fx.duplicate()
		return u


var map: Object               # fight_stand(칸) · fight_shot(칸)
var units: Array = []         # Unit(맨 앞이 손오공)
var turn := 1
var phase := "player"         # player · foe · won · lost
var events: Array = []        # 화면이 차례로 보여 줄 일: {e: move|face|strike|slide|bump|dmg|stun|skip|wake|die, u: id, …}
var rng := RandomNumberGenerator.new()
var next_id := 0
# 떨어진 장비: 요괴 하나가 장비를 지니고 있다가(loot_of) 쓰러지면 그 칸(설 수 없으면 가장 가까운 빈 땅)에 떨어뜨린다(ground, 'loot' 일).
# 아군이 그 칸을 밟거나 지나가면 줍는다(picked, 'pick' 일. 주머니 남은 칸 bag_free만큼). ground는 방이 넘겨준 그 방의 땅 장비와 같은 것이라
# 전투가 끝나도 안 주운 장비는 그 방에 남는다
var ground := {}              # 칸 → 아이템
var loot_of := {}             # 요괴 id → 쓰러지면 떨어뜨릴 아이템
var bag_free := 999           # 주울 수 있는 남은 주머니 칸
var picked: Array = []        # 이 전투에서 주운 것 [{it, at}] (화면이 차례로 보인다)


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


static func make_foe(kind: String, cell: Vector2i, elite := false) -> Unit:
	var d: Dictionary = FOES[kind]
	var u := Unit.new()
	u.kind = kind
	u.name = ("정예 " if elite else "") + String(d.name)
	u.art = d.art
	u.hp = d.hp
	u.max_hp = d.hp
	u.atk = maxi(1, int(d.atk) + CH_ATK) + CH_UP
	u.move = d.move
	u.reach_l = d.range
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
	if not out.any(func(t): return int(FOES[t].range) == 1):
		out[out.size() - 1] = "grunt"
	return out


# ---------- 판 ----------
func stand_ok(p: Vector2i) -> bool:
	return map.fight_stand(p)


func shot_blocked(p: Vector2i) -> bool:
	return map.fight_shot(p)


## 깊은 물 칸(밀리면 빠진다)
func deep_at(p: Vector2i) -> bool:
	return map != null and map.has_method("fight_deep") and map.fight_deep(p)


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


## 이번 차례 이동력: 젖어 있으면 -1, 장비(날쌘)는 첫 턴 +
func move_of(u: Unit) -> int:
	return maxi(0, u.move - (1 if u.wet > 0 else 0) + u.chase + (u.f("first_move") if turn == 1 else 0))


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
## 걸음 거리(from에서, max 걸음까지): 설 수 있는 칸, 다른 편 칸은 못 지나간다(같은 편은 지나가되 서지는 못한다)
func bfs(u: Unit, from: Vector2i, max_d: int) -> Dictionary:
	var m := {from: {"d": 0, "prev": null}}
	var q: Array = [from]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		var cd: int = m[c].d
		if cd >= max_d:
			continue
		for d in D4:
			var n: Vector2i = c + d
			if m.has(n) or not stand_ok(n):
				continue
			var o := unit_at(n)
			if o != null and o != u and o.ally != u.ally:
				continue
			m[n] = {"d": cd + 1, "prev": c}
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
	var m := bfs(u, u.origin, move_of(u))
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


func move_to(u: Unit, to: Vector2i) -> bool:
	var p := path_to(u, to)
	if p.is_empty() or phase != "player":
		return false
	u.face = away(p[p.size() - 2] if p.size() > 1 else u.cell, to)
	u.cell = to
	if u.ally:
		_pick_at(u, p)   # 지나가는 칸의 장비도 줍는다
	return true


# ---------- 아군 행동 ----------
func poke_targets(u: Unit) -> Array:
	var out := []
	if u.soak:
		return out
	for d in D4:
		var o := unit_at(u.cell + d)
		if o != null and not o.ally:
			out.append(o)
	return out


## 늘어나라 여의봉!가 닿는 칸(나무·바위 앞에서 멈춘다)
func stretch_line(from: Vector2i, d: Vector2i) -> Array:
	var out := []
	for i in range(1, STRETCH_LEN + 1):
		var c := from + d * i
		if shot_blocked(c):
			break
		out.append(c)
	return out


func stretch_ready(u: Unit) -> bool:
	return u.cool <= 0 and not u.acted and not u.soak


## 늘어나라 여의봉!가 d쪽으로 처음 맞힐 요괴(없으면 null)
func stretch_target(u: Unit, d: Vector2i) -> Unit:
	for c in stretch_line(u.cell, d):
		var o := unit_at(c)
		if o != null and not o.ally:
			return o
	return null


func poke(u: Unit, t: Unit) -> bool:
	if phase != "player" or u.acted or u.soak or t == null or man(u.cell, t.cell) != 1:
		return false
	events.clear()
	var before := _foe_state()
	var back := back_of(t.cell, t.face, u.cell)
	var stun0 := t.stunned()
	var d := away(u.cell, t.cell)
	u.face = d
	events.append({"e": "strike", "u": u.id, "t": t.id, "kind": "poke", "dir": d, "at": t.cell})
	var later := []
	_push(t, d, 1 + (u.f("push_stun") if stun0 else 0), u, later)
	_flush(later)
	if t.alive():
		_hit(t, u.atk + u.f("dmg") + (u.f("vs") if stun0 else 0) + (BACK if back else 0), back)
	_after_hit(u, before)
	_act_done(u)
	return true


func stretch(u: Unit, d: Vector2i) -> bool:
	if phase != "player" or not stretch_ready(u) or not D4.has(d):
		return false
	events.clear()
	var before := _foe_state()
	u.face = d
	var line := stretch_line(u.cell, d)
	var t := stretch_target(u, d)
	events.append({"e": "strike", "u": u.id, "t": t.id if t != null else -1, "kind": "stretch", "dir": d, "len": line.size(), "at": t.cell if t != null else u.cell})
	if t != null:
		var back := back_of(t.cell, t.face, u.cell)
		var stun0 := t.stunned()
		var n := STRETCH_LEN + 1 - man(u.cell, t.cell)
		var later := []
		_push(t, d, n, u, later)
		_flush(later)
		if t.alive():
			_hit(t, stretch_dmg(u) + (u.f("vs") if stun0 else 0) + (BACK if back else 0), back)
	u.cool = stretch_cd(u)
	u.used_skill = true
	_after_hit(u, before)
	_act_done(u)
	return true


## 늘어나라 여의봉! 피해(장비·부적 더함, 등 치기·기절 요괴 몫은 빼고)
func stretch_dmg(u: Unit) -> int:
	var n := STRETCH_DMG + u.f("stretch_dmg") + u.f("dmg")
	if u.hp * 2 <= u.max_hp:
		n += u.f("lowhp")
	if not u.used_skill:
		n += u.f("first_dmg")
	return n


## 늘어나라 여의봉! 쿨타임(장비 줄은 2 아래로 안 내려가고, 전투 첫 스킬은 거기서 더 짧게)
func stretch_cd(u: Unit) -> int:
	var c := maxi(mini(2, STRETCH_CD), STRETCH_CD - u.f("stretch_cd"))
	if not u.used_skill:
		c = maxi(1, c - u.f("first_cd"))
	return c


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
		if not u.killed and u.f("kill_cd") > 0 and u.cool > 0:
			u.cool = maxi(0, u.cool - u.f("kill_cd"))
		u.killed = true
		_heal(u, kills * u.f("kill"))
	if not stuns.is_empty():
		if not u.stunned_one and u.f("deep") > 0:
			stuns[0].stun += u.f("deep")
		u.stunned_one = true
		if stuns.size() >= 2:
			_heal(u, u.f("two_stun"))


func _heal(u: Unit, n: int) -> void:
	var g := mini(n, u.max_hp - u.hp)
	if g <= 0 or not u.alive():
		return
	u.hp += g
	events.append({"e": "heal", "u": u.id, "n": g})


func wait(u: Unit) -> bool:
	if phase != "player" or u.acted:
		return false
	events.clear()
	_act_done(u)
	return true


func _act_done(u: Unit) -> void:
	_wet_tick(u)
	u.acted = true
	u.origin = u.cell
	_check_end()


# ---------- 밀기·충돌·피해 ----------
## t를 d쪽으로 n칸. 막히면 거기서 멈추고 부딪힌다(둘 다 충돌 피해와 기절, 부딪힌 요괴는 밀리지 않는다).
## 깊은 물이면 빠져 그 칸에 멈추고(sink, 젖음), 낭떠러지면 떨어져 쓰러진다(fall · die).
## 충돌 피해는 later에 모아 둔다(아군이 민 것). 지나간 길은 slide, 부딪힘은 bump로 남긴다
func _push(t: Unit, d: Vector2i, n: int, src: Unit, later: Array) -> void:
	if t == null or not t.alive() or n <= 0:
		return
	var start := t.cell
	var hit_u: Unit = null
	var hit_wall := false
	var sank := false
	var fell := false
	for i in n:
		var nx := t.cell + d
		var b := unit_at(nx)
		if b != null:
			if not (b.ally and src != null and src.ally):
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
			break
		if not stand_ok(nx):
			hit_wall = true
			break
		t.cell = nx
	if t.cell != start:
		events.append({"e": "slide", "u": t.id, "from": start, "to": t.cell})
		if t.ally and not fell and not sank:
			_pick_at(t, [t.cell])
	if not t.ally:
		t.face = -d   # 밀리면 민 쪽을 본다
	if fell:
		events.append({"e": "fall", "u": t.id, "at": t.cell, "dir": d})
		t.hp = 0
		events.append({"e": "die", "u": t.id})
		_drop_loot(t)
		return
	if sank:
		events.append({"e": "sink", "u": t.id, "at": t.cell})
	if hit_wall or hit_u != null:
		events.append({"e": "bump", "u": t.id, "o": hit_u.id if hit_u != null else -1, "at": t.cell + d, "n": bump_of(src)})   # n: 부딪힌 쪽마다 받을 충돌 피해
		_crash(t, src, later)
		if hit_u != null:
			_crash(hit_u, src, later)


func _crash(v: Unit, src: Unit, later: Array) -> void:
	if src != null and src.ally and not v.ally:
		later.append([v, bump_of(src)])
	else:
		_hit(v, bump_of(src), false, true)
	_stun(v)


## src가 밀어 부딪힐 때 충돌 피해 = 민 쪽의 기술(+ 아군은 장비 bump). 민 쪽이 없으면 1
func bump_of(src: Unit) -> int:
	if src == null:
		return 1
	return maxi(1, src.tech) + (src.f("bump") if src.ally else 0)


func _flush(later: Array) -> void:
	for p in later:
		if p[0].alive():
			_hit(p[0], p[1], false, true)   # later에는 충돌 피해만 모인다


## crash: 충돌 피해(화면은 따로 숫자를 띄우지 않고 '부딪힘! n'으로 보인다)
func _hit(t: Unit, n: int, back: bool, crash := false) -> void:
	if not t.alive() or n <= 0:
		return
	if n >= t.hp and t.f("last") > 0 and not t.lasted:   # 장비: 전투마다 한 번 쓰러질 피해를 체력 1로 버틴다
		t.lasted = true
		n = t.hp - 1
		events.append({"e": "endure", "u": t.id})
		if n <= 0:
			return
	t.hp = maxi(0, t.hp - n)
	events.append({"e": "dmg", "u": t.id, "n": n, "back": back, "crash": crash})
	if t.alive():
		_set_chase(t, 0)   # 피해를 받으면 추격이 모두 사라진다
	if not t.alive():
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


func _stun(u: Unit) -> void:
	if not u.alive():
		return
	if u.ally:
		if u.imm > 0:
			return
		u.stun = maxi(u.stun, 1)
	else:
		if u.stunned():
			return   # 이미 기절해 있으면 늘지 않는다
		u.stun = 1
	events.append({"e": "stun", "u": u.id})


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


## 장비를 지닌 요괴가 쓰러졌다: 그 칸에 떨어뜨린다
func _drop_loot(t: Unit) -> void:
	if not loot_of.has(t.id):
		return
	var it: Dictionary = loot_of[t.id]
	loot_of.erase(t.id)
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
		return stand_ok(p) and not deep_at(p) and not drop_at(p) and not ground.has(p) and (not free or unit_at(p) == null)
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


## 아군이 cells를 밟았다: 떨어진 장비가 있으면 줍는다(주머니 남은 칸만큼)
func _pick_at(u: Unit, cells: Array) -> void:
	for c in cells:
		if ground.has(c) and bag_free > 0:
			var it: Dictionary = ground[c]
			ground.erase(c)
			bag_free -= 1
			picked.append({"it": it, "at": c})
			events.append({"e": "pick", "u": u.id, "at": c})


func _check_end() -> void:
	if not hero().alive():
		phase = "lost"
	elif foes().is_empty():
		phase = "won"


# ---------- 요괴 차례 ----------
## 아군 차례를 끝내고 요괴들이 차례로 움직이고 친다 → 새 라운드. 일어난 일은 events에
func end_player_turn() -> void:
	if phase != "player":
		return
	events.clear()
	phase = "foe"
	for e in units.duplicate():
		if e.ally or not e.alive():
			continue
		e.soak = in_deep(e)
		if e.stun > 0:
			e.stun -= 1
			if e.stun == 0:
				e.hold = 1
			events.append({"e": "skip", "u": e.id})
			_wet_tick(e)
			continue
		if e.hold > 0:
			e.hold = 0
			events.append({"e": "wake", "u": e.id})
		if e.soak:   # 깊은 물: 행동 없이 한 칸만(물 밖 땅 쪽, 아군에게 가까운 칸)
			var to := _swim_to(e)
			if to != e.cell:
				e.face = to - e.cell
				events.append({"e": "move", "u": e.id, "path": [e.cell, to]})
				e.cell = to
			_wet_tick(e)
			continue
		var plan := plan_of(e)
		var path: Array = plan.path
		if not path.is_empty():
			e.face = away(path[path.size() - 2] if path.size() > 1 else e.cell, path[path.size() - 1])
			events.append({"e": "move", "u": e.id, "path": [e.cell] + path})
			e.cell = path[path.size() - 1]
		var tg: Unit = plan.target
		var struck := tg != null and tg.alive() and can_hit(e, e.cell, tg.cell)
		if struck:
			_strike_foe(e, tg)
		if e.alive():
			_set_chase(e, 0 if struck else maxi(e.chase, mini(chase_cap(), e.chase + 1)))
		_wet_tick(e)
		_check_end()
		if phase != "foe":
			return
	_new_round()


func _strike_foe(e: Unit, t: Unit) -> void:
	var f := away(e.cell, t.cell)
	if f != Vector2i.ZERO:
		e.face = f
	var mel := e.reach_l > 1 and man(e.cell, t.cell) == 1
	events.append({"e": "strike", "u": e.id, "t": t.id, "kind": "shoot" if e.reach_l > 1 and not mel else "bite", "dir": f})
	_hit(t, est_dmg(e, t, e.cell), false)


func _new_round() -> void:
	turn += 1
	phase = "player"
	for a in allies():
		if a.cool > 0:
			a.cool -= 1
		if a.imm > 0:
			a.imm -= 1
		a.acted = false
		a.origin = a.cell
		a.soak = in_deep(a)
		if a.stun > 0:
			a.stun -= 1
			if a.stun == 0:
				a.imm = 1
			a.acted = true   # 기절해서 이번 턴을 쉰다
			_wet_tick(a)
			events.append({"e": "skip", "u": a.id})


## 요괴 e가 다음 차례에 칠 수 있는 칸(걸어서 설 수 있는 칸 어디서든 칠 수 있는 곳, 설 수 있는 칸만). 기절해 쉬거나 깊은 물에 있으면 없다
func threat(e: Unit) -> Dictionary:
	var out := {}
	if e == null or e.ally or not e.alive() or e.stun > 0 or in_deep(e):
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
				if dd == 1 or (not pin and los(k, c)):
					out[c] = true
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
	return not pinned_at(e, from) and los(from, to)


## 요괴 e가 x에서 아군 a를 치면 들어갈 피해(원거리 요괴가 붙어서 치면 절반, 최소 1). 아군의 방어와 화살 막는 장비를 뺀다(최소 1)
func est_dmg(e: Unit, a: Unit, x: Vector2i) -> int:
	var d := e.atk
	var shot := e.reach_l > 1 and man(x, a.cell) > 1
	if e.reach_l > 1 and not shot:
		d = maxi(1, d / 2)
	d -= a.def + (a.f("ranged") if shot else 0)
	return maxi(1, d)


func _tile_risk(e: Unit, x: Vector2i) -> float:
	var r := 0.0
	if e.reach_l > 1 and not pinned_at(e, e.cell):
		for a in allies():
			if man(a.cell, x) == 1:
				r += 2.0   # 원거리 요괴는 붙으러 가지 않는다(이미 붙어 있으면 그 자리에서 친다)
				break
	return r


func _attack_val(e: Unit, x: Vector2i, a: Unit) -> float:
	var loss := est_dmg(e, a, x)
	var v := float(loss) + (15.0 if loss >= a.hp else 0.0)
	v += 2.0 * (1.0 - float(a.hp) / a.max_hp)
	return v


## 요괴 e의 이번 차례: {path: 걸을 칸들(지금 칸 빼고), target: 칠 아군(없으면 null)}
func plan_of(e: Unit) -> Dictionary:
	var al := allies()
	if al.is_empty():
		return {"path": [], "target": null}
	var mv := move_of(e)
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
			if v.d <= mv:
				if risk < 0.0:
					risk = _tile_risk(e, k)
				var sc: float = _attack_val(e, k, a) - risk - float(v.d) * 0.05
				if best == null or sc > best.sc:
					best = {"k": k, "a": a, "sc": sc}
			elif far == null or v.d < far.d:
				far = {"k": k, "d": v.d}
	if best != null and best.sc >= 0.0:
		return {"path": _path_of(m, best.k), "target": best.a}
	if best != null:   # 칠 수는 있지만 위험이 더 크다: 안전한 칸으로 다가가기만
		var tg: Unit = best.a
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
		var u := add_unit(make_foe(kind, pos, elite))
		u.face = away(u.cell, h.cell)
		if u.face == Vector2i.ZERO:
			u.face = Vector2i.DOWN
	turn = 1
	phase = "player"
	h.acted = false
	h.origin = h.cell
	h.cool = 0
	if h.f("open") > 0 and not foes().is_empty():   # 장비: 전투 시작 때 가장 가까운 요괴 하나 기절
		var near: Unit = foes()[0]
		for o in foes():
			if man(o.cell, h.cell) < man(near.cell, h.cell):
				near = o
		near.stun = 1
	return area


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
	f.turn = turn
	f.phase = phase
	f.next_id = next_id
	for u in units:
		f.units.append(u.copy())
	f.ground = ground.duplicate()   # 미리 보기가 방의 땅 장비를 건드리지 않게
	f.loot_of = loot_of.duplicate()
	f.bag_free = bag_free
	f.picked = picked.duplicate()
	return f


## 아군 행동 결과 미리 보기: {id: {hp: 뒤 체력, cell: 뒤 칸, stun: 기절하나, back: 등 치기}}. kind = poke(t) · stretch(d)
func preview(kind: String, arg) -> Dictionary:
	var f := clone()
	var h := f.hero()
	var ok := false
	if kind == "poke":
		ok = f.poke(h, f.by_id(arg))
	else:
		ok = f.stretch(h, arg)
	if not ok:
		return {}
	var out := {}
	for u in f.units:
		var o := by_id(u.id)
		if o == null or o.ally or not o.alive():
			continue
		if u.hp != o.hp or u.cell != o.cell or (u.stun > 0 and o.stun == 0):
			out[u.id] = {"hp": u.hp, "cell": u.cell, "stun": u.stun > 0 and not o.stunned(), "back": false}
	for ev in f.events:
		if ev.e == "dmg" and ev.back and out.has(ev.u):
			out[ev.u].back = true
		if (ev.e == "sink" or ev.e == "fall") and out.has(ev.u):
			out[ev.u][String(ev.e)] = true
	return out
