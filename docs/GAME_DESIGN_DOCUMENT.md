# Break Fight — Game Design Document

> Complete design specification for a 1v1 fighting game where the battling is the breaking.

**Version:** 1.0
**Status:** Design-locked, ready for production
**Engine:** Godot 4.3 | **Language:** GDScript | **Target:** Web (HTML5), Desktop

---

## Table of Contents

1. [Game Overview](#1-game-overview)
2. [Core Mechanics](#2-core-mechanics)
3. [Controls](#3-controls)
4. [Characters](#4-characters)
5. [Move Lists & Frame Data](#5-move-lists--frame-data)
6. [Stage Design](#6-stage-design)
7. [Game Modes](#7-game-modes)
8. [Art Direction](#8-art-direction)
9. [Audio Design](#9-audio-design)
10. [UI / UX Specification](#10-ui--ux-specification)
11. [Technical Architecture](#11-technical-architecture)
12. [Balance Philosophy](#12-balance-philosophy)
13. [Content Pipeline](#13-content-pipeline)
14. [Appendices](#14-appendices)

---

## 1. Game Overview

### Concept

Break Fight is a 1v1 competitive fighting game built on the vocabulary of breaking (bboying/bgirling). Every attack is a real breaking move — toprock, footwork, power moves, and freezes — translated into fighting game mechanics. The game rewards rhythmic, varied offense through a Flow meter that powers special moves and supers.

### Pillars

1. **Move authenticity** — Every attack reads as a genuine breaking move. Silhouette and motion clarity come first.
2. **Flow as identity** — The Flow meter rewards dance-like variety. Mashing the same move drains flow; chaining different moves builds it.
3. **Readable depth** — Easy to watch, hard to master. Spectators should recognize the moves; players master the spacing and rhythm.

### Genre & References

- **Genre:** 2D 1v1 fighting game (traditional structure, breaking-flavored content)
- **Mechanical references:** Street Fighter (6-button → adapted to 4-button), Tekken (power/spin identity), Guilty Gear (rushdown flow)
- **Aesthetic references:** Hip-hop culture, cypher circles, 90s arcade fighting games, hand-drawn animation (Skullgirls, Them's Fightin' Herds)

### Target Audience

- Fighting game enthusiasts looking for fresh thematic content
- Breaking/hip-hop culture community
- Indie game players who value distinctive art and motion design

---

## 2. Core Mechanics

### 2.1 Movement

| Input | Action | Properties |
|-------|--------|------------|
| Left / Right | Walk | Standard ground movement; speed varies per character |
| Double-tap forward | Dash | Quick burst forward; can be canceled into attacks |
| Double-tap backward | Backdash | Quick retreat; 6 frames of invincibility at startup |
| Up | Jump | Can be empty or attack-canceled; air control limited |
| Down | Crouch | Lowers hurtbox; enables low attacks and crouch block |
| Down (in air) | Air dive kick | Character-specific downward strike |

### 2.2 Attack System (4-Button)

| Button | Name | Role |
|--------|------|------|
| **L** (Light) | Toprock | Fast pokes, low damage, plus on block, chainable into itself |
| **M** (Medium) | Footwork | Workhorse attacks, moderate speed and damage |
| **H** (Heavy) | Power | Slow, high damage, causes knockdown on counter-hit |
| **S** (Special) | Signature | Character-specific moves with unique properties |

### 2.3 Flow Meter

The Flow meter is the game's signature mechanic. It represents the fighter's rhythm and momentum.

**Structure:** 3 segments per player, displayed as pips above the health bar.

**Building flow:**
- Landing a hit grants +1 flow (first hit of a combo per move)
- Chaining *different* move categories (L → M → H → S) grants a variety bonus
- Whiffing a special move on read (not mashing) grants +0.5 flow

**Losing flow:**
- Getting hit loses 1 segment
- Standing idle for 3+ seconds drains flow slowly
- Using the same move 3 times consecutively stops granting flow (anti-mash)

**Spending flow:**
- **EX Move** (1 segment): Enhanced version of a special — more hits, armor, or better knockdown
- **Super** (3 segments, full meter): Cinematic power move with full invincibility startup, high damage

### 2.4 Defense

| Input | Action | Properties |
|-------|--------|------------|
| Hold back | Block high/mid | Standard block; blocks high and mid attacks |
| Hold down-back | Block low | Blocks low and mid attacks; fails against overheads |
| L + M (simultaneous) | Parry | 4-frame window; on success, stuns attacker and grants full flow |
| S while blocking | Pushblock | Costs 0.5 flow; creates space between fighters |

**Block rules:**
- Overhead attacks must be blocked standing (hold back)
- Low attacks must be crouching blocked (hold down-back)
- Mid attacks can be blocked either way
- Chip damage: blocked specials deal small chip damage

### 2.5 Throw System

- **Input:** M + H simultaneously
- **Range:** Close (within 80 pixels)
- **Properties:** Beats blocking; techable within 8 frames by pressing M + H
- **Each character has a unique throw animation** (a freeze, shove, or spin)

### 2.6 Counter-Hit System

- Landing a hit on an opponent during their move's startup frames triggers a counter-hit
- Counter-hits deal 25% more damage and grant 50% more stun
- Visual and audio feedback distinguishes counter-hits (flash + sound cue)

---

## 3. Controls

### 3.1 Input Notation

The game uses standard fighting game numpad notation for motion inputs:

```
7 8 9
4 5 6    (5 = neutral, 6 = forward, 4 = back, 2 = down, etc.)
1 2 3
```

**Common motions:**
- **QCF (Quarter-Circle Forward):** 236 — down, down-forward, forward
- **QCB (Quarter-Circle Back):** 214 — down, down-back, back
- **DP (Dragon Punch / Z-motion):** 623 — forward, down, down-forward
- **Double QCF:** 236236 — super motion

### 3.2 Keyboard Layout

| Action | P1 | P2 |
|--------|----|----|
| Move | W/A/S/D | Arrow keys |
| Light | F | Numpad 1 |
| Medium | G | Numpad 2 |
| Heavy | H | Numpad 3 |
| Special | J | Numpad 4 |
| Throw | T | Numpad 5 |
| Parry | Y | Numpad 6 |

### 3.3 Gamepad Layout

| Action | Button |
|--------|--------|
| Move | Left stick / D-pad |
| Light | X / Square |
| Medium | Y / Triangle |
| Heavy | RB / R1 |
| Special | B / Circle |
| Throw | LB / L1 |
| Parry | A / Cross (pressed with Light) |

### 3.4 Input Buffer

The game maintains an 8-frame input buffer. Pressed inputs remain "fresh" for 8 frames, making special move motions feel responsive even with imperfect timing. Motion inputs (QCF, QCB) must be completed within 12 frames to register.

---

## 4. Characters

### Design Philosophy

Each character represents a distinct breaking style and translates it into a fighting game archetype. Characters are balanced around a rock-paper-scissors dynamic: power beats speed, speed beats defense, defense beats power.

### 4.1 Vortex — Power / Spin Specialist

**Archetype:** Grappler / Zoner hybrid
**Style:** Power moves (windmills, flares, headspins)
**Difficulty:** Beginner-friendly

| Stat | Rating | Notes |
|------|--------|-------|
| Speed | Slow | Walk speed 180, dash has long recovery |
| Power | High | Highest raw damage per hit |
| Range | Long | Spin attacks cover wide arcs |
| Flow gain | Low | Builds flow slowly; spends it well |

**Gameplan:** Vortex controls space with wide, sweeping power moves. He wins neutral trades through superior range and damage. His slow speed means he must read the opponent's approach rather than react. He excels at punishing whiffs with heavy, high-damage counters.

**Personality:** Calm, grounded, deliberate. Every move has weight. He treats the floor like a planet and orbits it.

**Visual identity:** Cool palette (deep blues, purples, silver). Baggy pants, fitted top. Movements are smooth and circular.

### 4.2 Minx — Toprock / Rushdown Specialist

**Archetype:** Rushdown / Mixup
**Style:** Toprock and footwork (quick steps, freezes, threads)
**Difficulty:** Intermediate

| Stat | Rating | Notes |
|------|--------|-------|
| Speed | Fast | Walk speed 230, fastest light attacks |
| Power | Low | Lowest raw damage per hit |
| Range | Short | Attacks are close-range |
| Flow gain | High | Builds flow quickly through variety |

**Gameplan:** Minx overwhelms opponents with speed and mixups. She builds flow rapidly through varied offense and spends it on EX moves for damage. Her low raw damage means she needs volume — many hits, many mixups. She wins by making the opponent guess wrong.

**Personality:** Energetic, flashy, confident. She is already hitting you twice while you load the first one.

**Visual identity:** Warm palette (reds, oranges, gold). Fitted athletic wear. Movements are sharp and angular.

### 4.3 Future Characters (Post-V1)

| Name | Style | Archetype | Notes |
|------|-------|-----------|-------|
| **Glaze** | Popping / Locking | Setplay / Trap | Places "freeze frames" on the stage that trigger effects |
| **Cipher** | All-rounder / Foundation | Shonen protagonist | Balanced; the "Ryu" of the roster |
| **Stacks** | Krumping | Aggressive rushdown | Builds momentum through consecutive hits; risk/reward |
| **Drift** | Floating / Gliding | Zoner / Keepaway | Controls space with long-range glides and sweeps |

---

## 5. Move Lists & Frame Data

### 5.1 Frame Data Conventions

All frame data assumes 60 frames per second. A move has three phases:

- **Startup:** Frames before the hitbox becomes active (wind-up)
- **Active:** Frames during which the hitbox can connect
- **Recovery:** Frames after the hitbox deactivates (vulnerability)

**Key terms:**
- **Frame advantage:** On block/hit, the difference between when the attacker recovers and when the defender recovers. Positive = attacker acts first.
- **Stun:** Frames the defender is frozen after being hit or blocking.
- **Hitstop:** Frames both fighters freeze on contact (creates impact feel).

### 5.2 Vortex Move List

#### Normals

| Move | Input | Startup | Active | Recovery | Damage | Hitstun | Blockstun | Notes |
|------|-------|---------|--------|----------|--------|---------|-----------|-------|
| Jab tap | L | 5 | 3 | 8 | 30 | 10 | 9 | Chains to L/M |
| Knee drop | M | 9 | 4 | 14 | 60 | 14 | 12 | Good range |
| Windmill sweep | H | 14 | 5 | 20 | 110 | 18 | 16 | Hits low+mid, knockdown |
| Spin shove | M+H (throw) | 6 | 2 | 12 | 80 | 16 | 14 | Throw; techable |

#### Specials

| Move | Input | Startup | Active | Recovery | Damage | Flow | Notes |
|------|-------|---------|--------|----------|--------|------|-------|
| Flare Launch | 236+S | 10 | 6 | 18 | 90 | +1 | Horizontal spin advance |
| Airflare | 214+S | 6 | 8 | 24 | 70 | 0 | Invincible startup, anti-air |
| Headspin | 623+H | 18 | 4 | 22 | 120 | 0 | Overhead (must block standing) |

#### EX Moves (cost 1 flow)

| Move | Input | Startup | Active | Recovery | Damage | Notes |
|------|-------|---------|--------|----------|--------|-------|
| Flare Launch EX | 236+S (with flow) | 8 | 8 | 16 | 130 | More hits, better knockdown |

#### Super (cost 3 flow)

| Move | Input | Startup | Active | Recovery | Damage | Notes |
|------|-------|---------|--------|----------|--------|-------|
| Black Hole | 236236+S | 12 | 10 | 30 | 300 | Full invuln, pulls opponent, 5-hit cinematic |

### 5.3 Minx Move List

#### Normals

| Move | Input | Startup | Active | Recovery | Damage | Hitstun | Blockstun | Notes |
|------|-------|---------|--------|----------|--------|---------|-----------|-------|
| Quick tap | L | 4 | 3 | 7 | 25 | 10 | 9 | Fastest light in game; chains L→L→M |
| Salsa step kick | M | 8 | 4 | 12 | 50 | 13 | 11 | Slight forward movement |
| Cross-step sweep | H | 12 | 5 | 16 | 80 | 15 | 13 | Knockdown |
| Freeze shove | M+H (throw) | 5 | 2 | 10 | 60 | 14 | 12 | Throw; techable |

#### Specials

| Move | Input | Startup | Active | Recovery | Damage | Flow | Notes |
|------|-------|---------|--------|----------|--------|------|-------|
| Thread Needle | 236+S | 8 | 6 | 16 | 70 | +1 | Low-profile dash, goes under highs |
| Cartwheel | 214+S | 7 | 5 | 18 | 60 | +1 | Evasive, can cross up, cancelable to air attack |
| Chicken Wing | 623+H | 10 | 4 | 14 | 75 | +1 | Mid, plus on block (pressure tool) |

#### EX Moves (cost 1 flow)

| Move | Input | Startup | Active | Recovery | Damage | Notes |
|------|-------|---------|--------|----------|--------|-------|
| Thread Needle EX | 236+S (with flow) | 6 | 8 | 14 | 110 | Faster, more hits, better knockdown |

#### Super (cost 3 flow)

| Move | Input | Startup | Active | Recovery | Damage | Notes |
|------|-------|---------|--------|----------|--------|-------|
| Cypher Queen | 236236+S | 10 | 12 | 26 | 250 | Full invuln, rapid 8-hit string, ends in freeze |

### 5.4 Frame Data Balance Targets

| Category | Startup | Damage | On Block |
|----------|---------|--------|----------|
| Light | 4-5f | 25-30 | +2 to +4 |
| Medium | 8-9f | 50-60 | 0 to -2 |
| Heavy | 12-14f | 80-110 | -4 to -6 |
| Special | 8-18f | 60-120 | -2 to +2 |
| Super | 10-12f | 250-300 | Knockdown |

---

## 6. Stage Design

### 6.1 Cypher Stage (Default)

**Theme:** A breaking circle in an urban setting — warehouse, subway platform, or rooftop at dusk.

**Visual layers (back to front):**
1. **Skybox:** Gradient dusk sky or industrial interior
2. **Background buildings / walls:** Parallax layer, 30% speed
3. **Crowd silhouettes:** Parallax layer, 50% speed, occasional movement
4. **Back wall:** Static, defines stage bounds
5. **Floor:** The cypher circle — a marked circle where the battle happens
6. **Foreground elements:** Subtle, do not obstruct fighters

**Stage dimensions:**
- Playable width: 1000 pixels (fighters clamp at ±500 from center)
- Floor at y=300 (720p viewport)
- No stage hazards or platforms (V1)

**Camera behavior:**
- Default: Static side view, centered on midpoint between fighters
- Push-in: On round start and super activation (tween over 0.3s)
- Vertical lift: On air moves and juggles (subtle, 20px)
- Screenshake: On heavy hits, proportional to damage (2-12px amplitude)
- Slow-motion: 0.3x for 8 frames on counter-hit; 0.2x for 20 frames on final KO hit

### 6.2 Future Stages

| Name | Theme | Visual Hook |
|------|-------|-------------|
| Subway | Train platform | Passing trains in background |
| Rooftop | City skyline at night | Neon signs, stars |
| Warehouse | Industrial | Chain-link fence, graffiti |
| Club | Dance floor | Strobe lights, fog |

---

## 7. Game Modes

### 7.1 Versus (Local)

- Two players fight locally (keyboard + keyboard, or keyboard + gamepad)
- Best of 3 rounds
- 99-second round timer
- Select characters and stage before match

### 7.2 Versus (AI)

- Single player fights a CPU opponent
- Adjustable AI difficulty: Easy / Normal / Hard / Expert
- AI uses the same FighterAI system with different reaction times and aggression

### 7.3 Training Mode

- Dummy opponent with configurable behavior (stand, block, crouch, record)
- Frame data display (startup/active/recovery overlay)
- Hitbox/hurtbox visualization toggle
- Input history display
- Reset positions button

### 7.4 Future Modes (Post-V1)

| Mode | Description |
|------|-------------|
| Arcade | Single-player ladder with character-specific endings |
| Online Ranked | Rollback netcode (GGPO-style), ranked ladder |
| Online Casual | Unranked matches with rollback |
| Replay | Watch and share match recordings |
| Tutorial | Interactive lessons on mechanics |

---

## 8. Art Direction

### 8.1 Visual Style

**Approach:** Hand-drawn, frame-by-frame animation at high resolution (1080p), authored with the option to downsample for stylistic consistency.

**Why hand-drawn:** Breaking moves are full-body rotational motions (windmills, flares, airflares). These require high frame counts and strong silhouette to read clearly. Pixel art at low resolution would destroy the motion clarity that is the game's core product.

**Animation principles (applied to every move):**
1. **Strong key poses** — Every move has a clear peak pose (freeze frame at the apex)
2. **Anticipation** — Wind-up frames before power moves; the "tell" that a big move is coming
3. **Follow-through** — Breaking momentum carries past the pose; limbs overshoot then settle
4. **Squash and stretch** — Subtle deformation on impact and landing for weight
5. **Silhouette readability** — Every move must read from its silhouette alone (test by filling the sprite black)

### 8.2 Character Design Rules

- **Silhouette test:** Each character must be identifiable by silhouette alone at fighting-game distance
- **Palette limit:** Each character uses a limited palette (4-6 colors) for clarity
- **Proportions:** Slightly exaggerated (larger hands/feet) for motion readability
- **Color coding:** Vortex = cool (blue/purple), Minx = warm (red/orange). Future characters follow the same logic.

### 8.3 Animation Frame Targets

| Move Type | Frame Count | Notes |
|-----------|-------------|-------|
| Light attack | 8-12 frames | Snappy, minimal |
| Medium attack | 12-18 frames | Clear anticipation and follow-through |
| Heavy attack | 18-26 frames | Strong wind-up, impactful peak |
| Special move | 20-35 frames | Full motion arc, character-specific flair |
| Super move | 40-60 frames | Cinematic, multiple key poses |
| Idle | 8-12 frames (looping) | Subtle breathing + character-specific fidget |
| Walk cycle | 8-10 frames (looping) | Reflects character personality |
| Hit reaction | 6-10 frames | Exaggerated for readability |
| KO freeze | 1 holding frame | Signature pose held for 1 second |

### 8.4 Hit Feedback Visuals

- **Hit flash:** Defender flashes white for 3 frames on contact
- **Hit stop:** Both fighters freeze (hitstop) — heavier hits = longer freeze
- **Screenshake:** Camera shakes proportional to hit damage
- **Hit sparks:** Impact effect at contact point (color matches attacker)
- **Slow-motion:** Counter-hits and final KO hits trigger brief slow-mo

### 8.5 Stage Art

- **Style:** Painterly, slightly gritty — evokes urban hip-hop aesthetic
- **Palette:** Muted backgrounds so fighters pop (fighters are saturated, stages are desaturated)
- **Parallax:** Minimum 3 layers for depth
- **Lighting:** Dramatic, directional — rim lighting on fighters separates them from background

---

## 9. Audio Design

### 9.1 Music

**Style:** Instrumental hip-hop, boom-bap and trap influences. Beats that evoke the rhythm of breaking without overpowering gameplay.

**Implementation:**
- **Menu music:** Looping track, moderate energy
- **Character select:** Short sting per character
- **Battle music:** Per-stage themes, 2-3 minute loops, seamless
- **Round start:** 1-bar drum fill into the beat
- **Round end:** Musical sting (win/lose)
- **Low health:** Music intensifies (layered filter or added percussion)

**Dynamic music system:** Music layers can be added/removed based on game state (flow meter full, low health, final round).

### 9.2 Sound Effects

| Category | Examples | Notes |
|----------|----------|-------|
| Movement | Footsteps, cloth rustle, breath | Subtle, character-specific weight |
| Attacks | Whoosh (light), thud (medium), boom (heavy) | Pitch and intensity scale with attack strength |
| Impact | Punch/kick connects, block | Distinct sounds for hit vs. blocked |
| Specials | Unique per move | Flare Launch has a spinning whoosh; Airflare has a rising tone |
| Super | Cinematic, layered | Bass drop + impact + character vocalization |
| UI | Menu navigation, selection, round call | Clean, satisfying clicks |
| announcer | "Round 1, Fight!", "KO!", "Vortex Wins!" | Energetic, hip-hop influenced delivery |
| Crowd | Reactions, cheers, gasps | Ambient layer that responds to big moments |

### 9.3 Audio Technical Specs

- **Sample rate:** 44.1 kHz
- **Format:** OGG Vorbis for music (looping), WAV for SFX (low latency)
- **Voice:** Announcer in English; character vocalizations are non-word exclamations (accessible globally)
- **Mixing:** SFX prioritized over music; duck music 3dB on super activation

---

## 10. UI / UX Specification

### 10.1 Screen Flow

```
Title Screen
    │
    ├── Versus (Local) ──► Character Select ──► Stage Select ──► Fight
    ├── Versus (AI)   ──► Character Select ──► Stage Select ──► Fight
    ├── Training      ──► Character Select ──► Fight
    ├── Options       ──► (audio, controls, display)
    └── Quit
```

### 10.2 HUD Layout (During Fight)

```
┌─────────────────────────────────────────────────────────────┐
│ [P1 Name] [████████████░░░] [●●○]         99      [○○●] [████████░░░░░] [P2 Name] │
│  (health bar)  (flow pips)    (timer)  (flow pips)  (health bar)  │
└─────────────────────────────────────────────────────────────┘
```

**Elements:**
- **Health bars:** Top corners, deplete from the center outward (classic fighter style)
- **Flow pips:** 3 pips per player, displayed between name and health bar
- **Timer:** Top center, counts down from 99, flashes red under 10 seconds
- **Round indicators:** Small dots showing rounds won (best of 3)

### 10.3 Character Select

- Character portraits in a grid
- Selected character shows an animated preview
- Player tags (P1, P2) with ready indicator
- Random select option
- Stage select follows character select

### 10.4 Round Flow

1. **Round intro (1.5s):** "ROUND 1" → "FIGHT!" with character poses
2. **Fight:** Normal gameplay
3. **KO / Time Over:** Slow-motion on final hit, "K.O." or "TIME OVER"
4. **Round result:** "VORTEX WINS!" with winner pose (2s)
5. **Next round** or **Match result:** "VORTEX WINS THE MATCH!" with victory screen

### 10.5 UI Art Style

- **Aesthetic:** Urban, graffiti-influenced but clean and readable
- **Fonts:** Bold, angular display font for headers; clean sans-serif for data
- **Colors:** High contrast — white/yellow text on dark backgrounds
- **Animations:** Snappy transitions (0.15s), slight bounce on selections

---

## 11. Technical Architecture

### 11.1 Scene Structure

```
project.godot                    # Project config, autoloads, input map
scenes/
  fighter/
    Fighter.tscn                 # Base fighter scene (state machine, physics)
    Vortex.tscn                  # Extends Fighter
    Minx.tscn                    # Extends Fighter
  stages/
    CypherStage.tscn             # Main stage (camera, UI, round flow)
  ui/
    UI.tscn                      # HUD (health, flow, timer, intros)
scripts/
  autoload/
    GameManager.gd               # Round state, scoring, flow meter
    InputBuffer.gd               # Global input buffering + motion detection
  fighter/
    Fighter.gd                   # Base: state machine, physics, health
    Vortex.gd                    # Vortex move set
    Minx.gd                      # Minx move set
  combat/
    FrameData.gd                 # Resource: all move stats
    CombatResolver.gd            # Hit detection, effects, flow
    Hitbox.gd                    # Active hitbox area
    Hurtbox.gd                   # Passive hurtbox area
  ai/
    FighterAI.gd                 # Utility-based AI controller
resources/
  frame_data/                    # .tres files for move data (future)
```

### 11.2 Key Systems

**State Machine (Fighter):**
- Every action is a state; transitions are data-driven
- States: Idle, Walk, Crouch, Jump, Dash, Attack, Block, Parry, Hitstun, Blockstun, Knockdown, Wakeup, Throw, Thrown, Win, Lose, Intro
- Attack state is parameterized by the active move's FrameData

**Input Buffer (autoload):**
- Tracks directional and button inputs per player with frame timestamps
- Detects motion inputs (QCF, QCB, DP) within a 12-frame window
- Provides `is_just_pressed()` and `is_pressed()` queries

**Combat Resolver (autoload):**
- Checks hitbox vs. hurtbox overlap each physics frame
- Applies damage, stun, knockback, hitstop, screenshake
- Tracks connected pairs to prevent multi-hit
- Reports to GameManager for flow bookkeeping

**Frame Data (Resource):**
- All move statistics live in Resource files, not code
- This is the balance layer — tuning means editing resources, not recompiling

### 11.3 Data-Driven Balance

All balance-critical numbers live in FrameData resources:
- Startup / active / recovery frames
- Damage, hitstun, blockstun
- Knockback magnitude
- Hitstop duration, screenshake amount
- Flow gain / cost
- Hitbox geometry (offset, size)

Tuning the game means editing these values, not touching scripts. This separation is non-negotiable — the game will be balanced over months of playtesting.

### 11.4 Performance Targets

| Metric | Target |
|--------|--------|
| Frame rate | 60 FPS locked (fighting games require frame-perfect timing) |
| Resolution | 1280×720 internal, scales to viewport |
| Input latency | < 1 frame (16.6ms) |
| Load time | < 3 seconds to first fight |
| HTML5 bundle | < 20MB initial download |

### 11.5 Deployment

**Primary: HTML5 (Web)**
- Godot HTML5 export → static files
- Host on GitHub Pages / Cloudflare Pages
- Instant play via URL, no install
- Auto-deploy on each meaningful commit

**Secondary: Desktop**
- Same project, one-click export to Linux/Windows/Mac
- Distribute via itch.io and Steam (post-V1)

**Not V1:** Mobile (fighting games need precise input; touch controls require a redesign)

---

## 12. Balance Philosophy

### 12.1 Design Principles

1. **Everything has a counter.** No move is safe from all angles. Every attack has a defensive answer (block, parry, backdash, jump).
2. **Risk matches reward.** Slow, powerful moves are unsafe on block. Fast, safe moves deal less damage.
3. **Neutral is a game.** Spacing, whiff punishment, and footsies matter as much as combos.
4. **Comebacks are possible.** The Flow meter lets a losing player build to a game-changing super. But it requires skill to build flow while behind.
5. **No 0-death.** The defender always has an option on wakeup. Okizeme (pressure on wakeup) is strong but not inescapable.

### 12.2 Character Balance Targets

| Archetype | Win Rate Target | Skill Expression |
|-----------|-----------------|------------------|
| Power (Vortex) | 48-52% | Reads, spacing, punishes |
| Rushdown (Minx) | 48-52% | Mixups, flow management, pressure |
| All-rounder (Cipher) | 48-52% | Adaptability, fundamentals |
| Zoner (Drift) | 48-52% | Space control, patience |
| Setplay (Glaze) | 48-52% | Trap placement, conditioning |

### 12.3 Anti-Patterns (Things to Avoid)

- **Infinite combos:** No combo should loop indefinitely. All combos must end (scaling or drop).
- **Safe on block specials:** Specials that are plus on block with no counterplay remove the defender's agency.
- **One-touch kills:** Outside of a full-meter super read, no single hit should decide the round.
- **Flow snowballing:** A player who is already ahead should not gain flow faster than a player who is behind.

---

## 13. Content Pipeline

### 13.1 Character Production Pipeline

1. **Design** — Move list, frame data, personality, silhouette concepts
2. **Concept art** — Character turnarounds, expression sheet, color palette
3. **Rig / skeleton** — If using skeletal animation; otherwise, key pose planning
4. **Animation** — Frame-by-frame animation of all moves (see frame targets in §8.3)
5. **Implementation** — FrameData resources, hitbox tuning, feel iteration
6. **Audio** — Move SFX, voice, super call
7. **Playtest** — Balance tuning, bug fixing, feel refinement

### 13.2 Animation Production Order

For each character, animate in this order (most important first):
1. Idle (needed for greybox replacement)
2. Light attack (most-used move, establishes timing baseline)
3. Heavy attack (most visually impactful)
4. Special moves (character identity)
5. Super move (cinematic payoff)
6. Movement (walk, jump, dash)
7. Reactions (hit, block, KO)
8. Intro / victory poses

### 13.3 Tools

| Purpose | Tool |
|---------|------|
| Animation | Aseprite (frame-by-frame), Spine (skeletal alternative) |
| Sprite editing | Aseprite, Photoshop |
| Audio SFX | Audacity, BFXR (placeholder) |
| Music | Any DAW; contract composer for final tracks |
| Version control | Git + Git LFS (for binary assets) |

---

## 14. Appendices

### Appendix A: Glossary

| Term | Definition |
|------|------------|
| **Frame** | 1/60th of a second. The fundamental unit of fighting game timing. |
| **Startup** | Frames before a move's hitbox becomes active. |
| **Active** | Frames during which a move's hitbox can hit the opponent. |
| **Recovery** | Frames after the hitbox deactivates; the attacker is vulnerable. |
| **Hitstun** | Frames the defender is frozen after being hit. |
| **Blockstun** | Frames the defender is frozen after blocking. |
| **Hitstop** | Frames both fighters freeze on contact (creates impact). |
| **Frame advantage** | Who recovers first after a block/hit. Positive = attacker acts first. |
| **Knockdown** | A hit that forces the opponent to the ground, followed by a wakeup. |
| **Okizeme** | Pressure applied against a waking-up opponent. |
| **Whiff** | An attack that misses the opponent entirely. |
| **Whiff punish** | Punishing a missed attack during its recovery. |
| **Counter-hit** | Hitting the opponent during their move's startup. |
| **Overhead** | An attack that must be blocked standing. |
| **Low** | An attack that must be blocked crouching. |
| **Mid** | An attack that can be blocked either way. |
| **Chip damage** | Damage dealt by a blocked special move. |
| **EX** | An enhanced special move that costs flow meter. |
| **Super** | A cinematic, high-damage move that costs full meter. |
| **QCF** | Quarter-Circle Forward (236) motion input. |
| **QCB** | Quarter-Circle Back (214) motion input. |
| **DP** | Dragon Punch / Z-motion (623) input. |
| **Cypher** | The circle where breaking battles happen. |

### Appendix B: Round Timing

| Phase | Duration | Notes |
|-------|----------|-------|
| Round intro | 1.5s | "ROUND X" → "FIGHT!" |
| Fight | 99s max | Timer counts down |
| KO slow-mo | 0.4s | 0.3x speed on final hit |
| Round result | 2s | Winner announcement |
| Match result | 4s | Victory screen, option to rematch |

### Appendix C: Damage Scaling

Combo damage scales with each successive hit to prevent infinite-damage loops:

| Hit # | Damage % |
|-------|----------|
| 1st hit | 100% |
| 2nd hit | 90% |
| 3rd hit | 80% |
| 4th hit | 70% |
| 5th hit | 60% |
| 6th+ hit | 50% (floor) |

Minimum damage floor: 10% of move's base damage (ensures even long combos deal some damage).

### Appendix D: Version Roadmap

| Version | Content | Milestone |
|---------|---------|-----------|
| 0.1 | Greybox prototype, 1 move, hitbox system | Feel validation |
| 0.2 | Full greybox, both characters, all systems | Playable demo |
| 0.3 | Vortex art pass, stage art | Visual proof |
| 0.4 | Minx art pass, audio placeholder | Content complete |
| 0.5 | HTML5 deploy, training mode | Shareable alpha |
| 0.6 | Balance pass, AI polish | Playtest ready |
| 1.0 | Final audio, VFX, polish | Release |

---

*End of Game Design Document. All systems specified here are implementable using the existing project scaffold in `/data/bboy-street-fighter/`.*
