# AI Controller

## Purpose
Define the utility-based AI system that controls CPU fighters. The AI evaluates the game state, scores possible actions, and selects the best one. It should produce believable, adjustable opponent behavior without being omniscient.

## Requirements

### Requirement: The AI SHALL evaluate game state before acting
The AI SHALL read the current state (distances, health, flow, opponent state) before making a decision.

#### Scenario: AI reads distance to opponent
- **WHEN** the AI makes a decision
- **THEN** it calculates the horizontal distance to the opponent
- **AND** it uses this distance to score attack options

#### Scenario: AI reads opponent state
- **WHEN** the AI makes a decision
- **THEN** it checks whether the opponent is attacking, blocking, or idle
- **AND** it uses this to score defensive options

### Requirement: The AI SHALL use a utility-based scoring system
The AI SHALL assign a score to each possible action and select the highest-scoring one.

#### Scenario: Actions are scored by situation
- **WHEN** the opponent is far away (>150 pixels)
- **THEN** the "approach" action scores higher than "retreat"
- **AND** the AI moves toward the opponent

#### Scenario: Actions are scored by opponent behavior
- **WHEN** the opponent is attacking and within range
- **THEN** the "block" action scores higher than "approach"
- **AND** the AI defends

#### Scenario: Highest-scoring action is selected
- **WHEN** multiple actions have been scored
- **THEN** the AI selects the action with the highest score
- **AND** executes it on the next frame

### Requirement: The AI SHALL have adjustable difficulty
The AI SHALL expose parameters that control its skill level.

#### Scenario: Reaction time varies by difficulty
- **WHEN** the AI difficulty is set to "Easy"
- **THEN** the AI has a longer reaction delay before responding to opponent actions
- **WHEN** the difficulty is "Expert"
- **THEN** the AI reacts almost immediately

#### Scenario: Aggression varies by difficulty
- **WHEN** the AI aggression is set low
- **THEN** the AI scores defensive actions higher
- **WHEN** the AI aggression is set high
- **THEN** the AI scores offensive actions higher

### Requirement: The AI SHALL make decisions at a fixed interval
The AI SHALL NOT decide every frame — it SHALL evaluate at a fixed interval (default 0.15 seconds) to simulate human reaction time and prevent frame-perfect responses.

#### Scenario: AI decides every 0.15 seconds
- **WHEN** the AI is active
- **THEN** it evaluates and selects a new action every 0.15 seconds
- **AND** between decisions, it continues executing the current action

### Requirement: The AI SHALL execute movement actions
The AI SHALL be able to move toward or away from the opponent.

#### Scenario: AI approaches when far
- **WHEN** the opponent is far away
- **AND** the AI selects "approach"
- **THEN** the AI sets its velocity toward the opponent

#### Scenario: AI retreats when pressured
- **WHEN** the opponent is close and the AI selects "retreat"
- **THEN** the AI sets its velocity away from the opponent

### Requirement: The AI SHALL execute attack actions
The AI SHALL be able to trigger moves from its character's move set.

#### Scenario: AI uses a normal attack
- **WHEN** the AI selects "light" and is within range
- **THEN** it calls `_start_move(&"light")` on its fighter
- **AND** the fighter performs the light attack

#### Scenario: AI uses a special when flow is available
- **WHEN** the AI selects a special move
- **AND** the fighter has sufficient flow
- **THEN** the AI triggers the special move

### Requirement: The AI SHALL execute defensive actions
The AI SHALL be able to block and parry.

#### Scenario: AI blocks when opponent attacks
- **WHEN** the opponent is in `ATTACK` state and within range
- **AND** the AI selects "block"
- **THEN** the AI transitions its fighter to `BLOCK` state

#### Scenario: AI attempts parry on read
- **WHEN** the opponent is attacking and the AI selects "parry"
- **THEN** the AI calls `_try_parry()` on its fighter
