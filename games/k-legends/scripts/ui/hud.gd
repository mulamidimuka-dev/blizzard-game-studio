class_name Hud
extends CanvasLayer
## Mobile MOBA HUD (layout inspired by the reference screenshots): left joystick, arc of skill buttons on the right,
## minimap top-left, timer/score top-centre, player bars, shop. Touch + mouse emulation + keyboard fallback.

signal shop_buy(item_id)
signal quit_request

var sim
var me
var move_vec := Vector2.ZERO
var presses: Array = []
var joy_idx := -1
var joy_origin := Vector2.ZERO
var joy_pos := Vector2.ZERO
var btn_idx := {}            # touch index -> action
var buttons := {}            # action -> {pos, r}
var announce_text := ""
var announce_left := 0.0
var font: Font
var canvas: Control
var shop_open := false
var shop_panel: PanelContainer
var feed: Array = []
var vp := Vector2(1600, 720)


func _ready() -> void:
	font = load("res://assets/fonts/Kenney_Future.ttf")
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	canvas.draw.connect(_draw_hud)
	_layout()
	_build_shop()


func _layout() -> void:
	vp = Vector2(1600, 720)
	buttons = {
		"attack": {"pos": Vector2(1400, 570), "r": 86.0, "label": "ATK", "col": Color(1.0, 0.45, 0.2)},
		"s1": {"pos": Vector2(1215, 610), "r": 56.0, "label": "1", "col": Color(0.3, 0.7, 1.0)},
		"s2": {"pos": Vector2(1230, 470), "r": 56.0, "label": "2", "col": Color(0.5, 0.9, 0.4)},
		"ult": {"pos": Vector2(1370, 390), "r": 62.0, "label": "ULT", "col": Color(1.0, 0.8, 0.2)},
		"dash": {"pos": Vector2(1530, 410), "r": 44.0, "label": "DASH", "col": Color(0.8, 0.5, 1.0)},
		"shop": {"pos": Vector2(1500, 60), "r": 38.0, "label": "$", "col": Color(1.0, 0.85, 0.3)},
	}


func _build_shop() -> void:
	shop_panel = PanelContainer.new()
	shop_panel.visible = false
	shop_panel.position = Vector2(420, 60)
	shop_panel.size = Vector2(760, 600)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.12, 0.94)
	sb.set_corner_radius_all(18)
	sb.border_color = Color(0.7, 0.4, 1.0)
	sb.set_border_width_all(3)
	shop_panel.add_theme_stylebox_override("panel", sb)
	add_child(shop_panel)


func rebuild_shop() -> void:
	for c in shop_panel.get_children():
		c.queue_free()
	var vb := VBoxContainer.new()
	shop_panel.add_child(vb)
	var title := Label.new()
	title.text = "BOUTIQUE  -  Or : %d   (appuyer pour acheter, 6 emplacements)" % me.gold
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 24)
	vb.add_child(title)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(720, 480)
	vb.add_child(sc)
	var gv := GridContainer.new()
	gv.columns = 2
	sc.add_child(gv)
	var rec: Array = ItemDB.recommended(String(me.hero["role"]))
	var all: Dictionary = ItemDB.all()
	for id in all:
		var it: Dictionary = all[id]
		var b := Button.new()
		var star := "* " if rec.has(id) else ""
		b.text = "%s%s  %d or\n%s" % [star, it["name"], it["cost"], _item_stats(it)]
		b.custom_minimum_size = Vector2(350, 70)
		b.add_theme_font_override("font", font)
		b.add_theme_font_size_override("font_size", 16)
		b.disabled = me.gold < int(it["cost"]) or me.items.size() >= ItemDB.SLOTS
		b.pressed.connect(func(): shop_buy.emit(id); rebuild_shop())
		gv.add_child(b)
	var close := Button.new()
	close.text = "FERMER"
	close.add_theme_font_override("font", font)
	close.pressed.connect(func(): shop_open = false; shop_panel.visible = false)
	vb.add_child(close)


func _item_stats(it: Dictionary) -> String:
	var parts: Array = []
	for k in ["atk", "hp", "def", "speed", "crit", "cdr", "tenacity", "regen"]:
		if it.has(k):
			parts.append("%s +%s" % [k, str(it[k])])
	return ", ".join(parts)


func announce(text: String) -> void:
	announce_text = text
	announce_left = 2.5


func feed_add(text: String) -> void:
	feed.push_front({"t": text, "left": 5.0})
	if feed.size() > 4:
		feed.pop_back()


