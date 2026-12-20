class_name SaveData
extends RefCounted
## Local save (user://k_legends_save.json): coins, unlocked heroes, stats, settings. Corrupt files fall back to defaults.

const PATH := "user://k_legends_save.json"
const VERSION := 1
static var d: Dictionary = {}


static func defaults() -> Dictionary:
	return {"v": VERSION, "coins": 200, "xp": 0, "unlocked": ["dominic_d", "nova", "kai_bastion", "rhea_blade", "lumi", "vex_arrow"],
		"last_hero": "dominic_d", "wins": 0, "losses": 0, "kills": 0, "deaths": 0, "music": 0.7, "sfx": 0.9, "quality": 1}


static func load_data() -> void:
	d = defaults()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary and int((parsed as Dictionary).get("v", 0)) == VERSION:
				for k in (parsed as Dictionary):
					d[k] = parsed[k]


static func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))


static func hero_cost(id: String) -> int:
	var i: int = Roster.ORDER.find(id)
	return 300 + (i / 6) * 150 + (i % 6) * 40


static func is_unlocked(id: String) -> bool:
	return (d["unlocked"] as Array).has(id)


static func try_unlock(id: String) -> bool:
	var c := hero_cost(id)
	if is_unlocked(id) or int(d["coins"]) < c:
		return false
	d["coins"] = int(d["coins"]) - c
	(d["unlocked"] as Array).append(id)
	save()
	return true


static func record_match(won: bool, kills: int, deaths: int) -> Dictionary:
	var coins: int = (Balance.WIN_COINS if won else Balance.LOSS_COINS) + kills * Balance.KILL_COINS
	d["coins"] = int(d["coins"]) + coins
	d["wins" if won else "losses"] = int(d["wins" if won else "losses"]) + 1
	d["kills"] = int(d["kills"]) + kills
	d["deaths"] = int(d["deaths"]) + deaths
	save()
	return {"coins": coins}
