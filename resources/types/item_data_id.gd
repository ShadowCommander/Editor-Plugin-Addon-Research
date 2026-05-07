extends Resource
class_name ItemData

@export_custom(PROPERTY_HINT_NONE, ResourceRegistry.AUTO_ID) var id: String:
	set(value):
		id = value
		emit_changed()
		notify_property_list_changed()
		print("id changed %s" % value)

@export var update_string: String
