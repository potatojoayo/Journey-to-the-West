extends Node2D
## 바닥 위에 얹는 표시: 옅은 칸 선, 이동 범위(파랑, 바깥 테두리만), 커서 칸(흰 점선).
## 1픽셀 선은 draw_line 대신 1픽셀 사각형으로 그려 흐려지지 않게 한다.

var battle


func _draw() -> void:
	var b = battle.board
	var cs: int = b.cell_size
	var w: int = b.cols * cs
	var h: int = b.rows * cs
	var line := Color(0.08, 0.16, 0.04, 0.2)
	for c in range(1, b.cols):
		draw_rect(Rect2(c * cs, 0, 1, h), line)
	for r in range(1, b.rows):
		draw_rect(Rect2(0, r * cs, w, 1), line)
	# 이동 범위
	var cells: Dictionary = battle.reach_cells
	var fill := Color(0.27, 0.59, 1.0, 0.31)
	var edge := Color(0.67, 0.86, 1.0, 1.0)
	for p in cells:
		draw_rect(Rect2(p.x * cs + 1, p.y * cs + 1, cs - 2, cs - 2), fill)
	for p in cells:
		var x0: int = p.x * cs + 1
		var y0: int = p.y * cs + 1
		var e := cs - 2
		if not cells.has(p + Vector2i.UP):
			draw_rect(Rect2(x0, y0, e, 1), edge)
		if not cells.has(p + Vector2i.DOWN):
			draw_rect(Rect2(x0, y0 + e - 1, e, 1), edge)
		if not cells.has(p + Vector2i.LEFT):
			draw_rect(Rect2(x0, y0, 1, e), edge)
		if not cells.has(p + Vector2i.RIGHT):
			draw_rect(Rect2(x0 + e - 1, y0, 1, e), edge)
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
