# Combat Resolution

## Purpose
Define how hits are detected, resolved, and applied. The combat resolver is the authoritative system that determines when an attack connects, calculates damage and knockback, applies hitstop and screenshake, and updates the flow meter.

## Requirements

### Requirement: The resolver SHALL detect hitbox-hurtbox overlaps
The system SHALL check for overlaps between attacker hitboxes and defender hurtboxes each physics frame.

#### Scenario: Hitbox overlaps hurtbox during active frames
- **WHEN** a fighter's hitbox is active (monitoring enabled)
- **AND** the hitbox area overlaps an opponent's hurtbox area
- **THEN** the resolver registers a hit
- **AND** the hit is resolved using the move's FrameData

#### Scenario: Hitbox does not connect outside active frames
- **WHEN** a fighter's hitbox exists but is not monitoring (startup or recovery phase)
- **AND** the hitbox geometry overlaps the opponent's hurtbox
- **THEN** no hit is registered
- **AND** the fighter continues the attack animation

### Requirement: The resolver SHALL prevent multi-hit from a single move
A move SHALL only hit once per active window unless the move explicitly allows multi-hit.

#### Scenario: Single-hit move connects once
- **WHEN** a move with `allow_multi_hit = false` is active
- **AND** the hitbox overlaps the opponent's hurtbox
- **THEN** the hit is registered and the (hitbox, defender) pair is recorded
- **AND** subsequent overlaps in the same active window are ignored

#### Scenario: Multi-hit move connects multiple times
- **WHEN** a move with `allow_multi_hit = true` is active
- **AND** the hitbox overlaps the opponent's hurtbox
- **THEN** each overlap registers as a separate hit
- **AND** the move can connect on multiple frames

### Requirement: The resolver SHALL apply damage and knockback
On a successful hit, the resolver SHALL calculate and apply damage, stun frames, and knockback velocity.

#### Scenario: Clean hit applies full damage
- **WHEN** a hit connects and the defender is not blocking
- **THEN** the defender loses health equal to the move's `damage`
- **AND** the defender enters `HITSTUN` for `hitstun_frames`
- **AND** the defender is pushed back by the move's knockback vector

#### Scenario: Blocked hit applies chip damage
- **WHEN** a hit connects and the defender is blocking correctly
- **THEN** the defender loses health equal to the move's `chip_damage`
- **AND** the defender enters `BLOCKSTUN` for `blockstun_frames`
- **AND** the defender is pushed back by 30% of the knockback vector

#### Scenario: Counter-hit applies bonus damage
- **WHEN** a hit connects while the defender is in their own move's startup frames
- **THEN** the hit is flagged as a counter-hit
- **AND** damage is increased by 25%
- **AND** stun is increased by 50%

### Requirement: The resolver SHALL validate block direction
A block SHALL only succeed if the defender is blocking in the correct direction for the attack type.

#### Scenario: Standing block fails against low attack
- **WHEN** the defender is standing and holding back
- **AND** the incoming attack has `is_low = true`
- **THEN** the block fails
- **AND** the hit connects as if unblocked

#### Scenario: Crouch block fails against overhead attack
- **WHEN** the defender is crouching and holding down-back
- **AND** the incoming attack has `is_overhead = true`
- **THEN** the block fails
- **AND** the hit connects as if unblocked

#### Scenario: Mid attack is blocked by either direction
- **WHEN** the incoming attack is a mid (neither overhead nor low)
- **THEN** both standing block and crouch block succeed

### Requirement: The resolver SHALL apply hitstop on contact
Both fighters SHALL freeze briefly on hit to create impact feel.

#### Scenario: Hitstop freezes both fighters
- **WHEN** a hit connects
- **THEN** both the attacker and defender freeze for `hitstop_frames`
- **AND** the game's time scale is set to near-zero
- **AND** after the hitstop duration, time scale returns to normal

#### Scenario: Heavier hits have longer hitstop
- **WHEN** a heavy attack connects (hitstop_frames = 8)
- **THEN** the freeze lasts longer than a light attack (hitstop_frames = 4)

### Requirement: The resolver SHALL trigger screenshake
The camera SHALL shake on hit, proportional to the move's impact.

#### Scenario: Screenshake scales with move power
- **WHEN** a move with `screenshake_amount = 8` connects
- **THEN** the camera shakes with amplitude 8
- **AND** the shake decays over 0.2 seconds

### Requirement: The resolver SHALL update the flow meter
The resolver SHALL notify the GameManager of hit events so flow can be updated.

#### Scenario: Landing a hit grants flow
- **WHEN** a hit connects and the defender is not blocking
- **THEN** the attacker gains flow according to the move's `flow_gain`
- **AND** the GameManager records the move use for anti-mash tracking

#### Scenario: Getting hit loses flow
- **WHEN** a defender takes a clean hit (not blocked)
- **THEN** the defender loses 1 flow segment

#### Scenario: Blocking does not grant or lose flow
- **WHEN** a hit is blocked
- **THEN** neither fighter gains nor loses flow from the block
