extends GdUnitTestSuite

const CENTER := Vector2(160, 120)
const EDGE := Vector2(319, 120)
const INITIAL_POSITION := Vector3(2, 3, 4)

var _saved_options: AssetPlacerOptions
var _saved_presenter: AssetPlacerPresenter
var _viewport: SubViewport
var _camera: Camera3D
var _placer: AssetPlacer
var _preview: AssetPreviewContainer


func before_test() -> void:
	_saved_options = AssetPlacerOptionsManager.get_options()
	_saved_presenter = AssetPlacerPresenter.instance
	AssetPlacerOptionsManager._loaded_options = AssetPlacerOptions.new()
	var presenter := AssetPlacerPresenter.new()
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.size = Vector2i(320, 240)
	add_child(_viewport)

	_camera = Camera3D.new()
	_viewport.add_child(_camera)
	_camera.position = Vector3(0, 0, 5)
	_camera.current = true

	_preview = AssetPreviewContainer.new()
	_preview.options = presenter.options
	_preview.add_child(Node3D.new())
	_viewport.add_child(_preview)
	_preview.position = INITIAL_POSITION

	_placer = AssetPlacer.new(null, true)
	_placer.preview_node = _preview
	_placer.set_placement_mode(GapPlacementMode.SurfacePlacement.new())
	await get_tree().physics_frame


func after_test() -> void:
	_placer.preview_node = null
	_placer = null
	_viewport.queue_free()
	AssetPlacerPresenter.instance = _saved_presenter
	AssetPlacerOptionsManager._loaded_options = _saved_options
	await get_tree().process_frame


func test_ray_miss_does_not_move_preview_or_offer_placement() -> void:
	var moved_on_miss := _placer.move_preview(CENTER, _camera)
	assert_bool(moved_on_miss).is_false()
	assert_bool(_preview.visible).is_false()
	assert_vector(_preview.position).is_equal(INITIAL_POSITION)

	assert_bool(_placer.should_drag_place()).is_false()
	if not moved_on_miss:
		assert_bool(_placer.place_asset(_camera)).is_false()


func test_deferred_surface_preview_is_discarded_when_the_strategy_changes() -> void:
	_add_surface(BoxShape3D.new(), Vector3.FORWARD * 0.5)
	AssetPlacerPresenter.instance.set_active(true)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var action := AssetPlacer.PlacementAction.PREVIEW
	assert_int(_placer.request_placement(_camera, CENTER, action)).is_equal(
		AssetPlacementStrategy.ActionResult.DEFERRED
	)
	assert_vector(_preview.position).is_equal(INITIAL_POSITION)

	_placer.set_placement_mode(GapPlacementMode.SurfacePlacement.new())
	await get_tree().physics_frame
	await get_tree().process_frame
	assert_vector(_preview.position).is_equal(INITIAL_POSITION)

	assert_int(_placer.request_placement(_camera, CENTER, action)).is_equal(
		AssetPlacementStrategy.ActionResult.DEFERRED
	)
	await get_tree().physics_frame
	await get_tree().process_frame
	assert_bool(_preview.position.is_zero_approx()).is_true()

	var plane_origin := Vector3.BACK
	var plane := PlaneOptions.new(Vector3.BACK, plane_origin)
	_placer.set_placement_mode(GapPlacementMode.PlanePlacement.new(plane))
	assert_int(_placer.request_placement(_camera, CENTER, action)).is_equal(
		AssetPlacementStrategy.ActionResult.APPLIED
	)
	assert_bool(_preview.position.is_equal_approx(plane_origin)).is_true()

	var plane_behind_camera := PlaneOptions.new(Vector3.BACK, Vector3.BACK * 10.0)
	_placer.set_placement_mode(GapPlacementMode.PlanePlacement.new(plane_behind_camera))
	assert_int(_placer.request_placement(_camera, CENTER, action)).is_equal(
		AssetPlacementStrategy.ActionResult.SKIPPED
	)
	assert_bool(_preview.visible).is_false()


func test_edge_miss_clears_a_valid_hit_and_preview_recovers() -> void:
	var box := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	box.add_child(shape)
	_viewport.add_child(box)
	box.position.z = -0.5
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	assert_bool(_preview.global_position.is_zero_approx()).is_true()
	assert_bool(_placer.should_drag_place()).is_true()
	var moved_on_miss := _placer.move_preview(EDGE, _camera)
	assert_bool(moved_on_miss).is_false()
	assert_bool(_placer.should_drag_place()).is_false()
	if not moved_on_miss:
		assert_bool(_placer.place_asset(_camera)).is_false()
	assert_bool(_preview.visible).is_false()

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	assert_bool(_preview.visible).is_true()
	_placer.set_placement_mode(GapPlacementMode.SurfacePlacement.new())
	assert_bool(_placer.should_drag_place()).is_false()


func test_brush_placement_stays_on_ceiling_with_normal_alignment_disabled() -> void:
	var ceiling_mesh := BoxMesh.new()
	_add_surface(ceiling_mesh.create_convex_shape(), Vector3.UP * 0.5)
	await _assert_brush_places_on_ceiling(false)


func test_brush_placement_stays_on_concave_ceiling_with_normal_alignment_enabled() -> void:
	var ceiling_mesh := BoxMesh.new()
	_add_surface(ceiling_mesh.create_trimesh_shape(), Vector3.UP * 0.5)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	await _assert_brush_places_on_ceiling(true)


