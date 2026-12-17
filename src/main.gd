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

var seed_value: int
var world: Array[String] = []
var player := Vector2i(12, 30)
var mode := "title"
var message := "WASD move  |  E inspect  |  N new run  |  M map  |  Esc pause"
var show_map := false
var floor_id := 0
var health := 5
var turns := 0
var enemy := Vector2i(12, 12)
var facing := Vector2i(1, 0)
var last_damage_turn := -100
var render_font: FontFile

func _ready() -> void:
	render_font = FONT_SOURCE.duplicate()
	render_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	seed_value = int(Time.get_unix_time_from_system())
	if FileAccess.file_exists(SAVE_PATH):
		_load_run()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if mode == "title":
			if event.keycode == KEY_N or event.keycode == KEY_ENTER: _new_run()
			elif event.keycode == KEY_R: _new_run(seed_value)
			return
		if mode == "dead":
			if event.keycode == KEY_N: _new_run()
			return
		if event.keycode == KEY_ESCAPE:
			mode = "paused" if mode == "playing" else "playing"
			message = "The way is held. Press Esc to return." if mode == "paused" else "The road waits."
		elif mode == "paused":
			return
		elif event.keycode == KEY_M:
			show_map = not show_map
		elif event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_SPACE:
			_attack()
		elif event.keycode == KEY_W: _move(Vector2i(0, -1))
		elif event.keycode == KEY_S: _move(Vector2i(0, 1))
		elif event.keycode == KEY_A: _move(Vector2i(-1, 0))
		elif event.keycode == KEY_D: _move(Vector2i(1, 0))
		queue_redraw()

func _new_run(forced_seed: int = -1) -> void:
	seed_value = forced_seed if forced_seed >= 0 else (int(Time.get_unix_time_from_system()) ^ randi())
	_generate()
	player = Vector2i(12, 30)
	facing = Vector2i(1, 0)
	floor_id = 0
	health = 5
	turns = 0
	mode = "playing"
	show_map = false
	message = "Old wheel ruts bend toward a ruined watch. Find its buried stair."
	_save_run()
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
			if x == 87 and y == 30: ch = "D"
			if x > 98 and x < 112 and y > 22 and y < 38: ch = "^" if (x + y) % 4 else " "
			row += ch
		world.append(row)

func _move(delta: Vector2i) -> void:
	var target := player + delta
	var tile := " "
	if floor_id == 1:
		if target.x < 1 or target.x >= 111 or target.y < 1 or target.y >= 26:
			message = "Fractured stone closes the passage."
			return
	else:
		if target.x < 1 or target.x >= WORLD_W - 1 or target.y < 1 or target.y >= WORLD_H - 1: return
		tile = _tile(target)
		if tile == "#" or tile == "^":
			message = "Stone bars the way." if tile == "#" else "A broken escarpment cuts the trail."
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
		message = _describe(player)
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
	_draw_line("W A S D  move      E  inspect / descend      M  map      SPACE  strike      ESC  pause", 80, 540)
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
	_draw_line("┌─ FPARL ─────────────────────────── THE HEATH OF VEY ──────────────────────────┐", 24, 24)
	_draw_line("│ Seed %d   /   Day 01                                    Health %d / 5      │" % [seed_value, health], 24, 42)
	if floor_id == 1:
		_draw_cavern()
	else:
		_draw_heath()
	_draw_line("└───────────────────────────────────────────────────────────────────────────────┘", 24, 708)
	_draw_line(message.left(106), 34, 660)
	_draw_line("WASD move   E inspect / descend   SPACE strike   M map   ESC pause", 34, 684)

func _draw_heath() -> void:
	for y in VIEW_H:
		var row := ""
		var wy := clampi(player.y + y - VIEW_H / 2, 0, WORLD_H - 1)
		for x in VIEW_W:
			var wx := clampi(player.x + x - VIEW_W / 2, 0, WORLD_W - 1)
			var p := Vector2i(wx, wy)
			if p == player:
				row += "@"
			else:
				row += _heath_glyph(_tile(p), p)
		_draw_line(row, 30, 72 + y * CELL_H)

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

func _draw_cavern() -> void:
	_draw_line("│ UNDERWATCH  /  LOWER PASSAGE                                           TURN %d │" % turns, 24, 60)
	for y in 27:
		var row := ""
		for x in 112:
			var edge := x == 0 or y == 0 or x == 111 or y == 26
			var ch := " "
			if edge:
				ch = ["╱", "╲", "▓", "╳", "▒"][(x * 3 + y * 5 + seed_value) % 5]
			elif y == 5 or y == 21:
				ch = ["─", "━", "┄", "≡", "═"][(x + seed_value) % 5]
			elif x % 17 == 0 and y > 5 and y < 22:
				ch = "│" if y % 3 else "┃"
			elif (x + y * 2 + seed_value) % 11 == 0:
				ch = "·" if y > 13 else " "
			if x == 6 and y == 13: ch = "D"
			if Vector2i(x, y) == enemy: ch = "◉"
			if Vector2i(x, y) == player: ch = "@"
			row += ch
		_draw_line(row, 30, 78 + y * CELL_H)
	_draw_line("The stair is the broken square at the western wall. Clear the crawler with SPACE.", 34, 606)

func _draw_pause() -> void:
	_draw_line("", 80, 324)
	_draw_line("╔════════════════════╗", 500, 324)
	_draw_line("║  WAY HELD / PAUSED ║", 500, 342)
	_draw_line("║  ESC  return       ║", 500, 360)
	_draw_line("╚════════════════════╝", 500, 378)

func _draw_line(text: String, x: float, y: float) -> void:
	draw_string(render_font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)

func _save_run() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"version":1,"seed":seed_value,"x":player.x,"y":player.y,"world":world,"floor":floor_id,"health":health,"turns":turns,"enemy_x":enemy.x,"enemy_y":enemy.y,"dead":mode == "dead"}))

func _load_run() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f: return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY and data.has("world") and data.has("x") and data.has("y") and data.world is Array and data.world.size() == WORLD_H:
		seed_value = int(data.seed)
		player = Vector2i(int(data.x), int(data.y))
		world.clear()
		for row in data.world: world.append(str(row))
		floor_id = int(data.get("floor", 0))
		health = int(data.get("health", 5))
		turns = int(data.get("turns", 0))
		enemy = Vector2i(int(data.get("enemy_x", 12)), int(data.get("enemy_y", 12)))
		mode = "dead" if bool(data.get("dead", false)) else "playing"
		if mode == "dead": message = "Your run has ended. The record is sealed."
