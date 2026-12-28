class_name AssetPlacer
extends RefCounted

enum PlacementAction { PREVIEW, PLACE, DRAG }

const META_ASSET_ID = SceneInstancingStrategy.META_ASSET_ID
const DEBOUNCE_DELAY_SEC: float = 0.3

var preview_node: Node3D
var asset: AssetResource
var preview_transform_step: float = 0.1
var preview_rotate_step: float = 5

var undo_redo: EditorUndoRedoManager
var preview_material = load("res://addons/asset_placer/utils/preview_material.tres")
var last_placed_position: Vector3 = Vector3(INF, INF, INF)
var _is_in_stroke: bool = false
var _stroke_id: int = 0
var _has_placement_point: bool = false

var _is_node_transform_mode: bool = false
var _original_transform: Transform3D
var _placement_strategy: AssetPlacementStrategy
var _instancing_strategy: InstancingStrategy
var _threaded_physics: bool

var _presenter: AssetPlacerPresenter:
	get:
		return AssetPlacerPresenter.instance


func _init(undo_redo: EditorUndoRedoManager, threaded_physics: bool = false):
	self.undo_redo = undo_redo
	_threaded_physics = threaded_physics
	set_instancing_mode(SceneInstancingStrategy.new())


func set_instancing_mode(strategy: InstancingStrategy) -> void:
	if strategy == null or strategy == _instancing_strategy:
		return
	cancel_pending_placement()
	end_stroke()
	strategy.setup(undo_redo)

	_instancing_strategy = strategy
	last_placed_position = Vector3(INF, INF, INF)


func start_placement(root: Window, asset: AssetResource, placement: GapPlacementMode):
	stop_placement()
	self.asset = asset
	_is_node_transform_mode = false

	preview_node = AssetPreviewContainer.new()
	preview_node.init(asset, _presenter.options, preview_material)
	preview_node.hide()
	root.add_child(preview_node)

	set_placement_mode(placement)

	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.size() == 1 and selected[0] is Node3D and _presenter != null:
		# Randomize the preview once
		preview_node.force_next_stroke()


func start_node_transform(node: Node3D, placement: GapPlacementMode):
	stop_placement()
	_is_node_transform_mode = true
	preview_node = node
	_original_transform = node.global_transform
	set_placement_mode(placement)


func request_placement(
	camera: Camera3D, position: Vector2, action: PlacementAction
) -> AssetPlacementStrategy.ActionResult:
	if not is_instance_valid(preview_node) or _placement_strategy == null:
		return AssetPlacementStrategy.ActionResult.SKIPPED

	return _placement_strategy.dispatch_placement(
		camera.get_tree(),
		_threaded_physics,
		_apply_placement.bind(weakref(camera), position, action)
	)


func cancel_pending_placement() -> void:
	if _placement_strategy:
		_placement_strategy.cancel_deferred_placement()


func _apply_placement(camera_ref: WeakRef, position: Vector2, action: PlacementAction) -> bool:
	var camera := camera_ref.get_ref() as Camera3D
	if not camera or not camera.is_inside_tree() or not _presenter.plugin_is_active():
		return false
	if not move_preview(position, camera):
		return false
	if action == PlacementAction.PLACE:
		return place_asset(camera)
	if action == PlacementAction.DRAG and should_drag_place():
		place_asset(camera)
	return true


func move_preview(mouse_position: Vector2, camera: Camera3D) -> bool:
	_has_placement_point = false
	if not preview_node or _presenter == null or _placement_strategy == null:
		return false

	var options := _presenter.options
	var hit := _placement_strategy.get_placement_point(camera, mouse_position, options)
	if hit == null:
		if preview_node is AssetPreviewContainer:
			preview_node.hide()
		_presenter.show_error.emit("No Surface to Collide With")
		return false

	if preview_node is AssetPreviewContainer:
		preview_node.show()
		preview_node.update_preview(hit.position, hit.normal, options.brush_radius > 0.0)
	else:
		preview_node.global_position = hit.position

	_has_placement_point = true
	return true


func place_asset(camera: Camera3D):
	if preview_node and _presenter != null and _has_placement_point:
		if _is_node_transform_mode:
			_confirm_node_transform()
			return true
		else:
			var is_brush_mode = _presenter.options.brush_radius > 0.0
			var transforms: Array[Transform3D] = []
			if is_brush_mode:
				transforms = _get_brush_transforms(camera)
			elif preview_node is AssetPreviewContainer:
				var preview_transforms = preview_node.get_children_transforms()
				if preview_transforms.size() > 0:
					transforms.append(preview_transforms[0])
			else:
				transforms.append(preview_node.global_transform)
			if transforms.is_empty():
				return false

			var scene := EditorInterface.get_edited_scene_root()
			var scene_root := _presenter.resolve_placement_parent(scene)
			if scene_root == null:
				return false
			var options := _presenter.options
			var parent := AssetParentSelector.pick_parent(
				scene_root, asset, options.group_automatically
			)

			if not is_instance_valid(parent) or not is_instance_valid(asset.get_resource()):
				return false

			if not _is_in_stroke:
				undo_redo.create_action("Place Asset(s): %s" % asset.name, 0, parent)
				# Mode changes replace the strategy; history must retain its original method target.
				undo_redo.add_do_reference(_instancing_strategy)
				_is_in_stroke = true

			_instancing_strategy.place_instances(asset, transforms, parent)

			_presenter.on_asset_placed()
			last_placed_position = (
				preview_node.brush_decal.global_position
				if is_brush_mode
				else preview_node.global_position
			)

			if preview_node is AssetPreviewContainer:
				preview_node.force_next_stroke()

			_schedule_commit()
			return true
	else:
		return false


