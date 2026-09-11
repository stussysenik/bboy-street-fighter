# Character: Vortex

## Purpose
Define Vortex, the power/spin specialist. Vortex is a beginner-friendly character who controls space with wide, sweeping power moves. He wins neutral trades through superior range and damage but is slow and builds flow slowly.

## Requirements

### Requirement: Vortex SHALL have power/sin identity
Vortex SHALL be a slow, high-damage character whose attacks cover wide arcs. His walk speed SHALL be 180 (slower than average).

#### Scenario: Vortex is slower than Minx
- **WHEN** comparing character stats
- **THEN** Vortex's walk speed (180) is lower than Minx's (230)

#### Scenario: Vortex deals high damage
- **WHEN** Vortex's heavy attack connects
- **THEN** it deals 110 damage (higher than Minx's 80)

### Requirement: Vortex SHALL have a complete move set
Vortex SHALL have normal attacks (L, M, H), a throw, three special moves, one EX move, and one Super.

#### Scenario: Vortex has four normal attacks
- **WHEN** the player controls Vortex
- **THEN** pressing L performs "Jab tap" (5f startup, 30 damage)
- **AND** pressing M performs "Knee drop" (9f startup, 60 damage)
- **AND** pressing H performs "Windmill sweep" (14f startup, 110 damage, knockdown)
- **AND** pressing M+H performs "Spin shove" (throw, 80 damage)

#### Scenario: Vortex has three special moves
- **WHEN** the player inputs 236+S
- **THEN** Vortex performs "Flare Launch" (horizontal spin advance, 90 damage, +1 flow)
- **WHEN** the player inputs 214+S
- **THEN** Vortex performs "Airflare" (invincible anti-air, 70 damage)
- **WHEN** the player inputs 623+H
- **THEN** Vortex performs "Headspin" (overhead, 120 damage, knockdown)

#### Scenario: Vortex has an EX move
- **WHEN** the player inputs 236+S with at least 1 flow segment
- **THEN** Vortex performs "Flare Launch EX" (130 damage, more hits, better knockdown)
- **AND** 1 flow segment is consumed

#### Scenario: Vortex has a Super move
- **WHEN** the player inputs 236236+S with full meter (3 segments)
- **THEN** Vortex performs "Black Hole" (300 damage, full invincibility, 5-hit cinematic)
- **AND** all 3 flow segments are consumed

### Requirement: Vortex's moves SHALL have correct frame data
All of Vortex's moves SHALL conform to the frame data table in the Game Design Document.

#### Scenario: Windmill sweep causes knockdown
- **WHEN** Vortex's H attack connects
- **THEN** the defender is knocked down
- **AND** the defender enters `KNOCKDOWN` state

#### Scenario: Headspin is an overhead
- **WHEN** Vortex performs Headspin (623+H)
- **THEN** the move has `is_overhead = true`
- **AND** the defender must block standing to avoid damage

#### Scenario: Airflare has invincible startup
- **WHEN** Vortex performs Airflare (214+S)
- **THEN** the move has `is_invincible = true`
- **AND** Vortex cannot be hit during the startup frames

### Requirement: Vortex SHALL have a cool color palette
Vortex's default color SHALL be cool blue (RGB 0.3, 0.5, 1.0) for greybox identification.

#### Scenario: Vortex is blue in greybox
- **WHEN** the game is in greybox mode
- **THEN** Vortex's sprite is rendered as a blue rectangle
