class_name NarrativeCopy
extends RefCounted

const UI_FONT_PATH: String = "res://assets/fonts/Silkscreen-Regular.ttf"
const MAX_LENGTH: int = 180


static func copy_fields(resource: Resource) -> Dictionary[String, String]:
	var fields: Dictionary[String, String] = {}
	for property: Dictionary in resource.get_property_list():
		var is_script_string: bool = (
			property["type"] == TYPE_STRING
			and int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0
		)
		if is_script_string:
			fields[property["name"]] = resource.get(property["name"])
	return fields


static func problems(resource: Resource, font: Font) -> PackedStringArray:
	var found: PackedStringArray = []
	var fields: Dictionary[String, String] = copy_fields(resource)
	for field: String in fields:
		var text: String = fields[field]
		if text.strip_edges().is_empty():
			found.append("empty copy field '%s'" % field)
		if text.length() > MAX_LENGTH:
			found.append("'%s' is over %d characters" % [field, MAX_LENGTH])
		for index: int in text.length():
			var code: int = text.unicode_at(index)
			if code != 10 and not font.has_char(code):
				found.append("'%s' uses U+%04X, which the UI font lacks" % [field, code])
	return found
