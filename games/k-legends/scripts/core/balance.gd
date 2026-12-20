class_name Balance
extends RefCounted
## Central tunables for K-LEGENDS: ETERNAL STAGE.
##
## STATUS: every number in this file is a PROPOSITION. The approved TDD-001..015 values were not
## reachable during the 2026-12-19 audit, so nothing here is presented as a validated decision.
## Replace values here (and only here) when the approved figures are supplied.

const TPS := 60
const DT := 1.0 / 60.0

# --- Precision systems (PROPOSITION) ---
const INPUT_BUFFER_TICKS := 6          # 100 ms
const INPUT_DEDUPE_TICKS := 2          # same action re-pressed inside 33 ms is ignored
const COMBO_WINDOW_TICKS := 20         # extra ticks after recovery to chain a basic attack
const HIT_REGISTRY_TICKS := 600        # one hit per target per action
const TURN_RATE_DEG_PER_TICK := 24.0
const AIM_ASSIST_MAX_DEG := 35.0
const ACQUIRE_RANGE := 10.0
const LEASH_FACTOR := 1.35
const SOFTLOCK_CONE_DEG := 70.0
const MAX_STEPS_PER_FRAME := 5

# --- Combat (PROPOSITION) ---
const DEFENSE_K := 100.0
const MIN_DAMAGE := 1.0
const CRIT_MULT := 1.5
const DMG_SCALE := 0.32   # PROPOSITION: global pacing knob (target match 12-18 min)
const DASH_DIST := 5.0
const DASH_TICKS := 12
const DASH_IFRAMES := 9
const DASH_CD_S := 5.0
const PERFECT_DODGE_TICKS := 6
const PERFECT_DODGE_REFUND := 0.5
const SPAWN_INVULN_TICKS := 120

# --- Match (PROPOSITION) ---
const ARENA_HALF := Vector2(20.0, 12.0)
const MATCH_SECONDS := 180
const KILLS_TO_WIN := 15
const RESPAWN_SECONDS := 4.0
const COUNTDOWN_SECONDS := 3.0
## Obstacles as Vector3(x, z, radius) on the ground plane.
const OBSTACLES: Array = [
	Vector3(0.0, 0.0, 1.8),
	Vector3(-6.0, -5.0, 1.3), Vector3(6.0, 5.0, 1.3),
	Vector3(-6.0, 5.0, 1.3), Vector3(6.0, -5.0, 1.3),
	Vector3(-12.5, 0.0, 1.1), Vector3(12.5, 0.0, 1.1),
]
const SPAWNS := [
	[Vector2(-17.0, -4.0), Vector2(-17.0, 0.0), Vector2(-17.0, 4.0)],
	[Vector2(17.0, -4.0), Vector2(17.0, 0.0), Vector2(17.0, 4.0)],
]

# --- Progression (PROPOSITION) ---
const MAX_LEVEL := 20
const STAT_PER_LEVEL := 0.04
const WIN_COINS := 120
const LOSS_COINS := 60
const KILL_COINS := 10
const WIN_XP := 140
const LOSS_XP := 70
const KILL_XP := 12

const HERO_ORDER := ["dominic_d", "nova", "kai_bastion", "rhea_blade", "lumi", "vex_arrow"]
const STARTER_HEROES := ["dominic_d", "nova"]
const UNLOCK_COST := {"kai_bastion": 300, "rhea_blade": 500, "lumi": 500, "vex_arrow": 800}


static func xp_for_level(level: int) -> int:
	return 100 + 40 * (level - 1)


static func level_scale(level: int) -> float:
	return 1.0 + STAT_PER_LEVEL * float(maxi(level, 1) - 1)


