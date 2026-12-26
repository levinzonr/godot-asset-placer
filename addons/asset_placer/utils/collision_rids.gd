class_name CollisionRids
extends RefCounted


static func collect(node: Node) -> Array[RID]:
	var rids: Array[RID] = []
	if node != null:
		_collect(node, rids)
	return rids


static func _collect(node: Node, rids: Array[RID]) -> void:
	if node is CollisionObject3D:
		rids.append(node.get_rid())
	for child in node.get_children():
		_collect(child, rids)
