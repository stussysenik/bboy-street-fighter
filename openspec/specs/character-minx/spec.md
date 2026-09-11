# Character: Minx

## Purpose
Define Minx, the toprock/rushdown specialist. Minx is an intermediate character who overwhelms opponents with speed and mixups. She builds flow rapidly through varied offense and spends it on EX moves for damage.

## Requirements

### Requirement: Minx SHALL have speed/rushdown identity
Minx SHALL be a fast, low-damage character who builds flow quickly. Her walk speed SHALL be 230 (faster than average).

#### Scenario: Minx is faster than Vortex
- **WHEN** comparing character stats
- **THEN** Minx's walk speed (230) is higher than Vortex's (180)

#### Scenario: Minx deals lower raw damage
- **WHEN** Minx's heavy attack connects
- **THEN** it deals 80 damage (lower than Vortex's 110)

#### Scenario: Minx builds flow faster
- **WHEN** Minx lands a light attack
- **THEN** it grants +1 flow (her light has higher flow gain than Vortex's)

### Requirement: Minx SHALL have a complete move set
Minx SHALL have normal attacks (L, M, H), a throw, three special moves, one EX move, and one Super.

#### Scenario: Minx has four normal attacks
- **WHEN** the player controls Minx
- **THEN** pressing L performs "Quick tap" (4f startup, 25 damage — fastest light in game)
- **AND** pressing M performs "Salsa step kick" (8f startup, 50 damage)
- **AND** pressing H performs "Cross-step sweep" (12f startup, 80 damage, knockdown)
- **AND** pressing M+H performs "Freeze shove" (throw, 60 damage)

#### Scenario: Minx has three special moves
- **WHEN** the player inputs 236+S
- **THEN** Minx performs "Thread Needle" (low-profile dash, 70 damage, +1 flow, goes under highs)
- **WHEN** the player inputs 214+S
- **THEN** Minx performs "Cartwheel" (evasive, can cross up, 60 damage, +1 flow)
- **WHEN** the player inputs 623+H
- **THEN** Minx performs "Chicken Wing" (mid, plus on block, 75 damage, +1 flow)

#### Scenario: Minx has an EX move
- **WHEN** the player inputs 236+S with at least 1 flow segment
- **THEN** Minx performs "Thread Needle EX" (110 damage, faster, more hits)
- **AND** 1 flow segment is consumed

#### Scenario: Minx has a Super move
- **WHEN** the player inputs 236236+S with full meter (3 segments)
- **THEN** Minx performs "Cypher Queen" (250 damage, full invincibility, 8-hit string, ends in freeze)
- **AND** all 3 flow segments are consumed

### Requirement: Minx's moves SHALL have correct frame data
All of Minx's moves SHALL conform to the frame data table in the Game Design Document.

#### Scenario: Quick tap is the fastest light attack
- **WHEN** Minx performs her L attack
- **THEN** it has 4 frames of startup
- **AND** it is the fastest normal attack in the game

#### Scenario: Thread Needle goes under high attacks
- **WHEN** Minx performs Thread Needle (236+S)
- **THEN** the move has `is_low = true`
- **AND** Minx's hurtbox is lowered during the dash
- **AND** high attacks pass over her

#### Scenario: Chicken Wing is plus on block
- **WHEN** Minx's Chicken Wing (623+H) is blocked
- **THEN** Minx recovers before the defender
- **AND** Minx can act first (frame advantage on block)

### Requirement: Minx SHALL have a warm color palette
Minx's default color SHALL be warm red/orange (RGB 1.0, 0.4, 0.2) for greybox identification.

#### Scenario: Minx is red/orange in greybox
- **WHEN** the game is in greybox mode
- **THEN** Minx's sprite is rendered as a red/orange rectangle
