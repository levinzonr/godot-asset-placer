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

	_placer = AssetPlacer.new(null)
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
		assert_bool(_placer.place_asset()).is_false()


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
		assert_bool(_placer.place_asset()).is_false()
	assert_bool(_preview.visible).is_false()

	assert_bool(_placer.move_preview(CENTER, _camera)).is_true()
	assert_bool(_preview.visible).is_true()
	_placer.set_placement_mode(GapPlacementMode.SurfacePlacement.new())
	assert_bool(_placer.should_drag_place()).is_false()
