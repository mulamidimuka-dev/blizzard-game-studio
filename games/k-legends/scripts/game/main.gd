extends Node
## Entry point: menu -> hero select -> 5v5 match -> results. Everything is built in code (no hand-made scenes).

var audio: AudioHub
var ui: CanvasLayer
var font: Font
var selected := "dominic_d"
var role_filter := "Tous"
var match_node: MatchView = null
var info_label: Label
var grid: GridContainer
var coins_label: Label
var start_btn: Button
var buy_btn: Button


func _ready() -> void:
	SaveData.load_data()
	font = load("res://assets/fonts/Kenney_Future.ttf")
	audio = AudioHub.new()
	add_child(audio)
	selected = String(SaveData.d.get("last_hero", "dominic_d"))
	_show_menu()


func _clear_ui() -> void:
	if ui != null:
		ui.queue_free()
	ui = CanvasLayer.new()
	add_child(ui)


func _label(text: String, size: int, col: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _button(text: String, size: int, cb: Callable, col: Color = Color(0.45, 0.25, 0.85)) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(14)
	b.add_theme_stylebox_override("normal", sb)
	var sh := sb.duplicate() as StyleBoxFlat
	sh.bg_color = col.lightened(0.2)
	b.add_theme_stylebox_override("hover", sh)
	b.add_theme_stylebox_override("pressed", sh)
	b.pressed.connect(func(): audio.play("ui-click-01"); cb.call())
	return b


func _bg() -> void:
	var r := ColorRect.new()
	r.color = Color(0.05, 0.03, 0.12)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(r)


# ---------------------------------------------------------------- menu / hero select
func _show_menu() -> void:
	_clear_ui()
	_bg()
	audio.play_music("menu")
	var root := VBoxContainer.new()
	root.position = Vector2(30, 14)
	root.size = Vector2(1540, 690)
	ui.add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	var title := _label("K-LEGENDS : ETERNAL STAGE", 38, Color(1.0, 0.8, 0.3))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	coins_label = _label("Pièces : %d    V %d / D %d" % [SaveData.d["coins"], SaveData.d["wins"], SaveData.d["losses"]], 22)
	top.add_child(coins_label)
	top.add_child(_button("Réglages", 20, _show_settings, Color(0.3, 0.3, 0.5)))
	var filters := HBoxContainer.new()
	root.add_child(filters)
	for r in ["Tous", "Fighter", "Mage", "Tank", "Assassin", "Support", "Marksman"]:
		filters.add_child(_button(r, 18, func(): role_filter = r; _fill_grid(), Color(0.25, 0.2, 0.5) if r != role_filter else Color(0.6, 0.3, 0.9)))
	var mid := HBoxContainer.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(mid)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(900, 520)
	mid.add_child(sc)
	grid = GridContainer.new()
	grid.columns = 4
	sc.add_child(grid)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(580, 520)
	mid.add_child(side)
	info_label = _label("", 20)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(560, 380)
	side.add_child(info_label)
	buy_btn = _button("Débloquer", 24, _unlock_selected, Color(0.9, 0.6, 0.1))
	side.add_child(buy_btn)
	start_btn = _button("JOUER  -  5 contre 5", 34, _start_match, Color(0.2, 0.7, 0.4))
	start_btn.custom_minimum_size = Vector2(560, 90)
	side.add_child(start_btn)
	_fill_grid()


func _fill_grid() -> void:
	for c in grid.get_children():
		c.queue_free()
	var all: Dictionary = Roster.all()
	for id in Roster.order():
		var h: Dictionary = all[id]
		if role_filter != "Tous" and h["role"] != role_filter:
			continue
		var unlocked := SaveData.is_unlocked(id)
		var col: Color = (h["color"] as Color).darkened(0.35 if unlocked else 0.7)
		var b := _button("%s\n%s%s" % [h["name"], h["role"], "" if unlocked else "  [verrouillé]"], 16, func(): selected = id; _refresh_info(), col)
		b.custom_minimum_size = Vector2(212, 80)
		if id == selected:
			b.text = "> " + b.text
		grid.add_child(b)
	_refresh_info()


func _refresh_info() -> void:
	var h: Dictionary = Roster.all()[selected]
	var s := "%s  -  %s  (%s)\n\"%s\"\n\nPV %d   ATQ %d   DEF %d   VIT %.1f\n" % [h["name"], h["role"], h["agency"], h["tagline"], h["hp"], h["atk"], h["def"], h["speed"]]
	s += "\nAttaque de base : combo en 3 temps\n"
	for sk in h["skills"]:
		s += "\n[%s] %s - %s (%.0f s)" % [String(sk["id"]).to_upper(), sk["name"], sk["desc"], sk["cd"]]
	info_label.text = s
	var un := SaveData.is_unlocked(selected)
	buy_btn.visible = not un
	buy_btn.text = "Débloquer : %d pièces" % SaveData.hero_cost(selected)
	buy_btn.disabled = int(SaveData.d["coins"]) < SaveData.hero_cost(selected)
	start_btn.disabled = not un
	coins_label.text = "Pièces : %d    V %d / D %d" % [SaveData.d["coins"], SaveData.d["wins"], SaveData.d["losses"]]


func _unlock_selected() -> void:
	if SaveData.try_unlock(selected):
		audio.play("power-up-05")
	_fill_grid()


func _show_settings() -> void:
	_clear_ui()
	_bg()
	var vb := VBoxContainer.new()
	vb.position = Vector2(500, 150)
	vb.custom_minimum_size = Vector2(600, 400)
	ui.add_child(vb)
	vb.add_child(_label("Réglages", 40))
	for k in ["music", "sfx"]:
		vb.add_child(_label("Musique" if k == "music" else "Effets", 24))
		var s := HSlider.new()
		s.min_value = 0
		s.max_value = 1
		s.step = 0.05
		s.value = float(SaveData.d[k])
		s.custom_minimum_size = Vector2(500, 40)
		s.value_changed.connect(func(v): SaveData.d[k] = v; audio.apply_volumes())
		vb.add_child(s)
	vb.add_child(_label("Crédits : voir docs/ASSET_LICENSES.md\n(Kenney CC0, QuietStack CC0, décor gothique CC-BY 4.0 : Samuel Francis Johnson)", 16))
	vb.add_child(_button("Retour", 28, func(): SaveData.save(); _show_menu()))


# ---------------------------------------------------------------- match flow
func _start_match() -> void:
	SaveData.d["last_hero"] = selected
	SaveData.save()
	var all_ids: Array = Roster.order()
	var pool: Array = all_ids.filter(func(i): return i != selected)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = pool[i]; pool[i] = pool[j]; pool[j] = t
	var t0: Array = [selected] + pool.slice(0, 4)
	var t1: Array = pool.slice(4, 9)
	_clear_ui()
	match_node = MatchView.new()
	add_child(match_node)
	match_node.start([t0, t1], selected, audio, rng.randi())
	match_node.finished.connect(_match_done)


func _match_done(res: Dictionary) -> void:
	match_node.queue_free()
	match_node = null
	var rewards := SaveData.record_match(res["won"], res["kills"], res["deaths"])
	_clear_ui()
	_bg()
	audio.play_music("victory" if res["won"] else "results")
	var vb := VBoxContainer.new()
	vb.position = Vector2(480, 120)
	ui.add_child(vb)
	vb.add_child(_label("VICTOIRE !" if res["won"] else "DÉFAITE", 70, Color(1, 0.85, 0.3) if res["won"] else Color(0.8, 0.5, 0.9)))
	vb.add_child(_label("Score %d - %d   Durée %d:%02d" % [res["score"][0], res["score"][1], res["time"] / 60, res["time"] % 60], 28))
	vb.add_child(_label("K/D/A : %d / %d / %d    Dégâts : %d    Niveau : %d" % [res["kills"], res["deaths"], res["assists"], res["damage"], res["level"]], 24))
	vb.add_child(_label("+%d pièces" % rewards["coins"], 32, Color(1, 0.8, 0.2)))
	vb.add_child(_button("Continuer", 34, _show_menu, Color(0.2, 0.7, 0.4)))
