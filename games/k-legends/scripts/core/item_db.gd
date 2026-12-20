class_name ItemDB
extends RefCounted
## Shop items (idea 61-72). All numbers are PROPOSITIONS. Items never sell raw power for money:
## they are bought with in-match gold only.

const SLOTS := 6
const SELL_RATIO := 0.7   # idea 69


static func all() -> Dictionary:
	return {
		# Attaque
		"mic_blade": {"name": "Lame-Micro", "family": "Attaque", "cost": 350, "atk": 12.0},
		"amp_edge": {"name": "Ampli Tranchant", "family": "Attaque", "cost": 900, "atk": 28.0},
		"stage_cannon": {"name": "Canon de Scène", "family": "Attaque", "cost": 1500, "atk": 45.0, "crit": 0.10},
		"lucky_pick": {"name": "Médiator Porte-Bonheur", "family": "Attaque", "cost": 700, "crit": 0.15},
		# Magie
		"voice_crystal": {"name": "Cristal de Voix", "family": "Magie", "cost": 400, "atk": 10.0, "cdr": 0.05},
		"glitter_orb": {"name": "Orbe Scintillant", "family": "Magie", "cost": 1000, "atk": 22.0, "cdr": 0.10},
		"echo_crown": {"name": "Couronne d'Écho", "family": "Magie", "cost": 1600, "atk": 35.0, "cdr": 0.15},
		# Défense
		"stage_jacket": {"name": "Veste de Scène", "family": "Défense", "cost": 400, "hp": 150.0, "def": 8.0},
		"spot_shield": {"name": "Bouclier Projecteur", "family": "Défense", "cost": 950, "hp": 300.0, "def": 20.0},
		"iron_fan": {"name": "Éventail de Fer", "family": "Défense", "cost": 1500, "hp": 500.0, "def": 30.0, "tenacity": 0.15},
		"vital_vest": {"name": "Gilet Vital", "family": "Défense", "cost": 600, "hp": 350.0},
		# Mobilité
		"dance_shoes": {"name": "Chaussures de Danse", "family": "Mobilité", "cost": 300, "speed": 0.4},
		"skate_wheels": {"name": "Patins Néon", "family": "Mobilité", "cost": 800, "speed": 0.8},
		"cable_boots": {"name": "Bottes à Câble", "family": "Mobilité", "cost": 1100, "speed": 0.6, "cdr": 0.05},
		# Utilitaires
		"lens": {"name": "Lentille de Vision", "family": "Utilitaire", "cost": 250, "vision": 2.0},
		"balm": {"name": "Baume de Loge", "family": "Utilitaire", "cost": 450, "regen": 4.0},
		"walkie": {"name": "Talkie de Régie", "family": "Utilitaire", "cost": 500, "cdr": 0.08, "speed": 0.2},
		# Spéciaux (idées 64, 70)
		"fan_heart": {"name": "Coup de Cœur", "family": "Spécial", "cost": 1800, "atk": 20.0, "hp": 250.0, "unique": true},
		"comeback_pass": {"name": "Pass de Rattrapage", "family": "Spécial", "cost": 600, "atk": 18.0, "hp": 200.0, "comeback": true},
		"black_market": {"name": "Relique des Coulisses", "family": "Spécial", "cost": 2200, "atk": 40.0, "hp": 400.0, "def": 20.0, "once_per_match": true},
	}


static func get_item(id: String) -> Dictionary:
	return all().get(id, {})


## Role-based shopping list used by the bots and as the "recommended" tab (idea 61).
static func recommended(role: String) -> Array:
	match role:
		"Fighter": return ["dance_shoes", "mic_blade", "stage_jacket", "amp_edge", "spot_shield", "stage_cannon"]
		"Mage": return ["dance_shoes", "voice_crystal", "vital_vest", "glitter_orb", "echo_crown", "walkie"]
		"Tank": return ["dance_shoes", "stage_jacket", "vital_vest", "spot_shield", "iron_fan", "balm"]
		"Assassin": return ["dance_shoes", "mic_blade", "lucky_pick", "amp_edge", "skate_wheels", "stage_cannon"]
		"Support": return ["dance_shoes", "balm", "voice_crystal", "stage_jacket", "walkie", "lens"]
		"Marksman": return ["dance_shoes", "mic_blade", "lucky_pick", "amp_edge", "stage_cannon", "cable_boots"]
	return ["dance_shoes", "mic_blade", "stage_jacket"]
