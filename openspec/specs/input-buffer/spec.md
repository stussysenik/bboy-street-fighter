# Input Buffer

## Purpose
Define the input buffering and motion detection system. Fighting games require responsive, forgiving input handling — the input buffer stores recent inputs so that special move motions (quarter-circles, dragon punches) register even when the player's timing is not frame-perfect.

## Requirements

### Requirement: The system SHALL maintain a per-player input buffer
The input buffer SHALL track directional inputs and button states for each player independently, with frame-accurate timestamps.

#### Scenario: Two players have independent buffers
- **WHEN** two fighters are active (P1 and P2)
- **THEN** each player's inputs are stored in a separate buffer
- **AND** P1's motion inputs do not interfere with P2's

#### Scenario: Inputs are timestamped with frame numbers
- **WHEN** a directional input or button press occurs
- **THEN** the system records the current physics frame number alongside the input
- **AND** the timestamp is used to determine if the input is still "fresh"

### Requirement: The buffer SHALL expire stale inputs
Inputs SHALL remain fresh for a configurable window (default 8 frames) and then expire.

#### Scenario: Input expires after buffer window
- **WHEN** a directional input was recorded 9 frames ago
- **AND** the buffer window is 8 frames
- **THEN** the input is no longer considered for motion detection
- **AND** it is removed from the buffer history

#### Scenario: Fresh inputs are available for motion detection
- **WHEN** a directional input was recorded 3 frames ago
- **THEN** the input is still fresh
- **AND** it can contribute to a motion input detection

### Requirement: The system SHALL detect motion inputs
The buffer SHALL recognize standard fighting game motions: quarter-circle forward (QCF: 236), quarter-circle back (QCB: 214), dragon punch (DP: 623), and double quarter-circle forward (236236).

#### Scenario: QCF motion is detected
- **WHEN** the player inputs down (2), then down-forward (3), then forward (6) within 12 frames
- **AND** presses the special button
- **THEN** the system detects a QCF motion
- **AND** the associated special move can be triggered

#### Scenario: QCB motion is detected
- **WHEN** the player inputs down (2), then down-back (1), then back (4) within 12 frames
- **AND** presses the special button
- **THEN** the system detects a QCB motion

#### Scenario: DP motion is detected
- **WHEN** the player inputs forward (6), then down (2), then down-forward (3) within 12 frames
- **AND** presses the special button
- **THEN** the system detects a DP motion

#### Scenario: Motion detection respects facing direction
- **WHEN** the fighter is facing left
- **THEN** forward is treated as the direction toward the opponent (left)
- **AND** the motion input is mirrored so the player always inputs relative to their facing

#### Scenario: Incomplete motion is not detected
- **WHEN** the player inputs down (2) and down-forward (3) but never reaches forward (6)
- **THEN** no QCF is detected
- **AND** the partial input remains in the buffer for potential completion

### Requirement: The system SHALL provide button state queries
The buffer SHALL expose whether a button is currently pressed or was just pressed this frame.

#### Scenario: Just-pressed returns true only on the frame of press
- **WHEN** the player presses the Light button on frame 100
- **THEN** `is_just_pressed(Light)` returns true on frame 100
- **AND** `is_just_pressed(Light)` returns false on frame 101

#### Scenario: Is-pressed returns true while held
- **WHEN** the player holds the Medium button from frame 50 to frame 60
- **THEN** `is_pressed(Medium)` returns true for frames 50 through 60
- **AND** `is_pressed(Medium)` returns false on frame 61

### Requirement: The buffer SHALL handle diagonal inputs correctly
Directional inputs SHALL be converted to numpad notation (1-9) relative to the fighter's facing, with diagonals (1, 3, 7, 9) recognized when both axes exceed a threshold.

#### Scenario: Down-forward registers as numpad 3 when facing right
- **WHEN** the fighter faces right
- **AND** the player holds down and right simultaneously
- **THEN** the input is recorded as numpad 3 (down-forward)

#### Scenario: Down-back registers as numpad 1 when facing right
- **WHEN** the fighter faces right
- **AND** the player holds down and left simultaneously
- **THEN** the input is recorded as numpad 1 (down-back)
