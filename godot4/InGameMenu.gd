class_name InGameMenu
extends Control

# GG's in-game menu (UI/InGameMenu.cpp): a modal window centered over the map
# with Save, Load (single player) or Concede (multiplayer), Exit to Menu,
# Options and Done.  Enter and Escape behave like "Done".
#
# GG sizes the window as ButtonWidth + 40 by 5.75 * ButtonCellHeight + 40 with
# 160 px wide, 24 px tall buttons in 40 px cells, which is the 200x270 panel
# used here.  Save opens the Godot-side save-file dialog, but the actual save
# still needs the C++ calls listed in README.md; Load/Concede, Exit to Menu and
# Options stay disabled until their bridges exist.  Done closes the window.

signal menu_closed


func _ready() -> void:
	# GG::MODAL windows are the top window while they run, so the outer frame
	# keeps the highlighted border even with no focused control inside.
	$CUIWndPanelContainer.set_modal(true)

	$CUIWndPanelContainer/VBoxContainer/Title.text = tr("GAME_MENU_WINDOW_TITLE")

	var save := _button("Save")
	var load_or_concede := _button("LoadOrConcede")
	var exit_to_menu := _button("ExitToMenu")
	var options := _button("Options")
	var done := _button("Done")

	save.text = tr("GAME_MENU_SAVE")
	load_or_concede.text = (
		tr("GAME_MENU_LOAD")
		if GlobalFreeOrionNode.get_single_player_game()
		else tr("GAME_MENU_CONCEDE")
	)
	exit_to_menu.text = tr("GAME_MENU_RESIGN")
	options.text = tr("INTRO_BTN_OPTIONS")
	done.text = tr("DONE")

	load_or_concede.disabled = true
	exit_to_menu.disabled = true
	options.disabled = true

	save.pressed.connect(_on_save_pressed)
	done.pressed.connect(_on_done_pressed)
	$SaveFileDialog.save_requested.connect(_on_save_requested)


func _button(name: String) -> Button:
	return ($CUIWndPanelContainer/VBoxContainer/Inner/Buttons).get_node(name)


func _unhandled_input(event: InputEvent) -> void:
	# The save dialog is a modal child; let it consume Escape before Done does.
	if $SaveFileDialog.visible:
		return
	if event is InputEventKey and not event.echo:
		if (
			event.keycode == KEY_ESCAPE
			or event.keycode == KEY_ENTER
			or event.keycode == KEY_KP_ENTER
		):
			_close()


func _on_save_pressed() -> void:
	if (
		GlobalFreeOrionNode.has_method("can_save_now")
		and not GlobalFreeOrionNode.call("can_save_now")
	):
		return
	$SaveFileDialog.open()


func _on_save_requested(path: String) -> void:
	$SaveFileDialog.hide()
	if not GlobalFreeOrionNode.has_method("save_game"):
		_show_save_unavailable()
		return
	if GlobalFreeOrionNode.has_method("send_partial_orders"):
		GlobalFreeOrionNode.call("send_partial_orders")
	GlobalFreeOrionNode.call("save_game", path)
	_close()


func _show_save_unavailable() -> void:
	var dialog := AcceptDialog.new()
	dialog.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	dialog.title = tr("GAME_MENU_SAVE")
	dialog.dialog_text = tr("UNABLE_TO_SAVE_NOW_TRY_AGAIN")
	dialog.confirmed.connect(_on_save_unavailable_closed.bind(dialog))
	dialog.close_requested.connect(_on_save_unavailable_closed.bind(dialog))
	add_child(dialog)
	dialog.popup_centered(Vector2i(300, 120))


func _on_save_unavailable_closed(dialog: AcceptDialog) -> void:
	if is_instance_valid(dialog):
		dialog.queue_free()


func _on_done_pressed() -> void:
	_close()


func _close() -> void:
	menu_closed.emit()
	queue_free()
