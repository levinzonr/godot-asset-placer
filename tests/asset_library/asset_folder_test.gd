extends GdUnitTestSuite


func test_extension_filter_applies_alongside_collection_rule() -> void:
	var folder := AssetFolder.new("res://models")
	var collection_rule := AddToCollectionRule.new()
	collection_rule.collection_id = 1
	folder.add_rule(collection_rule)

	var name_rule := FilterByNameRule.new()
	name_rule.pattern = ".TSCN"
	folder.add_rule(name_rule)

	var scene := AssetResource.new("uid://scene", "tree.tscn", [], folder.path)
	var model := AssetResource.new("uid://model", "tree.gltf", [], folder.path)
	assert_bool(folder.name_passes_filters(scene.name)).is_true()
	assert_bool(folder.name_passes_filters(model.name)).is_false()
	assert_bool(folder.has_asset(scene)).is_true()
	assert_bool(folder.has_asset(model)).is_false()


func test_collection_rule_by_itself_allows_all_filenames() -> void:
	var folder := AssetFolder.new()
	folder.add_rule(AddToCollectionRule.new())

	assert_bool(folder.name_passes_filters("tree.tscn")).is_true()
	assert_bool(folder.name_passes_filters("tree.gltf")).is_true()


func test_filename_can_match_any_of_multiple_name_filters() -> void:
	var folder := AssetFolder.new()
	for pattern in [".tscn", "rock"]:
		var rule := FilterByNameRule.new()
		rule.pattern = pattern
		folder.add_rule(rule)

	assert_bool(folder.name_passes_filters("tree.tscn")).is_true()
	assert_bool(folder.name_passes_filters("rock.gltf")).is_true()
	assert_bool(folder.name_passes_filters("tree.gltf")).is_false()
