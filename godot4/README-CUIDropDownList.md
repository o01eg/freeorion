# CUIDropDownList component

This document explains the `CUIDropDownList` Godot component line by line.

Files covered:
- `godot4/CUIDropDownList.gd` (script, 154 lines)
- `godot4/CUIDropDownList.tscn` (scene, 16 lines)

The component is a GG-styled `OptionButton` replacement. It draws the FreeOrion/GG drop-down arrow (yellow triangle in a bordered box) instead of Godot's stock arrow, styles the popup to match GG's list look, and keeps popup/window focus behavior aligned with `GG::CUIDropDownList` / `CUIListBox` (`UI/CUIControls.cpp`, `UI/CUIDrawUtil.cpp`, `UI/ClientUI.cpp`).

## `godot4/CUIDropDownList.gd`

- **L1** `class_name CUIDropDownList` — Registers this script as a global class named `CUIDropDownList`, so scenes/scripts can instance/reference it by type.
- **L2** `extends OptionButton` — Inherits from Godot's built-in `OptionButton` (button that opens a popup item list), keeping its selection/popup behavior while customizing visuals/behavior.
- **L3** *(blank)* — Separator between header and the comment block.
- **L4** `# GG::CUIDropDownList does not use the stock OptionButton arrow: it draws a` — Comment: explains why the stock arrow is not used; GG draws its own arrow.
- **L5** `# yellow isosceles triangle inside a small bordered box at the right hand side` — Comment: describes GG's arrow appearance (yellow isosceles triangle inside a small bordered box on the right).
- **L6** `# of the control.  Geometry and colours come from UI/CUIControls.cpp` — Comment: points to the GG C++ source for geometry/colors.
- **L7** `# (CUIDropDownList::InitBuffer / ::Render), UI/CUIDrawUtil.cpp (AdjustBrightness,` — Comment: specific GG functions/utilities used as reference (`InitBuffer`/`Render`, `AdjustBrightness`).
- **L8** `# BufferStoreAngledCornerRectangleVertices) and UI/ClientUI.cpp` — Comment: continues the GG reference (`BufferStoreAngledCornerRectangleVertices`, `ClientUI.cpp`).
- **L9** `# ("ui.dropdownlist.arrow.color" = 130,130,0).` — Comment: records the GG option default for the arrow color (RGB 130,130,0).
- **L10** `const ARROW_MARGIN := 3` — Constant pixel margin used around the arrow/box geometry (matches GG's `margin = 3`).
- **L11** `const ARROW_WIDTH := 11` — Constant arrow/box base width in pixels (matches GG's computed triangle width for this control size).
- **L12** `const BOX_WIDTH := ARROW_WIDTH + 3 * ARROW_MARGIN  # 20` — Total arrow-box width: triangle width plus 3 margins = 20 px.
- **L13** `const BOX_HEIGHT := ARROW_WIDTH + 2 * ARROW_MARGIN  # 17` — Total arrow-box height: triangle width plus 2 margins = 17 px.
- **L14** `# GG cuts the bottom-right corner of the control *and* of the arrow box` — Comment: GG chamfers the bottom-right corner of both the control and the arrow box.
- **L15** `# (InitBuffer passes lower_right_angled = true; the 5 px angle offset is` — Comment: references GG's `InitBuffer`/`lower_right_angled` and the 5 px angle offset.
- **L16** `# rasterized as a ~7 px chamfer).` — Comment: notes the 5 px offset rasterizes to about a 7 px chamfer in this pixel box.
- **L17** `const BOX_CHAMFER := 7` — Constant chamfer size (pixels) used when clipping the arrow-box bottom-right corner.
- **L18** *(blank)* — Separator before color constants.
- **L19** `const ARROW_FILL_COLOR := Color(0.509804, 0.509804, 0.0, 1)  # (130, 130, 0)` — Arrow fill color (GG `ui.dropdownlist.arrow.color`, RGB 130,130,0).
- **L20** `const ARROW_BORDER_COLOR := Color(0.803922, 0.803922, 0.294118, 1)  # (205, 205, 75)` — Arrow outline color (GG arrow border, brightened relative to fill; RGB 205,205,75).
- **L21** `const BOX_BORDER_COLOR := Color(0.486275, 0.486275, 0.486275, 1)  # CtrlBorderColor, (124)` — Normal arrow-box border color = GG `CtrlBorderColor` (124,124,124).
- **L22** `const BOX_BORDER_DISABLED_COLOR := Color(0.498039, 0.498039, 0.498039, 1)  # 127` — Disabled arrow-box border color (disabled/grayed border, stored as 127,127,127).
- **L23** `const BOX_BORDER_FOCUS_COLOR := Color(0.972549, 0.972549, 0.972549, 1)  # LightenClr(124), (248)` — Focused arrow-box border color = `LightenClr(CtrlBorderColor)` (248,248,248).
- **L24** *(blank)* — Separator before the next comment.
- **L25** `# GG::CUIListBox paints the currently selected popup row in (71, 71, 71),` — Comment: documents GG selected-row popup color.
- **L26** `# which PopupHover.tres provides for Godot's popup rows.` — Comment: maps that GG color to the `PopupHover.tres` used by the Godot popup.
- **L27** *(blank)* — Separator before state variable.
- **L28** `var _popup_open := false` — Runtime state flag tracking whether the drop-down popup is currently open (used to pick normal vs focus border behavior).
- **L29** *(blank)* — Separator before methods.
- **L30** *(blank)* — Extra separator (style/spacing).
- **L31** `func _ready() -> void:` — Godot lifecycle callback when the node enters the scene tree; performs initialization.
- **L32** `	update_arrow()` — Draws/applies the initial custom arrow icon for the current state.
- **L33** `	focus_entered.connect(update_arrow)` — Rebuilds the arrow when the control gains focus (so border can switch to focus color).
- **L34** `	focus_exited.connect(update_arrow)` — Rebuilds the arrow when the control loses focus (so border returns to normal/disabled as appropriate).
- **L35** *(blank)* — Separator before popup setup.
- **L36** `	var popup := get_popup()` — Gets the internal `PopupMenu` used by this `OptionButton`.
- **L37** `	popup.add_theme_stylebox_override("panel", preload("res://assets/resources/PopupPanel.tres"))` — Applies the GG-like panel/frame style to the popup list background/border.
- **L38** `	popup.add_theme_stylebox_override("hover", preload("res://assets/resources/PopupHover.tres"))` — Applies the GG-like hover/selected-row highlight style.
- **L39** `	popup.add_theme_color_override("font_color", Color(1, 1, 1))` — Forces popup item text color to white.
- **L40** `	popup.add_theme_color_override("font_hover_color", Color(1, 1, 1))` — Forces hovered/focused popup item text color to white (no color shift on hover).
- **L41** `	popup.about_to_popup.connect(_on_popup_about_to_popup)` — Hooks popup-open event to custom open handling.
- **L42** `	popup.popup_hide.connect(_on_popup_hide)` — Hooks popup-close event to custom close handling.
- **L43** `	# PopupMenu has no per-item background colour; it draws the "hover" style` — Comment: explains a Godot `PopupMenu` limitation/workaround.
- **L44** `	# box for the focused row, so keep the focused row on the current selection` — Comment: to keep the highlight on the selected row, focus must track selection.
- **L45** `	# whenever the mouse is not over the list.` — Comment: applies this when mouse leaves the list.
- **L46** `	popup.mouse_exited.connect(func() -> void: popup.set_focused_item(selected))` — When mouse leaves the popup, refocuses the currently selected item so the hover-style highlight stays on selection.
- **L47** *(blank)* — Separator between methods.
- **L48** *(blank)* — Extra separator.
- **L49** `# GG::CUIListBox rows have no check marks, but Godot's OptionButton popup marks` — Comment: GG rows have no checkmarks, but Godot shows them by default.
- **L50** `# the selected row with a radio check box by default.` — Comment: clarifies the default Godot behavior being removed.
- **L51** `func uncheck_rows() -> void:` — Public/helper method to remove checkable markers from popup rows.
- **L52** `	var popup := get_popup()` — Gets the internal popup menu.
- **L53** `	for i in range(popup.item_count):` — Iterates over every popup item index.
- **L54** `		popup.set_item_as_checkable(i, false)` — Marks each item as not checkable, removing radio/check marks.
- **L55** *(blank)* — Separator between methods.
- **L56** *(blank)* — Extra separator.
- **L57** `# The arrow box border follows the control border: 124 normally, 127 when the` — Comment: describes border-color state rule (normal/disabled).
- **L58** `# control is disabled and 248 while the drop-down has focus` — Comment: continues rule (focus color).
- **L59** `# (GG::CUIDropDownList::Render uses the same border colour for both).` — Comment: notes GG draws control and arrow box with the same border color.
- **L60** `func update_arrow() -> void:` — Recomputes and applies the arrow icon texture based on current state.
- **L61** `	var border := BOX_BORDER_COLOR` — Starts with the normal border color as default.
- **L62** `	if disabled:` — Checks disabled state first (highest priority for this visual).
- **L63** `		border = BOX_BORDER_DISABLED_COLOR` — Uses disabled border color when control is disabled.
- **L64** `	elif has_focus() and not _popup_open:` — Otherwise, uses focus color only when focused and the popup is not open.
- **L65** `		border = BOX_BORDER_FOCUS_COLOR` — Applies the lightened focus border color.
- **L66** `	set("theme_override_icons/arrow", ImageTexture.create_from_image(_make_arrow_texture(border)))` — Generates the arrow image for the chosen border color, wraps it as an `ImageTexture`, and sets it as the OptionButton arrow icon override.
- **L67** *(blank)* — Separator between methods.
- **L68** *(blank)* — Extra separator.
- **L69** `func _on_popup_about_to_popup() -> void:` — Handler called just before the popup opens.
- **L70** `	_popup_open = true` — Marks popup as open.
- **L71** `	# GG only lightens the border while the control itself has focus; its list` — Comment: explains GG behavior while list is open.
- **L72** `	# is a separate window, so the border stays at 124 while the list is open.` — Comment: therefore border should not stay lightened while popup is open.
- **L73** `	set("theme_override_styles/focus", preload("res://assets/resources/DropDownListNormal.tres"))` — Temporarily swaps the focus style to the normal style so the control border is not lightened while popup is open.
- **L74** `	update_arrow()` — Rebuilds arrow with border appropriate for "popup open" state.
- **L75** `	_set_window_popup_open(true)` — Notifies ancestor window/frame that a popup is open (so it can dim/unfocus its frame styling).
- **L76** *(blank)* — Separator.
- **L77** `	var popup := get_popup()` — Gets the popup menu.
- **L78** `	popup.min_size = Vector2i(maxi(0, int(size.x) - 5), 0)` — Sets popup minimum width close to the control width (minus 5 px) so the list aligns visually with the control.
- **L79** `	popup.set_focused_item(selected)` — Focuses the currently selected item when opening, so the highlight shows the current selection.
- **L80** *(blank)* — Separator.
- **L81** *(blank)* — Extra separator.
- **L82** `func _on_popup_hide() -> void:` — Handler called when the popup closes/hides.
- **L83** `	_popup_open = false` — Marks popup as closed.
- **L84** `	set("theme_override_styles/focus", preload("res://assets/resources/DropDownListFocus.tres"))` — Restores the real focus style (lightened border) for when the control regains focus.
- **L85** `	# GG keeps the focus on the drop-down after its list closes, so the border` — Comment: GG returns focus to the drop-down after close.
- **L86** `	# is lightened again.` — Comment: so the focus/lightened border should return.
- **L87** `	grab_focus()` — Explicitly returns keyboard/UI focus to this control after popup closes.
- **L88** `	update_arrow()` — Rebuilds arrow to reflect restored focus/closed state.
- **L89** `	_set_window_popup_open(false)` — Notifies ancestor window/frame that popup is no longer open.
- **L90** *(blank)* — Separator between methods.
- **L91** *(blank)* — Extra separator.
- **L92** `# The drop-down list is a separate window in GG, so the window that owns this` — Comment: explains GG window-focus behavior.
- **L93** `# control loses focus (and its highlighted border) while the list is open.` — Comment: owner window should appear unfocused while popup is open.
- **L94** `func _set_window_popup_open(open: bool) -> void:` — Helper that propagates popup-open state to an ancestor window/controller.
- **L95** `	var node := get_parent()` — Starts walking up from the immediate parent.
- **L96** `	while node:` — Loops while there is an ancestor node to inspect.
- **L97** `		if node.has_method("set_popup_open"):` — Checks whether this ancestor exposes a `set_popup_open` method (duck-typed contract).
- **L98** `			node.set_popup_open(open)` — Calls the ancestor's handler with the open/closed state.
- **L99** `			return` — Stops after notifying the first matching ancestor.
- **L100** `		node = node.get_parent()` — Moves one level up the scene tree.
- **L101** *(blank)* — Separator between methods.
- **L102** *(blank)* — Extra separator.
- **L103** `func _make_arrow_texture(border_color: Color) -> Image:` — Builds the arrow icon image (not a Texture2D yet) using the given box border color.
- **L104** `	var img := Image.create(BOX_WIDTH, BOX_HEIGHT, true, Image.FORMAT_RGBA8)` — Creates a transparent RGBA image with the arrow-box dimensions; mipmaps enabled (`true`) per Godot API.
- **L105** `	# Pixels on or beyond this diagonal are outside the chamfered box.` — Comment: explains the chamfer test.
- **L106** `	var chamfer := (BOX_WIDTH - 1) + (BOX_HEIGHT - 1) - BOX_CHAMFER  # 28` — Computes diagonal threshold for bottom-right chamfer clipping (28 for 20x17 box and chamfer 7).
- **L107** *(blank)* — Separator.
- **L108** `	for y in range(BOX_HEIGHT):` — Iterates image rows.
- **L109** `		for x in range(BOX_WIDTH):` — Iterates image columns.
- **L110** `			var on_edge := x == 0 or y == 0 or x == BOX_WIDTH - 1 or y == BOX_HEIGHT - 1` — Detects whether the pixel lies on the box outer rectangle edge.
- **L111** `			if x + y > chamfer:` — Pixels beyond chamfer diagonal are outside the chamfered box.
- **L112** `				img.set_pixel(x, y, Color(0, 0, 0, 0))` — Makes chamfered-out pixels fully transparent.
- **L113** `			elif on_edge or x + y == chamfer:` — Pixels on the outer edge or exactly on chamfer line form the border.
- **L114** `				img.set_pixel(x, y, border_color)` — Paints border pixels with the requested border color.
- **L115** `			else:` — Remaining pixels are inside the box but not on border.
- **L116** `				img.set_pixel(x, y, Color(0, 0, 0, 0))` — Leaves interior transparent (triangle will be drawn over it).
- **L117** *(blank)* — Separator before triangle drawing.
- **L118** `	# Triangle in box local coordinates: GG::BufferStoreIsoscelesTriangle uses` — Comment: describes GG triangle orientation reference.
- **L119** `	# the top edge of its rect as the base and the apex at the bottom center.` — Comment: base is on top, apex points down.
- **L120** `	# GG: base at control y = 2 * margin, apex at control y = sz.y - 2 * margin,` — Comment: gives GG's vertical placement in control coordinates.
- **L121** `	# i.e. 3 px inside the box on both sides.` — Comment: translates placement to box-local margin.
- **L122** `	var base_ul := Vector2(ARROW_MARGIN + 1.5, ARROW_MARGIN)` — Left end of the triangle base line (slightly inset for shape/antialias-like pixel coverage).
- **L123** `	var base_lr := Vector2(BOX_WIDTH - ARROW_MARGIN - 1.5, ARROW_MARGIN)` — Right end of the triangle base line.
- **L124** `	var apex := Vector2((base_ul.x + base_lr.x) * 0.5, BOX_HEIGHT - ARROW_MARGIN - 1.0)` — Bottom-center apex point of the triangle.
- **L125** *(blank)* — Separator.
- **L126** `	_fill_triangle(img, _grow_triangle(base_ul, base_lr, apex, 0.6), ARROW_BORDER_COLOR, chamfer)` — Draws a slightly expanded triangle first as the arrow border/outline.
- **L127** `	_fill_triangle(img, [base_ul, base_lr, apex], ARROW_FILL_COLOR, chamfer)` — Draws the inner triangle on top as the yellow fill.
- **L128** `	return img` — Returns the finished image.
- **L129** *(blank)* — Separator between methods.
- **L130** *(blank)* — Extra separator.
- **L131** `func _grow_triangle(a: Vector2, b: Vector2, c: Vector2, amount: float) -> Array:` — Expands a triangle outward from its centroid by `amount` pixels (used to create an outline).
- **L132** `	var center := (a + b + c) / 3.0` — Computes triangle centroid.
- **L133** `	return [` — Returns the three expanded vertices as an array.
- **L134** `		center + (a - center) * (1.0 + amount / max(0.001, (a - center).length())),` — Moves vertex `a` away from centroid by `amount` (scaled by distance; guarded against divide-by-zero).
- **L135** `		center + (b - center) * (1.0 + amount / max(0.001, (b - center).length())),` — Moves vertex `b` away from centroid by `amount`.
- **L136** `		center + (c - center) * (1.0 + amount / max(0.001, (c - center).length())),` — Moves vertex `c` away from centroid by `amount`.
- **L137** `	]` — Ends the returned vertex array.
- **L138** *(blank)* — Separator between methods.
- **L139** *(blank)* — Extra separator.
- **L140** `func _fill_triangle(img: Image, triangle: Array, color: Color, chamfer: int) -> void:` — Rasterizes a filled triangle into the image, respecting the box chamfer.
- **L141** `	for y in range(BOX_HEIGHT):` — Iterates image rows.
- **L142** `		for x in range(BOX_WIDTH):` — Iterates image columns.
- **L143** `			if x + y > chamfer:` — Skips pixels outside the chamfered box.
- **L144** `				continue` — Moves to next pixel.
- **L145** `			var p := Vector2(x + 0.5, y + 0.5)` — Uses pixel center for point-in-triangle test (reduces edge aliasing artifacts).
- **L146** `			if _inside_triangle(p, triangle[0], triangle[1], triangle[2]):` — Tests whether pixel center lies inside the triangle.
- **L147** `				img.set_pixel(x, y, color)` — Paints the pixel with the triangle color.
- **L148** *(blank)* — Separator between methods.
- **L149** *(blank)* — Extra separator.
- **L150** `func _inside_triangle(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:` — Point-in-triangle test using edge cross products (barycentric sign test).
- **L151** `	var d1 := (b - a).cross(p - a)` — Signed area/cross product relative to edge AB.
- **L152** `	var d2 := (c - b).cross(p - b)` — Signed area/cross product relative to edge BC.
- **L153** `	var d3 := (a - c).cross(p - c)` — Signed area/cross product relative to edge CA.
- **L154** `	return (d1 >= 0 and d2 >= 0 and d3 >= 0) or (d1 <= 0 and d2 <= 0 and d3 <= 0)` — Point is inside when all three cross products have the same sign (or are on edges).

## `godot4/CUIDropDownList.tscn`

- **L1** `[gd_scene load_steps=5 format=3 uid="uid://8t752v3txjos"]` — Scene file header: Godot 4 scene, 5 load steps (1 script + 3 style resources + scene), stable UID.
- **L2** *(blank)* — Separator.
- **L3** `[ext_resource type="Script" uid="uid://dcpanuasaoopb" path="res://CUIDropDownList.gd" id="1_dropdown"]` — External resource: the `CUIDropDownList.gd` script.
- **L4** `[ext_resource type="StyleBox" uid="uid://b3lj6rsb2mspy" path="res://assets/resources/DropDownListDisabled.tres" id="1_2c5pb"]` — External resource: disabled dropdown style box (master id/uid).
- **L5** `[ext_resource type="StyleBox" uid="uid://waxwmqgefau0" path="res://assets/resources/DropDownListFocus.tres" id="1_k0ej5"]` — External resource: focused dropdown style box (master id/uid).
- **L6** `[ext_resource type="StyleBox" uid="uid://6fu0c2rk1tbk" path="res://assets/resources/DropDownListNormal.tres" id="2_ppows"]` — External resource: normal dropdown style box (master id/uid).
- **L7** *(blank)* — Separator before nodes.
- **L8** `[node name="CUIDropDownList" type="OptionButton"]` — Root node named `CUIDropDownList`, typed as `OptionButton`.
- **L9** `theme_override_colors/font_disabled_color = Color(1, 1, 1, 1)` — Keeps font white even when disabled (GG-like behavior; visuals come from box colors).
- **L10** `theme_override_colors/font_color = Color(1, 1, 1, 1)` — Sets normal font color to white.
- **L11** `theme_override_styles/focus = ExtResource("1_k0ej5")` — Uses `DropDownListFocus.tres` for focused state.
- **L12** `theme_override_styles/disabled = ExtResource("1_2c5pb")` — Uses `DropDownListDisabled.tres` for disabled state.
- **L13** `theme_override_styles/hover = ExtResource("2_ppows")` — Uses normal style for hover (no separate hover style asset in this component).
- **L14** `theme_override_styles/pressed = ExtResource("2_ppows")` — Uses normal style for pressed state.
- **L15** `theme_override_styles/normal = ExtResource("2_ppows")` — Uses normal style for default state.
- **L16** `script = ExtResource("1_dropdown")` — Attaches `CUIDropDownList.gd`, giving the OptionButton the custom GG arrow/popup behavior.

## Incremental implementation (small atomic verifiable steps)

The component can be landed as a sequence of small commits. Each step keeps the
scene loadable and has a concrete verification. Suggested order (later steps
depend on earlier ones):

### Step 1 — Scene scaffold + dropdown styles

**Goal:** Add a reusable GG-styled `OptionButton` scene with no custom drawing yet.

**Changes**
- Add `godot4/CUIDropDownList.tscn`: root `OptionButton` named `CUIDropDownList`.
- Set font colors to white (`font_color`, `font_disabled_color`).
- Assign style overrides: `normal`/`hover`/`pressed` = `DropDownListNormal.tres`,
  `disabled` = `DropDownListDisabled.tres`, `focus` = `DropDownListFocus.tres`.
- Add `godot4/CUIDropDownList.gd` with `class_name CUIDropDownList` and
  `extends OptionButton` (empty `_ready` or no behavior yet).
- Attach the script to the scene.

**Verify**
- `gdformat -c godot4/CUIDropDownList.gd` and `gdlint godot4/CUIDropDownList.gd`.
- Headless probe (Godot `--headless -s`, temporary script): load
  `res://CUIDropDownList.tscn`, assert node is `OptionButton`, script/class is
  `CUIDropDownList`, font colors are white, and the five style overrides resolve
  to the expected `StyleBox` resources.

### Step 2 — Popup panel/row/text styling

**Goal:** Make the internal popup look like GG's list (dark panel, gray hover row,
white text).

**Changes**
- In `_ready()`, get `get_popup()` and override:
  - `panel` -> `PopupPanel.tres`
  - `hover` -> `PopupHover.tres`
  - `font_color` / `font_hover_color` -> white

**Verify**
- Headless probe: instance the scene (added to tree so `_ready` runs), get popup,
  assert `panel` and `hover` overrides are set and font colors are white.
- Manual/X11 smoke (optional): open a dropdown in `ServerConnectWnd` and confirm
  dark bordered popup with white text.

### Step 3 — Remove default check marks

**Goal:** Match GG rows, which have no radio/check marks.

**Changes**
- Add `uncheck_rows()` that iterates popup items and calls
  `set_item_as_checkable(i, false)`.
- Callers that populate items (e.g. `ServerConnectWnd._init_client_type_list()`)
  call `uncheck_rows()` after populating.

**Verify**
- Headless probe: instance scene, add 2-3 items, confirm Godot marks selection by
  default as needed, call `uncheck_rows()`, assert every item is not checkable.
- X11 smoke: open client-type dropdown; no radio/check marks are drawn.

### Step 4 — Custom GG arrow texture (static)

**Goal:** Replace Godot's stock arrow with the GG yellow triangle in a bordered,
bottom-right-chamfered box.

**Changes**
- Add geometry/color constants (`ARROW_*`, `BOX_*`, `*_COLOR`).
- Add `_make_arrow_texture(border_color)`, `_grow_triangle()`,
  `_fill_triangle()`, `_inside_triangle()`.
- Add `update_arrow()` that builds the texture and sets
  `theme_override_icons/arrow`.
- Call `update_arrow()` from `_ready()`.

**Verify**
- `gdformat -c` / `gdlint`.
- Headless probe: instance scene, read `theme_override_icons/arrow` as texture,
  convert to image, assert size is 20x17; assert chamfered pixel transparent
  (e.g. `19,16`), border pixel is `BOX_BORDER_COLOR` (e.g. `0,0`), interior
  background transparent (e.g. `2,2`), and a pixel inside the triangle is
  `ARROW_FILL_COLOR` / border pixel near triangle edge is `ARROW_BORDER_COLOR`.
- X11 smoke: compare arrow box/triangle against GG (position, chamfer, colors).

### Step 5 — Focus/disabled arrow border updates

**Goal:** Arrow-box border follows control state like GG (normal 124, disabled 127,
focused 248).

**Changes**
- In `update_arrow()`, choose border by state: disabled -> disabled color;
  has focus and popup not open -> focus color; else normal.
- Connect `focus_entered` and `focus_exited` to `update_arrow()`.

**Verify**
- Headless probe (node in tree): with focus, arrow border pixel is focus color;
  after releasing focus / disabling, border pixel changes to normal/disabled color.
- X11 smoke: Tab to dropdown (border lightens), Tab away (normal), disabled state
  shows disabled border.

### Step 6 — Popup open/close focus and selection behavior

**Goal:** Match GG popup lifecycle: no lightened border while the separate popup is
open; selected row stays highlighted; focus returns to control on close.

**Changes**
- Add `_popup_open` state.
- Connect popup `about_to_popup` / `popup_hide`.
- On open: set `_popup_open`, swap `focus` style override to `DropDownListNormal.tres`,
  update arrow, set popup min width (`size.x - 5`), focus selected item.
- On hide: clear `_popup_open`, restore `DropDownListFocus.tres`, `grab_focus()`,
  update arrow.
- On popup `mouse_exited`, refocus selected item so highlight stays on selection.

**Verify**
- Headless probe: add items/select one; invoke open handler (or emit signal) and
  assert `_popup_open == true`, focus style override is normal, popup min width set,
  focused item == selected; invoke hide handler and assert `_popup_open == false`,
  focus style restored, control regains focus, arrow updated.
- X11 smoke: open list (control border returns to normal while list open), move
  mouse away (selected row remains highlighted), close list (focus/border returns).

### Step 7 — Notify owner window about popup-open state

**Goal:** Let the owning GG-style window dim/unfocus its frame while the popup (a
separate GG window) is open.

**Changes**
- Add `_set_window_popup_open(open)` that walks ancestors and calls
  `set_popup_open(open)` on the first node that implements it.
- Call it with `true` on open and `false` on hide.

**Verify**
- Headless probe: place dropdown under a dummy ancestor Control implementing
  `set_popup_open(open)` that records values; trigger open/hide handlers and assert
  it received `true` then `false`.
- X11 smoke: open dropdown inside `ServerConnectWnd`; window frame loses focused
  highlight while popup is open and restores after close (requires
  `CUIWndPanelContainer.set_popup_open`).

## Integration notes

- `ServerConnectWnd.tscn` instances `CUIDropDownList.tscn` and
  `ServerConnectWnd.gd` types/calls it (`_client_type() -> CUIDropDownList`,
  `client_type.uncheck_rows()`). Step 1 (class/scene) and Step 3 (`uncheck_rows`)
  are required before that wiring compiles/loads cleanly.
- The component depends on existing style assets: `DropDownListNormal.tres`,
  `DropDownListDisabled.tres`, `DropDownListFocus.tres`, `PopupPanel.tres`,
  `PopupHover.tres`.
- Keep validation small per step: `gdformat`/`gdlint` for touched `.gd`, one
  focused headless probe per step, and only one X11 smoke when visual behavior is
  involved.
