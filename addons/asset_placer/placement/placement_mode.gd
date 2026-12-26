class_name GapPlacementMode
extends RefCounted


func create_strategy(_preview: Node3D) -> AssetPlacementStrategy:
	push_error("Placement mode must implement create_strategy")
	return null


class SurfacePlacement:
	extends GapPlacementMode

	func create_strategy(preview: Node3D) -> AssetPlacementStrategy:
		return SurfaceAssetPlacementStrategy.from_preview(preview)


class PlanePlacement:
	extends GapPlacementMode
	var plane_options: PlaneOptions

	func _init(options: PlaneOptions = PlaneOptions.new(Vector3.UP, Vector3.ZERO)):
		self.plane_options = options

	func create_strategy(_preview: Node3D) -> AssetPlacementStrategy:
		return PlanePlacementStrategy.new(plane_options)


class Terrain3DPlacement:
	extends GapPlacementMode
	var _terrain_3d_node_path: NodePath

	func _init(path: NodePath):
		self._terrain_3d_node_path = path

	func create_strategy(_preview: Node3D) -> AssetPlacementStrategy:
		return Terrain3DAssetPlacementStrategy.new(get_terrain_3d_node())

	func get_terrain_3d_node() -> Node3D:
		var root = EditorInterface.get_edited_scene_root()
		if root and not _terrain_3d_node_path.is_empty():
			return root.get_node_or_null(_terrain_3d_node_path) as Node3D
		return null
