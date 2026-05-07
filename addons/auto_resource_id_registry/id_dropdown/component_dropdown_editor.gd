extends EditorProperty

# The main control for editing the property.
var property_control = OptionButton.new()
# An internal value of the property.
var current_value: StringName
# A guard against internal changes when the property is updated.
var updating_lock = false

var property_indicies: Array[String] = []


func _init(id: StringName):
	# Add the control as a direct child of EditorProperty node.
	add_child(property_control)
	#set_bottom_editor(property_control)
	# Make sure the control is able to retain the focus.
	add_focusable(property_control)
	# Setup the initial state and connect to the signal to track changes.
	property_indicies.clear()
	for item in ResourceRegistry.get_ids(id):
		property_control.add_item(item)
		property_indicies.append(item)
	property_control.item_selected.connect(_on_item_selected)
	print("Component ID OptionButton added")


func _on_item_selected(index: int):
	if (updating_lock):
		return

	current_value = property_control.get_item_text(index)
	emit_changed(get_edited_property(), current_value)


func _update_property():
	# Read the current value from the property.
	var new_value = get_edited_object()[get_edited_property()]
	if (new_value == current_value):
		return

	# Update the control with the new value.
	updating_lock = true
	current_value = new_value
	property_control.select(property_indicies.find(current_value))
	updating_lock = false
