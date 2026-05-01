extends Resource
class_name TrackedResource

@export var id: String:
	set(value):
		id = value
		_update_lookup_tables()

func _update_lookup_tables() -> void:
	pass
