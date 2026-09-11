# Fighter State Machine

## Purpose
Define the state machine that governs every fighter's behavior. The state machine is the core of gameplay feel — it determines what a fighter can do at any moment, how states transition, and how the system enforces the rules of engagement (e.g., you cannot attack during hitstun).

## Requirements

### Requirement: The fighter SHALL maintain a well-defined state at all times
The fighter SHALL always be in exactly one state from the canonical state enum. The system SHALL track both the current state and the previous state to enable transition logic.

#### Scenario: Fighter starts in intro state
- **WHEN** a new round begins
- **THEN** the fighter enters the `INTRO` state
- **AND** the fighter cannot move or attack until the round officially starts

#### Scenario: State transitions are atomic
- **WHEN** the fighter transitions from one state to another
- **THEN** the previous state is fully exited before the new state is entered
- **AND** no frame exists where the fighter is "between" states

### Requirement: The state machine SHALL support all canonical states
The system SHALL implement these states: `IDLE`, `WALK`, `CROUCH`, `JUMP`, `DASH`, `ATTACK`, `BLOCK`, `PARRY`, `HITSTUN`, `BLOCKSTUN`, `KNOCKDOWN`, `WAKEUP`, `THROW`, `THROWN`, `WIN`, `LOSE`, `INTRO`.

#### Scenario: Movement states are available when grounded and neutral
- **WHEN** the fighter is in `IDLE` and receives directional input
- **THEN** the fighter transitions to `WALK` (or `CROUCH` for down, `JUMP` for up)
- **AND** the transition occurs on the same frame as the input

#### Scenario: Attack state is parameterized by move
- **WHEN** the fighter enters `ATTACK`
- **THEN** the state references the active move's `FrameData`
- **AND** the attack progresses through startup → active → recovery phases based on frame counts

#### Scenario: Stun states lock out player input
- **WHEN** the fighter is in `HITSTUN` or `BLOCKSTUN`
- **THEN** the fighter cannot initiate movement or attacks
- **AND** the state persists for exactly the stun duration defined by the incoming move's frame data

#### Scenario: Knockdown leads to wakeup
- **WHEN** the fighter enters `KNOCKDOWN`
- **THEN** the fighter is invincible while on the ground
- **AND** after 0.8 seconds transitions to `WAKEUP`
- **AND** after 0.3 seconds of wakeup transitions to `IDLE`

### Requirement: State transitions SHALL enforce gameplay rules
The system SHALL reject invalid transitions to prevent exploits.

#### Scenario: Cannot attack during stun
- **WHEN** the fighter is in `HITSTUN`, `BLOCKSTUN`, or `KNOCKDOWN`
- **AND** the player presses an attack button
- **THEN** the attack input is ignored
- **AND** the fighter remains in the stun state

#### Scenario: Cannot block while airborne
- **WHEN** the fighter is in `JUMP`
- **AND** the player holds back
- **THEN** the fighter does not enter `BLOCK`
- **AND** the fighter remains in `JUMP`

#### Scenario: Parry has a fixed duration
- **WHEN** the fighter enters `PARRY`
- **THEN** the state lasts exactly 6 frames (0.1 seconds)
- **AND** after 6 frames the fighter returns to `IDLE`
- **AND** if an opponent's attack connects during the parry window, the parry succeeds

### Requirement: The attack state SHALL drive move execution
The `ATTACK` state SHALL track the current move's frame progression and manage the hitbox lifecycle.

#### Scenario: Attack progresses through phases
- **WHEN** the fighter is in `ATTACK`
- **THEN** the system tracks the current frame within the move
- **AND** during startup frames the hitbox is inactive
- **AND** during active frames the hitbox is enabled and can connect
- **AND** during recovery frames the hitbox is inactive and the fighter is vulnerable

#### Scenario: Attack ends after recovery
- **WHEN** the attack frame counter reaches the move's total frame count
- **THEN** the fighter transitions to `IDLE`
- **AND** the hitbox is deactivated
- **AND** any invincibility granted by the move is removed

#### Scenario: Cancelable attacks can interrupt recovery
- **WHEN** the active move has `cancelable = true`
- **AND** the attack has connected (hit or was blocked)
- **AND** the player inputs a move listed in `cancel_into`
- **THEN** the fighter immediately begins the new move
- **AND** the current move's recovery is skipped
