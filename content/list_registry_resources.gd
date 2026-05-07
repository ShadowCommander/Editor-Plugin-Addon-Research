extends VBoxContainer

func _ready() -> void:
	for type_id in ResourceRegistry.resource_type_lookup:
		var id_lookup := ResourceRegistry.resource_type_lookup[type_id]
		var vbox := VBoxContainer.new()
		add_child(vbox)
		var type_label := Label.new()
		type_label.text = type_id
		type_label.add_theme_font_size_override("font_size", 20)
		vbox.add_child(type_label)
		
		for id in id_lookup:
			var resource: Resource = id_lookup[id]
			var label := Label.new()
			label.text = "%s - %s" % [id, resource]
			vbox.add_child(label)
