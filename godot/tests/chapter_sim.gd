extends SceneTree
## godot --headless --path godot --script res://tests/chapter_sim.gd -- 1 100 open active
## 새 게임에서 주 경로를 따라간다. open: 현재 습득 가능한 기술, base: 기본 공격과 고유기만.
## caves: open과 같되 주 경로에 있는 중간보스 굴에 들어간다. 결과는 한 판마다 JSON 한 줄.
## 네 번째 인수는 active(새 액티브), passive(패시브), upgrade(연마), balanced(기존 기본값).
## 우선 항목을 살 수 없으면 기존 공통 순위로 소비한다. 마지막에 선택 시드 목록을 붙일 수 있다.
class SimRoom extends RoomDesign:
	func _build_ground() -> void:
		pass # 지형 데이터 생성 이후 물 반사 등 렌더링만 생략

	func _build_props() -> void:
		# 이동과 채집물 배치에 쓰는 정보만 유지하고 나무·안개·조명 그림은 생략한다.
		world = Node2D.new()
		add_child(world)
		loot_nodes.clear()
		_sync_loot()
		_place_reeds()
		_place_flowers()

	func place_player(c:Vector2i) -> void:
		player_cell=c
		hop_t=-1.0
		player.position=foot(c)

	func _mount_fight(f: Fight, area: Rect2i) -> void:
		fight_view = FightView.new(self, f, area)

const PRIORITY := ["swing","flurry","momentum","pull","vault","hardpoke","onehair","iron","rock","cloud","hair","tangle","aimpoke","rush","stretch","swap","furnace","hitrun","wound","flame","fly","ride","wind","eyes","return"]
const BRANCH := {"swing":"BAA","flurry":"ABA","vault":"ABB","pull":"AAB","stretch":"AAA","hair":"BAA","rock":"AAA","cloud":"AAA","swap":"AAA","flame":"BAA","ride":"ABA","wind":"ABB","fly":"BAB"}
const FOCUS := {"active":"new", "passive":"pas", "upgrade":"up", "balanced":""}

var room: RoomDesign
var m: Dictionary
var build := "balanced"
var mode: String
var logbook: Array
var outcome: String
var depth: int

func _initialize():
	call_deferred("_run")

func _run():
	var args := OS.get_cmdline_user_args()
	var first := 1 if args.is_empty() else int(args[0])
	var count := 1 if args.size()<2 else int(args[1])
	mode = "open" if args.size()<3 else args[2]
	var filter_arg := 3
	if args.size() > 3 and FOCUS.has(args[3]):
		build = args[3]
		filter_arg += 1
	var seeds := args[filter_arg].split(",") if args.size() > filter_arg else PackedStringArray()
	var valid := mode in ["open", "base", "caves"] and count > 0 and args.size() <= filter_arg + 1
	for selected in seeds:
		if not selected.is_valid_int() or int(selected) < first or int(selected) >= first + count:
			valid = false
	if not valid:
		push_error("usage: first_seed count open|base|caves [active|passive|upgrade|balanced] [seed,seed,...]")
		quit(1)
		return
	for id in range(first,first+count):
		if not seeds.is_empty() and not seeds.has(str(id)):
			continue
		room = SimRoom.new()
		room.dungeon_seed = id
		room.room_seed = id
		root.add_child(room)
		room.enc_rng.seed = 10000 + id
		room.loot_rng.seed = 20000 + id
		room._enc_plan(room.doors[1] if room.doors.size()>1 else room.doors[0], room.player_cell)
		m = room.party[0]
		logbook = []
		outcome = "route_error"
		play()
		var result := {
			"seed":id, "mode":mode, "build":build,
			"gathered":room.gathered.keys().map(func(c):return room.gather_at[c]),
			"outcome":outcome, "depth":depth,
			"hp":maxi(0, logbook.back().out) if not logbook.is_empty() else m.hp,
			"lv":m.lv, "wis":m.wis, "sk":m.sk, "pas":m.pas,
			"wins":room.chapter_wins, "fights":logbook
		}
		print("RUN ",JSON.stringify(result))
		if room.fight_view!=null:
			room.fight_view.free()
		room.free()
		await process_frame
	quit()

func prepare():
	while m.pts > 0:
		Items.raise(m,"def" if Items.stats(m).def == 0 else "atk")
	for i in room.bag.size():
		var it: Dictionary = room.bag[i]
		if it == null or not Items.can_wear(m,it):
			continue
		var old = m.eq[it.s]
		if old == null or value(it)>value(old):
			room.bag[i] = Items.wear(m,it.s,it)
	room.bag = room.bag.filter(func(it): return it!=null)
	while m.hp <= Items.max_hp(m)-Items.HERB and room.items.get("herb",0)>0:
		Items.use(m,room.items,"herb")
	while mode!="base" and m.wis>0 and Skills.ready_count(m,room.mats)>0:
		var best := -100
		var pick := {}
		for group in Skills.train_groups(m):
			for o in group[1]:
				if Skills.check(m,room.mats,o).state!="ok":
					continue
				var weight := 50-PRIORITY.find(o.id)
				if o.t=="up":
					weight -= 6 + Skills.level(m,o.id)
				if o.t=="new" and Skills.on_full(m):
					continue
				if o.t == FOCUS[build]:
					weight += 100
				if weight>best:
					best=weight
					pick=o
		if pick.is_empty():
			break
		var ab: String = BRANCH[pick.id][Skills.level(m,pick.id)] if pick.t=="up" else ""
		if not Skills.train(m,room.mats,pick,ab):
			break

