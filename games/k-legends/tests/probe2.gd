extends SceneTree
func _init() -> void:
	var inst = (load("res://assets/anim/UAL1_Standard.glb") as PackedScene).instantiate()
	var ap: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
	print("libs=", ap.get_animation_library_list())
	var names = ap.get_animation_list()
	print("first names=", names.slice(0,5))
	var a: Animation = ap.get_animation(names[0])
	for nm in names:
		if str(nm).ends_with("Idle_Loop"):
			a = ap.get_animation(nm); print("idle=", nm, " len=", a.length, " tracks=", a.get_track_count(), " first=", a.track_get_path(0), " loop=", a.loop_mode)
	print("ap root_node=", ap.root_node, " ap path=", inst.get_path_to(ap))
	var sk: Skeleton3D = inst.find_child("Skeleton3D", true, false)
	print("UAL1 skel path=", inst.get_path_to(sk), " bones=", sk.get_bone_count())
	for n in ["body_male","body_female","hair_buns","hair_long","hair_buzzed","brows_regular"]:
		var i2 = (load("res://assets/characters/%s.glb" % n) as PackedScene).instantiate()
		var sk2: Skeleton3D = i2.find_child("Skeleton3D", true, false)
		var meshes: Array = []
		for c in i2.find_children("*", "MeshInstance3D", true, false): meshes.append(c.name)
		print(n, " skel=", (i2.get_path_to(sk2) if sk2 else "none"), " bones=", (sk2.get_bone_count() if sk2 else 0), " meshes=", meshes)
	for m in ["stone_golem","chinese_dragon","lich","basilisk_serpent"]:
		var mi = (load("res://assets/models/%s.glb" % m) as PackedScene).instantiate()
		var bb := AABB(); var first := true
		for c in mi.find_children("*", "MeshInstance3D", true, false):
			bb = c.get_aabb() if first else bb.merge(c.get_aabb()); first = false
		print(m, " size=", bb.size)
	print("gothic=", load("res://assets/env/gothic/scene.gltf") != null)
	quit()
