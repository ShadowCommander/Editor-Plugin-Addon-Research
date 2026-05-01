@tool
extends Node

## Dictionary[ResourceClass, Dictionary[ResourceName, Resource]]
var resource_type_lookup: Dictionary[String, Dictionary] = {}

func _ready() -> void:
	_populate_lookup_table()

func _populate_lookup_table() -> void:
	var resources := FileParser.parse_items("res://", func(resource): return resource is ItemData, ".tres")
	resource_type_lookup.clear()
	for resource in resources:
		var type = resource.get_script().get_global_name()
		if type == null or type == "":
			push_warning("Tried to parse a resource instanced from a script without a class_name %s" % [resource])
			continue
		
		var id_lookup: Dictionary = resource_type_lookup.get_or_add(str(type), {})
		if id_lookup.has(resource.id):
			push_warning("ID overlap between %s and just modified %s" % [id_lookup.get(resource.id), resource])
			continue
			
		id_lookup[resource.id] = resource
		(resource as Resource).changed.connect(_on_resource_changed)
	print(resource_type_lookup)

func _on_resource_changed() -> void:
	print("_on_resource_changed")

## Returns whether value should be accepted. False the value should be reverted.
func change_id(object: Object, old_value: String, current_value: String) -> bool:
	if old_value == current_value:
		return true
	
	var type = object.get_script().get_global_name()
	if type == null or type == "":
		push_warning("Tried to set id (%s) on resource instanced from a script without a class_name %s" % [current_value, object])
		return true
	
	print("change_id. type: %s" % [type])
	
	var id_lookup: Dictionary = resource_type_lookup.get_or_add(str(type), {})
	print("change_id. id_lookup: %s" % id_lookup)
	if id_lookup.has(current_value):
		push_warning("ID overlap between %s and just modified %s" % [id_lookup.get(current_value), object])
		return false
	
	if id_lookup.has(old_value):
		id_lookup.erase(old_value)
	id_lookup[current_value] = object
	print("change_id %s, resource_type_lookup: %s" % [type, resource_type_lookup])
	
	_replace_in_scenes(type, old_value, current_value)
	return true

func _refresh_editor(open_scene_path: String) -> void:
	#EditorInterface.reload_scene_from_path.call_deferred(open_scene_path)
	return
	var ei = EditorInterface
	
	# 1. Always scan the filesystem first
	ei.get_resource_filesystem().scan()
	
	# Small delay to let the filesystem scan start
	await get_tree().create_timer(0.1).timeout
	
	# 2. If the scene we modified is currently open, reload it properly
	if not open_scene_path.is_empty():  # or check specifically
		var current_tab = ei.get_current_scene()
		if current_tab:
			# This is the most reliable way when the scene is open
			ei.reload_current_scene()   # or use the shortcut equivalent
			print("Reloaded currently open scene: ", open_scene_path)
	
	# 3. Force inspector refresh
	var inspector = ei.get_inspector()
	if inspector:
		inspector.refresh()
	
	# 4. Extra safety: notify the edited object
	var inspected = ei.get_inspected_object()
	if inspected:
		inspected.notify_property_list_changed()

#region Rename all values in scenes

func _replace_in_scenes(resource_name: String, old_value: String, new_value: String) -> void:
	var objects := FileParser.parse_items_with_files("res://", func(resource): return resource is PackedScene, ".tscn")
	var replaced_count: int = 0
	for path in objects:
		var scene: PackedScene = objects[path]
		print(path)
		replaced_count += _replace_in_scene(resource_name, path, scene, old_value, new_value)
		
		_refresh_editor(path)
	print("Replaced %s values" % replaced_count)
	# Refresh editor filesystem so changes appear immediately
	EditorInterface.get_resource_filesystem().scan()

var substring_replace: bool = false

func _replace_in_scene(resource_name: String, scene_path: String, packed: PackedScene, old_value: String, new_value: String) -> int:
	var instance := packed.instantiate()
	if not instance:
		print("Failed to instantiate: ", scene_path)
		return 0
	
	var count := _replace_in_node(resource_name, instance, old_value, new_value)
	
	if count == 0:
		instance.queue_free()
		return 0  # No changes → skip saving
	
	# Repack and save
	var new_packed := PackedScene.new()
	if new_packed.pack(instance) != OK:
		print("Failed to pack scene: ", scene_path)
		instance.queue_free()
		return 0
	
	if ResourceSaver.save(new_packed, scene_path) != OK:
		print("Failed to save scene: ", scene_path)
	else:
		print("✓ Updated %d properties in: %s" % [count, scene_path])
	
	instance.queue_free()
	return count

func _replace_in_node(resource_name: String, node: Node, old_value: String, new_value: String, count: int = 0) -> int:
	if not node:
		return count
	
	# Process exported string properties
	for prop in node.get_property_list():
		if prop.hint_string != resource_name:
			continue
		print("_replace_in_node %s" % [prop])
		print("_replace_in_node usage: %s" % [prop.usage])
		if not (prop.usage & PROPERTY_USAGE_EDITOR):
			continue
		print("_replace_in_node passed usage")
		print("prop_type: %s %s" % [type_string(prop.type), type_string(TYPE_STRING)])
		if prop.type != TYPE_STRING and prop.type != TYPE_STRING_NAME:
			continue
		print("%s has hint_string %s" % [node, resource_name])
		
		var current := node.get(prop.name) as String
		if current.is_empty():
			continue  # Guard: skip empty strings
		
		var new_str := current
		var should_replace := false
		
		if substring_replace:
			if current.contains(old_value):
				new_str = current.replace(old_value, new_value)
				should_replace = true
		else:
			if current == old_value:
				new_str = new_value
				should_replace = true
		
		if should_replace:
			node.set(prop.name, new_str)
			print("  Replaced in %s (%s) | Property: %s" % [node.name, node.get_class(), prop.name])
			count += 1
	
	# Recurse into children
	for child in node.get_children():
		count = _replace_in_node(resource_name, child, old_value, new_value, count)
	
	return count

#endregion

#region Public

func get_types() -> Array[String]:
	return resource_type_lookup.keys()

## Dictionary[String, Resource]
func get_ids(id: StringName) -> Dictionary:
	return resource_type_lookup.get(id)

#endregion
