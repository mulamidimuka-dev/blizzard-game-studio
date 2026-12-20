class_name HitDetection
extends RefCounted
## Hit Detection Precision. All geometry lives on the ground plane (x, z) as Vector2.


## Cone test. `facing` must be normalised. The cone is widened by the angular size of the
## target's hurtbox so grazing edge contacts count.
static func arc_hit(origin: Vector2, facing: Vector2, reach: float, arc_deg: float, target: Vector2, t_radius: float) -> bool:
	var to := target - origin
	var d := to.length()
	if d > reach + t_radius:
		return false
	if d <= t_radius:
		return true
	var ang := rad_to_deg(absf(facing.angle_to(to)))
	var slack := rad_to_deg(asin(clampf(t_radius / d, 0.0, 1.0)))
	return ang <= arc_deg * 0.5 + slack


static func circle_hit(center: Vector2, radius: float, target: Vector2, t_radius: float) -> bool:
	return center.distance_to(target) <= radius + t_radius


## Swept test: a circle of `radius` travelling from a to b. Prevents tunnelling by fast projectiles/dashes.
static func segment_circle_hit(a: Vector2, b: Vector2, radius: float, target: Vector2, t_radius: float) -> bool:
	var ab := b - a
	var len2 := ab.length_squared()
	var t := 0.0
	if len2 > 0.000001:
		t = clampf((target - a).dot(ab) / len2, 0.0, 1.0)
	return (a + ab * t).distance_to(target) <= radius + t_radius


## True if the swept segment touches an obstacle circle (Vector3 x, z, r).
static func segment_blocked(a: Vector2, b: Vector2, obstacles: Array) -> bool:
	for o in obstacles:
		var c := Vector2(o.x, o.y)
		if segment_circle_hit(a, b, 0.0, c, o.z):
			return true
	return false
