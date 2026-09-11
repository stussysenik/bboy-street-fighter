# Game Manager

## Purpose
Define the GameManager singleton that orchestrates match flow, round state, scoring, and global game state. The GameManager is the authority on "what phase of the match are we in" and "who won."

## Requirements

### Requirement: The GameManager SHALL track match state
The system SHALL maintain the current phase of the match: `INTRO`, `FIGHT`, `ROUND_END`, or `MATCH_END`.

#### Scenario: Match starts in intro
- **WHEN** `start_match()` is called
- **THEN** the state is set to `INTRO`
- **AND** the round number is set to 1
- **AND** both players' win counts are reset to 0

#### Scenario: Fighting begins after intro
- **WHEN** `begin_fighting()` is called
- **THEN** the state transitions from `INTRO` to `FIGHT`
- **AND** fighters can now move and attack

### Requirement: The GameManager SHALL manage rounds
The system SHALL handle round progression, including round timers and win conditions.

#### Scenario: Round timer counts down during fight
- **WHEN** the state is `FIGHT`
- **THEN** the round timer decreases by delta time each frame
- **AND** the timer starts at 99 seconds

#### Scenario: Round ends on knockout
- **WHEN** a fighter's health reaches 0
- **THEN** the round ends
- **AND** the winning player's win count increments
- **AND** the state transitions to `ROUND_END`

#### Scenario: Round ends on timeout
- **WHEN** the round timer reaches 0
- **THEN** the round ends
- **AND** the player with higher health percentage wins the round
- **AND** if health is equal, P1 wins (favor defender alternative)

#### Scenario: Match ends when a player wins enough rounds
- **WHEN** a player reaches 2 round wins (best of 3)
- **THEN** the state transitions to `MATCH_END`
- **AND** a `match_ended` signal is emitted with the winner's ID

#### Scenario: Next round starts after a non-final round
- **WHEN** a round ends but neither player has 2 wins
- **THEN** after a 3-second delay, a new round begins
- **AND** the round number increments
- **AND** both fighters are reset to full health

### Requirement: The GameManager SHALL track round wins
The system SHALL count rounds won per player and determine the match winner.

#### Scenario: Win count increments on knockout
- **WHEN** P1 scores a knockout
- **THEN** `p1_wins` increments by 1

#### Scenario: Match winner is determined
- **WHEN** `p1_wins` reaches 2
- **THEN** P1 is declared the match winner
- **AND** the match ends

### Requirement: The GameManager SHALL emit signals for state transitions
The system SHALL notify other systems (UI, stage, fighters) of match events.

#### Scenario: Round start signal
- **WHEN** a round begins
- **THEN** a `round_started` signal emits with the round number
- **AND** the stage shows the round intro

#### Scenario: Round end signal
- **WHEN** a round ends
- **THEN** a `round_ended` signal emits with the winner's ID
- **AND** the UI shows the round result

#### Scenario: Match end signal
- **WHEN** the match ends
- **THEN** a `match_ended` signal emits with the winner's ID
- **AND** the UI shows the victory screen

### Requirement: The GameManager SHALL register fighters
The system SHALL hold references to both active fighters so other systems can access them.

#### Scenario: Fighters are registered at spawn
- **WHEN** the stage spawns fighters
- **THEN** the stage calls `GameManager.fighters = [p1, p2]`
- **AND** the GameManager can access either fighter by index
