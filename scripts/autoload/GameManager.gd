extends Node

## Manages match/round state, scoring, and global flow meter.
## Autoload singleton — persists across scene changes.

signal round_started(round_number: int)
signal round_ended(winner_id: int)
signal match_ended(winner_id: int)
signal flow_changed(player_id: int, new_value: int, max_value: int)

enum MatchState { INTRO, FIGHT, ROUND_END, MATCH_END }

const MAX_FLOW := 3
const ROUNDS_TO_WIN := 2
const ROUND_TIME := 99.0

var state: MatchState = MatchState.INTRO
var round_number: int = 1
var p1_wins: int = 0
var p2_wins: int = 0

# Flow meter per player
var flow: Array[int] = [0, 0]
var flow_decay_timer: Array[float] = [0.0, 0.0]
const FLOW_DECAY_DELAY := 3.0  # seconds of idle before flow drains
const FLOW_DRAIN_RATE := 1.0   # segments per second when draining

# Round timer
var round_timer: float = ROUND_TIME
var fighters: Array[Node] = []  # set by the stage

var _p1_repeat_count: int = 0
var _p1_last_move: StringName = &""
var _p2_repeat_count: int = 0
var _p2_last_move: StringName = &""
var _round_transitioning: bool = false  # guard against double KO

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS  # run even when paused

func start_match() -> void:
	round_number = 1
	p1_wins = 0
	p2_wins = 0
	flow = [0, 0]
	_round_transitioning = false
	start_round()

func start_round() -> void:
	state = MatchState.INTRO
	round_timer = ROUND_TIME
	flow = [0, 0]
	flow_decay_timer = [0.0, 0.0]
	_p1_repeat_count = 0
	_p1_last_move = &""
	_p2_repeat_count = 0
	_p2_last_move = &""
	round_started.emit(round_number)
	# Stage handles the "FIGHT!" delay; this just sets up state

func begin_fighting() -> void:
	state = MatchState.FIGHT

func _process(delta: float) -> void:
	if state != MatchState.FIGHT:
		return
	# Round timer
	round_timer -= delta
	if round_timer <= 0:
		round_timer = 0
		_end_round_by_timeout()
		return
	# Flow decay (per player)
	for pid in range(2):
		if flow[pid] > 0:
			if flow_decay_timer[pid] >= FLOW_DECAY_DELAY:
				_flow_drain(pid, delta)
			else:
				flow_decay_timer[pid] += delta

func _flow_drain(player_id: int, delta: float) -> void:
	flow_decay_timer[player_id] += delta
	if flow_decay_timer[player_id] >= FLOW_DRAIN_RATE:
		flow_decay_timer[player_id] -= FLOW_DRAIN_RATE
		flow[player_id] = max(0, flow[player_id] - 1)
		flow_changed.emit(player_id, flow[player_id], MAX_FLOW)

## Called by CombatResolver when a fighter lands a hit.
func on_hit_landed(attacker_id: int, move_name: String, flow_gain: int, is_repeat: bool) -> void:
	flow_decay_timer[attacker_id] = 0.0  # reset idle timer
	if is_repeat:
		return  # no flow for mashing same move
	var max_gain: int = MAX_FLOW - flow[attacker_id]
	var gain: int = clamp(flow_gain, 0, max_gain)
	flow[attacker_id] = clamp(flow[attacker_id] + gain, 0, MAX_FLOW)
	flow_changed.emit(attacker_id, flow[attacker_id], MAX_FLOW)

## Called when a fighter takes damage — loses flow.
func on_hit_taken(player_id: int) -> void:
	flow[player_id] = max(0, flow[player_id] - 1)
	flow_decay_timer[player_id] = 0.0
	flow_changed.emit(player_id, flow[player_id], MAX_FLOW)

## Spend flow for EX (1) or SUPER (all). Returns true if affordable.
func try_spend_flow(player_id: int, amount: int) -> bool:
	if flow[player_id] >= amount:
		flow[player_id] -= amount
		flow_changed.emit(player_id, flow[player_id], MAX_FLOW)
		return true
	return false

func register_move_use(player_id: int, move_name: String) -> void:
	# Track for anti-mash (no flow for 3x same move)
	if player_id == 0:
		if move_name == _p1_last_move:
			_p1_repeat_count += 1
		else:
			_p1_repeat_count = 0
		_p1_last_move = move_name
	else:
		if move_name == _p2_last_move:
			_p2_repeat_count += 1
		else:
			_p2_repeat_count = 0
		_p2_last_move = move_name

func is_move_repeated(player_id: int) -> bool:
	if player_id == 0:
		return _p1_repeat_count >= 2  # 3rd use = repeated
	return _p2_repeat_count >= 2

func report_knockout(knocked_out_id: int) -> void:
	if _round_transitioning:
		return
	_round_transitioning = true
	var winner_id := 1 - knocked_out_id
	if winner_id == 0:
		p1_wins += 1
	else:
		p2_wins += 1
	state = MatchState.ROUND_END
	round_ended.emit(winner_id)
	if p1_wins >= ROUNDS_TO_WIN or p2_wins >= ROUNDS_TO_WIN:
		state = MatchState.MATCH_END
		match_ended.emit(winner_id)
		_round_transitioning = false
	else:
		# Next round after delay
		await get_tree().create_timer(3.0).timeout
		round_number += 1
		start_round()
		_round_transitioning = false

func _end_round_by_timeout() -> void:
	# Higher health wins; tie goes to P1
	var winner_id := 0
	if fighters.size() >= 2:
		var h1: float = fighters[0].health if fighters[0] else 0.0
		var h2: float = fighters[1].health if fighters[1] else 0.0
		if h2 > h1:
			winner_id = 1
	report_knockout(1 - winner_id)
