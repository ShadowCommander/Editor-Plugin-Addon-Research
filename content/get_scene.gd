extends Node

func _ready() -> void:
	var files = FileParser.parse_items("res://", func(resource): return resource is PackedScene)
	for file in files:
		print(file)
