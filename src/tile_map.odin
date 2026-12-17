package soloquest

import "core:fmt"
import "core:math"
import rl "vendor:raylib"
import "local:odin-tiled/tiled"

Tile_Map :: struct {
	width: i32,
	height: i32,
	tiles: []Tile,
	tile_width: i32,
	tile_height: i32,
}

tile_map_new :: proc(width: i32, height: i32) -> Tile_Map {
	tile_map: Tile_Map
	tile_map.width = width
	tile_map.height = height
	tile_map.tile_width = 16	// TODO: Change these from hardcoded values
	tile_map.tile_height = 16 // TODO: Change these from hardcoded values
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

	for &t in tile_map.tiles {
		tile_find_neighbors(tile_map, &t)
	}

	return tile_map
}

tile_map_draw :: proc(t_map: tiled.Map, texture: rl.Texture2D) {
	tile_width: i32 = 16
	tile_height: i32 = 16

	for layer in t_map.layers {
		if layer.type == .TileLayer && layer.name == "background" {
			current_time += rl.GetFrameTime()

			for y in 0..<layer.height {
				for x in 0..<layer.width {
					gid := layer.data[y * layer.width + x]
					if gid == 0 {
						continue
					}
					tile_x := i32(gid - 1) % (texture.width / tile_width)
					tile_y := i32(gid - 1) / (texture.width / tile_height)

					src_rect := rl.Rectangle {
						x = f32(tile_x * tile_width),
						y = f32(tile_y * tile_height),
						width = f32(tile_width),
						height = f32(tile_height),
					}

					dst_rect := rl.Rectangle {
						x = f32(x * tile_width) + math.cos(current_time) * 4.0 - 4,
						y = f32(y * tile_height) + math.sin(current_time) * 4.0 - 4,
						width = f32(f32(tile_width) * 1.5),
						height = f32(f32(tile_height) * 1.5),
					}

					rl.DrawTexturePro(texture, src_rect, dst_rect, rl.Vector2{0, 0}, 0, rl.WHITE)
				}
			}
		} else if layer.type == .TileLayer {
			for y in 0..<layer.height {
				for x in 0..<layer.width {
					gid := layer.data[y * layer.width + x]
					if gid == 0 {
						continue
					}
					tile_x := i32(gid - 1) % (texture.width / tile_width)
					tile_y := i32(gid - 1) / (texture.width / tile_height)
					src_rect := rl.Rectangle{
						x = f32(tile_x * tile_width),
						y = f32(tile_y * tile_height),
						width = f32(tile_width),
						height = f32(tile_height),
					}

					dst_rect := rl.Rectangle{
						x = f32(x * tile_width),
						y = f32(y * tile_height),
						width = f32(tile_width),
						height = f32(tile_height),
					}

					rl.DrawTexturePro(texture, src_rect, dst_rect, rl.Vector2{0, 0}, 0, rl.WHITE)
					if debug {
						for prop in layer.properties {
							if prop.value == true {
								rl.DrawCircle(i32(dst_rect.x + 8), i32(dst_rect.y + 8), 5, rl.MAGENTA)
							}
						}
					}
				}
			}
		} 
	}
}

tile_map_free :: proc(tile_map: ^Tile_Map) {
	for &tile in tile_map.tiles {
		delete(tile.neighbors)
	}

	delete(tile_map.tiles)
}

tile_map_print :: proc(tile_map: Tile_Map) {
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

