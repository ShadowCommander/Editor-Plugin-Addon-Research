@tool
extends EditorPlugin

var plugin

#region Plugin

func _enable_plugin() -> void:
	# Add autoloads here.
	add_autoload_singleton("ResourceLookup", "res://addons/component_id_reference/resource_lookup.gd")

func _disable_plugin() -> void:
	# Remove autoloads here.
	remove_autoload_singleton("ResourceLookup")

#endregion

func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	plugin = preload("res://addons/component_id_reference/editor_inspector_plugin.gd").new()
	add_inspector_plugin(plugin)
	var filesystem := EditorInterface.get_resource_filesystem()
	filesystem.filesystem_changed.connect(_on_filesystem_changed)
	ResourceLoader.property_list_changed.connect(_on_property_list_changed)
	print("ComponentIDReference plugin loaded")


func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	remove_inspector_plugin(plugin)
	var filesystem := EditorInterface.get_resource_filesystem()
	filesystem.filesystem_changed.disconnect(_on_filesystem_changed)
	ResourceLoader.property_list_changed.disconnect(_on_property_list_changed)

func _on_property_list_changed() -> void:
	print("Property list changed")


func _on_filesystem_changed() -> void:
	print("Filesystem changed")
	# _parse_items()
	pass

func _parse_items(dir: String = "res://", compare: Callable = func(resource): return true, file_extension: String = "") -> Array[Resource]:
	var resources: Array[Resource] = []
	
	for file in ResourceLoader.list_directory(dir):
		if file == ".godot/":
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
	EditorFileSystemDirectory
	EditorFileSystem
	#print(resources)
	return resources