func test_brush_sample_follows_a_step_in_the_ceiling() -> void:
	_add_surface(BoxShape3D.new(), Vector3.UP * 0.5)
	var step := BoxShape3D.new()
	step.size = Vector3(0.25, 0.5, 1.0)
	_add_surface(step, Vector3(0.25, -0.25, 0.0))
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	await _assert_brush_places_on_ceiling(false, Vector3.DOWN * 0.5)


func test_brush_sample_skips_a_surface_miss() -> void:
	_add_surface(BoxShape3D.new(), Vector3.FORWARD * 0.5)
	_preview.options.brush_radius = 1.0
	var sample := _preview.get_child(1) as Node3D
	sample.position.x = 1.0
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	assert_bool(_placer._get_brush_transforms(_camera).is_empty()).is_true()


func test_brush_regenerates_samples_for_two_strokes_in_one_tick() -> void:
	var asset := AssetResource.new("", "Box")
	asset._resource = BoxMesh.new()
	_preview.asset = asset
	_preview.options.brush_radius = 1.0
	_preview.options.brush_density = 1.0
	_preview.preview_aabb = AABB(Vector3(-0.5, -0.5, -0.5), Vector3.ONE)

	_preview.update_preview(Vector3.ZERO, Vector3.UP, true)
	var first_stroke := _preview.get_children_transforms()
	_preview.force_next_stroke()
	_preview.update_preview(Vector3.ZERO, Vector3.UP, true)
	var next_stroke := _preview.get_children_transforms()

	assert_int(first_stroke.size()).is_equal(3)
	assert_int(next_stroke.size()).is_equal(3)
	assert_bool(first_stroke == next_stroke).is_false()


func test_plane_brush_and_single_placement_use_the_same_plane() -> void:
	_add_surface(BoxShape3D.new(), Vector3.UP * 1.5)
	_camera.position = Vector3.UP * 5.0
	_camera.rotation.x = -PI * 0.5
	_placer.set_placement_mode(GapPlacementMode.PlanePlacement.new())
	_preview.options.brush_radius = 1.0
	var sample := _preview.get_child(1) as Node3D
	sample.position.x = 0.25
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	var sample_screen_pos := _camera.unproject_position(sample.global_position)
	var placed := _placer._get_brush_transforms(_camera)
	assert_int(placed.size()).is_equal(1)
	if placed.size() == 1:
		_preview.options.brush_radius = 0.0
		assert_bool(_placer.move_preview(sample_screen_pos, _camera)).is_true()
		assert_bool(placed[0].origin.is_equal_approx(_preview.global_position)).is_true()


func test_terrain_brush_samples_behind_camera_and_resamples_snapped_height() -> void:
	var terrain := TerrainStub.new()
	_viewport.add_child(terrain)
	var strategy: AssetPlacementStrategy = Terrain3DAssetPlacementStrategy.new(terrain)
	var contact := Vector3(1.25, 0.0, 6.25)
	assert_bool(_camera.is_position_behind(contact)).is_true()

	_preview.options.align_normals = false
	_preview.options.grid_snap_enabled = true
	_preview.options.grid_snap_step = 1.0
	var hit := strategy.get_brush_placement_point(_camera, contact, _preview.options)

	assert_object(hit).is_not_null()
	if hit != null:
		assert_vector(hit.position).is_equal(Vector3(1.0, 2.0, 6.0))
		assert_vector(hit.normal).is_equal(Vector3.UP)


func test_surface_strategy_reads_updated_preview_collision_exclusions() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	body.add_child(shape)
	_preview.add_child(body)
	_preview.position = Vector3.ZERO
	var strategy := GapPlacementMode.SurfacePlacement.new().create_strategy(_preview)
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_object(strategy.get_placement_point(_camera, CENTER, _preview.options)).is_not_null()
	_preview.preview_rids.assign([body.get_rid()])
	assert_object(strategy.get_placement_point(_camera, CENTER, _preview.options)).is_null()


func _assert_brush_places_on_ceiling(align_normals: bool, surface_offset := Vector3.ZERO) -> void:
	_add_surface(BoxShape3D.new(), Vector3.DOWN * 3.0)
	_camera.position = Vector3.DOWN * 1.5
	_camera.rotation.x = PI * 0.5
	_preview.options.brush_radius = 1.0
	_preview.options.align_normals = align_normals
	_preview.options.use_asset_origin = false
	_preview.preview_aabb = AABB(Vector3(-0.5, -0.5, -0.5), Vector3.ONE)
	var sample := _preview.get_child(1) as Node3D
	sample.position.x = 0.25
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	var ghost := sample.global_transform
	var contact := ghost * (Vector3.DOWN * 0.5)
	assert_float(contact.y).is_equal_approx(0.0, 0.001)
	var placed := _placer._get_brush_transforms(_camera)
	assert_int(placed.size()).is_equal(1)
	if placed.size() == 1:
		assert_bool(placed[0].is_equal_approx(ghost.translated(surface_offset))).is_true()
		var expected_up := Vector3.DOWN if align_normals else Vector3.UP
		assert_bool(placed[0].basis.y.is_equal_approx(expected_up)).is_true()


func _add_surface(surface: Shape3D, position: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = surface
	body.add_child(shape)
	_viewport.add_child(body)
	body.position = position


class TerrainStub:
	extends Node3D
	var data := TerrainDataStub.new()


class TerrainDataStub:
	func get_height(position: Vector3) -> float:
		return position.x * 2.0

	func get_normal(_position: Vector3) -> Vector3:
		return Vector3(1.0, 1.0, 0.0).normalized()
