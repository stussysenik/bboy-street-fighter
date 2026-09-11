# Flow Meter

## Purpose
Define the Flow meter, the game's signature mechanic. Flow represents a fighter's rhythm and momentum. It rewards varied, dance-like offense and powers special moves and supers.

## Requirements

### Requirement: The Flow meter SHALL have a fixed capacity
Each player's Flow meter SHALL hold a maximum of 3 segments, displayed as pips above the health bar.

#### Scenario: Flow starts at zero at round start
- **WHEN** a new round begins
- **THEN** both players' flow meters are reset to 0 segments

#### Scenario: Flow cannot exceed maximum
- **WHEN** a player has 3 flow segments
- **AND** they land a hit that would grant +1 flow
- **THEN** the flow remains at 3 (the maximum)
- **AND** the excess is lost

### Requirement: Flow SHALL be gained through varied offense
The system SHALL reward players who chain different moves together.

#### Scenario: Landing a hit grants flow
- **WHEN** a player lands a clean hit (not blocked)
- **AND** the move is not a repeat of the previous two moves
- **THEN** the player gains flow equal to the move's `flow_gain` value

#### Scenario: Repeated moves do not grant flow
- **WHEN** a player uses the same move 3 times in a row
- **AND** the third use lands
- **THEN** no flow is granted for that hit

#### Scenario: Blocked hits do not grant flow
- **WHEN** a player's attack is blocked
- **THEN** no flow is granted
- **AND** the move is still recorded for repeat tracking

### Requirement: Flow SHALL be lost when hit or idle
The system SHALL punish passivity and taking damage.

#### Scenario: Getting hit loses one flow segment
- **WHEN** a player takes a clean hit
- **THEN** they lose 1 flow segment
- **AND** flow cannot go below 0

#### Scenario: Standing idle drains flow
- **WHEN** a player does not attack or get hit for 3 consecutive seconds
- **THEN** flow drains at 1 segment per second
- **AND** the drain stops when the player takes any action or gets hit

### Requirement: Flow SHALL be spendable on EX moves
Players SHALL spend 1 flow segment to enhance a special move.

#### Scenario: EX move requires and consumes flow
- **WHEN** a player inputs a special move that has an EX version
- **AND** the player has at least 1 flow segment
- **THEN** the EX version is used instead of the normal version
- **AND** 1 flow segment is consumed

#### Scenario: EX move is blocked when flow is insufficient
- **WHEN** a player inputs a special move that has an EX version
- **AND** the player has 0 flow segments
- **THEN** the normal version of the special is used
- **AND** no flow is consumed

### Requirement: Flow SHALL be spendable on Supers
Players SHALL spend all 3 flow segments to perform a Super move.

#### Scenario: Super requires full meter
- **WHEN** a player inputs a Super move
- **AND** the player has 3 flow segments
- **THEN** the Super is performed
- **AND** all 3 flow segments are consumed

#### Scenario: Super is blocked when meter is not full
- **WHEN** a player inputs a Super move
- **AND** the player has fewer than 3 flow segments
- **THEN** the Super is not performed
- **AND** the input is ignored (no flow consumed)

### Requirement: The Flow meter SHALL emit change events
The system SHALL notify the UI whenever flow changes so the display updates.

#### Scenario: Flow change triggers UI update
- **WHEN** a player's flow changes (gain or loss)
- **THEN** a `flow_changed` signal is emitted with the player ID, new value, and maximum
- **AND** the UI updates the flow pip display
