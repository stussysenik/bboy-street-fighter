# Game Conventions

## Purpose
Define global conventions and standards that apply across all systems. These rules ensure consistency in code, data, and design.

## Requirements

### Requirement: All balance data SHALL live in resources, not code
Numbers that affect gameplay balance SHALL be stored in FrameData resources, not hardcoded in scripts.

#### Scenario: Damage values are in FrameData
- **WHEN** a designer wants to change a move's damage
- **THEN** they edit the FrameData resource
- **AND** they do not modify any GDScript file

#### Scenario: Frame timing is in FrameData
- **WHEN** a designer wants to make a move faster
- **THEN** they edit the startup/active/recovery frames in the FrameData resource

### Requirement: The game SHALL run at a locked 60 FPS
Fighting games require frame-perfect timing. The game SHALL run at exactly 60 frames per second.

#### Scenario: Physics runs at 60 Hz
- **WHEN** the game is running
- **THEN** `_physics_process` is called exactly 60 times per second
- **AND** frame data values (e.g., "5 frames of startup") map to real time (5/60 = 0.083 seconds)

### Requirement: All fighters SHALL use the same base class
Every character SHALL extend the `Fighter` base class.

#### Scenario: New characters extend Fighter
- **WHEN** a new character is added
- **THEN** their script extends `Fighter`
- **AND** they override `_register_moves()` to define their move set
- **AND** they do not reimplement the state machine

### Requirement: The game SHALL use signal-based communication
Systems SHALL communicate through signals, not direct references where possible.

#### Scenario: CombatResolver emits hit signals
- **WHEN** a hit connects
- **THEN** CombatResolver emits `hit_connected`
- **AND** any system can listen without a direct reference to the resolver

#### Scenario: GameManager emits state signals
- **WHEN** the match state changes
- **THEN** GameManager emits the appropriate signal
- **AND** the UI and stage react to the signal

### Requirement: The game SHALL distinguish clean hits from blocked hits
The system SHALL always know whether a hit was clean or blocked, as this affects damage, flow, and feedback.

#### Scenario: Clean hit and blocked hit are different outcomes
- **WHEN** a hit connects
- **THEN** the system records whether it was blocked
- **AND** clean hits deal full damage and grant flow
- **AND** blocked hits deal chip damage and grant no flow

### Requirement: Facing direction SHALL be consistent
Fighters SHALL always face their opponent during neutral play, and all move geometry SHALL mirror based on facing.

#### Scenario: Fighters face each other
- **WHEN** both fighters are in neutral states
- **THEN** each fighter faces the other
- **AND** when one passes the other, both flip to maintain facing

#### Scenario: Move geometry mirrors with facing
- **WHEN** a fighter faces left
- **THEN** all hitbox x-offsets are negated
- **AND** the move visually faces the correct direction
