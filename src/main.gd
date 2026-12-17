extends Node2D

const SAVE_PATH := "user://run.json"
const FONT_SOURCE: FontFile = preload("res://assets/fonts/DejaVuSansMono.ttf")
const FONT_SIZE := 16
const CELL_W := 10.0
const CELL_H := 18.0
const SCREEN_W := 1280.0
const SCREEN_H := 720.0
const WORLD_W := 120
const WORLD_H := 60
const VIEW_W := 112
const VIEW_H := 29
const CAVE_W := 112
const CAVE_H := 27
const RAY_FOV := 1.22
const RAY_DEPTH := 80.0
const MOUSE_SENSITIVITY := 0.0028

var seed_value: int
var world: Array[String] = []
var player := Vector2i(12, 30)
var mode := "title"
var message := ""
var show_map := false
var floor_id := 0
var health := 5
var turns := 0
var enemy := Vector2i(12, 12)
var facing := Vector2i(1, 0)
var yaw := 0.0
var pitch := 0.0
var last_damage_turn := -100
var render_font: FontFile

func _ready() -> void:
	render_font = FONT_SOURCE.duplicate()
	render_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	seed_value = int(Time.get_unix_time_from_system())
	if FileAccess.file_exists(SAVE_PATH):
		_load_run()
	_set_mouse_capture(mode == "playing")
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mode == "playing" and not show_map:
		yaw = wrapf(yaw + event.relative.x * MOUSE_SENSITIVITY, -TAU, TAU)
		pitch = clampf(pitch + event.relative.y * MOUSE_SENSITIVITY, -0.42, 0.42)
		queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if mode == "title":
			if event.keycode == KEY_N or event.keycode == KEY_ENTER: _new_run()
			elif event.keycode == KEY_R: _new_run(seed_value)
			return
		if mode == "dead":
			if event.keycode == KEY_N: _new_run()
			return
		if event.keycode == KEY_F12:
			_capture_screenshot()
			return
		if event.keycode == KEY_ESCAPE:
			mode = "paused" if mode == "playing" else "playing"
			message = "The way is held. Press Esc to return." if mode == "paused" else "The road waits."
			_set_mouse_capture(mode == "playing" and not show_map)
		elif mode == "paused":
			if event.keycode == KEY_N: _new_run()
			return
		elif event.keycode == KEY_M:
			show_map = not show_map
			_set_mouse_capture(not show_map)
		elif event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_SPACE:
			_attack()
		elif event.keycode == KEY_W: _move(_forward_grid())
		elif event.keycode == KEY_S: _move(-_forward_grid())
		elif event.keycode == KEY_A: _move(_strafe_grid(-1))
		elif event.keycode == KEY_D: _move(_strafe_grid(1))
		queue_redraw()

