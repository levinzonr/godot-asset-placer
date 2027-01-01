@tool
extends EditorPlugin

const ADDON_PATH = "res://addons/asset_placer"

var synchronizer: Synchronize
var overlay: Control
var settings_repository: AssetPlacerSettingsRepository
var current_settings: AssetPlacerSettings
var asset_palette: AssetPalette:
	get():
		return APEditorSettingsManager.get_editor_settings().get_asset_palette()

var palette_session_state: AssetPaletteSessionState

var plugin_path: String:
	get():
		return get_script().resource_path.get_base_dir()

var _presenter: AssetPlacerPresenter
var _asset_placer: AssetPlacer
var _updater: PluginUpdater
var _async: AssetPlacerAsync
var _thumbnail_cache_store: ThumbnailCacheStore
var _thumbnail_render_service: ThumbnailRenderService
var _thumbnail_coordinator: ThumbnailGenerationCoordinator
var _asset_placer_window: AssetLibraryPanel
var _file_system: EditorFileSystem = EditorInterface.get_resource_filesystem()
var _plane_preview: Node3D
var _palette_session_state: AssetPaletteSessionState
# Actual type is EditorDock
var _dock: MarginContainer
var _asset_placer_button: Button
var _toolbar_button: AssetPlacerToolbarButton

var _migration_collection_id = null


func _enable_plugin():
	pass


func _disable_plugin():
	pass


func _enter_tree():
	_initialize_data_layer()
	set_input_event_forwarding_always_enabled()
	_run_migrations()

	_async = AssetPlacerAsync.new()
	_thumbnail_cache_store = ThumbnailCacheStore.new()
	_thumbnail_render_service = ThumbnailRenderService.new()
	_thumbnail_coordinator = ThumbnailGenerationCoordinator.new()
	get_tree().root.add_child(_thumbnail_coordinator)
	_presenter = AssetPlacerPresenter.new()
	AssetPlacerDockPresenter.new()
	_updater = PluginUpdater.new(ADDON_PATH + "/plugin.cfg", "")
	_plane_preview = (
		load("res://addons/asset_placer/ui/plane_preview/plan_preview.tscn").instantiate()
	)
	get_tree().root.add_child(_plane_preview)

	var threaded_physics: bool = ProjectSettings.get_setting_with_override(
		"physics/3d/run_on_separate_thread"
	)
	_asset_placer = AssetPlacer.new(get_undo_redo(), threaded_physics)
	_presenter.instancing_mode_changed.connect(_asset_placer.set_instancing_mode)
	synchronizer = Synchronize.new()
	scene_changed.connect(_handle_scene_changed)
	_init_parent_scene.call_deferred()
	_presenter.asset_selected.connect(start_placement)
	_presenter.asset_deselected.connect(_asset_placer.stop_placement)
	_asset_placer_window = (
		load("res://addons/asset_placer/ui/asset_library_panel.tscn").instantiate()
	)

	# Use new dock class in 4.6+
	if ClassDB.class_exists(&"EditorDock"):
		_dock = ClassDB.instantiate(&"EditorDock")
		_dock.title = "Asset Placer"
		_dock.available_layouts = 6  # Allow bottom and floating modes.
		_dock.default_slot = 8  # Same value as EditorDock.DOCK_SLOT_BOTTOM
		_dock.force_show_icon = true
		_dock.global = false
		_dock.closable = false
		_dock.add_child(_asset_placer_window)
		call("add_dock", _dock)
	else:
		_asset_placer_button = add_control_to_bottom_panel(_asset_placer_window, "Asset Placer")

	_asset_placer_window.visibility_changed.connect(_on_dock_visibility_changed)

	_toolbar_button = AssetPlacerToolbarButton.new()
	_toolbar_button.pressed.connect(_toggle_plugin_active)
	add_control_to_container(CONTAINER_SPATIAL_EDITOR_MENU, _toolbar_button)
	_toolbar_button.visible = current_settings.show_toolbar_button

	_presenter.placement_mode_changed.connect(_asset_placer.set_placement_mode)
	_presenter.parent_changed.connect(_asset_placer.cancel_pending_placement.unbind(1))

	synchronizer.sync_complete.connect(_on_sync_complete)

	self.overlay = (
		load("res://addons/asset_placer/ui/viewport_overlay/viewport_overlay.tscn").instantiate()
	)
	get_editor_interface().get_editor_viewport_3d().add_child(overlay)

	_file_system.resources_reimported.connect(_react_to_reimorted_files)
	if !_file_system.is_scanning():
		synchronizer.sync_all()

	_updater.updater_update_available.connect(_show_update_available)
	_updater.updater_up_to_date.connect(_show_plugin_up_to_date)
	_updater.update_ready.connect(_show_update_available)


