extends Resource
class_name ItemData

@export_custom(PROPERTY_HINT_NONE, "TrackedId") var id: String:
	set(value):
		id = value
		emit_changed()
		notify_property_list_changed()
		print("id changed %s" % value)
# Testing

@export var update_string: String
