Widget_ID :: int;

UI :: struct {
	font: Font;
	button_padding: float = 12;
	internal: *void;
}

Button :: struct {
	sprite: Texture2D;
	text: string;
}

Button_Style :: struct {
	width, height: float = 100;
	colour: Color = .{255, 0, 0, 255};
	hover_colour: Color = .{0, 0, 255, 255};
	held_colour: Color = .{0, 0, 160, 255};
	scale: float = 1;
	hover_scale: float = 1.2;
	font: Font;
	text_size: float = 20;
	text_colour: Color = .{255, 255, 255, 255};
}

Interaction :: struct {
	hovered, held, clicked: bool;
}

begin_ui :: (ui: *UI) {
	input := get_ui_state(ui);
	input.mouse = GetMousePosition();
	input.pressed = IsMouseButtonPressed(left_button);
	input.down = IsMouseButtonDown(left_button);
	input.released = IsMouseButtonReleased(left_button);
	input.hot_id = 0;
	input.buttons.count = 0;
	input.focus_seen = false;
	if input.pressed input.focused_id = 0;
	if input.pressed || (!input.down && !input.released) input.captured_id = 0;
}

end_ui :: (ui: *UI) {
	input := get_ui_state(ui);
	if !input.focus_seen input.focused_id = 0;
	if !input.down || input.released input.captured_id = 0;
}

normalised_to_screen :: (point: Vector2) -> Vector2 {
	return .{
		(point.x + 1) * 0.5 * cast(float)GetScreenWidth(),
		(1 - point.y) * 0.5 * cast(float)GetScreenHeight()
	};
}

create_button :: (ui: *UI, id: Widget_ID, pos: Vector2, button: Button = .{}, style: Button_Style = .{}) -> Interaction {
	input := get_ui_state(ui);
	size := Vector2.{style.width, style.height} * style.scale;
	centre := place_button(input, pos, size * max(1.0, style.hover_scale), ui.button_padding);
	bounds := Rectangle.{centre.x - size.x / 2, centre.y - size.y / 2, size.x, size.y};
	state := interact(ui, id, if_mouse_is_inside_urmom(input.mouse, bounds));

	visual_scale := style.scale;
	if state.hovered visual_scale *= style.hover_scale;
	size = Vector2.{style.width, style.height} * visual_scale;
	destination := Rectangle.{centre.x, centre.y, size.x, size.y};
	origin := size * 0.5;

	if button.sprite.id != 0 {
		source := Rectangle.{0, 0, cast(float)button.sprite.width, cast(float)button.sprite.height};
		tint := white;
		if state.held tint = .{190, 190, 190, 255};
		DrawTexturePro(button.sprite, source, destination, origin, 0, tint);
	} else {
		colour := style.colour;
		if state.hovered colour = style.hover_colour;
		if state.held colour = style.held_colour;
		DrawRectanglePro(destination, origin, 0, colour);
	}

	if button.text.count > 0 draw_button_text(centre, button.text, style, visual_scale, resolve_font(ui, style.font));
	return state;
}

checkbox :: (ui: *UI, id: Widget_ID, bounds: Rectangle, checked: *bool) -> bool {
	input := get_ui_state(ui);
	state := interact(ui, id, CheckCollisionPointRec(input.mouse, bounds));
	if state.clicked checked.* = !checked.*;
	draw_track(bounds, state);
	if checked.* {
		DrawRectangleRec(.{bounds.x + bounds.width * 0.2, bounds.y + bounds.height * 0.2,
			bounds.width * 0.6, bounds.height * 0.6}, white);
	}
	return state.clicked;
}

slider :: (ui: *UI, id: Widget_ID, bounds: Rectangle, value: *float, minimum: float = 0, maximum: float = 1) -> bool {
	input := get_ui_state(ui);
	assert(bounds.width > 0 && maximum > minimum);
	state := interact(ui, id, CheckCollisionPointRec(input.mouse, bounds));
	previous := value.*;
	if input.captured_id == id {
		fraction := clamp((input.mouse.x - bounds.x) / bounds.width, 0.0, 1.0);
		value.* = minimum + fraction * (maximum - minimum);
	}
	draw_track(bounds, state);
	fill := bounds;
	fill.width *= clamp((value.* - minimum) / (maximum - minimum), 0.0, 1.0);
	DrawRectangleRec(fill, white);
	return previous != value.*;
}

