class_name ServerConnectWnd
extends Control

signal ok_pressed
signal cancel_pressed

const VALID_NAME_CHARS := "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-"
const KEYBOARD_MARGIN := 8.0
const EDIT_NORMAL_STYLE := preload("res://assets/resources/EditNormal.tres")
const EDIT_DISABLED_STYLE := preload("res://assets/resources/EditDisabled.tres")
const EDIT_FOCUS_STYLE := preload("res://assets/resources/EditFocus.tres")
const LIST_NORMAL_STYLE := preload("res://assets/resources/ListNormal.tres")
const LIST_DISABLED_STYLE := preload("res://assets/resources/ListDisabled.tres")

var _host_selected := true
var _servers: Array[String] = []


func _ready() -> void:
	var client_type := _client_type()
	client_type.add_item("PLAYER")
	client_type.add_item("MODERATOR")
	client_type.add_item("OBSERVER")
	client_type.select(0)
	client_type.uncheck_rows()

	_host_bn().pressed.connect(_on_host_pressed)
	_join_bn().pressed.connect(_on_join_pressed)
	_refresh_bn().pressed.connect(_on_refresh_pressed)
	_ok_bn().pressed.connect(_on_ok_pressed)
	_cancel_bn().pressed.connect(_on_cancel_pressed)
	_name_edit().text_changed.connect(_on_name_changed)
	_ip_edit().text_changed.connect(_on_ip_changed)

	_set_radio_states(true)
	_populate_server_list()
	_enable_disable_controls()
	# GG::ServerConnectWnd::ModalInit() gives the modal window its highlighted
	# outer border and moves the focus to the player name edit.  The full-rect
	# ModalHost already blocks the window behind; set_modal() lights the frame.
	$ModalHost/Popup.set_modal(true)
	_name_edit().grab_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_on_cancel_pressed()
			# GG's modal window consumes the keys it acts on, so they do not also
			# reach the window behind it (e.g. re-activating the menu button that
			# regains focus when this window closes).
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_on_ok_pressed()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible:
		_keep_popup_above_keyboard()


# The window is centered, but on touch devices the virtual keyboard can cover
# its lower half while the player name or address edit has focus; keep the
# focused field (and, for the lower fields, the whole window) above the keyboard.
func _keep_popup_above_keyboard() -> void:
	var popup: Control = $ModalHost/Popup
	var keyboard_height := _virtual_keyboard_height()
	popup.position.y = _popup_target_y(popup, keyboard_height)


func _virtual_keyboard_height() -> float:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return 0.0
	var physical_height := DisplayServer.virtual_keyboard_get_height()
	if physical_height <= 0:
		return 0.0
	return float(physical_height) / get_window().content_scale_factor


func _popup_target_y(popup: Control, keyboard_height: float) -> float:
	var viewport_height := get_viewport_rect().size.y
	var centered_y := (viewport_height - popup.size.y) * 0.5
	if keyboard_height <= 0.0:
		return centered_y

	var focus := get_viewport().gui_get_focus_owner()
	if focus == null or not popup.is_ancestor_of(focus):
		return centered_y

	var focus_bottom := focus.get_global_rect().end.y - popup.get_global_rect().position.y
	var keyboard_top := viewport_height - keyboard_height
	var target_bottom := centered_y + focus_bottom
	if focus_bottom > popup.size.y * 0.5:
		# When editing the address (or another lower field), keep the whole
		# window including the OK/Cancel row above the keyboard.
		target_bottom = centered_y + popup.size.y
	var shift := maxf(0.0, target_bottom + KEYBOARD_MARGIN - keyboard_top)
	return centered_y - shift


func _host_bn() -> Button:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/GridContainer/HostRadioStateButton


func _join_bn() -> Button:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/GridContainer/JoinRadioStateButton


func _client_type() -> CUIDropDownList:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/GridContainer/ClientTypeList


func _lan_label() -> Label:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/LanLabel


func _server_list() -> PanelContainer:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/ServerList


