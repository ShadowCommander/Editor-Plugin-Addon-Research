extends EditorInspectorPlugin

const TrackedIdChanged = preload("res://addons/auto_resource_id_registry/tracked_id/tracked_id_changed.gd")


func _can_handle(object):
	return object is Resource


func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if hint_string == ResourceRegistryScript.AUTO_ID:
		add_property_editor(name, TrackedIdChanged.new(), true)
		return true
	return false
