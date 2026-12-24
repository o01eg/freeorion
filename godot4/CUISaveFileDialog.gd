class_name CUISaveFileDialog
extends Control

# GG's SaveFileDialog (UI/SaveFileDialog.cpp): a 600x400 modal window with a
# directory edit, a save preview list, a filename edit, and Delete / OK / Cancel
# buttons.  Every visible string comes from the FreeOrion stringtable through
# tr(); auto-translation is disabled on the controls so Godot's own translations
# cannot replace the GG wording.  The bridge call is made by the caller.

signal save_requested(path: String)
signal cancelled

const SP_SAVE_EXTENSION := ".sav"
const MP_SAVE_EXTENSION := ".mps"

var _item_paths := {}
var _selected_path := ""

@onready var _panel: PanelContainer = $ModalHost/Panel
@onready var _title: Label = $ModalHost/Panel/Content/Title
@onready var _directory_label: Label = $ModalHost/Panel/Content/DirectoryLabel
@onready var _directory: LineEdit = $ModalHost/Panel/Content/Directory
@onready var _file_list: Tree = $ModalHost/Panel/Content/FileList
@onready var _file_label: Label = $ModalHost/Panel/Content/FileLabel
@onready var _delete: Button = $ModalHost/Panel/Content/Delete
@onready var _name: LineEdit = $ModalHost/Panel/Content/Name
@onready var _ok: Button = $ModalHost/Panel/Content/OK
@onready var _cancel_button: Button = $ModalHost/Panel/Content/Cancel


func _ready() -> void:
	_title.text = tr("GAME_MENU_SAVE_FILES")
	_directory_label.text = tr("SAVE_DIRECTORY")
	_file_label.text = tr("SAVE_FILENAME")
	_delete.text = tr("DELETE")
	_ok.text = tr("OK")
	_cancel_button.text = tr("CANCEL")

	_configure_file_list()
	_panel.set_modal(true)

	_directory.text_submitted.connect(_on_directory_submitted)
	_name.text_submitted.connect(_on_name_submitted)
	_file_list.item_selected.connect(_on_file_selected)
	_file_list.item_activated.connect(_on_file_activated)
	_delete.pressed.connect(_on_delete_pressed)
	_ok.pressed.connect(_confirm)
	_cancel_button.pressed.connect(_cancel)


func open() -> void:
	_selected_path = ""
	_directory.text = _save_directory()
	_name.text = _default_filename()
	_populate_file_list()
	show()
	_name.grab_focus()
	_name.select_all()


func _configure_file_list() -> void:
	_file_list.columns = 5
	_file_list.column_titles_visible = true
	_file_list.set_column_title(0, _plain_tr("SAVE_TIME_TITLE"))
	_file_list.set_column_title(1, _plain_tr("SAVE_TURN_TITLE"))
	_file_list.set_column_title(2, _plain_tr("SAVE_PLAYER_TITLE"))
	_file_list.set_column_title(3, _plain_tr("SAVE_EMPIRE_TITLE"))
	_file_list.set_column_title(4, _plain_tr("SAVE_FILE_TITLE"))
	_file_list.set_column_expand(0, false)
	_file_list.set_column_expand(1, false)
	_file_list.set_column_expand(2, false)
	_file_list.set_column_expand(3, false)
	_file_list.set_column_expand(4, true)
	_file_list.set_column_custom_minimum_width(0, 100)
	_file_list.set_column_custom_minimum_width(1, 50)
	_file_list.set_column_custom_minimum_width(2, 80)
	_file_list.set_column_custom_minimum_width(3, 100)
	_file_list.set_column_custom_minimum_width(4, 230)
	_file_list.select_mode = Tree.SELECT_SINGLE


func _plain_tr(key: String) -> String:
	return tr(key).replace("<u>", "").replace("</u>", "")


func _extension() -> String:
	return (
		MP_SAVE_EXTENSION if not GlobalFreeOrionNode.get_single_player_game() else SP_SAVE_EXTENSION
	)


