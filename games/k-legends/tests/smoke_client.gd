extends SceneTree
## Headless smoke test of the whole client: boot scene, menu, 5v5 match view for N frames, results.
var frames := 0
var main: Node
func _init() -> void:
	main = (load("res://scenes/boot.tscn") as PackedScene).instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	frames += 1
	if frames == 5:
		print("menu ok, grid children=", main.grid.get_child_count())
		main._start_match()
	if frames == 8:
		print("match node=", main.match_node != null, " views=", main.match_node.views.size() if main.match_node else -1)
	if frames == 300:
		var m: MatchView = main.match_node
		print("after 300 frames: tick=", m.sim.tick, " views=", m.views.size(), " projectiles=", m.sim.projectiles.size(), " player hp=", int(m.me.hp), " anim=", m.me.anim)
		m.hud.presses.append("attack")
		m.hud.move_vec = Vector2(1, 0)
	if frames == 360:
		var m2: MatchView = main.match_node
		print("player pos=", m2.me.pos, " state=", m2.me.state, " kills=", m2.sim.stats)
		quit(0)
	return false
