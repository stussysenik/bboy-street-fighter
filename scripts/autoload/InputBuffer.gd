extends Node

## Global input buffer service.
## Tracks recent directional + button inputs per player so motion inputs
## (quarter-circles, etc.) feel responsive. Polled by each Fighter each frame.

const BUFFER_WINDOW := 12  # frames an input stays "fresh" for motion detection
const DIAGONAL_THRESHOLD := 0.4  # how long a diagonal must register before committing

enum Facing { RIGHT = 1, LEFT = -1 }

# One buffer per player. player 0 = P1, player 1 = P2
var _buffers: Array[Dictionary] = []

func _ready() -> void:
	_buffers.resize(2)
	for i in range(2):
		_buffers[i] = {
			"dirs": [],       # Array of {dir: Vector2, frame: int}
			"buttons": {},    # action -> {pressed: bool, just_pressed: bool, frame: int}
			"facing": Facing.RIGHT,
		}

var _current_frame: int = 0

## Call once per physics frame for each player.
## `dir` is the raw directional input (-1,0,1 on each axis).
## `actions` is a dictionary of action_name -> bool (is_pressed this frame).
func update(player_id: int, dir: Vector2, pressed_actions: PackedStringArray, frame: int) -> void:
	var buf := _buffers[player_id]
	_current_frame = frame
	# Store direction with timestamp (dedupe identical consecutive dirs)
	if buf.dirs.is_empty() or buf.dirs.back().dir != dir or (frame - buf.dirs.back().frame) > 1:
		buf.dirs.append({"dir": dir, "frame": frame})
	# Trim old entries
	while buf.dirs.size() > 20:
		buf.dirs.pop_front()

	# Determine which actions are newly pressed (weren't pressed last frame)
	for action in pressed_actions:
		if not buf.buttons.has(action):
			buf.buttons[action] = {"pressed": false, "just_pressed": false, "frame": 0}
		var b: Dictionary = buf.buttons[action]
		b.just_pressed = not b.pressed  # only true if wasn't pressed before
		b.pressed = true
		b.frame = frame

	# Clear pressed state for actions no longer held
	var pressed_set: Array[String] = []
	for pa in pressed_actions:
		pressed_set.append(pa)
	for action: String in buf.buttons:
		if action not in pressed_set:
			buf.buttons[action].pressed = false
			buf.buttons[action].just_pressed = false

func end_frame(player_id: int, released_actions: PackedStringArray) -> void:
	var buf := _buffers[player_id]
	for action in released_actions:
		if buf.buttons.has(action):
			buf.buttons[action].pressed = false
			buf.buttons[action].just_pressed = false

func is_just_pressed(player_id: int, action: String) -> bool:
	if not _buffers[player_id].buttons.has(action):
		return false
	return _buffers[player_id].buttons[action].just_pressed

func is_pressed(player_id: int, action: String) -> bool:
	if not _buffers[player_id].buttons.has(action):
		return false
	return _buffers[player_id].buttons[action].pressed

## Detects a motion sequence in numpad notation.
## e.g. [2,3,6] = quarter-circle-forward, [2,1,4] = quarter-circle-back.
## `suffix_button` must be just-pressed this frame (or within 3 frames).
## Returns true if the motion was completed recently (within BUFFER_WINDOW frames).
func detect_motion(player_id: int, motion: Array[int], suffix_button: String = "") -> bool:
	var buf := _buffers[player_id]
	if buf.dirs.is_empty():
		return false
	var current_frame: int = buf.dirs.back().frame

	# If a suffix button is required, it must be freshly pressed
	if suffix_button != "":
		if not is_just_pressed(player_id, suffix_button):
			return false

	# Walk backwards through dir history matching the motion in reverse
	var mi := motion.size() - 1
	for i in range(buf.dirs.size() - 1, -1, -1):
		var entry: Dictionary = buf.dirs[i]
		var numpad := _dir_to_numpad(entry.dir, buf.facing)
		if numpad == motion[mi]:
			mi -= 1
			if mi < 0:
				# Full motion matched — check it's within the time window
				var elapsed: int = current_frame - entry.frame
				return elapsed <= BUFFER_WINDOW
		# Allow frame gaps (player doesn't need frame-perfect diagonal transitions)
	return false

func set_facing(player_id: int, facing: Facing) -> void:
	_buffers[player_id].facing = facing

func get_facing(player_id: int) -> Facing:
	return _buffers[player_id].facing

## Convert a direction vector to numpad notation relative to facing.
## Numpad: 7 8 9 / 4 5 6 / 1 2 3  (5 = neutral)
func _dir_to_numpad(dir: Vector2, facing: Facing) -> int:
	# Flip horizontal for the side the fighter faces so motions are consistent
	var dx := dir.x * facing
	var dy := dir.y
	if dx > 0.3:
		if dy < -0.3: return 3
		if dy > 0.3:  return 9
		return 6
	elif dx < -0.3:
		if dy < -0.3: return 1
		if dy > 0.3:  return 7
		return 4
	else:
		if dy < -0.3: return 2
		if dy > 0.3:  return 8
		return 5
