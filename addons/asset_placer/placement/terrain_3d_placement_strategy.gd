class_name Terrain3DAssetPlacementStrategy
extends AssetPlacementStrategy

var terrain_3d_node: Node3D


func _init(node: Node3D):
	self.terrain_3d_node = node


func _query_screen_point(camera: Camera3D, mouse_position: Vector2) -> CollisionHit:
	if not is_instance_valid(terrain_3d_node) or not terrain_3d_node.has_method("get_intersection"):
		return null

	var from := camera.project_ray_origin(mouse_position)
	var direction := camera.project_ray_normal(mouse_position)
	# The GPU depth query returns the previous frame's result.
	var position: Vector3 = terrain_3d_node.get_intersection(from, direction, true)
	if not position.is_finite() or position.z > 3.4e38:
		return null
	return _sample_terrain(position)


func _query_world_point(_camera: Camera3D, contact_point: Vector3) -> CollisionHit:
	return _sample_terrain(contact_point)


func _sample_terrain(position: Vector3) -> CollisionHit:
	if not is_instance_valid(terrain_3d_node):
		return null
	var surface_position := _constrain_position(position)
	if not surface_position.is_finite():
		return null
	var normal: Vector3 = terrain_3d_node.data.get_normal(surface_position)
	return CollisionHit.new(surface_position, normal if normal.is_finite() else Vector3.UP)


func _constrain_position(position: Vector3) -> Vector3:
	position.y = terrain_3d_node.data.get_height(position)
	return position
