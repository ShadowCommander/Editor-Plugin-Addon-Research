@tool
extends EditorPlugin

var resource_plugin
var node_plugin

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
	resource_plugin = preload("res://addons/component_id_reference/resource_inspector_plugin.gd").new()
	add_inspector_plugin(resource_plugin)
	
	node_plugin = preload("res://addons/component_id_reference/node_inspector_plugin.gd").new()
	add_inspector_plugin(node_plugin)
	print("ComponentIDReference plugin loaded")
	
	resource_saved.connect(_on_resource_saved)


func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	remove_inspector_plugin(resource_plugin)
	remove_inspector_plugin(node_plugin)

func _on_resource_saved(resource: Resource) -> void:
	print("_on_resource_saved")
