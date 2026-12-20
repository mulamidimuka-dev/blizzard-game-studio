class_name DetectionHelper
extends RefCounted


static func blocked(a: Vector2, b: Vector2, obstacles: Array) -> bool:
	for o in obstacles:
		if HitDetection.segment_circle_hit(a, b, 0.0, Vector2(o.x, o.y), o.z):
			return true
	return false
