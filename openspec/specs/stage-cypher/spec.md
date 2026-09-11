# Stage: Cypher

## Purpose
Define the default stage where battles take place. The Cypher stage represents a breaking circle in an urban setting. It provides the visual backdrop, camera behavior, and spatial boundaries for combat.

## Requirements

### Requirement: The stage SHALL define combat boundaries
The stage SHALL clamp fighters within a playable area.

#### Scenario: Fighters cannot leave the stage
- **WHEN** a fighter moves beyond the stage edge
- **THEN** the fighter's position is clamped to ±500 pixels from center
- **AND** the fighter continues to function normally at the boundary

### Requirement: The stage SHALL have visual layers
The stage SHALL render multiple parallax layers to create depth.

#### Scenario: Background layers scroll at different rates
- **WHEN** the camera moves
- **THEN** the skybox layer does not move (0% parallax)
- **AND** the building layer moves at 30% of camera movement
- **AND** the crowd layer moves at 50% of camera movement
- **AND** the floor does not move (it is the reference plane)

### Requirement: The camera SHALL respond to gameplay events
The camera SHALL zoom, shake, and slow down based on what happens in the match.

#### Scenario: Camera pushes in on round start
- **WHEN** a round begins
- **THEN** the camera zooms in slightly over 0.3 seconds
- **AND** returns to normal after the intro

#### Scenario: Camera shakes on heavy hits
- **WHEN** a heavy attack connects
- **THEN** the camera shakes with amplitude proportional to the move's `screenshake_amount`
- **AND** the shake decays over 0.2 seconds

#### Scenario: Slow-motion on counter-hit
- **WHEN** a counter-hit occurs
- **THEN** the game enters slow-motion (0.3x speed) for 8 frames
- **AND** returns to normal speed

#### Scenario: Slow-motion on final KO
- **WHEN** a match-ending knockout occurs
- **THEN** the game enters slow-motion (0.2x speed) for 20 frames
- **AND** the KO is visually emphasized

### Requirement: The stage SHALL host the UI
The stage SHALL contain a UI layer that displays health bars, flow meters, and round information.

#### Scenario: UI is overlaid on the stage
- **WHEN** the stage is loaded
- **THEN** a UI control node is added as a child of the stage
- **AND** the UI renders on top of the game world
- **AND** the UI does not move with the camera

### Requirement: The stage SHALL spawn fighters at correct positions
The stage SHALL define spawn points for both fighters.

#### Scenario: Fighters spawn facing each other
- **WHEN** the stage spawns fighters
- **THEN** P1 spawns at x=-200 facing right
- **AND** P2 spawns at x=200 facing left
- **AND** both fighters spawn on the floor (y=300)
