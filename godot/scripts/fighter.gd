extends Node2D
## 싸우는 유닛 하나: Ninja Adventure 16픽셀 그림을 두 배로(열 = 아래·위·왼·오른, 행 = 걷기 네 장), 발밑 그림자, 체력 막대, 상태 표시.
## position은 발 자리(칸 아래쪽 가운데). 규칙 값(체력·공격·이동·상태)을 들고 있고, 계산은 전투 장면(battle_na.gd)이 한다

const K := 2
const FACE := {Vector2i.DOWN: 0, Vector2i.UP: 1, Vector2i.LEFT: 2, Vector2i.RIGHT: 3}

var id := ""
var title := ""
var team := "ally"
var max_hp := 10
var hp := 10
var atk := 2
var move := 3
var reach := 1          # 기본 공격 거리(아군: 일직선, 요괴: 맨해튼)
var ranged := false     # 요괴 원거리: 둘레 8칸에 아군이 있으면 못 쏘고 붙은 아군을 공격력 절반으로 친다
var red := 0            # 받는 피해 -
var push_atk := 0       # 기본 공격이 미는 칸
var bleed_atk := 0      # 기본 공격·베기가 거는 출혈
var skill := {}         # {id, name, cd, kind, text}
var cool := 0           # 남은 쿨타임(아군 차례 시작마다 -1)
var cell := Vector2i.ZERO
var origin := Vector2i.ZERO   # 이번 턴 처음 칸(여기서 이동력만큼)
var facing := Vector2i.DOWN
var acted := false
var stun := 0           # 다음 자기 차례를 쉰다
var stun_guard := false # 쉰 뒤 한 번은 다시 기절하지 않는다
var bleed := 0          # 자기 차례 시작에 이만큼 피해, 1 줄어든다
var chase := 0          # 요괴: 칠 대상이 없던 턴마다 이동 +1(최대 2)
var sprite: Sprite2D
var walk_tex: Texture2D
var atk_tex: Texture2D
var flash := 0.0


func setup(d: Dictionary, team_: String, at: Vector2i) -> void:
	id = d.get("id", "")
	title = d.title
	team = team_
	max_hp = d.hp
	hp = d.hp
	atk = d.atk
	move = d.move
	reach = d.get("reach", 1)
	ranged = d.get("ranged", false)
	red = d.get("red", 0)
	push_atk = d.get("push_atk", 0)
	bleed_atk = d.get("bleed_atk", 0)
	skill = d.get("skill", {})
	cell = at
	origin = at
	walk_tex = load("res://art/ninja/%s_walk.png" % d.tex)
	if d.has("atk_tex"):
		atk_tex = load("res://art/ninja/%s.png" % d.atk_tex)
	sprite = Sprite2D.new()
	sprite.texture = walk_tex
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.centered = false
	sprite.scale = Vector2(K, K)
	sprite.offset = Vector2(-8, -15)
	add_child(sprite)
	var bar := Bar.new()
	bar.u = self
	add_child(bar)
	face(facing)


func alive() -> bool:
	return hp > 0


## 바라보는 쪽(4방향). 대각선이면 더 많이 가는 축 쪽
func face(d: Vector2i) -> void:
	if d == Vector2i.ZERO:
		return
	if absi(d.x) >= absi(d.y):
		facing = Vector2i(signi(d.x), 0)
	else:
		facing = Vector2i(0, signi(d.y))
	pose(0)


## 걷기 그림 한 장(0이 선 모습)
func pose(row: int) -> void:
	sprite.texture = walk_tex
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.frame = row * 4 + FACE[facing]


## 공격 그림(있으면): 방향마다 한 장
func attack_pose() -> void:
	if atk_tex == null:
		pose(1)
		return
	sprite.texture = atk_tex
	sprite.vframes = 1
	sprite.hframes = 4
	sprite.frame = FACE[facing]


func _process(delta: float) -> void:
	if flash > 0.0:
		flash = maxf(0.0, flash - delta)
		sprite.modulate = Color(1, 1, 1).lerp(Color(3, 3, 3), flash / 0.15)


func hit_flash() -> void:
	flash = 0.15


func _draw() -> void:
	draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, 11.0, Color(0.05, 0.14, 0.04, 0.35))
	draw_set_transform(Vector2.ZERO)


## 체력 막대(발 아래)와 상태(머리 위: 기절 별, 출혈 방울)
class Bar extends Node2D:
	var u

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if not u.alive():
			return
		var w := 22
		var x := -w / 2
		draw_rect(Rect2(x - 1, 2, w + 2, 4), Color8(20, 14, 20))
		var fill := maxi(1, int(round(float(w) * u.hp / u.max_hp)))
		var col := Color8(120, 214, 80) if u.team == "ally" else Color8(232, 78, 62)
		draw_rect(Rect2(x, 3, fill, 2), col)
		for i in range(1, u.max_hp):   # 체력 한 칸마다 눈금(작은 체력만)
			if u.max_hp <= 10:
				draw_rect(Rect2(x + int(float(w) * i / u.max_hp), 3, 1, 2), Color8(20, 14, 20, 140))
		var top := -34
		if u.stun > 0:
			for k in 3:
				var a := Time.get_ticks_msec() / 300.0 + k * TAU / 3.0
				draw_rect(Rect2(Vector2(cos(a) * 8, top + sin(a) * 2).round() - Vector2(1, 1), Vector2(3, 3)), Color8(255, 226, 90))
		if u.bleed > 0:
			for k in mini(u.bleed, 4):
				draw_rect(Rect2(8 + k * 3, top + 6, 2, 3), Color8(214, 40, 48))
