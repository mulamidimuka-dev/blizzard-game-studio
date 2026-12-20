class_name Roster
extends RefCounted
## 30-hero roster for K-LEGENDS: ETERNAL STAGE (6 roles x 5).
##
## STATUS: every number here is a PROPOSITION (nothing validated). The 6 original heroes come
## straight from Balance.heroes() and are only augmented with "agency" and "visual".

const AGENCIES := ["Neon Crown", "Violet Pulse", "Steel Chorus", "Crimson Wave"]

const ORDER := [
	"dominic_d", "pulse", "oni_rex", "kuro_regent", "seren_clash",
	"nova", "echo", "hollow", "glacia", "cinder",
	"kai_bastion", "ward", "beatbot", "oba_titan", "hana_aegis",
	"rhea_blade", "zephyr", "nocturne", "sable", "kite_shade",
	"lumi", "mira", "sebene", "tori_chime", "tempo",
	"vex_arrow", "rook", "basil_venom", "umbra_drake", "lena_rift",
]

static var _cache: Dictionary = {}


static func order() -> Array:
	return ORDER.duplicate()


static func all() -> Dictionary:
	if _cache.is_empty():
		_cache = _build()
	return _cache.duplicate(true)


# ---------------------------------------------------------------- helpers

static func _v(rig: String, hair: String, brows: String, skin: Color, scale: float, acc: String = "") -> Dictionary:
	return {"rig": rig, "model": "", "hair": hair, "brows": brows, "skin": skin, "scale": scale, "accessory": acc}


static func _vs(model: String, skin: Color, scale: float) -> Dictionary:
	return {"rig": "static", "model": model, "hair": "none", "brows": "regular", "skin": skin, "scale": scale, "accessory": ""}


static func _arc(rng: float, arc: float, st: int, ac: int, rc: int, steps: Array, rm: float = 0.4) -> Dictionary:
	return {"kind": "arc", "range": rng, "arc": arc, "power": 1.0, "startup": st, "active": ac, "recovery": rc,
		"steps": steps, "recovery_move": rm}


static func _line(rng: float, spd: float, pr: float, st: int, rc: int, steps: Array, rm: float = 0.6) -> Dictionary:
	return {"kind": "line", "range": rng, "speed": spd, "proj_radius": pr, "power": 1.0, "startup": st, "active": 1,
		"recovery": rc, "steps": steps, "recovery_move": rm}


static func _sk(sid: String, nm: String, desc: String, kind: String, cd: float, st: int, ac: int, rc: int,
		extra: Dictionary) -> Dictionary:
	var d := {"id": sid, "name": nm, "desc": desc, "kind": kind, "cd": cd, "startup": st, "active": ac,
		"recovery": rc, "recovery_move": 0.0}
	for k in extra:
		d[k] = extra[k]
	return d


static func _st(t: String, dur: float, val: float) -> Dictionary:
	return {"type": t, "dur": dur, "val": val}


static func _hero(id: String, nm: String, role: String, tagline: String, agency: String, color: Color, accent: Color,
		skin: Color, stats: Array, basic: Dictionary, skills: Array, visual: Dictionary) -> Dictionary:
	return {
		"id": id, "name": nm, "role": role, "tagline": tagline, "agency": agency,
		"color": color, "accent": accent, "skin": skin,
		"hp": stats[0], "atk": stats[1], "def": stats[2], "speed": stats[3], "radius": stats[4],
		"crit": stats[5], "cdr": stats[6], "tenacity": stats[7],
		"basic": basic, "skills": skills, "visual": visual,
	}


# ---------------------------------------------------------------- data