func _set_mouse_capture(capture: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capture else Input.MOUSE_MODE_VISIBLE

func _capture_screenshot() -> void:
	var project_screenshots := ProjectSettings.globalize_path("res://docs/screenshots")
	var directory := project_screenshots if DirAccess.dir_exists_absolute(project_screenshots) else "user://screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var image := get_viewport().get_texture().get_image()
	var view_name := "survey" if show_map else ("underwatch" if floor_id == 1 else "heath")
	var path := "%s/FPARL-%d-%s.png" % [directory, seed_value, view_name]
	var error := image.save_png(path)
	message = "Screenshot saved to %s." % path if error == OK else "Could not save screenshot (error %d)." % error
	queue_redraw()

func _forward_grid() -> Vector2i:
	var direction := Vector2(cos(yaw), sin(yaw))
	return Vector2i(roundi(direction.x), roundi(direction.y))

func _strafe_grid(side: int) -> Vector2i:
	var forward := _forward_grid()
	return Vector2i(-forward.y, forward.x) * side

func _new_run(forced_seed: int = -1) -> void:
	seed_value = forced_seed if forced_seed >= 0 else (int(Time.get_unix_time_from_system()) ^ randi())
	_generate()
	player = Vector2i(12, 30)
	facing = Vector2i(1, 0)
	yaw = 0.0
	pitch = 0.0
	floor_id = 0
	health = 5
	turns = 0
	mode = "playing"
	show_map = false
	message = "Old wheel ruts bend toward a ruined watch. Find its buried stair."
	_save_run()
	_set_mouse_capture(true)
	queue_redraw()

func _generate() -> void:
	world.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in WORLD_H:
		var row := ""
		for x in WORLD_W:
			var n := sin(float(x) * 0.13 + float(seed_value % 91)) + cos(float(y) * 0.17)
			var ch := "." if n > -0.5 else ","
			if x == 12 or (x > 12 and x < 82 and abs(y - 30 - int(5 * sin(x * 0.07))) < 2): ch = "="
			if x > 45 and x < 58 and y > 18 and y < 42 and rng.randf() < 0.13: ch = "T"
			if x > 78 and x < 96 and y > 20 and y < 40: ch = "#"
			if x >= 78 and x < 87 and y == 30: ch = "="
			if x == 87 and y == 30: ch = "D"
			if x > 98 and x < 112 and y > 22 and y < 38: ch = "^" if (x + y) % 4 else " "
			row += ch
		world.append(row)

func _move(delta: Vector2i) -> void:
	var target := player + delta
	var tile := _cave_tile(target) if floor_id == 1 else _tile(target)
	if floor_id == 1:
		if target.x < 1 or target.x >= CAVE_W - 1 or target.y < 1 or target.y >= CAVE_H - 1:
			message = "Fractured stone closes the passage."
			return
	else:
		if target.x < 1 or target.x >= WORLD_W - 1 or target.y < 1 or target.y >= WORLD_H - 1: return
	if tile == "#" or tile == "^" or tile == "T":
		message = "Stone bars the way." if tile == "#" else ("A pine trunk bars the way." if tile == "T" else "A broken escarpment cuts the trail.")
		return
	facing = delta
	player = target
	turns += 1
	if floor_id == 1:
		message = "The lower passage bends through fractured stone."
	else:
		tile = _tile(player)
		if tile == "D":
			message = "A stair descends beneath the old watch. Press E to descend."
		elif tile == "T": message = "A black pine. Old cuts mark its eastern side."
		elif tile == "=": message = "Cart ruts run toward the abandoned settlement."
		else: message = "Open heath. The ridge remains east."
	if floor_id == 1:
		if player == enemy:
			if turns > last_damage_turn:
				health -= 1
				last_damage_turn = turns
			if health <= 0:
				mode = "dead"
				message = "Your run has ended. The record is sealed."
				_save_run()
				return
			message = "The tunnel crawler strikes. Space to fight."
		elif turns % 3 == 0 and enemy.x > player.x: enemy.x -= 1
	_save_run()

func _interact() -> void:
	if floor_id == 0 and _tile(player) == "D":
		floor_id = 1
		player = Vector2i(6, 13)
		enemy = Vector2i(12, 12)
		message = "Below the watch, a crawler moves in the dark. Find the stair back."
	elif floor_id == 1 and player == Vector2i(6, 13):
		floor_id = 0
		player = Vector2i(87, 30)
		message = "You climb back into the heath. The road remains open."
	else:
		message = "The lower stone is scored with old claw marks." if floor_id == 1 else _describe(player)
	_save_run()
	queue_redraw()

func _attack() -> void:
	if floor_id == 1 and enemy.x >= 0 and player.distance_to(enemy) <= 1.5:
		enemy = Vector2i(-10, -10)
		message = "The crawler recoils into a crack. The stair is clear."
	else:
		message = "Your strike finds only cold air."
	queue_redraw()
	_save_run()

func _tile(p: Vector2i) -> String:
	return world[p.y].substr(p.x, 1) if p.y >= 0 and p.y < world.size() and p.x >= 0 and p.x < WORLD_W else " "

func _cave_tile(p: Vector2i) -> String:
	if p.x < 0 or p.x >= CAVE_W or p.y < 0 or p.y >= CAVE_H: return "#"
	if p.x == 0 or p.x == CAVE_W - 1 or p.y == 0 or p.y == CAVE_H - 1: return "#"
	if p == Vector2i(6, 13): return "D"
	if p.x == 25 and p.y > 4 and p.y < 23 and p.y % 8 != 0: return "#"
	if p.x == 50 and p.y > 3 and p.y < 22 and p.y % 7 != 0: return "#"
	if p.x == 76 and p.y > 5 and p.y < 24 and p.y % 9 != 0: return "#"
	return "."

func _describe(p: Vector2i) -> String:
	var t := _tile(p)
	return {"D":"A stair under the watchtower. Its lower steps are swallowed by dark.", "T":"Pine resin seals a shallow inscription.", "=":"Old cart ruts, worn smooth by generations.", "#":"A roofless stone enclosure.", ".":"Wind combs the heath."}.get(t, "A narrow trail between stones.")

func _draw() -> void:
	if mode == "title":
		_draw_title()
		return
	if mode == "dead":
		_draw_dead()
		return
	_draw_play()
	if mode == "paused":
		_draw_pause()

func _draw_title() -> void:
	_draw_line("╔══════════════════════════════════════════════════════════════════════════════╗", 80, 52)
	_draw_line("║  F P A R L                                             FIELD NOTES   /   01  ║", 80, 70)
	_draw_line("╚══════════════════════════════════════════════════════════════════════════════╝", 80, 88)
	_draw_line(" ", 80, 126)
	_draw_line("                  .                 .                       .", 80, 162)
	_draw_line("        ♠        /|\\        ┌──────┐          ▲", 80, 180)
	_draw_line("       /|\\      / | \\       │      │         /#\\", 80, 198)
	_draw_line("      / | \\       |         │  ▫   │        /###\\       .", 80, 216)
	_draw_line("  ·  /  |  \\  ·   |  ━━━━━━━┴──────┴━━━━━━━/#####\\  ·", 80, 234)
	_draw_line("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━", 80, 252)
	_draw_line("A quiet frontier of roads, ruins, and buried histories.", 80, 306)
	_draw_line("Follow the heath road east. Descend beneath the watch. Return if you can.", 80, 342)
	_draw_line("", 80, 378)
	_draw_line("[ N ]  BEGIN A NEW RUN", 80, 432)
	_draw_line("[ R ]  REPLAY SEED  %d" % seed_value, 80, 468)
	_draw_line("W / S move   A / D strafe   Mouse look   E inspect   M survey   SPACE strike   ESC pause", 80, 540)
	_draw_line("A SILENT, SEED-BOUND ASCII EXPLORATION", 80, 612)
	_draw_line("", 80, 630)
	_draw_line("╔══════════════════════════════════════════════════════════════════════════════╗", 80, 666)

func _draw_dead() -> void:
	_draw_line("╔══════════════════════════════════════════════════════════════════════════════╗", 80, 52)
	_draw_line("║  THE RECORD IS SEALED                                                       ║", 80, 70)
	_draw_line("╚══════════════════════════════════════════════════════════════════════════════╝", 80, 88)
	_draw_line("", 80, 160)
	_draw_line("The road keeps its silence.", 80, 216)
	_draw_line("Seed %d   /   %d turns   /   Heath %s" % [seed_value, turns, "beneath the watch" if floor_id == 1 else "of Vey"], 80, 270)
	_draw_line("The local record is permanent. Begin again with [ N ].", 80, 324)
	_draw_line("[ N ]  BEGIN A NEW RUN", 80, 414)
	_draw_line("", 80, 486)
	_draw_line("╚══════════════════════════════════════════════════════════════════════════════╝", 80, 666)

func _draw_play() -> void:
	if show_map:
		_draw_map()
		return
	var region := "UNDERWATCH" if floor_id == 1 else "THE HEATH OF VEY"
	var heading := posmod(roundi(rad_to_deg(yaw)), 360)
	_draw_line("┌─ FPARL ───────────── %s ───────────── LOOK %03d° ───────────────┐" % [region, heading], 24, 24)
	_draw_line("│ Seed %d   /   Day 01                                      Health %d / 5    │" % [seed_value, health], 24, 42)
	_draw_ray_scene()
	_draw_line("└───────────────────────────────────────────────────────────────────────────────┘", 24, 708)
	_draw_line(message.left(106), 34, 660)
	_draw_line("MOUSE look   W/S forward/back   A/D strafe   E inspect   SPACE strike   M map   ESC pause", 34, 684)

func _draw_ray_scene() -> void:
	var canvas: Array = []
	for y in VIEW_H:
		var row: Array[String] = []
		row.resize(VIEW_W)
		row.fill(" ")
		canvas.append(row)
	var horizon := float(VIEW_H) * 0.43 - pitch * 8.0
	var origin := Vector2(float(player.x) + 0.5, float(player.y) + 0.5)
	for column in VIEW_W:
		var ray_offset := ((float(column) + 0.5) / float(VIEW_W) - 0.5) * RAY_FOV
		var angle := yaw + ray_offset
		var ray_direction := Vector2(cos(angle), sin(angle))
		var hit := _cast_ray(origin, ray_direction)
		var distance := maxf(float(hit.distance) * cos(ray_offset), 0.18)
		var wall_height := minf(float(VIEW_H) * 1.8, maxf(2.0, float(VIEW_H) * 0.9 / distance))
		var top := int(floor(horizon - wall_height * 0.5))
		var bottom := int(ceil(horizon + wall_height * 0.5))
		var hit_u := float(hit.u)
		for y in VIEW_H:
			if y < horizon - 2.0:
				var sky_hash := absi(column * 7919 + y * 1049 + seed_value % 4099) % 191
				if sky_hash == 0: canvas[y][column] = "·"
				continue
			if str(hit.tile) != " " and y >= top and y <= bottom:
				var vertical := clampf((float(y - top) + 0.5) / maxf(wall_height, 1.0), 0.0, 0.999)
				canvas[y][column] = _wall_glyph(str(hit.tile), hit_u, vertical, int(hit.cell.x), int(hit.cell.y), distance, int(hit.side))
			elif y > bottom:
				var row_depth := maxf(float(y) - horizon, 0.5)
				var floor_depth := minf(float(VIEW_H) * 0.52 / row_depth, RAY_DEPTH)
				var floor_point := origin + ray_direction * floor_depth
				var floor_cell := Vector2i(floori(floor_point.x), floori(floor_point.y))
				var ground_tile := _cave_tile(floor_cell) if floor_id == 1 else _tile(floor_cell)
				var ground_glyph := _floor_glyph(ground_tile, floor_point, floor_depth)
				if not ground_glyph.is_empty(): canvas[y][column] = ground_glyph
	var crosshair_y := clampi(roundi(horizon), 1, VIEW_H - 2)
	canvas[crosshair_y][VIEW_W >> 1] = "+"
	for row_index in VIEW_H:
		var line := ""
		for glyph in canvas[row_index]:
			line += glyph
		_draw_line(line, 80, 72 + row_index * CELL_H)
	if floor_id == 1:
		_draw_line("UNDERWATCH  /  Find the broken stair or drive off the crawler.", 34, 606)

func _cast_ray(origin: Vector2, direction: Vector2) -> Dictionary:
	var map_x := floori(origin.x)
	var map_y := floori(origin.y)
	var delta_x := absf(1.0 / direction.x) if absf(direction.x) > 0.00001 else 1.0e20
	var delta_y := absf(1.0 / direction.y) if absf(direction.y) > 0.00001 else 1.0e20
	var step_x := 1 if direction.x >= 0.0 else -1
	var step_y := 1 if direction.y >= 0.0 else -1
	var side_x := (float(map_x + 1) - origin.x) * delta_x if step_x > 0 else (origin.x - float(map_x)) * delta_x
	var side_y := (float(map_y + 1) - origin.y) * delta_y if step_y > 0 else (origin.y - float(map_y)) * delta_y
	var side := 0
	var distance := RAY_DEPTH
	var hit_tile := " "
	var hit_cell := Vector2i(-1, -1)
	for _step in 128:
		if side_x < side_y:
			map_x += step_x
			distance = side_x
			side_x += delta_x
			side = 0
		else:
			map_y += step_y
			distance = side_y
			side_y += delta_y
			side = 1
		if distance > RAY_DEPTH: break
		hit_cell = Vector2i(map_x, map_y)
		hit_tile = _cave_tile(hit_cell) if floor_id == 1 else _tile(hit_cell)
		if floor_id == 1 and enemy.x >= 0 and hit_cell == enemy:
			hit_tile = "C"
			break
		if hit_tile in ["#", "^", "T", "D"]:
			break
	var hit_point := origin + direction * distance
	var u := hit_point.y - floorf(hit_point.y) if side == 0 else hit_point.x - floorf(hit_point.x)
	return {"distance": distance, "tile": hit_tile, "cell": hit_cell, "u": u, "side": side}

func _wall_glyph(tile: String, u: float, v: float, cell_x: int, cell_y: int, depth: float, side: int) -> String:
	var grain := absi(cell_x * 53 + cell_y * 97 + int(u * 13.0) * 17 + int(v * 19.0) * 29 + seed_value % 43 + side * 7) % 13
	if tile == "T":
		if v < 0.43: return ["♠", "♣", "♧", "♣", "✦", "♧", "♠"][grain % 7]
		if v < 0.72: return ["╱", "╲", "†", "╲", "╱", "♣", "╲"][grain % 7]
		return "│" if grain % 3 else "┃"
	if tile == "D":
		if v < 0.12 or v > 0.88: return "┌" if v < 0.5 else "└"
		return "▣" if grain % 4 == 0 else ("┃" if u < 0.16 or u > 0.84 else " ")
	if tile == "C":
		if v < 0.28: return "╱" if grain % 2 == 0 else "╲"
		if v < 0.72: return "◉" if grain % 3 else "▓"
		return "╲" if grain % 2 == 0 else "╱"
	if tile == "^":
		if v < 0.24: return "▲" if grain % 3 else "△"
		return ["╱", "╲", "▓", "▒", "╳", "╱", "╲"][grain % 7]
	if tile == "#":
		if grain in [0, 1, 7]: return "─" if side == 0 else "│"
		return ["╬", "┼", "▓", "╬", "┤", "▒", "┼", "┬", "┴", "╳"][grain % 10]
	if depth > 12.0: return "░" if grain < 3 else "▒"
	return ["╱", "╲", "▓", "▒", "╳", "┼", "╱", "╲", "░", "▒", "┃", "│", "╳"][grain]

func _floor_glyph(tile: String, point: Vector2, depth: float) -> String:
	var x := floori(point.x)
	var y := floori(point.y)
	var phase := absi(x * 31 + y * 73 + seed_value % 997) % 16
	if tile == "=":
		if absf(point.y - roundf(point.y)) < 0.11: return "═" if phase % 3 == 0 else "━"
		return "·" if phase < 3 and depth < 22.0 else " "
	if tile == "#" or tile == "^": return " "
	var threshold := 5 if depth < 7.0 else (3 if depth < 15.0 else 1)
	if phase >= threshold: return " "
	return ["·", "˙", "'", ":", "∙"][phase % 5]

func _heath_glyph(tile: String, p: Vector2i) -> String:
	var phase := absi(p.x * 17 + p.y * 31 + seed_value % 23) % 7
	match tile:
		"=": return "━" if phase < 4 else "═"
		"T": return ["♠", "♣", "♧", "♣", "†", "♧", "♠"][phase]
		"#": return ["╬", "┼", "▓", "╬", "┤", "▒", "┼"][phase]
		"D": return "▣"
		"^": return ["▲", "△", "╱", "▲", "╲", "△", "▲"][phase]
		" ": return " "
		_: return ["·", "˙", ":", "′", "'", "ˈ", "∙"][phase]

func _draw_map() -> void:
	_draw_line("┌─ SURVEY ─────────────────────────── SEED %d ─────────────────────────────────┐" % seed_value, 24, 24)
	var map_w := 112
	var map_h := 34 if floor_id == 0 else 27
	for y in map_h:
		var row := ""
		if floor_id == 1:
			for x in map_w:
				var p := Vector2i(x, y)
				var is_edge := x == 0 or y == 0 or x == map_w - 1 or y == map_h - 1
				row += "@" if p == player else ("D" if p == Vector2i(6, 13) else ("◉" if p == enemy else ("╱" if is_edge else ("·" if (x + y) % 9 == 0 else " "))))
		else:
			var wy := clampi(player.y + y - map_h / 2, 0, WORLD_H - 1)
			for x in map_w:
				var wx := clampi(player.x + x - map_w / 2, 0, WORLD_W - 1)
				var p := Vector2i(wx, wy)
				row += "@" if p == player else _heath_glyph(_tile(p), p)
		_draw_line(row, 30, 72 + y * CELL_H)
	_draw_line("@ YOU   D STAIR   ◉ CRAWLER" if floor_id == 1 else "@ YOU   ━ ROAD   ♠ PINE   ▣ STAIR   ▓ RUIN   ▲ RIDGE", 30, 684)
	_draw_line("M return", 1110, 684)

func _draw_pause() -> void:
	_draw_line("", 80, 324)
	_draw_line("╔════════════════════╗", 500, 324)
	_draw_line("║  WAY HELD / PAUSED ║", 500, 342)
	_draw_line("║ ESC return / N run ║", 500, 360)
	_draw_line("╚════════════════════╝", 500, 378)

func _draw_line(text: String, x: float, y: float) -> void:
	draw_string(render_font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)

func _save_run() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"version":1,"seed":seed_value,"x":player.x,"y":player.y,"world":world,"floor":floor_id,"health":health,"turns":turns,"enemy_x":enemy.x,"enemy_y":enemy.y,"yaw":yaw,"pitch":pitch,"dead":mode == "dead"}))

func _load_run() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f: return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY and data.has("world") and data.has("x") and data.has("y") and data.world is Array and data.world.size() == WORLD_H:
		seed_value = int(data.seed)
		player = Vector2i(int(data.x), int(data.y))
		world.clear()
		for row in data.world: world.append(str(row))
		var approach_row := world[30]
		for x in range(78, 87): approach_row = approach_row.substr(0, x) + "=" + approach_row.substr(x + 1)
		world[30] = approach_row
		floor_id = int(data.get("floor", 0))
		health = int(data.get("health", 5))
		turns = int(data.get("turns", 0))
		enemy = Vector2i(int(data.get("enemy_x", 12)), int(data.get("enemy_y", 12)))
		yaw = float(data.get("yaw", 0.0))
		pitch = clampf(float(data.get("pitch", 0.0)), -0.42, 0.42)
		mode = "dead" if bool(data.get("dead", false)) else "playing"
		if mode == "dead":
			message = "Your run has ended. The record is sealed."
		else:
			message = "A saved run resumes. Mouse look is active; press Esc to release the cursor."
