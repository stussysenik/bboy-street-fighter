# Controls

## Purpose
Define the input mapping and control scheme. The game supports keyboard (two players on one keyboard) and gamepad input. Controls must be responsive, ergonomic, and follow fighting game conventions.

## Requirements

### Requirement: The game SHALL support keyboard input for two players
The keyboard SHALL be split so two players can play on one keyboard.

#### Scenario: P1 uses WASD + FGHTY
- **WHEN** P1 is configured for keyboard
- **THEN** W/A/S/D control movement (up/left/down/right)
- **AND** F = Light, G = Medium, H = Heavy, J = Special
- **AND** T = Throw, Y = Parry

#### Scenario: P2 uses arrow keys + numpad
- **WHEN** P2 is configured for keyboard
- **THEN** Arrow keys control movement
- **AND** Numpad 1 = Light, 2 = Medium, 3 = Heavy, 4 = Special
- **AND** Numpad 5 = Throw, Numpad 6 = Parry

### Requirement: The game SHALL support gamepad input
Players SHALL be able to use a gamepad.

#### Scenario: Gamepad face buttons map to attacks
- **WHEN** a gamepad is connected
- **THEN** X/Square = Light, Y/Triangle = Medium, RB/R1 = Heavy, B/Circle = Special
- **AND** LB/L1 = Throw, A/Cross = Parry (with Light)

#### Scenario: Gamepad stick or d-pad controls movement
- **WHEN** a gamepad is connected
- **THEN** the left stick or D-pad controls directional movement

### Requirement: The game SHALL use standard fighting game input notation
Motion inputs SHALL follow numpad notation conventions.

#### Scenario: QCF is 236
- **WHEN** a move requires quarter-circle forward
- **THEN** the player inputs down, down-forward, forward (2, 3, 6)

#### Scenario: QCB is 214
- **WHEN** a move requires quarter-circle back
- **THEN** the player inputs down, down-back, back (2, 1, 4)

#### Scenario: DP is 623
- **WHEN** a move requires dragon punch motion
- **THEN** the player inputs forward, down, down-forward (6, 2, 3)

### Requirement: Throw SHALL be a two-button input
The throw input SHALL require pressing two buttons simultaneously to prevent accidental throws.

#### Scenario: Throw requires M+H
- **WHEN** the player presses Medium and Heavy simultaneously
- **THEN** the fighter attempts a throw
- **AND** pressing only one of the two buttons does not trigger a throw

### Requirement: Parry SHALL be a dedicated input
Parry SHALL have its own button to make it accessible while blocking.

#### Scenario: Parry has a dedicated button
- **WHEN** the player presses the Parry button (Y for P1)
- **THEN** the fighter enters the parry state
- **AND** the player does not need to release block to parry
