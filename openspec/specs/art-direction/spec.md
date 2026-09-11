# Art Direction

## Purpose
Define the visual style and art production pipeline. The art direction is the game's identity — hand-drawn, frame-by-frame animation that makes breaking moves read clearly and feel impactful.

## Requirements

### Requirement: The game SHALL use hand-drawn frame-by-frame animation
All character animation SHALL be hand-drawn, not procedurally generated or skeletal (though skeletal is an acceptable production method if the output is hand-authored).

#### Scenario: Each move is a sequence of hand-drawn frames
- **WHEN** a character performs a move
- **THEN** the animation plays a sequence of individually drawn frames
- **AND** the frame count matches the move's total frame count from FrameData

#### Scenario: Animation follows the 12 principles
- **WHEN** any move is animated
- **THEN** it includes anticipation (wind-up before the action)
- **AND** it includes follow-through (motion carries past the end pose)
- **AND** key poses are held long enough to read

### Requirement: Every move SHALL pass the silhouette test
Each move SHALL be readable when the character is filled to a solid black silhouette.

#### Scenario: Silhouette is unique per move
- **WHEN** an animator completes a move
- **THEN** they fill the character to solid black
- **AND** the pose is distinguishable from all other moves at fighting-game distance
- **AND** if two moves look identical in silhouette, one is revised

### Requirement: Characters SHALL have limited palettes
Each character SHALL use 4-6 colors maximum for visual clarity.

#### Scenario: Vortex uses cool colors
- **WHEN** Vortex is rendered
- **THEN** his palette is limited to blues, purples, and silver
- **AND** no more than 6 distinct colors are used

#### Scenario: Minx uses warm colors
- **WHEN** Minx is rendered
- **THEN** her palette is limited to reds, oranges, and gold
- **AND** no more than 6 distinct colors are used

### Requirement: Stages SHALL use desaturated palettes
Stage backgrounds SHALL be less saturated than fighters so characters pop.

#### Scenario: Background is muted
- **WHEN** a stage is rendered
- **THEN** background colors are desaturated relative to the fighters
- **AND** fighters are visually distinct from the background

### Requirement: Hit feedback SHALL be visually clear
The system SHALL provide clear visual feedback when a hit connects.

#### Scenario: Defender flashes white on hit
- **WHEN** a hit connects
- **THEN** the defender's sprite flashes white for 3 frames
- **AND** the flash is visible against all backgrounds

#### Scenario: Hit spark appears at contact point
- **WHEN** a hit connects
- **THEN** a hit spark effect appears at the point of contact
- **AND** the spark color matches the attacker's accent color

#### Scenario: Hit stop freezes the action
- **WHEN** a hit connects
- **THEN** both fighters freeze for the hitstop duration
- **AND** the freeze creates a sense of impact

### Requirement: Animation SHALL meet frame count targets
Each category of animation SHALL meet minimum frame counts for quality.

#### Scenario: Light attacks are snappy
- **WHEN** a light attack is animated
- **THEN** it uses 8-12 frames total

#### Scenario: Heavy attacks are impactful
- **WHEN** a heavy attack is animated
- **THEN** it uses 18-26 frames total
- **AND** the wind-up is clearly longer than a light attack

#### Scenario: Supers are cinematic
- **WHEN** a Super move is animated
- **THEN** it uses 40-60 frames total
- **AND** it includes multiple key poses and dramatic angles
