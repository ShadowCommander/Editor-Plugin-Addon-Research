@tool
extends Node
class_name ResourceRegistryScript

const AUTO_ID: StringName = "AutoResourceId"

## Dictionary[ResourceClass, Dictionary[ResourceName, Resource]]
@export var resource_type_lookup: Dictionary[String, Dictionary] = {}

func _ready() -> void:
	_populate_lookup_table()

func _populate_lookup_table() -> void:
	var resources := FileParser.parse_items("res://", func(resource): return resource is Resource, ".tres")
	resource_type_lookup.clear()
	for resource: Resource in resources:
		var properties = resource.get_property_list().filter(func (prop):
			if prop.hint_string == AUTO_ID:
				return prop
		)
		if properties.size() == 0:
			continue
		var id = resource.get(properties[0].name)
		if id == null:
			continue
		var resource_script := resource.get_script()
		if resource_script == null:
			continue
		var type: StringName = resource_script.get_global_name()
		if type == null or type == "":
			push_warning("Tried to parse a resource instanced from a script without a class_name %s" % [resource])
			continue
		
		var id_lookup: Dictionary = resource_type_lookup.get_or_add(str(type), {})
		if id_lookup.has(id):
			push_warning("ID overlap between %s and just modified %s" % [id_lookup.get(resource.id), resource])
			continue
		id_lookup[id] = resource

## Returns whether value should be accepted. False the value should be reverted.
func change_id(object: Object, old_value: String, current_value: String) -> bool:
	if old_value == current_value:
		return true
	
	var type = object.get_script().get_global_name()
	if type == null or type == "":
		push_warning("Tried to set id (%s) on resource instanced from a script without a class_name %s" % [current_value, object])
		return true
	
	var id_lookup: Dictionary = resource_type_lookup.get_or_add(str(type), {})
	if id_lookup.has(current_value):
		push_warning("ID overlap between %s and just modified %s" % [id_lookup.get(current_value), object])
		return false
	
	id_lookup[current_value] = object
	
	# Erase old value if it wasn't a duplicate id.
	var old_lookup := id_lookup.get(old_value)
	if old_lookup != null and old_lookup == object:
		id_lookup.erase(old_value)
		_replace_in_scenes(type, old_value, current_value)
	return true


#region Rename all values in scenes

func _replace_in_scenes(resource_name: String, old_value: String, new_value: String) -> void:
	var objects := FileParser.parse_items_with_files("res://", func(resource): return resource is PackedScene, ".tscn")
	var replaced_count: int = 0
	for path in objects:
		var scene: PackedScene = objects[path]
		var replaced_num = _replace_in_scene(resource_name, path, scene, old_value, new_value)
		replaced_count += replaced_num
		
		if replaced_num > 0:
			_refresh_editor(path)
	
	# Refresh editor filesystem so changes appear immediately
	EditorInterface.get_resource_filesystem().scan()

func _refresh_editor(open_scene_path: String) -> void:
	if open_scene_path.is_empty():
		return
	var open_scenes = EditorInterface.get_open_scenes()
	if not open_scenes.has(open_scene_path):
		return
	# Cache edited_object so that inspector refocuses resource after reloading scenes
	# This is a hack because reload_scene_from_path changes the Inspector to the reloaded scene.
	var edited_object = EditorInterface.get_inspector().get_edited_object()
	
	EditorInterface.reload_scene_from_path.call_deferred(open_scene_path)
	
	# Continue hack and reset inspector to edited object
	await get_tree().create_timer(0.001).timeout
	EditorInterface.get_inspector().edit.call_deferred(edited_object)

var substring_replace: bool = false

func _replace_in_scene(resource_name: String, scene_path: String, packed: PackedScene, old_value: String, new_value: String) -> int:
	var instance := packed.instantiate()
	if not instance:
		push_warning("Failed to instantiate: ", scene_path)
		return 0
	
	var count := _replace_in_node(resource_name, instance, old_value, new_value)
	
	if count == 0:
		instance.queue_free()
		return 0
	
	# Repack and save
	var new_packed := PackedScene.new()
	if new_packed.pack(instance) != OK:
		push_warning("Failed to pack scene: ", scene_path)
		instance.queue_free()
		return 0
	
	if ResourceSaver.save(new_packed, scene_path) != OK:
		push_warning("Failed to save scene: ", scene_path)
	else:
		print("Updated %d properties in: %s" % [count, scene_path])
	
	instance.queue_free()
	return count

func _replace_in_node(resource_name: String, node: Node, old_value: String, new_value: String, count: int = 0) -> int:
	if not node:
		return count
	
	# Process exported string properties
	for prop in node.get_property_list():
		if prop.hint_string != resource_name or\
				not (prop.usage & PROPERTY_USAGE_EDITOR) or\
				prop.type != TYPE_STRING and prop.type != TYPE_STRING_NAME:
			continue
		
		var current := node.get(prop.name) as String
		if current.is_empty():
			continue
		
		var new_str := current
		var should_replace := false
		
		if substring_replace:
			if current.contains(old_value):
				new_str = current.replace(old_value, new_value)
				should_replace = true
		elif current == old_value:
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
func get_ids(id: StringName) -> Variant:
	return resource_type_lookup.get(id)

#endregion