func _exit_tree():
	if is_instance_valid(_toolbar_button):
		remove_control_from_container(CONTAINER_SPATIAL_EDITOR_MENU, _toolbar_button)
		_toolbar_button.queue_free()
		_toolbar_button = null
	if ClassDB.class_exists(&"EditorDock"):
		if is_instance_valid(_dock):
			call("remove_dock", _dock)
			_dock.queue_free()
		_dock = null
	else:
		if is_instance_valid(_asset_placer_window):
			remove_control_from_bottom_panel(_asset_placer_window)
	if is_instance_valid(_updater):
		if _updater.updater_up_to_date.is_connected(_show_plugin_up_to_date):
			_updater.updater_up_to_date.disconnect(_show_plugin_up_to_date)
		if _updater.updater_update_available.is_connected(_show_update_available):
			_updater.updater_update_available.disconnect(_show_update_available)
		if _updater.update_ready.is_connected(_show_update_available):
			_updater.update_ready.disconnect(_show_update_available)
	if is_instance_valid(overlay):
		overlay.queue_free()
	if is_instance_valid(_plane_preview):
		_plane_preview.queue_free()

	if _palette_session_state != null:
		_palette_session_state.shutdown()
		_palette_session_state = null

	APEditorSettingsManager.free_settings()
	AssetLibraryManager.free_library()

	if is_instance_valid(settings_repository):
		if settings_repository.settings_changed.is_connected(_react_to_settings_change):
			settings_repository.settings_changed.disconnect(_react_to_settings_change)
	if _file_system.resources_reimported.is_connected(_react_to_reimorted_files):
		_file_system.resources_reimported.disconnect(_react_to_reimorted_files)
	if is_instance_valid(_presenter):
		if _presenter.asset_selected.is_connected(start_placement):
			_presenter.asset_selected.disconnect(start_placement)
		if _presenter.asset_deselected.is_connected(_asset_placer.stop_placement):
			_presenter.asset_deselected.disconnect(_asset_placer.stop_placement)
	if is_instance_valid(_asset_placer_window):
		if _asset_placer_window.visibility_changed.is_connected(_on_dock_visibility_changed):
			_asset_placer_window.visibility_changed.disconnect(_on_dock_visibility_changed)
	if is_instance_valid(_asset_placer):
		_asset_placer.stop_placement()
	if scene_changed.is_connected(_handle_scene_changed):
		scene_changed.disconnect(_handle_scene_changed)
	if is_instance_valid(_asset_placer_window):
		_asset_placer_window.queue_free()

	if (
		is_instance_valid(synchronizer)
		and synchronizer.sync_complete.is_connected(_on_sync_complete)
	):
		synchronizer.sync_complete.disconnect(_on_sync_complete)
	if is_instance_valid(_thumbnail_coordinator):
		_thumbnail_coordinator.queue_free()
		_thumbnail_coordinator = null
	if is_instance_valid(_thumbnail_render_service):
		_thumbnail_render_service.dispose()
	_thumbnail_render_service = null
	_thumbnail_cache_store = null
	if is_instance_valid(_async):
		_async.await_completion()


func _init_parent_scene():
	var current_scene = get_tree().edited_scene_root
	if current_scene and current_scene is Node3D:
		_handle_scene_changed(current_scene)


func _handles(object):
	return object is Node3D


func _handle_scene_changed(scene: Node):
	if scene is Node3D:
		_presenter.select_parent(scene.get_path())
		_presenter.placement_mode = PlacementStrategyResolver.resolve_placement_strategy(scene)
	else:
		_presenter.clear_parent()


func _run_migrations():
	_migration_collection_id = load(
		"res://addons/asset_placer/data/migrations/collection_id_migration.gd"
	)
	_migration_collection_id.new().run()


func _initialize_data_layer():
	settings_repository = AssetPlacerSettingsRepository.new()
	current_settings = settings_repository.get_settings()
	settings_repository.settings_changed.connect(_react_to_settings_change)
	settings_repository.initialize_project_settings(current_settings)

	AssetPlacerOptionsManager.load_options()
	APEditorSettingsManager.load_editor_settings()

	AssetLibraryManager.load_asset_library(current_settings.asset_library_path)
	APEditorSettingsManager.get_editor_settings().get_asset_palette()
	_palette_session_state = AssetPaletteSessionState.new()