func consume_presses() -> Array:
	var p := presses
	presses = []
	return p


# ---------------------------------------------------------------- input
func _hit_button(p: Vector2) -> String:
	for a in buttons:
		if p.distance_to(buttons[a]["pos"]) <= float(buttons[a]["r"]) * 1.15:
			return a
	return ""


func _input(ev: InputEvent) -> void:
	if shop_open:
		return
	if ev is InputEventScreenTouch:
		var e := ev as InputEventScreenTouch
		var p := e.position
		if e.pressed:
			var a := _hit_button(p)
			if a == "shop":
				shop_open = true
				shop_panel.visible = true
				rebuild_shop()
			elif a != "":
				btn_idx[e.index] = a
				presses.append(a)
			elif p.x < 800 and joy_idx == -1 and p.y > 200:
				joy_idx = e.index
				joy_origin = p
				joy_pos = p
		else:
			if e.index == joy_idx:
				joy_idx = -1
				move_vec = Vector2.ZERO
			btn_idx.erase(e.index)
	elif ev is InputEventScreenDrag:
		var d := ev as InputEventScreenDrag
		if d.index == joy_idx:
			joy_pos = d.position
			var v := (joy_pos - joy_origin) / 90.0
			move_vec = v.limit_length(1.0)
			if v.length() > 1.0:
				joy_origin = joy_pos - v.normalized() * 90.0


func _process(delta: float) -> void:
	if announce_left > 0.0:
		announce_left -= delta
	for f in feed:
		f["left"] -= delta
	feed = feed.filter(func(x): return x["left"] > 0.0)
	# keyboard fallback (desktop tests)
	if joy_idx == -1:
		var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		if Input.is_key_pressed(KEY_A): k.x -= 1
		if Input.is_key_pressed(KEY_D): k.x += 1
		if Input.is_key_pressed(KEY_W): k.y -= 1
		if Input.is_key_pressed(KEY_S): k.y += 1
		move_vec = k.limit_length(1.0)
	for pair in [[KEY_J, "attack"], [KEY_K, "s1"], [KEY_L, "s2"], [KEY_U, "ult"], [KEY_SPACE, "dash"]]:
		if Input.is_key_pressed(pair[0]) and not _key_down.get(pair[0], false):
			presses.append(pair[1])
		_key_down[pair[0]] = Input.is_key_pressed(pair[0])
	canvas.queue_redraw()


var _key_down := {}


