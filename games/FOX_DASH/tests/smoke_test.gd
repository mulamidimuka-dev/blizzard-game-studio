extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene must load.")
	var game := packed.instantiate()
	assert(game != null, "Main scene must instantiate.")
	root.add_child(game)
	await process_frame
	await process_frame
	assert(game.has_method("_start_run"), "Run controller is missing.")
	assert(game.has_method("_show_characters"), "Character screen is missing.")
	assert(game.has_method("_show_missions"), "Mission screen is missing.")
	game._start_run()
	await process_frame
	assert(game.get("state") == "running", "Game must enter running state.")
	game._pause_run()
	await process_frame
	assert(game.get("state") == "paused", "Pause must change state.")
	game._resume_run()
	await process_frame
	assert(game.get("state") == "running", "Resume must restore running state.")
	game.queue_free()
	print("FOX DASH smoke test passed.")
	quit(0)
