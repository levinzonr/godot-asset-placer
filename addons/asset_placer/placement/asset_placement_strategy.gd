class_name AssetPlacementStrategy
extends RefCounted


class CollisionHit:
	var position: Vector3
	var normal: Vector3

	func _init(position: Vector3, normal: Vector3):
		self.position = position
		self.normal = normal


func get_placement_point(_camera: Camera3D, _mouse_position: Vector2) -> CollisionHit:
	return null


func constrain_position(position: Vector3) -> Vector3:
	return position