draw_label :: (ui: *UI, text: string, position: Vector2, text_size: float = 20, colour: Color = .{255, 255, 255, 255}, font: Font = .{}) {
	DrawTextEx(resolve_font(ui, font), temp_c_string(text), position, text_size, text_size / 10, colour);
}

input_box :: (ui: *UI, id: Widget_ID, bounds: Rectangle, value: *$T/.[string, int, float], font: Font = .{}, text_size: float = 20) -> bool {
	input := get_ui_state(ui);
	state := interact(ui, id, CheckCollisionPointRec(input.mouse, bounds));
	#if T == string {
		display := value.*;
	} else {
		display := tprint("%", value.*);
	}

	if state.hovered && input.pressed {
		input.focused_id = id;
		editor := get_editor(ui, id);
		if editor.bytes.data != display.data array_copy(*editor.bytes, cast([] u8)display);
		editor.bytes.count = display.count;
	}

	changed := false;
	if input.focused_id == id {
		input.focus_seen = true;
		editor := get_editor(ui, id);
		edited := false;
		backspace := cast(s32)KeyboardKey.BACKSPACE;
		if IsKeyPressed(backspace) || IsKeyPressedRepeat(backspace) {
			edited = erase_character(editor);
		}

		while true {
			key := GetCharPressed();
			if key == 0 break;
			if append_character(editor, key, T) edited = true;
		}

		display = .{editor.bytes.count, editor.bytes.data};
		if edited changed = write_input(value, display);
		if IsKeyPressed(cast(s32)KeyboardKey.ENTER) || IsKeyPressed(cast(s32)KeyboardKey.KP_ENTER) input.focused_id = 0;
	}

	draw_input(bounds, display, input.focused_id == id, state.hovered, resolve_font(ui, font), text_size);
	return changed;
}

deinit_ui :: (ui: *UI) {
	if !ui.internal { ui.* = .{}; return; }
	input := get_ui_state(ui);
	for input.editors array_free(it.bytes);
	array_free(input.editors);
	array_free(input.buttons);
	free(input);
	ui.* = .{};
}

#scope_file

UI_State :: struct {
	mouse: Vector2;
	pressed, down, released: bool;
	hot_id, captured_id, focused_id: Widget_ID;
	focus_seen: bool;
	editors: [..] Editor;
	buttons: [..] Rectangle;
}

get_ui_state :: inline (ui: *UI) -> *UI_State {
	if !ui.internal ui.internal = New(UI_State);
	return cast(*UI_State)ui.internal;
}

Editor :: struct {
	id: Widget_ID;
	bytes: [..] u8;
}

get_editor :: (ui: *UI, id: Widget_ID) -> *Editor {
	input := get_ui_state(ui);
	for * input.editors if it.id == id return it;
	editor := array_add(*input.editors);
	editor.* = .{id = id};
	return editor;
}

erase_character :: (editor: *Editor) -> bool {
	if editor.bytes.count == 0 return false;
	while editor.bytes.count > 0 {
		editor.bytes.count -= 1;
		if editor.bytes.data[editor.bytes.count] & 0xc0 != 0x80 break;
	}
	return true;
}

append_character :: (editor: *Editor, key: s32, $T: Type) -> bool {
	if key < 32 || key == 127 return false;
	#if T != string {
		if key == #char "-" {
			if editor.bytes.count != 0 return false;
		} else if key == #char "." && T == float {
			for editor.bytes if it == #char "." return false;
		} else if key < #char "0" || key > #char "9" return false;
	}

	length: s32;
	encoded := CodepointToUTF8(key, *length);
	for 0..length-1 array_add(*editor.bytes, encoded[it]);
	return true;
}

write_input :: (value: *string, text: string) -> bool {
	value.* = text;
	return true;
}

write_input :: (value: *int, text: string) -> bool {
	if !text || text == "-" return false;
	limit := "9223372036854775807";
	digits := text;
	if digits[0] == #char "-" {
		limit = "9223372036854775808";
		advance(*digits, 1);
	}
	while digits.count && digits[0] == #char "0" advance(*digits, 1);
	if digits.count > limit.count return false;
	if digits.count == limit.count {
		for digits {
			if it > limit[it_index] return false;
			if it < limit[it_index] break;
		}
	}
	number, valid, rest := string_to_int(text);
	if !valid || rest.count != 0 || number == value.* return false;
	value.* = number;
	return true;
}