static func heroes() -> Dictionary:
	return {
		"dominic_d": {
			"id": "dominic_d", "name": "Dominic-D", "role": "Fighter",
			"tagline": "Lead performer. Closes gaps and owns the centre stage.",
			"color": Color(0.95, 0.25, 0.6), "accent": Color(1.0, 0.85, 0.2), "skin": Color(0.55, 0.36, 0.25),
			"hp": 1100.0, "atk": 60.0, "def": 40.0, "speed": 6.2, "radius": 0.45, "crit": 0.10, "cdr": 0.0, "tenacity": 0.0,
			"basic": {"kind": "arc", "range": 2.3, "arc": 110.0, "power": 1.0, "startup": 8, "active": 3, "recovery": 10,
				"steps": [1.0, 1.1, 1.5], "recovery_move": 0.4},
			"skills": [
				{"id": "s1", "name": "Beat Slash", "desc": "Dash through enemies.", "kind": "dash", "cd": 6.0, "startup": 6, "active": 10,
					"recovery": 10, "dist": 4.5, "radius": 1.0, "power": 1.7, "recovery_move": 0.0},
				{"id": "s2", "name": "Spotlight Ring", "desc": "Burst that slows nearby foes.", "kind": "circle", "cd": 9.0, "startup": 10,
					"active": 3, "recovery": 14, "radius": 3.6, "power": 1.4, "status": {"type": "slow", "dur": 2.0, "val": 0.4}, "recovery_move": 0.0},
				{"id": "ult", "name": "Eternal Encore", "desc": "Huge shockwave that stuns.", "kind": "circle", "cd": 30.0, "startup": 16,
					"active": 4, "recovery": 20, "radius": 5.2, "power": 3.0, "status": {"type": "stun", "dur": 1.2, "val": 1.0}, "knock": 0.8, "recovery_move": 0.0},
			],
		},
		"nova": {
			"id": "nova", "name": "Nova", "role": "Mage",
			"tagline": "Star-caller with burst from range.",
			"color": Color(0.45, 0.35, 1.0), "accent": Color(0.4, 0.95, 1.0), "skin": Color(0.95, 0.8, 0.7),
			"hp": 800.0, "atk": 75.0, "def": 22.0, "speed": 5.8, "radius": 0.4, "crit": 0.08, "cdr": 0.0, "tenacity": 0.0,
			"basic": {"kind": "line", "range": 9.0, "speed": 15.0, "proj_radius": 0.35, "power": 1.0, "startup": 10, "active": 1, "recovery": 12,
				"steps": [1.0, 1.0, 1.3], "recovery_move": 0.6},
			"skills": [
				{"id": "s1", "name": "Prism Bolt", "desc": "Piercing beam of light.", "kind": "line", "cd": 5.0, "startup": 9, "active": 1,
					"recovery": 14, "range": 11.0, "speed": 20.0, "proj_radius": 0.5, "pierce": true, "power": 1.7, "recovery_move": 0.0},
				{"id": "s2", "name": "Starfall", "desc": "Burning meteor zone.", "kind": "ground", "cd": 8.0, "startup": 14, "active": 3,
					"recovery": 14, "cast_range": 8.0, "radius": 2.8, "power": 1.6, "status": {"type": "burn", "dur": 3.0, "val": 30.0}, "recovery_move": 0.0},
				{"id": "ult", "name": "Supernova Stage", "desc": "Massive delayed blast.", "kind": "ground", "cd": 32.0, "startup": 24,
					"active": 4, "recovery": 20, "cast_range": 9.0, "radius": 5.0, "power": 3.2, "status": {"type": "stun", "dur": 1.0, "val": 1.0}, "recovery_move": 0.0},
			],
		},
		"kai_bastion": {
			"id": "kai_bastion", "name": "Kai Bastion", "role": "Tank",
			"tagline": "Bass-heavy frontliner who shields the squad.",
			"color": Color(0.2, 0.55, 1.0), "accent": Color(0.9, 0.95, 1.0), "skin": Color(0.8, 0.6, 0.45),
			"hp": 1600.0, "atk": 42.0, "def": 70.0, "speed": 5.4, "radius": 0.55, "crit": 0.05, "cdr": 0.0, "tenacity": 0.25,
			"basic": {"kind": "arc", "range": 2.4, "arc": 120.0, "power": 1.0, "startup": 10, "active": 3, "recovery": 12,
				"steps": [1.0, 1.0, 1.4], "recovery_move": 0.4},
			"skills": [
				{"id": "s1", "name": "Wall Beat", "desc": "Gain a shield.", "kind": "buff", "cd": 10.0, "startup": 4, "active": 1,
					"recovery": 8, "shield": 260.0, "shield_dur": 4.0, "recovery_move": 0.5},
				{"id": "s2", "name": "Bass Quake", "desc": "Ground slam that stuns.", "kind": "circle", "cd": 9.0, "startup": 12, "active": 3,
					"recovery": 16, "radius": 3.2, "power": 1.1, "status": {"type": "stun", "dur": 0.8, "val": 1.0}, "recovery_move": 0.0},
				{"id": "ult", "name": "Iron Chorus", "desc": "Team shield and slowing shockwave.", "kind": "circle", "cd": 30.0, "startup": 14,
					"active": 3, "recovery": 18, "radius": 4.5, "power": 1.8, "status": {"type": "slow", "dur": 3.0, "val": 0.5},
					"self_shield": 400.0, "shield_dur": 5.0, "recovery_move": 0.0},
			],
		},
		"rhea_blade": {
			"id": "rhea_blade", "name": "Rhea Blade", "role": "Assassin",
			"tagline": "Fast, fragile, deadly on the beat.",
			"color": Color(0.9, 0.1, 0.25), "accent": Color(0.15, 0.15, 0.2), "skin": Color(0.95, 0.82, 0.75),
			"hp": 900.0, "atk": 70.0, "def": 28.0, "speed": 7.0, "radius": 0.4, "crit": 0.20, "cdr": 0.0, "tenacity": 0.0,
			"basic": {"kind": "arc", "range": 1.9, "arc": 90.0, "power": 1.0, "startup": 6, "active": 3, "recovery": 8,
				"steps": [1.0, 1.1, 1.4], "recovery_move": 0.5},
			"skills": [
				{"id": "s1", "name": "Flash Step", "desc": "Long dash strike.", "kind": "dash", "cd": 6.0, "startup": 4, "active": 8,
					"recovery": 8, "dist": 6.0, "radius": 0.9, "power": 1.8, "recovery_move": 0.0},
				{"id": "s2", "name": "Shadow Fan", "desc": "Wide blade sweep.", "kind": "arc", "cd": 7.0, "startup": 8, "active": 3,
					"recovery": 12, "range": 2.8, "arc": 170.0, "power": 1.7, "recovery_move": 0.0},
				{"id": "ult", "name": "Crimson Finale", "desc": "Deadly lunge across the stage.", "kind": "dash", "cd": 28.0, "startup": 10, "active": 10,
					"recovery": 16, "dist": 9.0, "radius": 1.2, "power": 3.2, "recovery_move": 0.0},
			],
		},
		"lumi": {
			"id": "lumi", "name": "Lumi", "role": "Support",
			"tagline": "Glow-light healer with crowd control.",
			"color": Color(0.3, 0.95, 0.6), "accent": Color(1.0, 1.0, 0.7), "skin": Color(0.98, 0.85, 0.75),
			"hp": 950.0, "atk": 48.0, "def": 35.0, "speed": 6.0, "radius": 0.4, "crit": 0.05, "cdr": 0.1, "tenacity": 0.0,
			"basic": {"kind": "line", "range": 8.0, "speed": 14.0, "proj_radius": 0.35, "power": 1.0, "startup": 9, "active": 1, "recovery": 11,
				"steps": [1.0, 1.0, 1.2], "recovery_move": 0.6},
			"skills": [
				{"id": "s1", "name": "Heal Wave", "desc": "Heal yourself and allies nearby.", "kind": "buff", "cd": 9.0, "startup": 6, "active": 1,
					"recovery": 10, "heal_power": 4.5, "ally_radius": 6.0, "recovery_move": 0.4},
				{"id": "s2", "name": "Glow Trap", "desc": "Zone that heavily slows.", "kind": "ground", "cd": 9.0, "startup": 12, "active": 3,
					"recovery": 12, "cast_range": 8.0, "radius": 3.0, "power": 0.9, "status": {"type": "slow", "dur": 2.5, "val": 0.55}, "recovery_move": 0.0},
				{"id": "ult", "name": "Encore Barrier", "desc": "Team shield and haste.", "kind": "buff", "cd": 32.0, "startup": 10, "active": 1,
					"recovery": 14, "shield": 320.0, "shield_dur": 5.0, "haste": 0.3, "haste_dur": 4.0, "ally_radius": 8.0, "recovery_move": 0.3},
			],
		},
		"vex_arrow": {
			"id": "vex_arrow", "name": "Vex Arrow", "role": "Marksman",
			"tagline": "Long-range sniper with a killer solo.",
			"color": Color(1.0, 0.6, 0.1), "accent": Color(0.2, 0.9, 0.9), "skin": Color(0.75, 0.55, 0.4),
			"hp": 850.0, "atk": 72.0, "def": 26.0, "speed": 5.9, "radius": 0.4, "crit": 0.25, "cdr": 0.0, "tenacity": 0.0,
			"basic": {"kind": "line", "range": 11.0, "speed": 18.0, "proj_radius": 0.3, "power": 1.0, "startup": 9, "active": 1, "recovery": 10,
				"steps": [1.0, 1.0, 1.35], "recovery_move": 0.6},
			"skills": [
				{"id": "s1", "name": "Double Tap", "desc": "Fast heavy shot.", "kind": "line", "cd": 5.0, "startup": 7, "active": 1,
					"recovery": 12, "range": 12.0, "speed": 22.0, "proj_radius": 0.4, "power": 1.6, "recovery_move": 0.2},
				{"id": "s2", "name": "Backstep Volley", "desc": "Jump back and slow the target.", "kind": "dash", "cd": 8.0, "startup": 3, "active": 8,
					"recovery": 8, "dist": 4.0, "radius": 1.0, "power": 0.6, "back": true,
					"status": {"type": "slow", "dur": 1.5, "val": 0.35}, "recovery_move": 0.0},
				{"id": "ult", "name": "Sniper Solo", "desc": "Piercing ultimate shot.", "kind": "line", "cd": 30.0, "startup": 18, "active": 1,
					"recovery": 18, "range": 16.0, "speed": 30.0, "proj_radius": 0.6, "pierce": true, "power": 3.4, "recovery_move": 0.0},
			],
		},
	}
