#import,file "./module.jai";
#import "Raylib";
#import "Basic";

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

		white := Color.{255, 255, 255, 255};
		DrawText("Poke the butt(on)", 32, 32, 30, white);
		DrawText(temp_c_string(tprint("Pokes: %", clicks)), 32, 80, 20, white);

		checkbox(*ui, 2, .{32, 132, 24, 24}, *spin);
		DrawText("Spin the butt(on)", 68, 134, 20, white);

		DrawText("Spin speed", 32, 184, 20, white);
		slider(*ui, 3, .{32, 216, 224, 20}, *speed, 0, 360);

		if spin angle += speed * GetFrameTime();
		centre := normalised_to_screen(.{0, 0});
		if create_button(*ui, 1, centre, .{rotation = angle, text = "Poke me"}).clicked clicks += 1;

		reset_centre := normalised_to_screen(.{0, -0.5});
		if create_button(*ui, 4, reset_centre, .{sprite = reset_sprite, text = "Reset"}).clicked {
			clicks = 0;
			spin = false;
			angle = 0;
		}

		reset_temporary_storage();
	}
}
