class_name AssetPlacementStrategy
extends RefCounted

enum ActionResult { SKIPPED, APPLIED, DEFERRED }


class CollisionHit:
	var position: Vector3
	var normal: Vector3

	func _init(position: Vector3, normal: Vector3):
		self.position = position
		self.normal = normal


## Runs a placement action and reports whether it applied, or schedules it for a safe tick.
func dispatch_placement(
	_tree: SceneTree, _threaded_physics: bool, action: Callable
) -> ActionResult:
	return ActionResult.APPLIED if action.call() else ActionResult.SKIPPED


func cancel_deferred_placement() -> void:
	pass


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


## Projects brush samples onto the placement surface, preserving their relative rotation and scale.
func resolve_brush_transforms(
	camera: Camera3D,
	samples: Array[Transform3D],
	local_contact: Vector3,
	preview_basis: Basis,
	options: AssetPlacerOptions,
) -> Array[Transform3D]:
	var transforms: Array[Transform3D] = []
	for sample in samples:
		var hit := get_brush_placement_point(camera, sample * local_contact, options)
		if hit == null:
			continue

		var basis := sample.basis
		if options.align_normals:
			var surface_basis := AssetTransformations.basis_from_normal(hit.normal, preview_basis.z)
			basis = surface_basis * preview_basis.inverse() * basis
		transforms.append(Transform3D(basis, hit.position - basis * local_contact))

	return transforms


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
