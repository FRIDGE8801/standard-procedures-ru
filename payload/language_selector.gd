extends Node

const PREF = "user://sp_ru_language.cfg"
var selection := "ru"
var pending := false
var boot_font: Font
var boot_font_is_custom := false
var settings_panel: Control
const BOOT_FONT = "res://assets/theme/fonts/Graph-35-pix.ttf"

func _ready():
	var config := ConfigFile.new()
	if config.load(PREF) == OK:
		selection = str(config.get_value("language", "locale", "ru"))
	if selection not in ["ru", "en"]:
		selection = "ru"
	TranslationServer.set_locale(selection)
	var custom := FontFile.new()
	var custom_path: String = str(get_script().resource_path).get_base_dir().path_join("ZelTerminalMono-Regular.ttf")
	if FileAccess.file_exists(custom_path) and custom.load_dynamic_font(custom_path) == OK:
		boot_font = custom
		boot_font_is_custom = true
	elif ResourceLoader.exists(BOOT_FONT):
		boot_font = load(BOOT_FONT) as Font
	get_tree().node_added.connect(_on_node_added)
	_queue_scan()

func _on_node_added(n: Node):
	if n is Label or n is RichTextLabel:
		call_deferred("_maybe_apply_intro_font", n)
	if n is Label and n.name == "Label":
		_queue_scan()

func _queue_scan():
	if pending:
		return
	pending = true
	call_deferred("_scan")

func _scan():
	pending = false
	if boot_font != null:
		for intro in get_tree().root.find_children("*", "Label", true, false):
			_maybe_apply_intro_font(intro)
		for intro in get_tree().root.find_children("*", "RichTextLabel", true, false):
			_maybe_apply_intro_font(intro)
	for node in get_tree().root.find_children("*", "Label", true, false):
		if not is_instance_valid(node) or node.text != "GAMEPLAY" or not str(node.get_path()).ends_with("/base_panel/HBoxContainer2/gameplay/vbox/Label"):
			continue
		var container := node.get_parent()
		if not container is BoxContainer:
			continue
		var panel := container.get_parent().get_parent() as Control
		if panel != null:
			_wire_settings(panel)
		if container.get_node_or_null("SP_LanguageRow") != null:
			continue
		_add_row(container, node)

func _add_row(container: Node, heading: Label):
	var row := HBoxContainer.new()
	row.name = "SP_LanguageRow"
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var label := Label.new()
	label.name = "LanguageLabel"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = "Язык" if selection == "ru" else "Language"
	var options := OptionButton.new()
	options.name = "LanguageOptions"
	options.add_item("Русский", 0)
	options.add_item("English", 1)
	options.select(0 if selection == "ru" else 1)
	var example := container.get_node_or_null("../../video/vbox/graphics_optionbutton") as OptionButton
	if example != null:
		options.theme = example.theme
		options.theme_type_variation = example.theme_type_variation
		for prop in example.get_property_list():
			var key := str(prop.name)
			if key.begins_with("theme_override_") and example.get(key) != null:
				options.set(key, example.get(key))
	row.add_child(label)
	row.add_child(options)
	container.add_child(row)
	container.move_child(row, heading.get_index() + 1)
	options.item_selected.connect(_language_changed.bind(label))

func _language_changed(index: int, label: Label):
	selection = "ru" if index == 0 else "en"
	TranslationServer.set_locale(selection)
	label.text = "Язык" if selection == "ru" else "Language"
	var config := ConfigFile.new()
	config.set_value("language", "locale", selection)
	config.save(PREF)
	_sync_settings_text()


func _with_intro_fallback(original: Font, fallback: Font) -> Font:
	if boot_font_is_custom:
		return fallback
	if original == null:
		return fallback
	var variation := FontVariation.new()
	variation.base_font = original
	var fallbacks: Array[Font] = [fallback]
	variation.fallbacks = fallbacks
	return variation

func _maybe_apply_intro_font(node: Node):
	if boot_font == null or not is_instance_valid(node) or not node.is_inside_tree() or node.has_meta("sp_ru_boot_font"):
		return
	if not str(node.get_path()).contains("/boot_canvas/"):
		return
	node.set_meta("sp_ru_boot_font", true)
	if node is Label:
		if node.label_settings != null and node.label_settings.font != null:
			var label_settings := node.label_settings.duplicate() as LabelSettings
			label_settings.font = _with_intro_fallback(label_settings.font, boot_font)
			node.label_settings = label_settings
		else:
			node.add_theme_font_override("font", _with_intro_fallback(node.get_theme_font("font"), boot_font))
	elif node is RichTextLabel:
		for key in ["normal_font", "bold_font", "italics_font", "bold_italics_font", "mono_font"]:
			node.add_theme_font_override(key, _with_intro_fallback(node.get_theme_font(key), boot_font))

func _wire_settings(panel: Control):
	settings_panel = panel
	if not panel.has_meta("sp_ru_settings_wired"):
		panel.set_meta("sp_ru_settings_wired", true)
		panel.visibility_changed.connect(_queue_settings_sync)
		for slider in panel.find_children("*", "HSlider", true, false):
			slider.value_changed.connect(_slider_changed)
	_sync_settings_text()

func _slider_changed(_value: float):
	_queue_settings_sync()

func _queue_settings_sync():
	call_deferred("_sync_settings_text")

func _sync_settings_text():
	if not is_instance_valid(settings_panel):
		return
	var source_prefixes := ["Sensitivity - ", "Master Volume - ", "Music Volume - "]
	var russian_prefixes := ["Чувствительность — ", "Общая громкость — ", "Громкость музыки — "]
	for label in settings_panel.find_children("*", "Label", true, false):
		var raw: String = label.text
		if raw.begins_with("Input device is determined by Steam.") or raw == "Push-to-talk is enabled by default.":
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = 0
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		for i in range(source_prefixes.size()):
			var suffix: String
			if raw.begins_with(source_prefixes[i]):
				suffix = raw.substr(source_prefixes[i].length())
			elif raw.begins_with(russian_prefixes[i]):
				suffix = raw.substr(russian_prefixes[i].length())
			else:
				continue
			label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			var prefix: String = russian_prefixes[i] if selection == "ru" else source_prefixes[i]
			if label.text != prefix + suffix:
				label.text = prefix + suffix
			break
