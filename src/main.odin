package soloquest

import "core:fmt"
import "core:mem"

Tile :: struct {
	id: i32,
	x: i32,
	y: i32,
	neighbors: [dynamic]Tile,
	walkable: bool,
}

Tile_Map :: struct {
	width: i32,
	height: i32,
	tiles: []Tile,
}

tile_map_new :: proc(width: i32, height: i32) -> Tile_Map {
	tile_map: Tile_Map
	tile_map.width = width
	tile_map.height = height
	tile_map.tiles = make([]Tile, width * height)

	for row: i32 = 0; row < tile_map.height; row += 1 {
		for col: i32 = 0; col < tile_map.width; col += 1 {
			index := row * tile_map.width + col
			tile_map.tiles[index] = {
				id = index,
				x = col,
				y = row,
				neighbors = make([dynamic]Tile, 0, 8),
				walkable = true,
			}
		}
	}

	return tile_map
}
tile_map_free :: proc(tile_map: ^Tile_Map) {
	for &tile in tile_map.tiles {
		delete(tile.neighbors)
	}

	delete(tile_map.tiles)
}

tile_map_draw :: proc(tile_map: Tile_Map) {
	for row: i32 = 0; row < tile_map.height; row += 1 {
		for col: i32 = 0; col < tile_map.width; col += 1 {
			index := row * tile_map.width + col
			fmt.printf("ID: %d (%d, %d) -> ", index, tile_map.tiles[index].x, tile_map.tiles[index].y)
			for n in tile_map.tiles[index].neighbors {
				fmt.printf("%d ", n.id)
			}
			fmt.println()
		}
	}
}

tile_find_neighbors :: proc(tile_map: Tile_Map, t: ^Tile) {
	for dy: i32 = -1; dy <= 1; dy += 1 {
		for dx: i32 = -1; dx <= 1; dx += 1 {
			if dy == 0 && dx == 0 {
				continue
			}

			nx := t.x + dx
			ny := t.y + dy

			if nx >= 0 && nx < tile_map.width && ny >= 0 && ny < tile_map.height {
				append(&t.neighbors, tile_map.tiles[ny * tile_map.width + nx])
			}
		}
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

	tile_map: Tile_Map = tile_map_new(5, 5)
	for &t in tile_map.tiles {
		tile_find_neighbors(tile_map, &t)
	}
	tile_map_draw(tile_map)
	tile_map_free(&tile_map)
}
