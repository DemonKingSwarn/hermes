main :: () {
	InitWindow(1280, 720, "Immediate Mode UI");
	if !IsWindowReady() return;
	defer CloseWindow();
	SetTargetFPS(60);

	reset_image := GenImageColor(100, 100, .{0, 0, 0, 0});
	ImageDrawCircle(*reset_image, 50, 50, 49, .{255, 190, 70, 255});
	ImageDrawCircle(*reset_image, 50, 50, 44, .{112, 47, 145, 255});
	reset_sprite := LoadTextureFromImage(reset_image);
	UnloadImage(reset_image);
	defer UnloadTexture(reset_sprite);

	ui: UI;
	defer deinit_ui(*ui);
	font_path :: "";
	if font_path.count > 0 ui.font = LoadFontEx(temp_c_string(font_path), 32, null, 0);
	defer if ui.font.texture.id != 0 && ui.font.texture.id != GetFontDefault().texture.id UnloadFont(ui.font);

	poke_id :: 1;
	spin_id :: 2;
	speed_id :: 3;
	reset_id :: 4;
	name_id :: 5;
	amount_id :: 6;
	speed_input_id :: 7;
	name := "urmom";
	amount := 1;
	clicks := 0;
	spin := false;
	speed: float = 90;
	angle: float = 0;

	while !WindowShouldClose() {
		BeginDrawing();
		defer EndDrawing();
		ClearBackground(.{0, 0, 0, 255});

		begin_ui(*ui);
		defer end_ui(*ui);

		draw_label(*ui, "Poke the butt(on)", .{32, 32}, 30);
		draw_label(*ui, tprint("% poked % times", name, clicks), .{32, 80}, 20);

		checkbox(*ui, spin_id, .{32, 132, 24, 24}, *spin);
		draw_label(*ui, "Spin the butt(on)", .{68, 134}, 20);

		draw_label(*ui, "Spin speed", .{32, 184}, 20);
		slider(*ui, speed_id, .{32, 216, 224, 20}, *speed, 0, 360);

		draw_label(*ui, "Who's poking?", .{32, 270}, 20);
		input_box(*ui, name_id, .{32, 298, 224, 36}, *name);
		draw_label(*ui, "Pokes per poke", .{32, 356}, 20);
		input_box(*ui, amount_id, .{32, 384, 224, 36}, *amount);
		draw_label(*ui, "Degrees per second", .{32, 442}, 20);
		input_box(*ui, speed_input_id, .{32, 470, 224, 36}, *speed);

		if spin angle += speed * GetFrameTime();
		centre := normalised_to_screen(.{0, 0});
		if create_button(*ui, poke_id, centre, .{rotation = angle, text = "Poke me"}).clicked clicks += amount;

		reset_centre := normalised_to_screen(.{0, -0.5});
		if create_button(*ui, reset_id, reset_centre, .{sprite = reset_sprite, text = "Reset"}).clicked {
			clicks = 0;
			spin = false;
			angle = 0;
		}

		reset_temporary_storage();
	}
}

#scope_file

#import,file "./module.jai";
#import "Raylib";
#import "Basic";