func _save_directory() -> String:
	var directory := ""
	if Engine.has_singleton("OptionsDB"):
		var options_db := Engine.get_singleton("OptionsDB")
		if options_db != null and options_db.has_method("get_string"):
			directory = String(options_db.call("get_string", "save.path"))
	if directory.is_empty():
		directory = String(GlobalFreeOrionNode.call("get_user_data_dir")).path_join("save")
	if not DirAccess.dir_exists_absolute(directory):
		DirAccess.make_dir_recursive_absolute(directory)
	return directory


func _default_filename() -> String:
	var now := Time.get_datetime_dict_from_system()
	return (
		"save-%04d%02d%02d_%02d%02d%02d%s"
		% [now.year, now.month, now.day, now.hour, now.minute, now.second, _extension()]
	)


func _populate_file_list() -> void:
	_item_paths.clear()
	_selected_path = ""
	_file_list.clear()

	var dir := DirAccess.open(_directory.text)
	if dir == null:
		return
	var filenames: Array[String] = []
	for filename in dir.get_files():
		if filename.ends_with(_extension()):
			filenames.append(String(filename))
	filenames.sort()
	filenames.reverse()

	for filename in filenames:
		var path := _directory.text.path_join(filename)
		var item := _file_list.create_item()
		item.set_text(0, _format_time(FileAccess.get_modified_time(path)))
		item.set_text(1, "")
		item.set_text(2, "")
		item.set_text(3, "")
		item.set_text(4, filename)
		_item_paths[item] = path


func _format_time(unix_time: int) -> String:
	if unix_time <= 0:
		return ""
	var date := Time.get_datetime_dict_from_unix_time(unix_time)
	return (
		"%04d-%02d-%02d %02d:%02d:%02d"
		% [date.year, date.month, date.day, date.hour, date.minute, date.second]
	)


func _on_directory_submitted(_new_text: String) -> void:
	_selected_path = ""
	_populate_file_list()


func _on_name_submitted(_new_text: String) -> void:
	_confirm()


func _on_file_selected() -> void:
	var item := _file_list.get_selected()
	if item == null:
		return
	_selected_path = String(_item_paths.get(item, ""))
	if not _selected_path.is_empty():
		_name.text = item.get_text(4)


func _on_file_activated() -> void:
	if _file_list.get_selected() != null:
		_confirm()


func _on_delete_pressed() -> void:
	if _selected_path.is_empty():
		return
	var dialog := ConfirmationDialog.new()
	dialog.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	dialog.title = tr("GAME_MENU_SAVE_FILES")
	dialog.dialog_text = tr("SAVE_REALLY_DELETE").replace("%1%", _name.text)
	dialog.get_ok_button().text = tr("YES")
	dialog.get_cancel_button().text = tr("NO")
	dialog.confirmed.connect(_on_delete_confirmed.bind(dialog))
	dialog.canceled.connect(_on_dialog_closed.bind(dialog))
	add_child(dialog)
	dialog.popup_centered(Vector2i(300, 120))


func _on_delete_confirmed(dialog: ConfirmationDialog) -> void:
	var path := _selected_path
	DirAccess.remove_absolute(path)
	_on_dialog_closed(dialog)
	_populate_file_list()


func _on_dialog_closed(dialog: Window) -> void:
	if is_instance_valid(dialog):
		dialog.queue_free()


func _confirm() -> void:
	var directory := _directory.text.strip_edges()
	var filename := _name.text.strip_edges()
	if directory.is_empty() or filename.is_empty():
		return
	var extension := _extension()
	if not filename.ends_with(extension):
		filename += extension
	hide()
	save_requested.emit(directory.path_join(filename))


func _cancel() -> void:
	hide()
	cancelled.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and not event.echo and event.keycode == KEY_ESCAPE:
		_cancel()
		get_viewport().set_input_as_handled()
