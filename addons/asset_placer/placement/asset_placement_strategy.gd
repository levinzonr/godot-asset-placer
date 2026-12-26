class_name AssetPlacementStrategy
extends RefCounted


class CollisionHit:
	var position: Vector3
	var normal: Vector3

	func _init(position: Vector3, normal: Vector3):
		self.position = position
		self.normal = normal


## Resolves the cursor hit with alignment and snapping applied. Returns null on a miss.
func get_placement_point(
	camera: Camera3D, mouse_position: Vector2, options: AssetPlacerOptions
) -> CollisionHit:
	return _resolve_hit(_query_screen_point(camera, mouse_position), options)


## Resolves placement for one brush instance using its world-space contact point.
func get_brush_placement_point(
	camera: Camera3D, contact_point: Vector3, options: AssetPlacerOptions
) -> CollisionHit:
	return _resolve_hit(_query_world_point(camera, contact_point), options)


func _query_screen_point(_camera: Camera3D, _mouse_position: Vector2) -> CollisionHit:
	push_error("Placement strategy must implement _query_screen_point")
	return null


func _query_world_point(camera: Camera3D, contact_point: Vector3) -> CollisionHit:
	if camera.is_position_behind(contact_point):
		return null
	return _query_screen_point(camera, camera.unproject_position(contact_point))


func _constrain_position(position: Vector3) -> Vector3:
	return position


func _resolve_hit(hit: CollisionHit, options: AssetPlacerOptions) -> CollisionHit:
	if hit == null:
		return null

	var normal := hit.normal if options.align_normals else Vector3.UP
	var position := hit.position
	if options.grid_snap_enabled:
		position = _constrain_position(_snap_position(position, normal, options.grid_snap_step))
	if not position.is_finite():
		return null

	return CollisionHit.new(position, normal)


func _snap_position(hit_pos: Vector3, normal: Vector3, grid_step: float) -> Vector3:
	# Build tangent basis aligned to the surface normal
	var n := normal.normalized()
	var tangent := Vector3.UP.cross(n).normalized()
	if tangent.length() < 0.001:
		tangent = Vector3.RIGHT.cross(n).normalized()
	var bitangent := n.cross(tangent).normalized()

	var local_tangent := tangent.dot(hit_pos)
	var local_bitangent := bitangent.dot(hit_pos)
	var local_height := n.dot(hit_pos)

	var snapped_tangent = round(local_tangent / grid_step) * grid_step
	var snapped_bitangent = round(local_bitangent / grid_step) * grid_step

	return tangent * snapped_tangent + bitangent * snapped_bitangent + n * local_height
