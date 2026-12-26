class_name SurfaceAssetPlacementStrategy
extends AssetPlacementStrategy

var exclude_rids: Array[RID]


func _init(exclude_rids: Array[RID]):
	self.exclude_rids = exclude_rids


static func from_preview(preview: Node3D) -> SurfaceAssetPlacementStrategy:
	if preview is AssetPreviewContainer:
		return SurfaceAssetPlacementStrategy.new(preview.preview_rids)
	return SurfaceAssetPlacementStrategy.new(CollisionRids.collect(preview))


func _query_screen_point(camera: Camera3D, mouse_position: Vector2) -> CollisionHit:
	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_dir = camera.project_ray_normal(mouse_position)
	var space_state = camera.get_world_3d().direct_space_state

	var params = PhysicsRayQueryParameters3D.new()
	params.from = ray_origin
	params.exclude = exclude_rids
	var ray_distance := maxf(1000.0, camera.far)
	params.to = ray_origin + ray_dir * ray_distance
	var result = space_state.intersect_ray(params)
	if not result.has("position") or not result.has("normal"):
		return null

	var position: Vector3 = result.position
	var normal: Vector3 = result.normal
	return CollisionHit.new(position, normal)