func _schedule_commit():
	_stroke_id += 1
	var current_id = _stroke_id
	var timer = Engine.get_main_loop().create_timer(DEBOUNCE_DELAY_SEC)
	timer.timeout.connect(
		func():
			if _is_in_stroke and _stroke_id == current_id:
				end_stroke()
	)


func end_stroke():
	if _is_in_stroke:
		undo_redo.commit_action(false)
		_is_in_stroke = false
		_stroke_id += 1


func should_drag_place() -> bool:
	if not preview_node or not _has_placement_point:
		return false
	if _is_node_transform_mode:
		return false

	var is_brush_mode = _presenter.options.brush_radius > 0.0
	var current_pos = (
		preview_node.brush_decal.global_position if is_brush_mode else preview_node.global_position
	)

	var aabb = preview_node.preview_aabb if preview_node is AssetPreviewContainer else AABB()
	var spacing = max(aabb.size.x, aabb.size.z)
	if spacing < 0.1:
		spacing = 0.1  # Minimum spacing safeguard

	if is_brush_mode:
		spacing = max(spacing, _presenter.options.brush_radius * 0.5)

	return current_pos.distance_to(last_placed_position) >= spacing


func _get_brush_transforms(camera: Camera3D) -> Array[Transform3D]:
	if preview_node is AssetPreviewContainer and _placement_strategy != null:
		var preview := preview_node as AssetPreviewContainer
		return _placement_strategy.resolve_brush_transforms(
			camera,
			preview.get_children_transforms(),
			preview.get_local_contact_point(),
			preview.global_transform.basis.orthonormalized(),
			preview.options
		)
	return []


func set_plugin_settings(settings: AssetPlacerSettings):
	preview_rotate_step = settings.rotation_step
	preview_transform_step = settings.transform_step
	if settings.preview_material_resource.is_empty():
		preview_material = null
	else:
		preview_material = load(settings.preview_material_resource)


func transform_preview(
	mode: AssetPlacerPresenter.TransformMode, axis: Vector3, direction: int
) -> bool:
	if not preview_node:
		return false

	match mode:
		AssetPlacerPresenter.TransformMode.None:
			return false
		AssetPlacerPresenter.TransformMode.Scale:
			if _is_node_transform_mode:
				var factor := 1.0 + preview_transform_step * direction
				var min_scale := 0.01
				var new_scale := preview_node.scale
				if axis.x != 0:
					new_scale.x = max(preview_node.scale.x * factor, min_scale)
				if axis.y != 0:
					new_scale.y = max(preview_node.scale.y * factor, min_scale)
				if axis.z != 0:
					new_scale.z = max(preview_node.scale.z * factor, min_scale)
				preview_node.scale = new_scale
			elif preview_node is AssetPreviewContainer:
				preview_node.apply_manual_transform(
					axis, direction, preview_transform_step, preview_rotate_step, true
				)
			return true
		AssetPlacerPresenter.TransformMode.Rotate:
			if _is_node_transform_mode:
				preview_node.rotate(axis.normalized() * direction, deg_to_rad(preview_rotate_step))
			elif preview_node is AssetPreviewContainer:
				preview_node.apply_manual_transform(
					axis, direction, preview_transform_step, preview_rotate_step, false
				)
			return true

		AssetPlacerPresenter.TransformMode.Move:
			_presenter.move_plane_up(direction)
			return true
		_:
			return false


func _confirm_node_transform():
	if _is_node_transform_mode and preview_node:
		# Create undo action for the node transformation
		undo_redo.create_action("Transform Node: %s" % preview_node.name, 0, preview_node)
		undo_redo.add_do_method(
			self, "_do_node_transform", preview_node, preview_node.global_transform
		)
		undo_redo.add_undo_method(self, "_undo_node_transform", preview_node, _original_transform)
		undo_redo.commit_action()

		# Exit node transform mode
		_presenter.end_node_transform_mode()
		stop_placement()


func _do_node_transform(node: Node3D, new_transform: Transform3D):
	node.global_transform = new_transform


func _undo_node_transform(node: Node3D, original_transform: Transform3D):
	node.global_transform = original_transform


func stop_placement():
	cancel_pending_placement()
	end_stroke()
	_has_placement_point = false
	self.asset = null
	var was_node_transform_mode = _is_node_transform_mode
	_is_node_transform_mode = false
	if preview_node and not was_node_transform_mode:
		preview_node.queue_free()
	preview_node = null
	last_placed_position = Vector3(INF, INF, INF)


func set_placement_mode(placement_mode: GapPlacementMode):
	cancel_pending_placement()
	_has_placement_point = false
	_placement_strategy = placement_mode.create_strategy(preview_node)
