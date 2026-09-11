class_name FighterAI
extends Node

## Utility-based AI controller. Reads game state, scores possible actions,
## picks the best one. Attached to a Fighter node.

@export var fighter: Fighter
@export var reaction_frames: int = 8     # delay before AI "notices" changes
@export var aggression: float = 0.7     # 0 = defensive, 1 = rushdown

var _decision_timer: float = 0.0
var _reaction_timer: float = 0.0
var _current_action: StringName = &""
var _action_cooldown: float = 0.0
const DECISION_INTERVAL := 0.15  # seconds between decisions

func _ready() -> void:
	if not fighter:
		fighter = get_parent() as Fighter
	set_physics_process(false)
	# Apply reaction delay: convert frames to seconds
	_reaction_timer = reaction_frames / 60.0

func activate() -> void:
	set_physics_process(true)

func deactivate() -> void:
	set_physics_process(false)
	_current_action = &""

func _physics_process(delta: float) -> void:
	if fighter == null or fighter.current_state in [fighter.State.LOSE, fighter.State.WIN, fighter.State.INTRO]:
		return
	_action_cooldown -= delta
	if _action_cooldown > 0:
		return
	# Reaction delay — AI doesn't "see" opponent changes immediately
	_reaction_timer -= delta
	if _reaction_timer > 0:
		return
	_reaction_timer = reaction_frames / 60.0
	_decision_timer -= delta
	if _decision_timer > 0:
		return
	_decision_timer = DECISION_INTERVAL
	_decide()

func _decide() -> void:
	if fighter == null or fighter.opponent == null:
		return
	var dist: float = abs(fighter.global_position.x - fighter.opponent.global_position.x)
	var opp := fighter.opponent
	var action := _pick_action(dist, opp)
	if action == &"":
		return
	_execute_action(action)

func _pick_action(dist: float, opp: Fighter) -> StringName:
	_score_cache.clear()
	# Movement options
	if dist > 150:
		score_action(&"approach", 0.6 + aggression * 0.3)
		score_action(&"retreat", (1.0 - aggression) * 0.4)
	elif dist < 60:
		score_action(&"back_off", (1.0 - aggression) * 0.5)
	# Attack options by range
	if dist < 70:
		score_action(&"light", 0.7 + aggression * 0.2)
		score_action(&"throw", 0.5)
		if opp.current_state in [opp.State.BLOCK, opp.State.BLOCKSTUN]:
			score_action(&"throw", 0.8)  # throw beats block
	if dist < 100:
		score_action(&"medium", 0.6)
	if dist < 130:
		score_action(&"heavy", 0.4 + aggression * 0.3)
	# Specials
	if dist < 120 and GameManager.flow[fighter.player_id] >= 1:
		score_action(&"flare_launch" if fighter.moves.has(&"flare_launch") else &"thread_needle", 0.5)
	# Defense
	if opp.current_state == opp.State.ATTACK and dist < 100:
		score_action(&"block", 0.6 + (1.0 - aggression) * 0.3)
		score_action(&"parry", (1.0 - aggression) * 0.4)
	# Pick highest score
	var best: StringName = &""
	var best_score := 0.0
	for action: StringName in _score_cache:
		if _score_cache[action] > best_score:
			best_score = _score_cache[action]
			best = action
	return best

func score_action(action: StringName, value: float) -> void:
	# Store in the score cache — _pick_action will read it
	if not _score_cache.has(action) or _score_cache[action] < value:
		_score_cache[action] = value

var _score_cache: Dictionary = {}

func _execute_action(action: StringName) -> void:
	_score_cache.clear()
	match action:
		&"approach":
			_move_toward_opponent()
		&"retreat", &"back_off":
			_move_away_from_opponent()
		&"block":
			_hold_block()
		&"parry":
			fighter._try_parry()
			_action_cooldown = 0.3
		&"throw":
			fighter._try_throw()
			_action_cooldown = 0.4
		_:
			# Attack action — inject button press so fighter._check_attack_input() triggers
			if fighter.moves.has(action):
				var btn := _get_button_for_move(action)
				if btn != "":
					InputBuffer.update(fighter.player_id, Vector2.ZERO, PackedStringArray([btn]), Engine.get_physics_frames())
				fighter._start_move(action)
				_action_cooldown = 0.5
			else:
				_action_cooldown = 0.1

func _get_button_for_move(move_name: StringName) -> String:
	match move_name:
		&"light":
			return "btn_light"
		&"medium":
			return "btn_medium"
		&"heavy":
			return "btn_heavy"
		_:
			return ""

func _move_toward_opponent() -> void:
	if fighter == null or fighter.opponent == null:
		return
	# Inject virtual movement input so fighter physics handles it naturally
	var dir: float = sign(fighter.opponent.global_position.x - fighter.global_position.x)
	var virtual_dir := Vector2(dir, 0.0)
	var pressed := PackedStringArray()
	if dir > 0:
		pressed.append("move_right")
	else:
		pressed.append("move_left")
	InputBuffer.update(fighter.player_id, virtual_dir, pressed, Engine.get_physics_frames())
	_action_cooldown = 0.2

func _move_away_from_opponent() -> void:
	if fighter == null or fighter.opponent == null:
		return
	var dir: float = -sign(fighter.opponent.global_position.x - fighter.global_position.x)
	var virtual_dir := Vector2(dir, 0.0)
	var pressed := PackedStringArray()
	if dir > 0:
		pressed.append("move_right")
	else:
		pressed.append("move_left")
	InputBuffer.update(fighter.player_id, virtual_dir, pressed, Engine.get_physics_frames())
	_action_cooldown = 0.2

func _hold_block() -> void:
	# Inject block direction (away from opponent) so _wants_block() succeeds
	if fighter.opponent:
		var away_dir: float = -sign(fighter.global_position.x - fighter.opponent.global_position.x)
		var virtual_dir := Vector2(away_dir, 0.0)
		var pressed := PackedStringArray()
		if away_dir > 0:
			pressed.append("move_right")
		else:
			pressed.append("move_left")
		InputBuffer.update(fighter.player_id, virtual_dir, pressed, Engine.get_physics_frames())
	# Transition to block
	if fighter.current_state in [fighter.State.IDLE, fighter.State.WALK, fighter.State.CROUCH]:
		fighter._transition_to(fighter.State.BLOCK)
	elif fighter.current_state == fighter.State.BLOCK:
		pass  # already blocking
	_action_cooldown = 0.25
