extends EditorInspectorPlugin

const TrackedIdResourceDropdown = preload("res://addons/auto_resource_id_registry/id_dropdown/component_dropdown_editor.gd")


func _can_handle(object):
	return object is Node or object is Resource


func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	for resource_name in ResourceRegistry.get_types():
		if hint_string != resource_name:
			continue
		add_property_editor(name, TrackedIdResourceDropdown.new(resource_name))
		return true
	return false
