package soloquest

import "core:fmt"
import "core:mem"
//import "core:math"
import rl "vendor:raylib"
import "local:odin-tiled/tiled"

WINDOW_WIDTH :: 640
WINDOW_HEIGHT :: 640

debug := true
current_time: f32 = 0.0

world_to_grid :: proc(world_pos: rl.Vector2, tile_size: i32) -> [2]i32 {
	return {i32(world_pos.x / f32(tile_size)), i32(world_pos.y / f32(tile_size))}
}

grid_to_world :: proc(gx: i32, gy: i32, tile_size: i32) -> rl.Vector2 {
	return {f32(gx * tile_size), f32(gy * tile_size)}
}

draw_hovered_tile :: proc(tile_map: Tile_Map, cam: rl.Camera2D) {
	mouse_world := rl.GetScreenToWorld2D(rl.GetMousePosition(), cam)
	tile := world_to_grid(mouse_world, tile_map.tile_width)

	if _, ok := tile_get(tile_map, tile.x, tile.y); ok {
		pos := grid_to_world(tile.x, tile.y, tile_map.width)
		rect := rl.Rectangle {pos.x, pos.y, f32(tile_map.tile_width), f32(tile_map.tile_height)}
		rl.DrawRectangleRec(rect, rl.Fade(rl.YELLOW, 0.25))
		rl.DrawRectangleLinesEx(rect, 2.0 / cam.zoom, rl.YELLOW)
	}
}

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		defer mem.tracking_allocator_destroy(&track)
		context.allocator = mem.tracking_allocator(&track)	
		defer {
			if len(track.allocation_map) > 0 {
				for _, leak in track.allocation_map {
					fmt.printf("[LEAK] %v leaked %m\n", leak.location, leak.size)
				}
			}
		
			if len(track.bad_free_array) > 0 {
				for bad_free in track.bad_free_array {
					fmt.printf("[BAD FREE] %p at %v\n", bad_free.memory, bad_free.location)
				}
			}
		} 
	}

	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Solo Quest!")
	defer rl.CloseWindow()

	overworld_map := tiled.parse_tilemap_and_tilesets("res/maps/overworld.json", context.allocator)
	overworld_texture := rl.LoadTexture("res/tilesheets/ground.png")
	defer rl.UnloadTexture(overworld_texture)

	tile_map: Tile_Map = tile_map_new(5, 5)
	//tile_map_print(tile_map)

	// X, Y, Radius
	// (2, 4)
	player: rl.Vector3 = {f32(2 * overworld_map.tile_width) + 8, f32(4 * overworld_map.tile_height) + 8, 8}

	// TODO: Get hover lines working with zoom.
	camera: rl.Camera2D
	//camera.target = {player.x + 8, player.y + 8}
	//camera.offset = {f32(rl.GetRenderWidth() / 2), f32(rl.GetRenderHeight() / 2)}
	camera.target = {0, 0}
	camera.offset ={0, 0}
	camera.rotation = 0.0
	camera.zoom = 1.0
//	hover_width := f32(overworld_map.tile_width) * camera.zoom
//	hover_height := f32(overworld_map.tile_height) * camera.zoom

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		// DrawWorld
		rl.BeginMode2D(camera)
		tile_map_draw(overworld_map, overworld_texture)
		rl.DrawCircle(i32(player.x), i32(player.y), player.z, rl.RED)
		rl.EndMode2D()

		// Draw UI
		//rl.DrawRectangleLinesEx({stw.x, stw.y, 16, 16}, 2, {0, 255, 255, 255})
		//rl.DrawRectangleLinesEx({math.floor(rl.GetMousePosition().x / hover_width) * hover_width, math.floor(rl.GetMousePosition().y / hover_height) * hover_height, hover_width, hover_height}, 2, {0, 255, 255, 255})
		draw_hovered_tile(tile_map, camera)
		rl.DrawText("Solo Quest", 25, 25, 20, rl.GOLD)
		rl.EndDrawing()
	}

	tile_map_free(&tile_map)
}
