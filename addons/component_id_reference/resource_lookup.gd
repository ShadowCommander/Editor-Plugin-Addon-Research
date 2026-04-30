@tool
extends Node

## Dictionary[ResourceClass, Dictionary[ResourceName, Resource]]
var resource_type_lookup: Dictionary[String, Dictionary] = {}

func _ready() -> void:
	_populate_lookup_table()

func _populate_lookup_table() -> void:
	var resources := _parse_items("res://", func(resource): return resource is ItemData, ".tres")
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
	print(resource_type_lookup)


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
	return true


#region Public

func get_types() -> Array[String]:
	return resource_type_lookup.keys()

## Dictionary[String, Resource]
func get_ids(id: StringName) -> Dictionary:
	return resource_type_lookup.get(id)

#endregion

#region Helpers

var dir_ignore: Array[String] = [".godot/", ".git/"]

func _parse_items(dir: String = "res://", compare: Callable = func(resource): return true, file_extension: String = "") -> Array[Resource]:
	var resources: Array[Resource] = []
	
	for file in ResourceLoader.list_directory(dir):
		if dir_ignore.has(file):
			continue
		print(dir + file)
		
		# Recursive directory search
		if file.ends_with("/"):
			_parse_items(dir + file)
			continue
		
		# Match file extension
		if not file.ends_with(file_extension):
			continue
		var resource = ResourceLoader.load(dir + file)
		if not compare.call(resource):
			continue
		
		resources.append(resource)
	return resources

#endregion
