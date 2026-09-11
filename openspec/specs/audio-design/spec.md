# Audio Design

## Purpose
Define the audio landscape: music, sound effects, and voice. Audio reinforces the hip-hop identity, provides gameplay feedback, and creates atmosphere.

## Requirements

### Requirement: The game SHALL have dynamic music
The music SHALL respond to game state changes.

#### Scenario: Battle music plays during fights
- **WHEN** a match is in the `FIGHT` state
- **THEN** the stage's battle music plays
- **AND** the music loops seamlessly

#### Scenario: Music intensifies at low health
- **WHEN** a player's health drops below 25%
- **THEN** additional musical layers are added (e.g., extra percussion)
- **AND** the music feels more urgent

#### Scenario: Round start has a drum fill
- **WHEN** "FIGHT!" appears on screen
- **THEN** a 1-bar drum fill plays
- **AND** the music kicks in on the downbeat

#### Scenario: Round end has a musical sting
- **WHEN** a round ends
- **THEN** a musical sting plays (different for win vs. loss)

### Requirement: The game SHALL have gameplay sound effects
Every action SHALL have a corresponding sound effect.

#### Scenario: Attacks have whoosh sounds
- **WHEN** a fighter swings an attack
- **THEN** a whoosh sound plays
- **AND** the pitch/intensity scales with the attack strength (light = high/thin, heavy = low/thick)

#### Scenario: Hits have impact sounds
- **WHEN** a hit connects
- **THEN** an impact sound plays
- **AND** the sound is distinct for clean hit vs. blocked hit

#### Scenario: Specials have unique sounds
- **WHEN** a special move is performed
- **THEN** a character-specific sound plays
- **AND** the sound is recognizable (e.g., Flare Launch has a spinning whoosh)

#### Scenario: Supers have cinematic sounds
- **WHEN** a Super move is performed
- **THEN** a layered, dramatic sound plays
- **AND** includes a bass drop and impact

### Requirement: The game SHALL have an announcer
An announcer SHALL call key match events.

#### Scenario: Announcer calls round start
- **WHEN** a round begins
- **THEN** the announcer says "Round One — Fight!" (or the round number)

#### Scenario: Announcer calls KO
- **WHEN** a knockout occurs
- **THEN** the announcer says "K.O.!"

#### Scenario: Announcer calls match result
- **WHEN** the match ends
- **THEN** the announcer says the winner's name (e.g., "Vortex Wins!")

### Requirement: The game SHALL have ambient crowd audio
The crowd SHALL react to the fight.

#### Scenario: Crowd reacts to big hits
- **WHEN** a heavy hit or Super connects
- **THEN** the crowd cheers or gasps

#### Scenario: Crowd reacts to close rounds
- **WHEN** a round is close
- **THEN** the crowd murmurs with anticipation

### Requirement: Audio SHALL be technically sound
All audio SHALL meet technical specifications.

#### Scenario: Music is OGG format
- **WHEN** music files are imported
- **THEN** they are in OGG Vorbis format
- **AND** they support seamless looping

#### Scenario: Sound effects are low-latency
- **WHEN** SFX files are imported
- **THEN** they are in WAV format
- **AND** they play with no perceptible delay

#### Scenario: Music ducks on super
- **WHEN** a Super move is performed
- **THEN** the music volume drops by 3 dB
- **AND** the Super sound effect is clearly audible
- **AND** the music returns to normal after the Super