func _react_to_settings_change(settings: AssetPlacerSettings):
	self.current_settings = settings
	_asset_placer.set_plugin_settings(settings)
	if is_instance_valid(_toolbar_button):
		_toolbar_button.visible = settings.show_toolbar_button


func _react_to_reimorted_files(_files: PackedStringArray):
	synchronizer.sync_all()


func _on_dock_visibility_changed():
	if not _asset_placer_window.visible:
		_presenter.toggle_transformation_mode(AssetPlacerPresenter.TransformMode.None)
		_deactivate_plugin()


func _ensure_3d_editor_visible() -> void:
	# Reselecting the active 3D tab moves keyboard focus away from the viewport.
	var container := EditorInterface.get_editor_viewport_3d().get_parent() as Control
	if not container or not container.is_visible_in_tree():
		EditorInterface.set_main_screen_editor("3D")


func start_placement(asset: AssetResource):
	_ensure_3d_editor_visible()
	AssetPlacerContextUtil.select_context()
	_asset_placer.start_placement(get_tree().root, asset, _presenter.placement_mode)


func _on_node_transform_mode_ended():
	# Node transform mode ended, no special action needed
	pass


func _handle_in_place_transform():
	if _presenter.is_node_transform_mode():
		_presenter.end_node_transform_mode()
		_asset_placer.stop_placement()
	# Start in-place transform when a Node3D is selected and no placement asset is active.
	elif (
		AssetPlacerContextUtil.is_current_selection_node3d()
		and not _presenter.has_placement_asset_selected()
	):
		var selection = EditorInterface.get_selection()
		var selected_nodes = selection.get_selected_nodes()
		if selected_nodes.size() == 1 and selected_nodes[0] is Node3D:
			_presenter.start_node_transform_mode(selected_nodes[0])
			_asset_placer.start_node_transform(selected_nodes[0], _presenter.placement_mode)
	# If we're in asset placement mode, Tab should also exit it
	elif _presenter.plugin_is_active() and not _presenter.is_node_transform_mode():
		_deactivate_plugin()


func _deactivate_plugin() -> void:
	if _presenter.is_node_transform_mode():
		_presenter.end_node_transform_mode()
	_presenter.clear_selection()
	_presenter.set_active(false)
	_asset_placer.stop_placement()


func _show_asset_placer_dock() -> void:
	if ClassDB.class_exists(&"EditorDock") and is_instance_valid(_dock):
		_dock.call("make_visible")
	else:
		make_bottom_panel_item_visible(_asset_placer_window)


func _toggle_plugin_active() -> void:
	if _presenter.plugin_is_active():
		_deactivate_plugin()
	else:
		_ensure_3d_editor_visible()
		AssetPlacerContextUtil.select_context()
		_presenter.set_active(true)
		_show_asset_placer_dock()