# ---------------------------------------------------------------- drawing
func _draw_hud() -> void:
	if sim == null or me == null:
		return
	var c := canvas
	# joystick
	var jo := joy_origin if joy_idx != -1 else Vector2(210, 560)
	var jp := joy_pos if joy_idx != -1 else jo
	c.draw_circle(jo, 100, Color(1, 1, 1, 0.10))
	c.draw_arc(jo, 100, 0, TAU, 48, Color(1, 1, 1, 0.45), 3.0)
	c.draw_circle(jp, 46, Color(1, 1, 1, 0.35))
	# buttons
	for a in buttons:
		var b: Dictionary = buttons[a]
		var col: Color = b["col"]
		var frac := 0.0
		var ready := true
		if a in ["s1", "s2", "ult", "dash"]:
			frac = me.cds.fraction(a)
			ready = me.cds.is_ready(a)
		if a in ["s1", "s2", "ult"] and me.status.has("silence"):
			ready = false
		var r: float = b["r"]
		c.draw_circle(b["pos"], r, Color(col.r, col.g, col.b, 0.85 if ready else 0.30))
		c.draw_arc(b["pos"], r, 0, TAU, 40, Color(1, 1, 1, 0.8), 3.0)
		if not ready and frac > 0.0:
			c.draw_arc(b["pos"], r * 0.55, -PI / 2, -PI / 2 + TAU * frac, 32, Color(1, 1, 1, 0.9), r * 0.9)
		var size := 30 if r > 50 else 22
		var txt: String = b["label"]
		var ts := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
		c.draw_string(font, b["pos"] + Vector2(-ts.x / 2, size * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)
		if a == "ult" and ready:
			c.draw_arc(b["pos"], r + 8, 0, TAU, 40, Color(1, 0.9, 0.3, 0.6 + 0.4 * sin(Time.get_ticks_msec() / 150.0)), 4.0)
	# top bar
	var secs: int = sim.tick / Balance.TPS
	var tt := "%02d:%02d" % [secs / 60, secs % 60]
	c.draw_rect(Rect2(640, 8, 320, 64), Color(0, 0, 0, 0.55), true)
	c.draw_string(font, Vector2(760, 48), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color.WHITE)
	c.draw_string(font, Vector2(655, 48), str(sim.score[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.4, 0.7, 1.0))
	c.draw_string(font, Vector2(915, 48), str(sim.score[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(1.0, 0.4, 0.5))
	# player panel
	var hp_f: float = me.hp_frac()
	c.draw_rect(Rect2(20, 650, 340, 26), Color(0, 0, 0, 0.6), true)
	c.draw_rect(Rect2(22, 652, 336 * hp_f, 22), Color(0.2, 0.9, 0.4).lerp(Color(0.95, 0.2, 0.2), 1.0 - hp_f), true)
	c.draw_string(font, Vector2(24, 640), "%s  Niv %d   %d/%d   Or %d   %d/%d/%d" % [me.name_s, me.level, int(me.hp), int(me.max_hp), me.gold, me.kills, me.deaths, me.assists], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	var xp_need: int = Balance.xp_for_level(me.level)
	c.draw_rect(Rect2(20, 680, 340, 8), Color(0, 0, 0, 0.6), true)
	c.draw_rect(Rect2(20, 680, 340 * clampf(float(me.xp) / float(maxi(xp_need, 1)), 0, 1), 8), Color(0.6, 0.4, 1.0), true)
	# items
	for i in me.items.size():
		var it: Dictionary = ItemDB.get_item(String(me.items[i]))
		c.draw_rect(Rect2(380 + i * 36, 650, 32, 32), Color(0.4, 0.3, 0.7, 0.8), true)
		c.draw_string(font, Vector2(383 + i * 36, 672), String(it["name"]).substr(0, 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	# minimap
	_draw_minimap(c)
	# respawn
	if not me.alive:
		var s := "Retour dans %d s" % int(ceil(float(me.respawn_left) / 60.0))
		c.draw_string(font, Vector2(640, 360), s, HORIZONTAL_ALIGNMENT_CENTER, 320, 40, Color(1, 1, 1, 0.9))
	if announce_left > 0.0:
		c.draw_string(font, Vector2(400, 150), announce_text, HORIZONTAL_ALIGNMENT_CENTER, 800, 54, Color(1, 0.9, 0.4, clampf(announce_left, 0, 1)))
	for i in feed.size():
		c.draw_string(font, Vector2(1000, 110 + i * 24), String(feed[i]["t"]), HORIZONTAL_ALIGNMENT_RIGHT, 580, 18, Color(1, 1, 1, clampf(float(feed[i]["left"]), 0, 1)))
	# boss / objective bar
	for u in sim.units:
		if u.kind == "boss" and u.alive and u.hp < u.max_hp:
			c.draw_rect(Rect2(560, 84, 480, 18), Color(0, 0, 0, 0.6), true)
			c.draw_rect(Rect2(562, 86, 476 * u.hp_frac(), 14), Color(1, 0.3, 0.2), true)
			c.draw_string(font, Vector2(560, 80), u.name_s, HORIZONTAL_ALIGNMENT_CENTER, 480, 16, Color.WHITE)
			break


func _draw_minimap(c: Control) -> void:
	var r := Rect2(16, 16, 260, 143)
	c.draw_rect(r, Color(0.05, 0.04, 0.1, 0.75), true)
	c.draw_rect(r, Color(0.7, 0.5, 1.0, 0.8), false, 2.0)
	for u in sim.units:
		if not u.alive:
			continue
		var p := Vector2(r.position.x + (u.pos.x / (Sim.HALF.x * 2.0) + 0.5) * r.size.x, r.position.y + (u.pos.y / (Sim.HALF.y * 2.0) + 0.5) * r.size.y)
		var col := Color(0.3, 0.6, 1.0) if u.team == 0 else (Color(1.0, 0.3, 0.4) if u.team == 1 else Color(0.9, 0.8, 0.2))
		match u.kind:
			"hero": c.draw_circle(p, 5.5 if u == me else 4.0, Color.WHITE if u == me else col)
			"minion": c.draw_circle(p, 1.6, col)
			"tower", "core": c.draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), col, true)
			"boss": c.draw_circle(p, 5.0, Color(1, 0.6, 0.1))
			"monster": c.draw_circle(p, 2.2, col)
