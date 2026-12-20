extends SceneTree
func _init() -> void:
	var u: PackedScene = load("res://assets/anim/UAL1_Standard.glb")
	var inst = u.instantiate()
	var ap: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
	print("UAL1 root=", inst.name, " anim_player=", ap != null)
	if ap:
		print("UAL1 anim count=", ap.get_animation_list().size())
		var a: Animation = ap.get_animation("Idle_Loop")
		print("Idle_Loop len=", a.length, " tracks=", a.get_track_count(), " first=", a.track_get_path(0))
		print("ap root_node=", ap.root_node, " ap path=", inst.get_path_to(ap))
	var sk: Skeleton3D = inst.find_child("Skeleton3D", true, false)
	print("UAL1 skel path=", inst.get_path_to(sk), " bones=", sk.get_bone_count())
	for n in ["body_male","body_female","hair_buns","hair_long","hair_buzzed","brows_regular"]:
		var s = load("res://assets/characters/%s.glb" % n)
		var i2 = s.instantiate()
		var sk2: Skeleton3D = i2.find_child("Skeleton3D", true, false)
		var meshes: Array = []
		for c in i2.find_children("*", "MeshInstance3D", true, false):
			meshes.append(c.name)
		print(n, " skel=", (i2.get_path_to(sk2) if sk2 else "none"), " bones=", (sk2.get_bone_count() if sk2 else 0), " meshes=", meshes)
	for m in ["stone_golem","chinese_dragon","lich","basilisk"]:
		var ps = load("res://assets/monsters/%s.glb" % m)
		var mi = ps.instantiate()
		var aabb := AABB()
		for c in mi.find_children("*", "MeshInstance3D", true, false):
			aabb = aabb.merge(c.get_aabb()) if aabb.size != Vector3.ZERO else c.get_aabb()
		print(m, " loaded size=", aabb.size)
	var g = load("res://assets/env/gothic/scene.gltf")
	print("gothic loaded=", g != null)
	quit()
