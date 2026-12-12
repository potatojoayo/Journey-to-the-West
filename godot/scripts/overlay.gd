extends Node2D
## 바닥 위에 얹는 표시: 이동 범위(파랑, 칸 선은 이 안에서만), 고른 유닛 발밑 고리, 커서 칸(흰 점선).
## 판 전체에는 칸 선을 그리지 않는다. 1픽셀 선은 draw_line 대신 1픽셀 사각형으로 그려 흐려지지 않게 한다.

var battle


func _draw() -> void:
	var b = battle.board
	var cs: int = b.cell_size
	# 이동 범위: 고른 유닛 칸까지 한 덩어리로 틈 없이 칠하고, 바깥은 1픽셀 테두리, 안쪽 칸 사이는 옅은 점선
	var area: Dictionary = battle.move_area() if battle.selected else {}
	var fill := Color(0.27, 0.59, 1.0, 0.28)
	var edge := Color(0.67, 0.86, 1.0, 1.0)
	var inner := Color(1.0, 1.0, 1.0, 0.32)
	for p in area:
		draw_rect(Rect2(p.x * cs, p.y * cs, cs, cs), fill)
	for p in area:
		var x0: int = p.x * cs
		var y0: int = p.y * cs
		if area.has(p + Vector2i.RIGHT):
			for i in range(1, cs, 2):
				draw_rect(Rect2(x0 + cs, y0 + i, 1, 1), inner)
		if area.has(p + Vector2i.DOWN):
			for i in range(1, cs, 2):
				draw_rect(Rect2(x0 + i, y0 + cs, 1, 1), inner)
		if not area.has(p + Vector2i.UP):
			draw_rect(Rect2(x0, y0, cs, 1), edge)
		if not area.has(p + Vector2i.DOWN):
			draw_rect(Rect2(x0, y0 + cs - 1, cs, 1), edge)
		if not area.has(p + Vector2i.LEFT):
			draw_rect(Rect2(x0, y0, 1, cs), edge)
		if not area.has(p + Vector2i.RIGHT):
			draw_rect(Rect2(x0 + cs - 1, y0, 1, cs), edge)
	# 고른 유닛 발밑 고리
	if battle.selected:
		var s: Vector2i = battle.selected.cell
		var c := Vector2(s.x * cs + cs / 2.0, s.y * cs + cs - 5)
		draw_set_transform(c, 0.0, Vector2(1.0, 0.36))
		draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 32, Color8(255, 214, 70), 2.0)
		draw_set_transform(Vector2.ZERO)
	# 커서 칸
	var hv: Vector2i = battle.hover
	if b.in_bounds(hv):
		var white := Color(1, 1, 1, 0.9)
		for i in range(0, cs, 4):
			draw_rect(Rect2(hv.x * cs + i, hv.y * cs, 2, 1), white)
			draw_rect(Rect2(hv.x * cs + i, hv.y * cs + cs - 1, 2, 1), white)
			draw_rect(Rect2(hv.x * cs, hv.y * cs + i, 1, 2), white)
			draw_rect(Rect2(hv.x * cs + cs - 1, hv.y * cs + i, 1, 2), white)