func _refresh_bn() -> Button:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/RefreshRow/Refresh


func _internet_label() -> Label:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/InternetLabel


func _ip_edit() -> LineEdit:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/IPEdit


func _name_edit() -> LineEdit:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/PlayerNameHBoxContainer/PlayerNameEdit


func _ok_bn() -> Button:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/OkCancelRow/Ok


func _cancel_bn() -> Button:
	return $ModalHost/Popup/Content/Inner/VBoxContainer/OkCancelRow/Cancel


func _set_radio_states(host: bool) -> void:
	_host_bn().checked = host
	_join_bn().checked = not host
	_host_bn().queue_redraw()
	_join_bn().queue_redraw()


func _populate_server_list() -> void:
	# Stub: the real client runs LAN discovery and adds the known server list.
	_servers = []
	var list: VBoxContainer = _server_list().get_node("List")
	for child in list.get_children():
		child.queue_free()
	for server_name in _servers:
		var row := Label.new()
		row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		row.text = server_name
		list.add_child(row)


func _name_ok(name: String) -> bool:
	if name.is_empty():
		return false
	for i in range(name.length()):
		if VALID_NAME_CHARS.find(name[i]) == -1:
			return false
	return true


func _enable_disable_controls() -> void:
	var host_selected := _host_selected
	var server_selected := not _servers.is_empty()
	var ip_entered := not _ip_edit().text.is_empty()

	_client_type().disabled = host_selected
	_client_type().update_arrow()
	_server_list().set("theme_override_styles/panel", _list_style(host_selected))
	_refresh_bn().disabled = host_selected
	_ip_edit().editable = not host_selected
	_apply_edit_style(_ip_edit(), host_selected)

	_ok_bn().disabled = (
		not _name_ok(_name_edit().text)
		or (not host_selected and not server_selected and not ip_entered)
	)

	_host_bn().queue_redraw()
	_join_bn().queue_redraw()


func _list_style(disabled: bool) -> StyleBoxFlat:
	if disabled:
		return LIST_DISABLED_STYLE
	return LIST_NORMAL_STYLE


# GG::CUIEdit renders its border in CtrlBorderColor (124), lightened to 248
# while it has focus, and DisabledColor() of those when it is disabled.
func _apply_edit_style(edit: LineEdit, disabled: bool) -> void:
	if disabled:
		edit.set("theme_override_styles/read_only", EDIT_DISABLED_STYLE)
		edit.set("theme_override_styles/normal", EDIT_DISABLED_STYLE)
		edit.set("theme_override_styles/focus", EDIT_DISABLED_STYLE)
	else:
		edit.set("theme_override_styles/normal", EDIT_NORMAL_STYLE)
		edit.set("theme_override_styles/focus", EDIT_FOCUS_STYLE)
		edit.set("theme_override_styles/read_only", EDIT_NORMAL_STYLE)


func _on_host_pressed() -> void:
	_host_selected = true
	_set_radio_states(true)
	_enable_disable_controls()


func _on_join_pressed() -> void:
	_host_selected = false
	_set_radio_states(false)
	_enable_disable_controls()


func _on_refresh_pressed() -> void:
	_populate_server_list()
	_enable_disable_controls()


func _on_name_changed(_text: String) -> void:
	_enable_disable_controls()


func _on_ip_changed(_text: String) -> void:
	_enable_disable_controls()


func _on_ok_pressed() -> void:
	if _ok_bn().disabled:
		return
	print(
		(
			"ServerConnectWnd OK: name=%s type=%s host=%s"
			% [
				_name_edit().text,
				_client_type().get_item_text(_client_type().selected),
				_ip_edit().text,
			]
		)
	)
	ok_pressed.emit()
	# Like GG's on-demand CUIWnd, the window destroys itself once it produced a
	# result; IntroScreen only re-enables the menu button and returns the focus.
	queue_free()


func _on_cancel_pressed() -> void:
	cancel_pressed.emit()
	queue_free()
