extends EditorInspectorPlugin

var RandomIntEditor = preload("res://addons/component_id_reference/component_dropdown_editor.gd")
const TrackedIdChanged = preload("res://addons/component_id_reference/tracked_id_changed.gd")


func _can_handle(object):
	# We support all objects in this example.
	return object is Resource


func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	# [Control:<Control#1638563647422>, 24, "comp", 34, "Component", 6, false]

	#print([object, [type, type_string(type)], name, hint_type, hint_string, usage_flags, wide])
	
	if hint_string == "ItemId":
		print("ItemId found! %s" % object)
		add_property_editor(name, RandomIntEditor.new())
		return true
	
	if hint_string == "TrackedId":
		add_property_editor(name, TrackedIdChanged.new(), true)
		return true
	
	return false
