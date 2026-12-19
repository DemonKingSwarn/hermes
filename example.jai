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
	labels_id :: 2;
	padding_id :: 3;
	reset_id :: 4;
	name_id :: 5;
	amount_id :: 6;
	padding_input_id :: 7;
	name := "urmom";
	amount := 1;
	clicks := 0;
	show_labels := true;

	while !WindowShouldClose() {
		BeginDrawing();
		defer EndDrawing();
		ClearBackground(.{0, 0, 0, 255});

		begin_ui(*ui);
		defer end_ui(*ui);

		draw_label(*ui, "Poke the butt(on)", .{32, 32}, 30);
		draw_label(*ui, tprint("% poked % times", name, clicks), .{32, 80}, 20);

		checkbox(*ui, labels_id, .{32, 132, 24, 24}, *show_labels);
		draw_label(*ui, "Show labels", .{68, 134}, 20);

		draw_label(*ui, "Button padding", .{32, 184}, 20);
		slider(*ui, padding_id, .{32, 216, 224, 20}, *ui.button_padding, 0, 60);

		draw_label(*ui, "Who's poking?", .{32, 270}, 20);
		input_box(*ui, name_id, .{32, 298, 224, 36}, *name);
		draw_label(*ui, "Pokes per poke", .{32, 356}, 20);
		input_box(*ui, amount_id, .{32, 384, 224, 36}, *amount);
		draw_label(*ui, "Padding in pixels", .{32, 442}, 20);
		input_box(*ui, padding_input_id, .{32, 470, 224, 36}, *ui.button_padding);

		pos := normalised_to_screen(.{0, 0});
		poke_text := "Poke me";
		reset_text := "Reset";
		if !show_labels {
			poke_text = "";
			reset_text = "";
		}
		if create_button(*ui, poke_id, pos, .{text = poke_text}).clicked clicks += amount;
		if create_button(*ui, reset_id, pos, .{reset_sprite, reset_text}).clicked clicks = 0;

		reset_temporary_storage();
	}
}

#scope_file

#import,file "./module.jai";
#import "Raylib";
#import "Basic";