# gdlint: disable=max-returns
func _forward_3d_gui_input(viewport_camera, event):
	# Keys typed during free look belong to the editor's navigation. Free look is
	# either held with RMB or toggled with its shortcut; the editor captures the
	# mouse while it is enabled, which is the only state a plugin can observe.
	if (
		event is InputEventKey
		and (
			Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
			or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		)
	):
		return EditorPlugin.AFTER_GUI_INPUT_PASS

	if current_settings.bindings[AssetPlacerSettings.Bindings.TogglePluginActive].is_pressed(event):
		_toggle_plugin_active()
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.InPlaceTransform].is_pressed(event):
		_handle_in_place_transform()
		return _handled()

	# Only process other inputs when plugin is active
	if not _presenter.plugin_is_active():
		return EditorPlugin.AFTER_GUI_INPUT_PASS

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		return false

	if asset_palette.get_palette_count() > 1:
		var is_pressed = event.is_pressed()
		if current_settings.bindings[AssetPlacerSettings.Bindings.PaletteNext].is_pressed(event):
			if is_pressed:
				_palette_session_state.next_palette()
			return _handled()
		if current_settings.bindings[AssetPlacerSettings.Bindings.PalettePrevious].is_pressed(
			event
		):
			if is_pressed:
				_palette_session_state.previous_palette()
			return _handled()

	if (
		not _presenter.is_node_transform_mode()
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and not event.ctrl_pressed
		and not event.meta_pressed
		and not event.alt_pressed
	):
		var slot := _palette_slot_from_key(event as InputEventKey)
		if slot >= 0:
			var asset: AssetResource = _palette_session_state.get_asset_at_slot(slot)
			if asset != null and asset.has_resource():
				_presenter.toggle_asset(asset)
				return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.Rotate].is_pressed(event):
		_presenter.toggle_transformation_mode(AssetPlacerPresenter.TransformMode.Rotate)
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.Scale].is_pressed(event):
		_presenter.toggle_transformation_mode(AssetPlacerPresenter.TransformMode.Scale)
		return _handled()
	if current_settings.bindings[AssetPlacerSettings.Bindings.Translate].is_pressed(event):
		_presenter.toggle_transformation_mode(AssetPlacerPresenter.TransformMode.Move)
		return _handled()
	if current_settings.bindings[AssetPlacerSettings.Bindings.GridSnapping].is_pressed(event):
		_presenter.toggle_grid_snapping()
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.BrushDensityIncrease].is_pressed(
		event
	):
		_presenter.increase_brush_density(0.1)
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.BrushSizeIncrease].is_pressed(event):
		_presenter.increase_brush_size(0.1)
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.BrushDensityDecrease].is_pressed(
		event
	):
		_presenter.increase_brush_density(-0.1)
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.BrushSizeDecrease].is_pressed(event):
		_presenter.increase_brush_size(-0.1)
		return _handled()

	if current_settings.binding_positive_transform.is_pressed(event):
		var axis := _presenter.preview_transform_axis
		if _asset_placer.transform_preview(_presenter.transform_mode, axis, 1):
			return _handled()

	elif current_settings.binding_negative_transform.is_pressed(event):
		var axis := _presenter.preview_transform_axis
		if _asset_placer.transform_preview(_presenter.transform_mode, axis, -1):
			return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.ToggleAxisX].is_pressed(event):
		_presenter.toggle_axis(Vector3.RIGHT)
		return _handled()
	if current_settings.bindings[AssetPlacerSettings.Bindings.ToggleAxisY].is_pressed(event):
		_presenter.toggle_axis(Vector3.UP)
		return _handled()
	if current_settings.bindings[AssetPlacerSettings.Bindings.ToggleAxisZ].is_pressed(event):
		_presenter.toggle_axis(Vector3.BACK)
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.ToggleInstancingMode].is_pressed(
		event
	):
		_presenter.cycle_instancing_mode()
		return _handled()

	if current_settings.bindings[AssetPlacerSettings.Bindings.TogglePlaneMode].is_pressed(event):
		_presenter.cycle_placement_mode()
		return _handled()

	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_ESCAPE:
			_presenter.cancel()
			return _handled()

	if event is InputEventMouse and _handle_placement_mouse_event(viewport_camera, event):
		return _handled()

	return EditorPlugin.AFTER_GUI_INPUT_PASS


func _handle_placement_mouse_event(camera: Camera3D, event: InputEventMouse) -> bool:
	var action := AssetPlacer.PlacementAction.PREVIEW
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0:
			action = AssetPlacer.PlacementAction.DRAG
	elif (
		event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	):
		action = AssetPlacer.PlacementAction.PLACE
	else:
		return false

	var result := _asset_placer.request_placement(camera, event.position, action)
	# Consume eligible events even when the surface query is deferred.
	return (
		result != AssetPlacementStrategy.ActionResult.SKIPPED
		and (action != AssetPlacer.PlacementAction.PREVIEW or event.button_mask == 0)
	)


func _show_plugin_up_to_date():
	if ClassDB.class_exists(&"EditorDock"):
		_dock.icon_name = &""
	else:
		_asset_placer_button.icon = null


func _show_update_available(_update: PluginUpdate):
	if ClassDB.class_exists(&"EditorDock"):
		_dock.icon_name = &"MoveUp"
	else:
		_asset_placer_button.icon = EditorIconTexture2D.new("MoveUp")
		_asset_placer_button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _palette_slot_from_key(event: InputEventKey) -> int:
	match event.keycode:
		KEY_1, KEY_KP_1:
			return 0
		KEY_2, KEY_KP_2:
			return 1
		KEY_3, KEY_KP_3:
			return 2
		KEY_4, KEY_KP_4:
			return 3
		KEY_5, KEY_KP_5:
			return 4
		KEY_6, KEY_KP_6:
			return 5
		KEY_7, KEY_KP_7:
			return 6
		KEY_8, KEY_KP_8:
			return 7
		KEY_9, KEY_KP_9:
			return 8
		KEY_0, KEY_KP_0:
			return 9
		_:
			return -1


func _handled():
	get_viewport().set_input_as_handled()
	return EditorPlugin.AFTER_GUI_INPUT_STOP


func _on_sync_complete(added, removed, scanned):
	var message := (
		"Asset Placer Sync complete\nAdded: %d Removed: %d Scanned total: %d"
		% [added, removed, scanned]
	)
	EditorToasterCompat.toast(message)