static func _build() -> Dictionary:
	var out: Dictionary = {}

	# --- Existing six (identical stats/kits, plus agency + visual) ---
	var base: Dictionary = Balance.heroes()
	var extra := {
		"dominic_d": ["Neon Crown", _v("superhero_male", "buzzed", "regular", Color(0.33, 0.21, 0.15), 1.0, "pendant_bar")],
		"nova": ["Violet Pulse", _v("superhero_female", "long", "female", Color(0.95, 0.8, 0.7), 0.97)],
		"kai_bastion": ["Steel Chorus", _v("superhero_male", "buzzed", "regular", Color(0.8, 0.6, 0.45), 1.12, "headset")],
		"rhea_blade": ["Crimson Wave", _v("superhero_female", "buns", "female", Color(0.95, 0.82, 0.75), 0.96)],
		"lumi": ["Neon Crown", _v("superhero_female", "buns", "female", Color(0.98, 0.85, 0.75), 0.94)],
		"vex_arrow": ["Violet Pulse", _v("superhero_male", "long", "regular", Color(0.75, 0.55, 0.4), 1.02, "shades")],
	}
	for hid in extra:
		var h: Dictionary = base[hid].duplicate(true)
		h["agency"] = extra[hid][0]
		h["visual"] = extra[hid][1]
		out[hid] = h

	# --- Fighters ---
	out["pulse"] = _hero("pulse", "Pulse", "Fighter", "Aimant de scène : il attire tout le monde dans son rythme.",
		"Violet Pulse", Color(0.55, 0.25, 0.95), Color(0.3, 0.95, 1.0), Color(0.62, 0.42, 0.3),
		[1150.0, 58.0, 42.0, 6.1, 0.46, 0.08, 0.0, 0.05],
		_arc(2.3, 110.0, 8, 3, 10, [1.0, 1.1, 1.45]),
		[
			_sk("s1", "Bass Hook", "Crochet sonore qui attire l'ennemi vers toi.", "line", 7.0, 8, 1, 14,
				{"range": 7.5, "speed": 18.0, "proj_radius": 0.45, "power": 1.2, "pull": 2.5}),
			_sk("s2", "Voltage Step", "Fente électrique qui ralentit.", "dash", 8.0, 6, 9, 10,
				{"dist": 4.0, "radius": 1.0, "power": 1.5, "status": _st("slow", 1.8, 0.35)}),
			_sk("ult", "Magnetic Encore", "Onde magnétique : attire et sonne les ennemis proches.", "circle", 30.0, 16, 4, 20,
				{"radius": 5.0, "power": 2.8, "pull": 2.5, "status": _st("stun", 1.0, 1.0)}),
		],
		_v("superhero_male", "long", "regular", Color(0.62, 0.42, 0.3), 1.03))

	out["oni_rex"] = _hero("oni_rex", "Oni Rex", "Fighter", "Idole démoniaque au pas de danse brutal.",
		"Crimson Wave", Color(0.85, 0.1, 0.15), Color(0.1, 0.1, 0.12), Color(0.75, 0.2, 0.15),
		[1300.0, 62.0, 48.0, 5.8, 0.52, 0.10, 0.0, 0.1],
		_arc(2.4, 120.0, 9, 3, 11, [1.0, 1.1, 1.5]),
		[
			_sk("s1", "Horn Rush", "Charge cornue qui repousse.", "dash", 7.0, 6, 10, 10,
				{"dist": 4.2, "radius": 1.1, "power": 1.7, "knock": 0.6}),
			_sk("s2", "Ember Stomp", "Piétinement brûlant autour de toi.", "circle", 9.0, 10, 3, 14,
				{"radius": 3.4, "power": 1.3, "status": _st("burn", 2.5, 28.0)}),
			_sk("ult", "Inferno Encore", "Explosion infernale qui étourdit.", "circle", 30.0, 16, 4, 20,
				{"radius": 5.0, "power": 3.0, "status": _st("stun", 1.1, 1.0), "knock": 0.8}),
		],
		_vs("horned_red_demon", Color(0.75, 0.2, 0.15), 1.1))

	out["kuro_regent"] = _hero("kuro_regent", "Kuro Regent", "Fighter", "Roi de l'ombre, chorégraphie lente mais écrasante.",
		"Steel Chorus", Color(0.2, 0.25, 0.4), Color(0.7, 0.8, 1.0), Color(0.5, 0.4, 0.45),
		[1250.0, 64.0, 44.0, 5.9, 0.5, 0.09, 0.0, 0.1],
		_arc(2.5, 100.0, 9, 3, 11, [1.0, 1.15, 1.5]),
		[
			_sk("s1", "Shadow Cleave", "Large coup d'ombre.", "arc", 6.0, 8, 3, 12,
				{"range": 3.0, "arc": 150.0, "power": 1.7}),
			_sk("s2", "Dark Chain", "Entrave sombre qui ralentit fortement.", "ground", 9.0, 12, 3, 14,
				{"cast_range": 6.0, "radius": 2.6, "power": 1.2, "status": _st("slow", 2.2, 0.5)}),
			_sk("ult", "Regent's Finale", "Onde d'ombre qui fige la scène.", "circle", 31.0, 18, 4, 20,
				{"radius": 5.2, "power": 3.0, "status": _st("stun", 1.2, 1.0)}),
		],
		_vs("anime_demon_lord", Color(0.5, 0.4, 0.45), 1.08))

	out["seren_clash"] = _hero("seren_clash", "Seren Clash", "Fighter", "Danseuse de combat, enchaîne sans jamais s'arrêter.",
		"Crimson Wave", Color(1.0, 0.35, 0.3), Color(0.15, 0.15, 0.2), Color(0.9, 0.7, 0.55),
		[1050.0, 61.0, 38.0, 6.5, 0.44, 0.12, 0.05, 0.0],
		_arc(2.2, 110.0, 7, 3, 9, [1.0, 1.1, 1.5], 0.5),
		[
			_sk("s1", "Spin Kick", "Coup tournoyant autour de toi.", "circle", 6.0, 7, 3, 10,
				{"radius": 2.6, "power": 1.5}),
			_sk("s2", "Slide Cut", "Glissade tranchante.", "dash", 7.0, 5, 9, 9,
				{"dist": 4.5, "radius": 0.9, "power": 1.6}),
			_sk("ult", "Final Formation", "Tempête de pas : zone qui ralentit puis sonne.", "circle", 28.0, 14, 4, 18,
				{"radius": 4.6, "power": 2.8, "status": _st("stun", 0.9, 1.0)}),
		],
		_v("superhero_female", "buns", "female", Color(0.9, 0.7, 0.55), 1.0))

	# --- Mages ---
	out["echo"] = _hero("echo", "Echo", "Mage", "Rejoue la dernière note : chaque sort a un écho.",
		"Violet Pulse", Color(0.4, 0.3, 0.9), Color(0.85, 0.7, 1.0), Color(0.88, 0.7, 0.6),
		[820.0, 72.0, 24.0, 5.8, 0.4, 0.08, 0.08, 0.0],
		_line(8.5, 15.0, 0.35, 10, 12, [1.0, 1.0, 1.3]),
		[
			_sk("s1", "Sound Lance", "Lance sonore perforante.", "line", 5.5, 9, 1, 14,
				{"range": 10.0, "speed": 20.0, "proj_radius": 0.45, "pierce": true, "power": 1.6}),
			_sk("s2", "Reverb", "Rejoue la dernière compétence lancée.", "buff", 10.0, 4, 1, 8,
				{"echo": true, "recovery_move": 0.5}),
			_sk("ult", "Infinite Loop", "Boucle sonore qui explose en zone.", "ground", 32.0, 22, 4, 20,
				{"cast_range": 9.0, "radius": 4.8, "power": 3.1, "status": _st("slow", 2.5, 0.6)}),
		],
		_v("superhero_male", "long", "regular", Color(0.88, 0.7, 0.6), 0.98, "headset"))

	out["hollow"] = _hero("hollow", "Hollow Maestro", "Mage", "Chef d'orchestre squelette, partition de malédictions.",
		"Steel Chorus", Color(0.3, 0.7, 0.55), Color(0.9, 0.95, 0.85), Color(0.85, 0.85, 0.75),
		[850.0, 73.0, 26.0, 5.6, 0.42, 0.07, 0.05, 0.1],
		_line(8.5, 14.0, 0.35, 10, 12, [1.0, 1.0, 1.3]),
		[
			_sk("s1", "Bone Note", "Note spectrale qui brûle.", "line", 5.0, 9, 1, 14,
				{"range": 10.0, "speed": 19.0, "proj_radius": 0.4, "power": 1.5, "status": _st("burn", 2.0, 24.0)}),
			_sk("s2", "Silent Bar", "Zone de silence.", "ground", 9.0, 14, 3, 14,
				{"cast_range": 8.0, "radius": 2.8, "power": 1.0, "status": _st("silence", 1.8, 1.0)}),
			_sk("ult", "Requiem Encore", "Requiem qui étourdit toute la zone.", "ground", 32.0, 24, 4, 20,
				{"cast_range": 9.0, "radius": 5.0, "power": 3.1, "status": _st("stun", 1.0, 1.0)}),
		],
		_vs("skeleton_mage", Color(0.85, 0.85, 0.75), 1.05))

	out["glacia"] = _hero("glacia", "Glacia", "Mage", "Diva des glaces : fige la piste de danse.",
		"Violet Pulse", Color(0.45, 0.8, 1.0), Color(1.0, 1.0, 1.0), Color(0.6, 0.8, 0.95),
		[900.0, 70.0, 28.0, 5.6, 0.5, 0.06, 0.06, 0.1],
		_line(8.0, 14.0, 0.4, 11, 12, [1.0, 1.0, 1.3]),
		[
			_sk("s1", "Frost Shard", "Éclat de glace qui ralentit.", "line", 5.0, 9, 1, 14,
				{"range": 9.5, "speed": 19.0, "proj_radius": 0.45, "power": 1.5, "status": _st("slow", 2.0, 0.4)}),
			_sk("s2", "Blizzard Ring", "Anneau de givre autour de toi.", "circle", 9.0, 10, 3, 14,
				{"radius": 3.4, "power": 1.4, "status": _st("slow", 2.5, 0.55)}),
			_sk("ult", "Absolute Zero", "Gel total qui étourdit.", "ground", 33.0, 24, 4, 20,
				{"cast_range": 8.5, "radius": 5.0, "power": 3.0, "status": _st("stun", 1.3, 1.0)}),
		],
		_vs("blue_ice_dragon", Color(0.6, 0.8, 0.95), 1.12))

	out["cinder"] = _hero("cinder", "Cinder", "Mage", "Pyrotechnicienne : le finale, c'est elle.",
		"Crimson Wave", Color(1.0, 0.45, 0.15), Color(1.0, 0.85, 0.3), Color(0.82, 0.58, 0.45),
		[790.0, 76.0, 22.0, 5.7, 0.4, 0.10, 0.0, 0.0],
		_line(9.0, 15.0, 0.35, 10, 12, [1.0, 1.0, 1.3]),
		[
			_sk("s1", "Spark Burst", "Gerbe d'étincelles.", "line", 4.5, 8, 1, 13,
				{"range": 9.5, "speed": 20.0, "proj_radius": 0.4, "power": 1.5, "status": _st("burn", 2.0, 26.0)}),
			_sk("s2", "Flare Field", "Champ de flammes.", "ground", 8.0, 14, 3, 14,
				{"cast_range": 8.0, "radius": 2.9, "power": 1.6, "status": _st("burn", 3.0, 32.0)}),
			_sk("ult", "Grand Pyro Finale", "Pluie de feu dévastatrice.", "ground", 33.0, 24, 4, 20,
				{"cast_range": 9.0, "radius": 5.2, "power": 3.3, "status": _st("burn", 3.0, 40.0)}),
		],
		_v("superhero_female", "long", "female", Color(0.82, 0.58, 0.45), 0.98))

	# --- Tanks ---
	out["ward"] = _hero("ward", "Ward", "Tank", "Gardien de régie : personne ne passe les coulisses.",
		"Steel Chorus", Color(0.4, 0.45, 0.55), Color(0.85, 0.9, 1.0), Color(0.8, 0.8, 0.75),
		[1550.0, 44.0, 68.0, 5.4, 0.55, 0.04, 0.0, 0.25],
		_arc(2.4, 120.0, 10, 3, 12, [1.0, 1.0, 1.4]),
		[
			_sk("s1", "Backstage Pass", "Bouclier de gardien.", "buff", 9.0, 4, 1, 8,
				{"shield": 280.0, "shield_dur": 4.0, "recovery_move": 0.5}),
			_sk("s2", "Gate Slam", "Coup de bouclier qui repousse et sonne.", "arc", 9.0, 10, 3, 14,
				{"range": 2.8, "arc": 130.0, "power": 1.2, "knock": 0.9, "status": _st("stun", 0.7, 1.0)}),
			_sk("ult", "Security Wall", "Mur de sécurité : ralentit et protège.", "circle", 30.0, 14, 3, 18,
				{"radius": 4.5, "power": 1.8, "status": _st("slow", 3.0, 0.5), "self_shield": 420.0, "shield_dur": 5.0}),
		],
		_vs("armored_skeleton_knight", Color(0.8, 0.8, 0.75), 1.12))

	out["beatbot"] = _hero("beatbot", "Beatbot", "Tank", "Robot de scène : basses lourdes, batterie infinie.",
		"Violet Pulse", Color(0.5, 0.5, 0.65), Color(0.3, 1.0, 0.9), Color(0.6, 0.6, 0.7),
		[1500.0, 46.0, 64.0, 5.5, 0.56, 0.05, 0.0, 0.2],
		_arc(2.3, 110.0, 10, 3, 12, [1.0, 1.0, 1.4]),
		[
			_sk("s1", "Power Chord", "Réacteur : bouclier d'énergie.", "buff", 9.0, 4, 1, 8,
				{"shield": 240.0, "shield_dur": 4.0, "recovery_move": 0.5}),
			_sk("s2", "Subwoofer Pulse", "Onde de basse qui sonne.", "circle", 9.0, 12, 3, 16,
				{"radius": 3.3, "power": 1.2, "status": _st("stun", 0.8, 1.0)}),
			_sk("ult", "Overclock Drop", "Surcharge : ralentit tout le monde.", "circle", 30.0, 14, 3, 18,
				{"radius": 4.6, "power": 1.9, "status": _st("slow", 3.0, 0.55), "self_shield": 380.0, "shield_dur": 5.0}),
		],
		_vs("mech_robot", Color(0.6, 0.6, 0.7), 1.1))

	out["oba_titan"] = _hero("oba_titan", "Oba Titan", "Tank", "Colosse au sourire large, rempart du groupe.",
		"Crimson Wave", Color(0.75, 0.2, 0.2), Color(1.0, 0.8, 0.3), Color(0.3, 0.2, 0.14),
		[1650.0, 42.0, 66.0, 5.3, 0.57, 0.04, 0.0, 0.3],
		_arc(2.5, 120.0, 10, 3, 12, [1.0, 1.0, 1.4]),
		[
			_sk("s1", "Shoulder Check", "Charge d'épaule.", "dash", 7.0, 6, 9, 10,
				{"dist": 3.5, "radius": 1.2, "power": 1.0, "knock": 0.7}),
			_sk("s2", "Earth Stomp", "Piétinement qui ralentit.", "circle", 8.0, 12, 3, 16,
				{"radius": 3.4, "power": 1.2, "status": _st("slow", 2.0, 0.45)}),
			_sk("ult", "Titan Roar", "Cri qui sonne et protège.", "circle", 29.0, 14, 3, 18,
				{"radius": 4.4, "power": 1.7, "status": _st("stun", 1.0, 1.0), "self_shield": 450.0, "shield_dur": 5.0}),
		],
		_v("superhero_male", "none", "regular", Color(0.3, 0.2, 0.14), 1.15, "pendant_bar"))

	out["hana_aegis"] = _hero("hana_aegis", "Hana Aegis", "Tank", "Gardienne élégante, bouclier en forme d'éventail.",
		"Neon Crown", Color(1.0, 0.6, 0.75), Color(1.0, 0.9, 0.5), Color(0.95, 0.8, 0.7),
		[1450.0, 45.0, 62.0, 5.6, 0.5, 0.05, 0.05, 0.2],
		_arc(2.3, 120.0, 9, 3, 11, [1.0, 1.0, 1.4]),
		[
			_sk("s1", "Fan Guard", "Éventail protecteur : bouclier.", "buff", 8.0, 4, 1, 8,
				{"shield": 250.0, "shield_dur": 4.0, "recovery_move": 0.5}),
			_sk("s2", "Petal Sweep", "Balayage de pétales qui repousse.", "arc", 8.0, 9, 3, 13,
				{"range": 2.8, "arc": 160.0, "power": 1.2, "knock": 0.7}),
			_sk("ult", "Crown Barrier", "Zone royale : bouclier d'équipe et ralentissement.", "circle", 30.0, 14, 3, 18,
				{"radius": 4.6, "power": 1.7, "status": _st("slow", 3.0, 0.5), "self_shield": 400.0, "shield_dur": 5.0}),
		],
		_v("superhero_female", "long", "female", Color(0.95, 0.8, 0.7), 1.05))

	# --- Assassins ---
	out["zephyr"] = _hero("zephyr", "Zephyr", "Assassin", "Souffle de vent : traverse la scène avant le premier temps.",
		"Violet Pulse", Color(0.3, 0.9, 0.85), Color(0.9, 1.0, 1.0), Color(0.9, 0.72, 0.6),
		[880.0, 72.0, 26.0, 7.1, 0.4, 0.20, 0.05, 0.0],
		_arc(1.9, 90.0, 6, 3, 8, [1.0, 1.1, 1.4], 0.5),
		[
			_sk("s1", "Gale Dash", "Très longue percée.", "dash", 7.0, 4, 8, 8,
				{"dist": 7.0, "radius": 0.9, "power": 1.7}),
			_sk("s2", "Cyclone Edge", "Lames tournoyantes.", "circle", 7.0, 6, 3, 10,
				{"radius": 2.4, "power": 1.5, "status": _st("slow", 1.5, 0.3)}),
			_sk("ult", "Tempest Finale", "Traversée fulgurante de la scène.", "dash", 28.0, 10, 10, 16,
				{"dist": 10.0, "radius": 1.3, "power": 3.2}),
		],
		_v("superhero_male", "buzzed", "regular", Color(0.9, 0.72, 0.6), 0.97))

	out["nocturne"] = _hero("nocturne", "Nocturne", "Assassin", "Vampire de minuit, il ne chante qu'après la fermeture.",
		"Crimson Wave", Color(0.35, 0.05, 0.15), Color(0.9, 0.85, 0.9), Color(0.9, 0.88, 0.88),
		[920.0, 73.0, 28.0, 6.9, 0.42, 0.18, 0.0, 0.05],
		_arc(1.9, 90.0, 6, 3, 8, [1.0, 1.1, 1.4], 0.5),
		[
			_sk("s1", "Bat Step", "Bond de chauve-souris.", "dash", 6.5, 4, 8, 8,
				{"dist": 5.5, "radius": 0.9, "power": 1.8}),
			_sk("s2", "Blood Note", "Entaille qui saigne.", "arc", 7.5, 8, 3, 12,
				{"range": 2.7, "arc": 140.0, "power": 1.6, "status": _st("burn", 2.5, 26.0)}),
			_sk("ult", "Midnight Encore", "Frappe nocturne dévastatrice.", "dash", 28.0, 10, 10, 16,
				{"dist": 8.5, "radius": 1.2, "power": 3.3}),
		],
		_vs("gothic_vampire", Color(0.9, 0.88, 0.88), 1.02))

	out["sable"] = _hero("sable", "Sable", "Assassin", "Silhouette noire, pas de danse silencieux.",
		"Steel Chorus", Color(0.15, 0.2, 0.35), Color(0.6, 0.75, 1.0), Color(0.45, 0.3, 0.22),
		[870.0, 71.0, 27.0, 7.0, 0.4, 0.22, 0.05, 0.0],
		_arc(1.9, 90.0, 6, 3, 8, [1.0, 1.1, 1.4], 0.5),
		[
			_sk("s1", "Slip Step", "Esquive offensive en arrière-plan.", "dash", 6.0, 4, 8, 8,
				{"dist": 5.0, "radius": 0.9, "power": 1.7}),
			_sk("s2", "Smoke Fan", "Éventail de fumée qui ralentit.", "arc", 8.0, 8, 3, 12,
				{"range": 2.8, "arc": 170.0, "power": 1.5, "status": _st("slow", 1.8, 0.4)}),
			_sk("ult", "Blackout Finale", "Coupure de lumière : bond fatal.", "dash", 27.0, 10, 10, 16,
				{"dist": 8.0, "radius": 1.2, "power": 3.2, "status": _st("silence", 1.2, 1.0)}),
		],
		_v("superhero_female", "buzzed_f", "female", Color(0.45, 0.3, 0.22), 0.96))

	out["kite_shade"] = _hero("kite_shade", "Kite Shade", "Assassin", "Voltige entre les lignes, lunettes noires de rigueur.",
		"Neon Crown", Color(0.95, 0.75, 0.3), Color(0.2, 0.2, 0.25), Color(0.8, 0.6, 0.48),
		[860.0, 74.0, 25.0, 7.2, 0.38, 0.19, 0.04, 0.0],
		_arc(1.8, 85.0, 6, 3, 8, [1.0, 1.1, 1.45], 0.5),
		[
			_sk("s1", "Wire Jump", "Saut au câble.", "dash", 6.0, 4, 8, 8,
				{"dist": 5.5, "radius": 0.9, "power": 1.7}),
			_sk("s2", "Razor Spin", "Tour de lame.", "circle", 7.0, 6, 3, 10,
				{"radius": 2.3, "power": 1.6}),
			_sk("ult", "Golden Cut", "Coup d'or fulgurant.", "dash", 28.0, 10, 10, 16,
				{"dist": 9.0, "radius": 1.2, "power": 3.3}),
		],
		_v("superhero_male", "buzzed", "regular", Color(0.8, 0.6, 0.48), 0.95, "shades"))

	# --- Supports ---
	out["mira"] = _hero("mira", "Mira", "Support", "Voix claire : soigne et protège toute la formation.",
		"Neon Crown", Color(1.0, 0.7, 0.85), Color(1.0, 0.95, 0.6), Color(0.93, 0.78, 0.68),
		[930.0, 46.0, 34.0, 6.1, 0.4, 0.05, 0.12, 0.0],
		_line(8.0, 14.0, 0.35, 9, 11, [1.0, 1.0, 1.2]),
		[
			_sk("s1", "Soft Refrain", "Soigne toi et les alliés proches.", "buff", 8.0, 6, 1, 10,
				{"heal_power": 4.8, "ally_radius": 6.0, "recovery_move": 0.4}),
			_sk("s2", "Mirror Note", "Note-bouclier pour l'équipe.", "buff", 10.0, 6, 1, 10,
				{"shield": 220.0, "shield_dur": 4.0, "ally_radius": 6.0, "recovery_move": 0.4}),
			_sk("ult", "Grace Encore", "Soin, bouclier et rythme pour l'équipe.", "buff", 32.0, 10, 1, 14,
				{"heal_power": 6.0, "shield": 300.0, "shield_dur": 5.0, "haste": 0.25, "haste_dur": 4.0,
				"ally_radius": 8.0, "recovery_move": 0.3}),
		],
		_v("superhero_female", "long", "female", Color(0.93, 0.78, 0.68), 0.98))

	out["sebene"] = _hero("sebene", "Sebene", "Support", "Guitare chaude de la rumba : fait danser les alliés plus vite.",
		"Neon Crown", Color(0.95, 0.6, 0.15), Color(0.3, 0.8, 0.4), Color(0.4, 0.27, 0.19),
		[960.0, 48.0, 33.0, 6.2, 0.42, 0.05, 0.1, 0.05],
		_line(8.0, 14.0, 0.35, 9, 11, [1.0, 1.0, 1.25]),
		[
			_sk("s1", "Warm Riff", "Riff chaleureux : soin de groupe.", "buff", 8.0, 6, 1, 10,
				{"heal_power": 4.2, "ally_radius": 6.5, "recovery_move": 0.4}),
			_sk("s2", "Sebene Groove", "Groove qui accélère les alliés.", "buff", 10.0, 6, 1, 10,
				{"haste": 0.3, "haste_dur": 3.5, "ally_radius": 7.0, "self_shield": 120.0, "shield_dur": 3.0, "recovery_move": 0.5}),
			_sk("ult", "Congo Encore", "Grand final : soin, bouclier et vitesse.", "buff", 32.0, 10, 1, 14,
				{"heal_power": 5.5, "shield": 280.0, "shield_dur": 5.0, "haste": 0.3, "haste_dur": 4.5,
				"ally_radius": 8.0, "recovery_move": 0.3}),
		],
		_v("superhero_male", "buzzed", "regular", Color(0.4, 0.27, 0.19), 1.0, "pendant_bar"))

	out["tori_chime"] = _hero("tori_chime", "Tori Chime", "Support", "Lutine sonnante : ses cloches ralentissent les rivaux.",
		"Violet Pulse", Color(0.8, 0.5, 1.0), Color(1.0, 0.9, 0.4), Color(0.85, 0.5, 0.5),
		[900.0, 47.0, 32.0, 6.3, 0.4, 0.05, 0.12, 0.0],
		_line(7.5, 14.0, 0.35, 9, 11, [1.0, 1.0, 1.2]),
		[
			_sk("s1", "Chime Heal", "Carillon de soin.", "buff", 8.5, 6, 1, 10,
				{"heal_power": 4.4, "ally_radius": 6.0, "recovery_move": 0.4}),
			_sk("s2", "Bell Trap", "Zone de cloches qui ralentit.", "ground", 9.0, 12, 3, 12,
				{"cast_range": 8.0, "radius": 3.0, "power": 0.9, "status": _st("slow", 2.5, 0.55)}),
			_sk("ult", "Midnight Chorus", "Bouclier et rythme d'équipe.", "buff", 33.0, 10, 1, 14,
				{"shield": 320.0, "shield_dur": 5.0, "haste": 0.3, "haste_dur": 4.0, "ally_radius": 8.0, "recovery_move": 0.3}),
		],
		_vs("anime_demon_girl", Color(0.85, 0.5, 0.5), 0.95))

	out["tempo"] = _hero("tempo", "Tempo", "Support", "Métronome humain : cale le groupe sur le bon tempo.",
		"Steel Chorus", Color(0.3, 0.7, 0.95), Color(1.0, 1.0, 0.8), Color(0.72, 0.5, 0.38),
		[940.0, 49.0, 36.0, 6.0, 0.42, 0.05, 0.1, 0.05],
		_line(8.0, 14.0, 0.35, 9, 11, [1.0, 1.0, 1.25]),
		[
			_sk("s1", "Click Track", "Soin cadencé.", "buff", 9.0, 6, 1, 10,
				{"heal_power": 4.5, "ally_radius": 6.0, "recovery_move": 0.4}),
			_sk("s2", "Off Beat", "Onde qui ralentit les ennemis.", "circle", 9.0, 10, 3, 14,
				{"radius": 3.2, "power": 0.9, "status": _st("slow", 2.0, 0.5)}),
			_sk("ult", "Perfect Tempo", "Bouclier et vitesse d'équipe.", "buff", 32.0, 10, 1, 14,
				{"shield": 330.0, "shield_dur": 5.0, "haste": 0.35, "haste_dur": 4.0, "ally_radius": 8.0, "recovery_move": 0.3}),
		],
		_v("superhero_male", "long", "regular", Color(0.72, 0.5, 0.38), 1.0, "headset"))

	# --- Marksmen ---
	out["rook"] = _hero("rook", "Rook", "Marksman", "Tireur de précision, ne rate jamais le refrain.",
		"Steel Chorus", Color(0.5, 0.6, 0.75), Color(1.0, 0.9, 0.3), Color(0.6, 0.42, 0.3),
		[860.0, 71.0, 27.0, 5.8, 0.4, 0.24, 0.0, 0.0],
		_line(11.0, 18.0, 0.3, 9, 10, [1.0, 1.0, 1.35]),
		[
			_sk("s1", "Crosshair", "Tir lourd précis.", "line", 5.5, 8, 1, 12,
				{"range": 12.0, "speed": 22.0, "proj_radius": 0.4, "power": 1.6, "recovery_move": 0.2}),
			_sk("s2", "Reposition", "Saut arrière qui ralentit.", "dash", 8.0, 3, 8, 8,
				{"dist": 4.0, "radius": 1.0, "power": 0.6, "back": true, "status": _st("slow", 1.5, 0.35)}),
			_sk("ult", "Last Call", "Tir perforant ultime.", "line", 30.0, 18, 1, 18,
				{"range": 16.0, "speed": 30.0, "proj_radius": 0.6, "pierce": true, "power": 3.3}),
		],
		_v("superhero_male", "buzzed", "regular", Color(0.6, 0.42, 0.3), 1.0, "shades"))

	out["basil_venom"] = _hero("basil_venom", "Basil Venom", "Marksman", "Serpent crooner : crachats de venom en rythme.",
		"Crimson Wave", Color(0.35, 0.75, 0.2), Color(0.95, 0.9, 0.2), Color(0.45, 0.6, 0.25),
		[880.0, 70.0, 28.0, 5.7, 0.5, 0.15, 0.0, 0.05],
		_line(10.5, 17.0, 0.35, 9, 11, [1.0, 1.0, 1.3]),
		[
			_sk("s1", "Venom Spit", "Crachat toxique.", "line", 5.5, 8, 1, 13,
				{"range": 11.0, "speed": 20.0, "proj_radius": 0.4, "power": 1.4, "status": _st("burn", 2.5, 24.0), "recovery_move": 0.2}),
			_sk("s2", "Coil Zone", "Zone de spirales qui ralentit.", "ground", 9.0, 12, 3, 12,
				{"cast_range": 8.0, "radius": 2.8, "power": 0.9, "status": _st("slow", 2.5, 0.5)}),
			_sk("ult", "Petrify Solo", "Regard pétrifiant à longue portée.", "line", 31.0, 18, 1, 18,
				{"range": 15.0, "speed": 28.0, "proj_radius": 0.6, "pierce": true, "power": 3.1, "status": _st("stun", 1.0, 1.0)}),
		],
		_vs("basilisk_serpent", Color(0.45, 0.6, 0.25), 1.1))

	out["umbra_drake"] = _hero("umbra_drake", "Umbra Drake", "Marksman", "Dragon noir, souffle de basses depuis le ciel.",
		"Violet Pulse", Color(0.25, 0.15, 0.4), Color(0.7, 0.3, 1.0), Color(0.3, 0.25, 0.35),
		[900.0, 72.0, 30.0, 5.5, 0.52, 0.18, 0.0, 0.1],
		_line(11.0, 18.0, 0.35, 10, 11, [1.0, 1.0, 1.35]),
		[
			_sk("s1", "Shadow Breath", "Souffle d'ombre perforant.", "line", 6.0, 9, 1, 13,
				{"range": 11.0, "speed": 21.0, "proj_radius": 0.5, "pierce": true, "power": 1.5, "recovery_move": 0.2}),
			_sk("s2", "Wing Gust", "Rafale qui repousse.", "circle", 9.0, 8, 3, 12,
				{"radius": 2.6, "power": 0.9, "knock": 0.9, "status": _st("slow", 1.5, 0.3)}),
			_sk("ult", "Eclipse Solo", "Rayon d'éclipse sur toute la scène.", "line", 32.0, 20, 1, 18,
				{"range": 16.5, "speed": 30.0, "proj_radius": 0.7, "pierce": true, "power": 3.3}),
		],
		_vs("black_dragon", Color(0.3, 0.25, 0.35), 1.12))

	out["lena_rift"] = _hero("lena_rift", "Lena Rift", "Marksman", "Archère de la scène, flèches synchronisées.",
		"Neon Crown", Color(0.95, 0.5, 0.65), Color(0.4, 0.9, 0.9), Color(0.92, 0.75, 0.62),
		[840.0, 69.0, 25.0, 6.0, 0.38, 0.23, 0.05, 0.0],
		_line(10.5, 18.0, 0.3, 8, 10, [1.0, 1.0, 1.35]),
		[
			_sk("s1", "Quick Draw", "Flèche rapide.", "line", 4.5, 7, 1, 12,
				{"range": 11.5, "speed": 24.0, "proj_radius": 0.35, "power": 1.5, "recovery_move": 0.3}),
			_sk("s2", "Rift Hop", "Saut arrière.", "dash", 7.5, 3, 8, 8,
				{"dist": 4.5, "radius": 1.0, "power": 0.6, "back": true, "status": _st("slow", 1.5, 0.35)}),
			_sk("ult", "Starlight Volley", "Flèche perforante ultime.", "line", 29.0, 18, 1, 18,
				{"range": 16.0, "speed": 30.0, "proj_radius": 0.55, "pierce": true, "power": 3.2}),
		],
		_v("superhero_female", "buns", "female", Color(0.92, 0.75, 0.62), 0.97))

	return out
