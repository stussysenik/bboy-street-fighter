# Hitbox / Hurtbox

## Purpose
Define the collision areas that drive combat. Hitboxes are the offensive areas that appear during a move's active frames. Hurtboxes are the defensive areas that define where a fighter can be hit. The relationship between these two area types is the foundation of all combat interaction.

## Requirements

### Requirement: Each fighter SHALL have a persistent hurtbox
Every fighter SHALL have a hurtbox area that is always active (unless the fighter is invincible).

#### Scenario: Hurtbox is active by default
- **WHEN** a fighter is on screen
- **THEN** their hurtbox area is monitoring for overlaps
- **AND** the hurtbox uses the fighter's collision layer

#### Scenario: Hurtbox is disabled during invincibility
- **WHEN** a fighter has invincibility frames (e.g., during a backdash or invincible special)
- **THEN** the hurtbox stops monitoring
- **AND** opponent hitboxes pass through without connecting

#### Scenario: Hurtbox resizes when crouching
- **WHEN** a fighter enters `CROUCH` state
- **THEN** the hurtbox height is reduced (from 96 to 50 pixels)
- **AND** the fighter can avoid high attacks by crouching

### Requirement: Hitboxes SHALL be created dynamically per move
Hitboxes SHALL NOT persist — they are created when a move enters its active phase and destroyed when the move ends.

#### Scenario: Hitbox is created at the start of active frames
- **WHEN** a move transitions from startup to active phase
- **THEN** a hitbox area is created in the fighter's hitbox holder
- **AND** the hitbox geometry matches the move's FrameData (offset and size)
- **AND** the hitbox begins monitoring for overlaps

#### Scenario: Hitbox is destroyed at the end of active frames
- **WHEN** a move transitions from active to recovery phase
- **THEN** the hitbox stops monitoring
- **AND** the hitbox area is removed from the scene tree

#### Scenario: Hitbox position updates each frame
- **WHEN** the fighter changes facing direction during an active move
- **THEN** the hitbox offset is recomputed to match the new facing
- **AND** the hitbox appears on the correct side of the fighter

### Requirement: Hitboxes SHALL use the correct collision layers
Hitboxes and hurtboxes SHALL be configured so that a fighter's hitbox only detects the opponent's hurtbox (not their own or their own hitbox).

#### Scenario: P1 hitbox detects P2 hurtbox only
- **WHEN** P1's hitbox is active
- **THEN** it monitors P2's hurtbox layer
- **AND** it does not detect P1's own hurtbox
- **AND** it does not detect P2's hitbox

### Requirement: The hitbox SHALL report overlaps to the resolver
When a hitbox detects an overlap with a hurtbox, it SHALL notify the CombatResolver.

#### Scenario: Overlap triggers resolution
- **WHEN** a hitbox area signal fires for an entered area
- **AND** the entered area belongs to the "hurtbox" group
- **THEN** the hitbox calls `CombatResolver.resolve_hit()`
- **AND** the resolver applies the hit using the hitbox's FrameData
