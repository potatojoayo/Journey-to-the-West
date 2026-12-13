extends Node2D
## 전투 유닛 하나: 32픽셀 스프라이트, 발밑 그림자, 칸 아래쪽 체력 막대.
## position은 발 위치(칸 아래쪽 가운데)다. 부모가 y로 정렬하면 앞뒤가 맞는다.
## lift: 높은 칸에 서면 그만큼 위로 그린다(정렬 기준인 position은 칸 줄에 두고 그림만 올린다. 2D 높이 시안에서 쓴다)

var team := "ally"
var move := 3
var max_hp := 30
var hp := 30
var cell := Vector2i.ZERO
var sprite: Sprite2D
var body: Node2D
var lift := 0.0:
	set(v):
		lift = v
		if body:
			body.position.y = -v
		queue_redraw()


func setup(tex: Texture2D, at: Vector2i, team_: String, hp_: int, move_: int) -> void:
	team = team_
	max_hp = hp_
	hp = hp_
	move = move_
	cell = at
	body = Node2D.new()
	body.position.y = -lift
	add_child(body)
	sprite = Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.offset = Vector2(-16, -31)   # 32×32 그림의 발이 position에 오게
	body.add_child(sprite)
	var bar := HpBar.new()
	bar.unit = self
	body.add_child(bar)


func _draw() -> void:
	# 발밑 그림자(자식인 스프라이트보다 먼저 그려져 아래에 깔린다)
	draw_set_transform(Vector2(0, -lift), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 10.0, Color(0.06, 0.16, 0.05, 0.38))
	draw_set_transform(Vector2.ZERO)


class HpBar extends Node2D:
	var unit

	func _draw() -> void:
		var w := 20
		var x := -w / 2
		var y := 2
		draw_rect(Rect2(x - 1, y - 1, w + 2, 3), Color8(14, 10, 14))
		var fill := maxi(1, int(float(w) * unit.hp / unit.max_hp))
		var col := Color8(111, 208, 74) if unit.team == "ally" else Color8(224, 72, 58)
		draw_rect(Rect2(x, y, fill, 1), col)