func value(it:Dictionary)->int:
	var score: int = it.lines.size()
	for line in it.lines:
		var a: Dictionary = Items.AFX[line]
		var delta := Items.power(a, Items.level_of(it)) - Items.power(a, 1)
		score += mini(2, delta)
		if line in ["w_atk","b_def","w_kill","b_rest","h_move"]:
			score+=3
	return score

func close_dialog():
	while room.ui.is_open():
		room.ui.close()

# 연출은 생략하되 각 방에서 걸을 수 있는 칸만 밟고 실제 기습 시점을 적용한다.
func walk(goals:Array)->bool:
	for retry in 6:
		var start := room.player_cell
		var prev := {start:start}
		var queue := [start]
		var found := false
		var c := start
		var i := 0
		while i<queue.size():
			c=queue[i]
			i+=1
			if c in goals:
				found=true
				break
			for d in Fight.D4:
				var n:Vector2i=c+d
				if not prev.has(n) and (room.in_map(n) or not room.in_map(c)) and room.walkable(n):
					queue.append(n)
					prev[n]=c
		if not found:
			return false
		var path := []
		while c!=start:
			path.push_front(c)
			c=prev[c]
		var interrupted := false
		for step in path:
			room.facing=room.DIRS.find(step-room.player_cell)
			var shade=room.shade_at(step)
			if shade!=null:
				room._shade_gone(shade.slot).queue_free()
			room.place_player(step)
			room._landed()
			close_dialog()
			if room.fight_view!=null:
				if not battle():
					return false
				for cell in room.loot_here().keys():
					if not walk([cell]) and outcome!="route_error":
						return false
				prepare()
				interrupted=true
				break
		if not interrupted:
			return true
	return false

func play():
	var route := [Vector2i.ZERO]+room.main_path+[room.boss_pos]
	depth=0
	for i in route.size():
		if i>0:
			var x := room.D4.find(route[i]-room.room_pos)
			if not walk([room.door_at(x)]):
				return
			room.go_room(x,false)
			depth=i
			room.place_player(room.door_at(room.OPP[x]))
			room._landed()
			if room.fight_view!=null and not battle():
				return
		for c in room.gather_sprites.keys()+room.box_sprites.keys():
			var sides := []
			for d in Fight.D4:
				sides.append(c+d)
			if walk(sides):
				room.facing=room.DIRS.find(c-room.player_cell)
				room.open_front()
				close_dialog()
				prepare()
			elif outcome!="route_error":
				return
		if room.room_pos==room.boss_pos or (mode=="caves" and room.room_lair.has(room.room_pos)):
			var door: Vector2i = room.obj_cells.keys()[0]+Vector2i.DOWN
			if not walk([door]):
				return
			room.facing=1
			if not room._at_gate():
				return
			# 화면 전환과 자동 이동을 생략하고 실제 전투와 같은 중앙에서 시작한다.
			room._enter_lair()
			room.place_player(room.Lair.START)
			room.start_fight()
			if room.fight_view==null or not battle():
				return
			if room.final_cleared:
				outcome="won"
				return
			collect_rewards()
			close_dialog()
			room._leave_lair()
			prepare()

# 상자를 먼저 열고 현재 장비보다 개선 폭이 가장 큰 장비를 고른다.
# 착용 후 제련할 때는 효과를 미리 보지 않고 평소 장비 평가 점수를 쓴다.
func collect_rewards() -> void:
	var report: Dictionary = logbook.back()
	var opts := room.lair_chest_options()
	var chosen := -1
	var best := -100
	for i in opts.size():
		var it: Dictionary = opts[i]
		var old = m.eq[it.s]
		var gain := value(it) - (0 if old == null else value(old))
		if gain > best:
			best = gain
			chosen = i
	if room.claim_lair_chest(chosen):
		report.chest = opts[chosen].lines.duplicate()
	prepare()
	report.prize = room.room_lair[room.room_pos].prize
	var slot := ""
	best = -1
	for it in room.forge_options():
		if value(it) > best:
			slot = it.s
			best = value(it)
	# 희귀 효과 하나는 최소 1점으로 보고, 확정 상승폭이 더 크면 레벨을 올린다.
	var leveling := false
	var gain_needed := 0 if slot == "" else 1
	for upgraded in room.forge_options(true):
		var delta := value(upgraded) - value(m.eq[upgraded.s])
		if delta > gain_needed:
			gain_needed = delta
			slot = upgraded.s
			leveling = true
	report.claimed = room.claim_lair_prize(slot, leveling)
	if report.claimed and slot != "":
		report.reforged = m.eq[slot].lines.duplicate()
		report.forge_level = Items.level_of(m.eq[slot])

