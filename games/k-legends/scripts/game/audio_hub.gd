class_name AudioHub
extends Node
## Music + SFX. Music files from the BGS Dropbox library (licence not documented: see docs/ASSET_LICENSES.md).

var music: AudioStreamPlayer
var sfx_pool: Array = []
var sfx := {}
var cur_track := ""


func _ready() -> void:
	music = AudioStreamPlayer.new()
	add_child(music)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_pool.append(p)
	for n in ["ui-click-01", "ui-click-04", "impact-02", "impact-04", "whoosh-01", "whoosh-03", "power-up-01", "power-up-05", "glitch-02", "glitch-06", "ui-notification-01", "ui-notification-04"]:
		var path := "res://assets/audio/sfx/%s.wav" % n
		if ResourceLoader.exists(path):
			sfx[n] = load(path)
	apply_volumes()


func apply_volumes() -> void:
	music.volume_db = linear_to_db(maxf(float(SaveData.d.get("music", 0.7)), 0.0001)) - 6.0


func play_music(name: String) -> void:
	if name == cur_track:
		return
	cur_track = name
	var path := "res://assets/audio/music/%s.mp3" % name
	if ResourceLoader.exists(path):
		var s: AudioStream = load(path)
		if s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = name in ["menu", "battle1", "battle2", "results"]
		music.stream = s
		music.play()


func play(n: String, vol: float = 1.0) -> void:
	if not sfx.has(n):
		return
	for p in sfx_pool:
		if not (p as AudioStreamPlayer).playing:
			(p as AudioStreamPlayer).stream = sfx[n]
			(p as AudioStreamPlayer).volume_db = linear_to_db(maxf(float(SaveData.d.get("sfx", 0.9)) * vol, 0.0001))
			(p as AudioStreamPlayer).play()
			return
