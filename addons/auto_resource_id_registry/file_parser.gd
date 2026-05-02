@tool
extends Node
class_name FileParser

static var dir_ignore: Array[String] = [".godot/", ".git/"]

static func parse_items_with_files(dir: String = "res://", compare: Callable = func(resource): return true, file_extension: String = "") -> Dictionary:
	var resources: Dictionary = {}
	
	for file in ResourceLoader.list_directory(dir):
		if dir_ignore.has(file):
			continue
		var full_path := dir.path_join(file)
		#print("%s %s" % [file, full_path])
		
		# Recursive directory search
		if file.ends_with("/"):
			resources.merge(parse_items_with_files(full_path, compare, file_extension))
			continue
		
		# Match file extension
		if not file.ends_with(file_extension):
			continue
		var resource = ResourceLoader.load(full_path)
		if not compare.call(resource):
			continue
		
		resources[full_path] = resource
	return resources

static func parse_items(dir: String = "res://", compare: Callable = func(resource): return true, file_extension: String = "") -> Array:
	return parse_items_with_files(dir, compare, file_extension).values()