func battle()->bool:
	var f:Fight=room.fight_view.fight
	var type := "shade" if room.fight_shade>=0 else "normal"
	if room.lair!=null:
		type="boss" if room.lair.site==3 else "mid"
	elif room.fight_elite:
		type="elite"
	var record := {"gear":Items.fx(m),"def":f.hero().def,"mats":room.mats.duplicate(),"depth":depth,"stage":room.chapter_stage(),"type":type,"in":m.hp,"lv":m.lv,"pack":f.foes().map(func(e):return e.kind),"sk":m.sk.duplicate(),"pas":m.pas.duplicate(),"used":{}}
	logbook.append(record)
	for t in 35:
		if f.active_charm() == "":
			for key in Items.CHARMS:
				if f.use_item(key):
					break
		for j in 12:
			if f.phase!="player" or not f.allies_left():
				break
			for u in f.allies():
				if not u.acted and f.phase=="player":
					var action:=act(f,u)
					record.used[action]=record.used.get(action,0)+1
		if f.phase!="player":
			break
		f.end_player_turn()
	record.turns=f.turn
	record.out=f.hero().hp
	record.result=f.phase
	if f.phase!="won":
		outcome=f.phase if f.phase=="lost" else "timeout"
		return false
	room.place_player(f.hero().cell)
	for pk in f.picked:
		room.take_loot(pk.it,pk.at)
	room.end_fight("won")
	close_dialog()
	prepare()
	return true

func perform(f:Fight,u:Fight.Unit,id:String,arg)->bool:
	if id=="wait":
		return f.wait(u)
	if id=="poke":
		return f.poke(u,f.unit_at(arg))
	return f.use(u,id,arg)

func act(f:Fight,h:Fight.Unit)->String:
	var start := h.cell
	var dest := start
	var choice := "wait"
	var arg
	var best := -1e6
	var foes := f.foes()
	# reach에는 분신을 통과해야 하는 칸도 있다. 실제 이동 경로가 연결된 칸만 평가한다.
	var reachable := f.reach(h)
	var connected := {start: true}
	var queue := [start]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		for d in Fight.D4:
			var next: Vector2i = here + d
			if reachable.has(next) and not connected.has(next):
				connected[next] = true
				queue.append(next)
	for c in reachable:
		if not connected.has(c):
			continue
		h.cell=c
		var opts := [["wait",null]]
		var near := 100
		var closest:Fight.Unit
		for e in foes:
			var dist:=Fight.man(c,e.cell)
			if dist<near:
				near=dist
				closest=e
			if dist==1 and f.can_act(h) and (not h.is_clone() or f.hero().up("hair",2)=="A"):
				opts.append(["poke",e.cell])
		for id in h.sk:
			if not f.skill_ready(h,id):
				continue
			if id=="stretch":
				for d in Fight.D4:
					if f.stretch_target(h,d) != null:
						opts.append([id,d])
			elif id=="cloud":
				if near<=5:
					opts.append([id,closest.cell])
			elif id=="hair":
				var cells:=f.skill_opts(h,id)
				cells.sort_custom(func(a,b):return Fight.man(a,closest.cell)<Fight.man(b,closest.cell))
				if cells.size()>=f.hair_need(h):
					opts.append([id,cells.slice(0,f.hair_need(h))])
			elif id=="swing" and near>3:
				continue
			else:
				for at in f.skill_opts(h,id):
					opts.append([id,at])
		for p in opts:
			var v:=0.0
			var after:=f
			if p[0]!="wait":
				after=f.clone()
				if not perform(after,after.by_id(h.id),p[0],p[1]):
					continue
				v-=0.2 if p[0]!="poke" else 0.0
				v+=(after.hero().hp-f.hero().hp)*3
				if after.phase=="won":
					v+=500
				if p[0]=="hair":
					v+=6
				if p[0]=="cloud":
					v+=5
				if p[0]=="rock" and near<=3:
					v+=4
			elif h.extra==0:
				v-=near*0.65
			var where:=after.by_id(h.id).cell
			for e in foes:
				var a:=after.by_id(e.id)
				v+=maxi(0,e.hp-maxi(0,a.hp))*2.5
				if not a.alive():
					v+=6
					continue
				if a.stun>0:
					if e.stun==0:
						v+=4
					continue
				var dist:=Fight.man(where,a.cell)
				if h.is_clone():
					v-=dist*0.12
				elif dist<=a.move+a.reach_l and not after.hero().rock:
					v-=maxi(1,a.atk-h.def)*0.95+(0.5 if dist<=a.reach_l else 0.0)
			if f.fire.has(c):
				v-=5
			v-=Fight.man(c,start)*0.015
			if v>best:
				best=v
				dest=c
				choice=p[0]
				arg=p[1]
	h.cell=start
	if dest!=start and not f.move_to(h,dest):
		push_error("invalid move")
	if f.phase=="player" and not perform(f,h,choice,arg):
		push_error("invalid action "+choice)
		f.wait(h)
	return choice