write_input :: (value: *float, text: string) -> bool {
	if !text || text == "-" || text == "." || text == "-." return false;
	number, valid, rest := string_to_float(text);
	if number > 3.4028234663852886e38 || number < -3.4028234663852886e38 return false;
	if !valid || rest.count != 0 || number == value.* return false;
	value.* = number;
	return true;
}

resolve_font :: (ui: *UI, preferred: Font) -> Font {
	if preferred.texture.id != 0 return preferred;
	if ui.font.texture.id != 0 return ui.font;
	return GetFontDefault();
}

draw_input :: (bounds: Rectangle, text: string, focused: bool, hovered: bool, font: Font, text_size: float) {
	border := Color.{75, 75, 85, 255};
	if hovered border = white;
	if focused border = .{255, 190, 70, 255};
	DrawRectangleRec(bounds, border);
	DrawRectangleRec(.{bounds.x+2, bounds.y+2, bounds.width-4, bounds.height-4}, .{30, 30, 36, 255});
	x := cast(s32)bounds.x + 8;
	y := cast(s32)bounds.y;
	width := cast(s32)bounds.width - 16;
	height := cast(s32)bounds.height;
	label := temp_c_string(text);
	spacing := text_size / 10;
	length := MeasureTextEx(font, label, text_size, spacing).x;
	BeginScissorMode(x, y, width, height);
	defer EndScissorMode();
	position := Vector2.{cast(float)x, bounds.y + (bounds.height - text_size) / 2};
	if focused position.x -= max(0.0, length + 3 - cast(float)width);
	DrawTextEx(font, label, position, text_size, spacing, white);
	if focused DrawRectangleRec(.{position.x + length + 1, position.y, 2, text_size}, white);
}


draw_button_text :: (centre: Vector2, text: string, style: Button_Style, visual_scale: float, font: Font) {
	label := temp_c_string(text);
	font_size := style.text_size * visual_scale;
	spacing := font_size / 10;
	origin := MeasureTextEx(font, label, font_size, spacing) * 0.5;
	DrawTextPro(font, label, centre, origin, 0, font_size, spacing, style.text_colour);
}

left_button :: cast(s32) MouseButton.LEFT;
white :: Color.{255, 255, 255, 255};

interact :: (ui: *UI, id: Widget_ID, inside: bool) -> Interaction {
	input := get_ui_state(ui);
	assert(id != 0);
	if inside && input.hot_id == 0 && (input.captured_id == 0 || input.captured_id == id) {
		input.hot_id = id;
		if input.pressed input.captured_id = id;
	}

	hovered := input.hot_id == id;
	captured := input.captured_id == id;
	return .{hovered, captured && input.down, captured && hovered && input.released};
}

place_button :: (input: *UI_State, pos: Vector2, size: Vector2, padding: float) -> Vector2 {
	half := size * 0.5;
	space := Rectangle.{pos.x - half.x, pos.y - half.y, size.x, size.y};
	gap := max(0.0, padding);
	vertical := false;
	moved := false;
	while true {
		blocked := false;
		for input.buttons {
			if space.x >= it.x + it.width + gap || it.x >= space.x + space.width + gap continue;
			if space.y >= it.y + it.height + gap || it.y >= space.y + space.height + gap continue;
			if !moved {
				offset := pos - Vector2.{it.x + it.width / 2, it.y + it.height / 2};
				vertical = offset.y * offset.y > offset.x * offset.x;
			}
			if vertical space.y = it.y + it.height + gap;
			else space.x = it.x + it.width + gap;
			moved = true;
			blocked = true;
			break;
		}
		if !blocked break;
	}
	array_add(*input.buttons, space);
	return Vector2.{space.x, space.y} + half;
}

if_mouse_is_inside_urmom :: (mouse: Vector2, butt: Rectangle) -> bool {
	return CheckCollisionPointRec(mouse, butt);
}

draw_track :: (bounds: Rectangle, state: Interaction) {
	colour := Color.{64, 64, 72, 255};
	if state.hovered || state.held colour = .{0, 0, 255, 255};
	DrawRectangleRec(bounds, colour);
}

#import "Basic";
#import "Raylib";
