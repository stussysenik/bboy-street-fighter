# UI / HUD

## Purpose
Define the heads-up display that shows match information during gameplay. The HUD must be readable at a glance, update in real time, and not obstruct the fighters.

## Requirements

### Requirement: The HUD SHALL display health bars
Each player SHALL have a health bar that depletes as they take damage.

#### Scenario: Health bars are at the top of the screen
- **WHEN** a match is in progress
- **THEN** P1's health bar is at the top-left
- **AND** P2's health bar is at the top-right
- **AND** both bars are visible at all times during fight

#### Scenario: Health bars deplete from the center
- **WHEN** a player takes damage
- **THEN** their health bar shrinks toward the center of the screen (classic fighter style)
- **AND** the bar color changes when health is low (below 25%)

#### Scenario: Health updates in real time
- **WHEN** a hit connects
- **THEN** the health bar updates within 1 frame of the damage being applied

### Requirement: The HUD SHALL display flow meters
Each player SHALL have a flow meter showing their current flow segments.

#### Scenario: Flow pips are displayed near health bars
- **WHEN** a match is in progress
- **THEN** P1's flow pips appear between their name and health bar
- **AND** P2's flow pips appear between their name and health bar
- **AND** each meter shows 3 pips

#### Scenario: Flow pips fill and empty
- **WHEN** a player gains flow
- **THEN** the corresponding pip fills (turns yellow/gold)
- **WHEN** a player loses flow
- **THEN** the corresponding pip empties (turns dark gray)

### Requirement: The HUD SHALL display the round timer
A timer SHALL count down from 99 seconds.

#### Scenario: Timer is at the top center
- **WHEN** a match is in progress
- **THEN** the timer displays at the top center of the screen
- **AND** it counts down from 99

#### Scenario: Timer flashes when low
- **WHEN** the timer reaches 10 seconds
- **THEN** the timer text turns red
- **AND** it flashes to draw attention

### Requirement: The HUD SHALL display round win indicators
Small dots SHALL show how many rounds each player has won.

#### Scenario: Round indicators appear after each round
- **WHEN** P1 wins a round
- **THEN** one of P1's round indicator dots fills
- **WHEN** P2 wins a round
- **THEN** one of P2's round indicator dots fills

### Requirement: The HUD SHALL display round intros and results
The system SHALL show "ROUND 1 — FIGHT!" at round start and the winner at round end.

#### Scenario: Round intro displays
- **WHEN** a round begins
- **THEN** "ROUND 1" appears for 0.75 seconds
- **AND** "FIGHT!" appears for 0.75 seconds
- **AND** fighters are in `INTRO` state during this time

#### Scenario: Round result displays
- **WHEN** a round ends
- **THEN** "VORTEX WINS!" (or the winner's name) appears
- **AND** the result displays for 2 seconds

#### Scenario: Match result displays
- **WHEN** the match ends
- **THEN** "VORTEX WINS THE MATCH!" appears
- **AND** the result displays for 4 seconds
- **AND** a rematch option is available

### Requirement: The HUD SHALL display character names
Each player's character name SHALL be visible near their health bar.

#### Scenario: Names are displayed
- **WHEN** a match is in progress
- **THEN** "VORTEX" appears near P1's health bar
- **AND** "MINX" appears near P2's health bar
