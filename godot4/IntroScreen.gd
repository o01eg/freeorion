extends Control

const ART_DIR := "res://assets/art/"


func _ready():
	GlobalFreeOrionNode.parsing_completed.connect(_on_freeorion_parsing_completed)
	GlobalFreeOrionNode.start_game.connect(_on_freeorion_start_game)

	GlobalFreeOrionNode.start_network_thread()
	GlobalFreeOrionNode.start_parsing_thread()

	var dpi := DisplayServer.screen_get_dpi()
	if dpi > 300:
		get_window().content_scale_factor = 1.75
	elif dpi > 200:
		get_window().content_scale_factor = 1.35
	else:
		get_window().content_scale_factor = 1.0

	var date := Time.get_date_dict_from_system(false)
	var time := Time.get_time_dict_from_system(false)
	var splash := "splash.png"
	var logo := "logo.png"
	if date.month == 4 and date.day == 1:
		splash = "splash0104.png"
		logo = "logo0104.png"
	elif date.month == 12 and date.day == 25:
		splash = "splash2512.png"
		logo = "logo2512.png"
	elif date.month == 10 and date.day == 31:
		splash = "splash3110.png"
		logo = "logo3110.png"
	elif time.second == 42:
		logo = "logo0104.png"
	$Splash.texture = load(ART_DIR + splash)
	$Logo.texture = load(ART_DIR + logo)

	var window := get_window()
	var margins := SafeArea.margins(window)
	var corner_margin := SafeArea.corner_inset(
		SafeArea.corner_radius(window, SafeArea.CORNER_BOTTOM_RIGHT)
	)
	$Version.offset_right = -maxf(margins.z, corner_margin)
	$Version.offset_bottom = -maxf(margins.w, corner_margin)
	$Version.text = GlobalFreeOrionNode.get_version()


func _on_freeorion_parsing_completed():
	if OptionsDB.get_bool("quickstart"):
		$Menu/VBoxContainer/MenuButtons/MarginContainer/VBoxContainer/QuickStart.disabled = true
		GlobalFreeOrionNode.new_single_player_game()
	else:
		$Menu/VBoxContainer/MenuButtons/MarginContainer/VBoxContainer/QuickStart.disabled = false
		$Menu/VBoxContainer/MenuButtons/MarginContainer/VBoxContainer/MultiPlayer.disabled = false


func _on_credits_pressed() -> void:
	var credits_wnd := preload("res://CreditsWnd.tscn").instantiate()
	credits_wnd.menu_left = $Menu.get_global_rect().position.x
	add_child(credits_wnd)


func _on_exit_game_pressed() -> void:
	get_tree().quit()


func _on_quick_start_pressed() -> void:
	$Menu/VBoxContainer/MenuButtons/MarginContainer/VBoxContainer/QuickStart.disabled = true
	GlobalFreeOrionNode.new_single_player_game()


func _on_freeorion_start_game(_is_new_game: bool) -> void:
	get_tree().change_scene_to_file("res://MapWnd.tscn")


func _multi_player_bn() -> Button:
	return $Menu/VBoxContainer/MenuButtons/MarginContainer/VBoxContainer/MultiPlayer


func _on_multi_player_pressed() -> void:
	_multi_player_bn().disabled = true
	# GG creates the server-connect window on demand as a modal CUIWnd
	# (Wnd::Create<ServerConnectWnd>() + Run()). The self-contained scene's root
	# is itself the full-rect blocker and carries the highlighted frame, so
	# opening it is just an instantiate + add; it destroys itself when OK or
	# Cancel is pressed.
	var scw = preload("res://ServerConnectWnd.tscn").instantiate()
	scw.ok_pressed.connect(_on_server_connect_closed)
	scw.cancel_pressed.connect(_on_server_connect_closed)
	add_child(scw)


func _on_website_pressed() -> void:
	var err: Error = OS.shell_open("https://freeorion.org")
	if err != OK:
		push_error("Couldn't open FreeOrion website: %s" % error_string(err))


func _on_about_pressed() -> void:
	pass


func _on_server_connect_closed() -> void:
	# The window has already destroyed itself; re-enable the menu button and
	# return the focus so the main-menu frame lights up again.
	_multi_player_bn().disabled = false
	_multi_player_bn().grab_focus()
