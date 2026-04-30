extends EditorProperty

# The main control for editing the property.
var property_control: LineEdit = LineEdit.new()
# An internal value of the property.
var current_value: String = ""
# An internal value of the property before editing.
var old_value: String = ""
# A guard against internal changes when the property is updated.
var updating = false

func _init():
	add_child(property_control)
	add_focusable(property_control)
	
	property_control.text_submitted.connect(_on_text_submitted)
	property_control.focus_exited.connect(_on_focus_exited)
	property_control.text_changed.connect(_on_text_changed)

	print("Tracked ID init")

#region Update property

func _update_property():
	# Read the current value from the property.
	var new_value = get_edited_object()[get_edited_property()]
	#print("new_value: %s, current_value: %s" % [new_value, current_value])
	if (new_value == current_value):
		return

	# Update the control with the new value.
	updating = true
	current_value = new_value
	old_value = new_value
	refresh_control_text()
	#print("_update_property")
	updating = false

func refresh_control_text():
	property_control.text = current_value

#endregion

func _on_text_submitted(new_text: String) -> void:
	print("_on_text_submitted %s" % new_text)
	_update_tracked_property()
	
func _on_text_changed(new_text: String) -> void:
	print("_on_text_changed")
	current_value = new_text
	emit_changed(get_edited_property(), current_value)

func _on_focus_exited() -> void:
	print("_on_focus_exited %s")
	_update_tracked_property()

func _update_tracked_property() -> void:
	print("Updating tracked property. object: %s, old_value: %s, current_value: %s" % [get_edited_object(), old_value, current_value])
	if not ResourceLookup.id_changed(get_edited_object(), old_value, current_value):
		current_value = old_value
	old_value = current_value
