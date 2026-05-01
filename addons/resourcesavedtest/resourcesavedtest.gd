@tool
extends EditorPlugin


func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass

func _enter_tree() -> void:
	resource_saved.connect(_on_resource_saved)

func _exit_tree() -> void:
	if resource_saved.is_connected(_on_resource_saved):
		resource_saved.disconnect(_on_resource_saved)

func _on_resource_saved(resource: Resource) -> void:
	print("Resource saved: ", resource.resource_path if resource else "null")
	# Your logic here (e.g., regenerate something, update caches, etc.)
