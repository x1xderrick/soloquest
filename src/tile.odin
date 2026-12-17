package soloquest

Tile :: struct {
	id: i32,
	x: i32,
	y: i32,
	neighbors: [dynamic]Tile,
	walkable: bool,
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

tile_get :: proc(tile_map: Tile_Map, x: i32, y: i32) -> (i32, bool) {
	if x < 0 || x >= tile_map.width || y < 0 || y >= tile_map.height {
		return 0, false
	}

	return tile_map.tiles[y * tile_map.width + x].id, true
}

