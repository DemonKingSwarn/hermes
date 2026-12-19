UI :: struct {
	mouse: Vector2;
	pressed, down, released: bool;
	hot_id, captured_id: int;
}

Button :: struct {
	width, height: float = 100;
	colour: Color = .{255, 0, 0, 255};
	hover_colour: Color = .{0, 0, 255, 255};
	held_colour: Color = .{0, 0, 160, 255};
	scale: float = 1;
	hover_scale: float = 1.2;
	rotation: float;
	sprite: Texture2D;
	text: string;
	text_size: float = 20;
	text_colour: Color = .{255, 255, 255, 255};
}

Interaction :: struct {
	hovered, held, clicked: bool;
}

begin_ui :: (ui: *UI) {
	ui.mouse = GetMousePosition();
	ui.pressed = IsMouseButtonPressed(left_button);
	ui.down = IsMouseButtonDown(left_button);
	ui.released = IsMouseButtonReleased(left_button);
	ui.hot_id = 0;
	if ui.pressed || (!ui.down && !ui.released) ui.captured_id = 0;
}

end_ui :: (ui: *UI) {
	if !ui.down || ui.released ui.captured_id = 0;
}

normalised_to_screen :: (point: Vector2) -> Vector2 {
	return .{
		(point.x + 1) * 0.5 * cast(float)GetScreenWidth(),
		(1 - point.y) * 0.5 * cast(float)GetScreenHeight()
	};
}

create_button :: (ui: *UI, id: int, centre: Vector2, button: Button = .{}) -> Interaction {
	size := Vector2.{button.width, button.height} * button.scale;
	bounds := Rectangle.{centre.x, centre.y, size.x, size.y};
	state := interact(ui, id, if_mouse_is_inside_urmom(ui.mouse, bounds, button.rotation));

	visual_scale := button.scale;
	if state.hovered visual_scale *= button.hover_scale;
	size = Vector2.{button.width, button.height} * visual_scale;
	destination := Rectangle.{centre.x, centre.y, size.x, size.y};
	origin := size * 0.5;

	if button.sprite.id != 0 {
		source := Rectangle.{0, 0, cast(float)button.sprite.width, cast(float)button.sprite.height};
		tint := white;
		if state.held tint = .{190, 190, 190, 255};
		DrawTexturePro(button.sprite, source, destination, origin, button.rotation, tint);
	} else {
		colour := button.colour;
		if state.hovered colour = button.hover_colour;
		if state.held colour = button.held_colour;
		DrawRectanglePro(destination, origin, button.rotation, colour);
	}

	if button.text.count > 0 draw_button_text(centre, button, visual_scale);
	return state;
}

checkbox :: (ui: *UI, id: int, bounds: Rectangle, checked: *bool) -> bool {
	state := interact(ui, id, CheckCollisionPointRec(ui.mouse, bounds));
	if state.clicked checked.* = !checked.*;
	draw_track(bounds, state);
	if checked.* {
		DrawRectangleRec(.{bounds.x + bounds.width * 0.2, bounds.y + bounds.height * 0.2,
			bounds.width * 0.6, bounds.height * 0.6}, white);
	}
	return state.clicked;
}

slider :: (ui: *UI, id: int, bounds: Rectangle, value: *float, minimum: float = 0, maximum: float = 1) -> bool {
	assert(bounds.width > 0 && maximum > minimum);
	state := interact(ui, id, CheckCollisionPointRec(ui.mouse, bounds));
	previous := value.*;
	if ui.captured_id == id {
		fraction := clamp((ui.mouse.x - bounds.x) / bounds.width, 0.0, 1.0);
		value.* = minimum + fraction * (maximum - minimum);
	}
	draw_track(bounds, state);
	fill := bounds;
	fill.width *= clamp((value.* - minimum) / (maximum - minimum), 0.0, 1.0);
	DrawRectangleRec(fill, white);
	return previous != value.*;
}

#scope_file

draw_button_text :: (centre: Vector2, button: Button, visual_scale: float) {
	font := GetFontDefault();
	label := temp_c_string(button.text);
	font_size := button.text_size * visual_scale;
	spacing := font_size / 10;
	origin := MeasureTextEx(font, label, font_size, spacing) * 0.5;
	DrawTextPro(font, label, centre, origin, button.rotation, font_size, spacing, button.text_colour);
}

left_button :: cast(s32) MouseButton.LEFT;
white :: Color.{255, 255, 255, 255};

interact :: (ui: *UI, id: int, inside: bool) -> Interaction {
	assert(id != 0);
	if inside && ui.hot_id == 0 && (ui.captured_id == 0 || ui.captured_id == id) {
		ui.hot_id = id;
		if ui.pressed ui.captured_id = id;
	}

	hovered := ui.hot_id == id;
	captured := ui.captured_id == id;
	return .{hovered, captured && ui.down, captured && hovered && ui.released};
}

if_mouse_is_inside_urmom :: (mouse: Vector2, butt: Rectangle, rotation: float) -> bool {
	centre := Vector2.{butt.x, butt.y};
	local_mouse := Vector2Rotate(mouse - centre, -rotation * cast(float)DEG2RAD);
	return CheckCollisionPointRec(local_mouse, .{-butt.width / 2, -butt.height / 2, butt.width, butt.height});
}

draw_track :: (bounds: Rectangle, state: Interaction) {
	colour := Color.{64, 64, 72, 255};
	if state.hovered || state.held colour = .{0, 0, 255, 255};
	DrawRectangleRec(bounds, colour);
}

#import "Basic";
#import "Raylib";
