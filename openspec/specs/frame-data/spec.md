# Frame Data

## Purpose
Define the FrameData resource that stores all move statistics. Frame data is the balance layer of the game — every number that defines how a move behaves lives in a FrameData resource, not in code. This separation allows designers to tune the game without recompiling scripts.

## Requirements

### Requirement: FrameData SHALL be a Resource
FrameData SHALL extend `Resource` so it can be saved as `.tres` files and referenced by scripts.

#### Scenario: FrameData is saved as a .tres file
- **WHEN** a designer creates a new move
- **THEN** they create a FrameData resource file (e.g., `vortex_windmill_sweep.tres`)
- **AND** the file persists in the `resources/frame_data/` directory
- **AND** the file can be edited without touching GDScript

#### Scenario: FrameData is referenced by Fighter scripts
- **WHEN** a Fighter registers its moves
- **THEN** each move name maps to a FrameData instance
- **AND** the Fighter reads all timing, damage, and geometry from the resource

### Requirement: FrameData SHALL store timing data
Each move SHALL define startup, active, and recovery frame counts.

#### Scenario: Timing phases are defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `startup_frames`, `active_frames`, and `recovery_frames`
- **AND** the total frame count is computed as the sum of all three

#### Scenario: Total frames is computed
- **WHEN** `startup_frames = 9`, `active_frames = 4`, `recovery_frames = 14`
- **THEN** `total_frames` returns 27

### Requirement: FrameData SHALL store damage and stun values
Each move SHALL define damage, chip damage, hitstun, and blockstun.

#### Scenario: Damage values are defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `damage` (health lost on clean hit)
- **AND** it stores `chip_damage` (health lost on block)
- **AND** it stores `hitstun_frames` (defender freeze on hit)
- **AND** it stores `blockstun_frames` (defender freeze on block)

### Requirement: FrameData SHALL store knockback data
Each move SHALL define knockback direction and whether it causes a knockdown.

#### Scenario: Knockback vector is defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `knockback_x` and `knockback_y`
- **AND** it stores `causes_knockdown` (boolean)

#### Scenario: Knockback respects facing
- **WHEN** a move with `knockback_x = 200` connects
- **THEN** the actual knockback is `200 * attacker_facing`
- **AND** a fighter facing right pushes the opponent right
- **AND** a fighter facing left pushes the opponent left

### Requirement: FrameData SHALL store hit feedback values
Each move SHALL define hitstop duration, screenshake amount, and whether it triggers a hit flash.

#### Scenario: Hit feedback values are defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `hitstop_frames`, `screenshake_amount`, and `hit_flash`

### Requirement: FrameData SHALL store flow meter values
Each move SHALL define how much flow it grants and how much it costs (for EX/supers).

#### Scenario: Flow values are defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `flow_gain` (segments granted on hit)
- **AND** it stores `flow_cost` (segments spent to use the move, for EX/supers)

### Requirement: FrameData SHALL store hitbox geometry
Each move SHALL define the hitbox position and size relative to the fighter.

#### Scenario: Hitbox geometry is defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `hitbox_offset` (Vector2, relative to fighter origin)
- **AND** it stores `hitbox_size` (Vector2, width and height of the hitbox)

#### Scenario: Hitbox is mirrored by facing
- **WHEN** a fighter faces left
- **THEN** the hitbox x-offset is negated
- **AND** the hitbox appears on the correct side of the fighter

### Requirement: FrameData SHALL store move properties
Each move SHALL define its type, block direction requirements, and special properties.

#### Scenario: Move properties are defined
- **WHEN** a FrameData resource is created
- **THEN** it stores `type` (normal, special, super, throw)
- **AND** it stores `is_overhead` (must block standing)
- **AND** it stores `is_low` (must block crouching)
- **AND** it stores `is_invincible` (startup invulnerability)
- **AND** it stores `is_armored` (armor during startup)
- **AND** it stores `cancelable` (can cancel recovery into another move)
- **AND** it stores `cancel_into` (array of move names this can cancel into)
