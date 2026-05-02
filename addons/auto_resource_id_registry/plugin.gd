@tool
extends EditorPlugin

var resource_plugin
var node_plugin

#region Plugin

func _enable_plugin() -> void:
	# Add autoloads here.
	add_autoload_singleton("ResourceRegistry", "res://addons/auto_resource_id_registry/resource_registry.tscn")

func _disable_plugin() -> void:
	# Remove autoloads here.
	remove_autoload_singleton("ResourceRegistry")

#endregion

func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	resource_plugin = preload("res://addons/auto_resource_id_registry/tracked_id/resource_inspector_plugin.gd").new()
	add_inspector_plugin(resource_plugin)
	
	node_plugin = preload("res://addons/auto_resource_id_registry/id_dropdown/node_inspector_plugin.gd").new()
	add_inspector_plugin(node_plugin)


func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	remove_inspector_plugin(resource_plugin)
	remove_inspector_plugin(node_plugin)
