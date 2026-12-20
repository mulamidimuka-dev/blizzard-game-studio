extends SceneTree
func _init() -> void:
	var ap: AnimationPlayer = (load("res://assets/anim/UAL1_Standard.glb") as PackedScene).instantiate().find_child("AnimationPlayer", true, false)
	print("UAL1:", ap.get_animation_list())
	for m in ["mannequin_man","mannequin_woman"]:
		var i = (load("res://assets/models/%s.glb" % m) as PackedScene).instantiate()
		var a: AnimationPlayer = i.find_child("AnimationPlayer", true, false)
		var bb := AABB(); var first := true
		for c in i.find_children("*", "MeshInstance3D", true, false):
			bb = c.get_aabb() if first else bb.merge(c.get_aabb()); first = false
		print(m, a.get_animation_list() if a else "noanim", " size=", bb.size)
	var h = (load("res://assets/characters/body_male.glb") as PackedScene).instantiate()
	var sk: Skeleton3D = h.find_child("Skeleton3D", true, false)
	print("head bone=", sk.find_bone("Head"), " names sample=", [sk.get_bone_name(0), sk.get_bone_name(5), sk.get_bone_name(10)])
	var bb2 := AABB(); var f2 := true
	for c in h.find_children("*", "MeshInstance3D", true, false):
		print("mesh ", c.name, " mats=", c.get_surface_override_material_count(), " size=", c.get_aabb().size)
	quit()
