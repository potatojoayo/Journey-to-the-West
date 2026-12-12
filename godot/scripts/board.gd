extends RefCounted
## 전투판: 칸, 막힌 칸, 유닛 자리. 화면과 떨어진 규칙 데이터라 나중에 시험하기 쉽다.
## 칸 좌표는 Vector2i(열, 줄). 상하좌우만 쓴다.

const CELL := 32
const DIRS := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var cols: int
var rows: int
var cell_size := CELL
var blocked := {}   # Vector2i -> true (나무·바위)
var units := {}     # Vector2i -> 유닛 노드
var heights := {}   # Vector2i -> 층(없으면 0). 한 번에 한 층까지만 오르내린다
const CLIMB := 1


func _init(c: int, r: int) -> void:
	cols = c
	rows = r


func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < cols and p.y < rows


func h(p: Vector2i) -> int:
	return heights.get(p, 0)


## 이웃한 두 칸을 걸어서 오갈 수 있는가(높이 차가 CLIMB 이하)
func can_step(a: Vector2i, b: Vector2i) -> bool:
	return absi(h(a) - h(b)) <= CLIMB


func is_free(p: Vector2i) -> bool:
	return in_bounds(p) and not blocked.has(p) and not units.has(p)


## from에서 상하좌우로 mv칸 안에 걸어갈 수 있는 칸과 거리(자기 칸은 빼고). 막힌 칸과 유닛 칸은 지나가지 못한다.
func reach(from: Vector2i, mv: int) -> Dictionary:
	var dist := {from: 0}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if dist[c] >= mv:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if dist.has(n) or not is_free(n) or not can_step(c, n):
				continue
			dist[n] = dist[c] + 1
			queue.append(n)
	dist.erase(from)
	return dist


## reach 결과로 from에서 to까지 걸어갈 칸 순서(from 빼고 to 포함)
func path_to(from: Vector2i, to: Vector2i, dist: Dictionary) -> Array[Vector2i]:
	var path: Array[Vector2i] = [to]
	var c := to
	var guard := 0
	while dist.get(c, 0) > 1 and guard < 64:
		guard += 1
		for d in DIRS:
			var n: Vector2i = c + d
			if dist.get(n, -1) == dist[c] - 1:
				c = n
				break
		path.push_front(c)
	return path


## area(칸 → 아무 값) 안의 칸만 밟아 from에서 to까지 가장 짧은 길(from 빼고 to 포함). 다른 유닛이 선 칸은 지나가지 못한다. 못 가면 빈 배열
func path_within(from: Vector2i, to: Vector2i, area: Dictionary) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	if from == to or not area.has(to):
		return none
	var prev := {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == to:
			break
		for d in DIRS:
			var n: Vector2i = c + d
			if prev.has(n) or not area.has(n) or not can_step(c, n):
				continue
			if units.has(n) and units[n] != units.get(from):
				continue
			prev[n] = c
			queue.append(n)
	if not prev.has(to):
		return none
	var path: Array[Vector2i] = []
	var k := to
	while k != from:
		path.push_front(k)
		k = prev[k]
	return path


func move_unit(u, to: Vector2i) -> void:
	units.erase(u.cell)
	units[to] = u
	u.cell = to
