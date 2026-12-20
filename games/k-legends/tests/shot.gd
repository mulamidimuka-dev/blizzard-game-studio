extends SceneTree
var frames := 0
var main: Node
func _init() -> void:
	main = (load("res://scenes/boot.tscn") as PackedScene).instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	img.save_png("/home/claude/scratch/shots/%s.png" % n)
	print("saved ", n, " ", img.get_size())
func _process(_d: float) -> bool:
	frames += 1
	if frames == 20: _shot("menu")
	if frames == 22: main._start_match()
	if frames == 400: _shot("match1")
	if frames == 900: _shot("match2"); quit(0)
	return false
