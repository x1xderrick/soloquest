package soloquest

import rl "vendor:raylib"

main :: proc() {
	rl.InitWindow(640, 480, "Solo Quest")
	defer rl.CloseWindow()

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		rl.DrawRectangle(100, 100, 100, 100, rl.RED)
		rl.DrawText("Solo Quest", 150, 150, 22, rl.GOLD)
		rl.EndDrawing()
	}
}