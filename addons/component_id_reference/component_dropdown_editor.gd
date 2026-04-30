extends EditorProperty

# The main control for editing the property.
var property_control = OptionButton.new()
# An internal value of the property.
var current_value: StringName
# A guard against internal changes when the property is updated.
var updating_lock = false


func _init():
	# Add the control as a direct child of EditorProperty node.
	add_child(property_control)
	#set_bottom_editor(property_control)
	# Make sure the control is able to retain the focus.
	add_focusable(property_control)
	# Setup the initial state and connect to the signal to track changes.
	refresh_control_text()
	property_control.add_item("InputComponent")
	property_control.add_item("OutputComponent")
	property_control.add_item("HealthComponent")
	property_control.item_selected.connect(_on_item_selected)
	print("Component ID OptionButton added")

func _on_item_selected(index: int):
	# Ignore the signal if the property is currently being updated.
	if (updating_lock):
		return

	# Generate a new random integer between 0 and 99.
	current_value = property_control.get_item_text(index)
	refresh_control_text()
	emit_changed(get_edited_property(), current_value)


func _update_property():
	# Read the current value from the property.
	var new_value = get_edited_object()[get_edited_property()]
	if (new_value == current_value):
		return

	# Update the control with the new value.
	updating_lock = true
	current_value = new_value
	refresh_control_text()
	updating_lock = false

func refresh_control_text():
	property_control.text = current_value
