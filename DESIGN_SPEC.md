# BREAK FIGHT — Design Spec

> A 1v1 fighting game where the battling IS the breaking. Move authenticity and execution are the identity.

---

## 1. Core Identity

Traditional 2D fighter structure (health bars, rounds, block/attack/throw) built on top of **real breaking moves**. The depth comes from:

1. **Move authenticity** — every attack is a real breaking move (toprock, footwork, power, freeze) with genuine properties
2. **Execution & flow** — chaining moves without pause builds a Flow meter; higher flow = damage buff + access to EX/Super
3. **Style expression** — how you string moves together *is* your fighting style, not a separate mode

This is NOT "Tekken but dancers." It's a fighter where the move vocabulary is breaking.

---

## 2. Core Mechanics

### 2.1 Movement
| Input | Action | Notes |
|-------|--------|-------|
| Left/Right | Walk | Standard ground movement |
| Double-tap | Dash | Forward/back, brief invuln on backdash |
| Up | Jump | Can be empty or attack-canceled |
| Down | Crouch | Low profile, enables low attacks |
| Special + dir | Power glide | Breaking-specific movement (spin/drift that repositions) |

### 2.2 Attack Buttons (4-button fighter)
| Button | Category | Breaking mapping |
|--------|----------|------------------|
| **L** (Light) | Fast poke | Toprock taps, quick hits — fast startup, low damage, +on block, chainable into itself |
| **M** (Medium) | Footwork strike | Knee drops, quick freezes — medium speed/damage, the workhorse |
| **H** (Heavy) | Power move | Windmill sweep, flare arc — slow, high damage, knockdown on counterhit |
| **S** (Special) | Signature | Character-specific (freeze, airflare, thread, etc.) — unique properties, EX version costs meter |

### 2.3 Flow Meter (the style mechanic)
- **3 segments**, shared bar (not per-character)
- **Builds on:**
  - Landing a hit (+1 per combo hit, scaling)
  - Chaining *different* move categories without repeating (variety bonus)
  - Whiffing with intent (a missed special that was a real read, not mashing)
- **Decays on:**
  - Getting hit (loses 1 segment)
  - Standing idle >3s (slow drain)
  - Repeating the same move 3x in a row (anti-mash)
- **Spends on:**
  - **EX move** (1 segment): enhanced special — more hits, armor, or better knockdown
  - **SUPER** (full meter): cinematic power move, big damage, full invuln startup

### 2.4 Defense
| Input | Action | Notes |
|-------|--------|-------|
| Back | Block high/mid | Standard |
| Down-back | Block low | Must block low against crouching L/H |
| L+M (simul) | Parry | Tight window, rewards with full Flow + stagger |
| S (on block) | Pushblock | Costs 0.5 flow, creates space |

### 2.5 Throw
- **M+H** — grab, beats block, techable with same input within 8f
- Each character has a unique throw animation (a freeze or a shove into a spin)

---

## 3. Round / Match Structure

- Best of 3 rounds
- 99-second timer (favor attacker on timeout — higher health % wins)
- Round start: 1.5s neutral intro pose (character does a signature toprock idle)
- KO: slow-mo on final hit, character hits a freeze pose

---

## 4. Characters (V1 Roster)

### 4.1 VORTEX — Power / Spin specialist (bboy)
*"The floor is a planet and he orbits it."*

| Stat | Rating | Playstyle |
|------|--------|-----------|
| Speed | Slow | Big damage, space control via spin range |
| Power | High | Wins neutral trades, rewards reads |
| Flow gain | Low | Doesn't build flow fast; spends it well |

**Moves:**
| Input | Move | Type | Notes |
|-------|------|------|-------|
| L | Jab tap | Toprock | 5f startup, chains to L/M |
| M | Knee drop | Footwork | 9f, good range |
| H | Windmill sweep | Power | 14f, hits low+mid, knockdown |
| ↓↘→ + S | **Flare Launch** | Special | Horizontal spin advance, +1 flow on hit |
| ↓↙← + S | **Airflare** | Special | Invincible startup, anti-air, big recovery |
| →↓↘ + H | **Headspin** | Power special | Overhead (must block standing), 18f |
| SUPER (full meter) | **Black Hole** | Super | Full invuln, pulls opponent in, 5-hit cinematic |

### 4.2 MINX — Toprock / Rushdown specialist (bgirl)
*"She's already hit you twice while you're loading the first one."*

| Stat | Rating | Playstyle |
|------|--------|-----------|
| Speed | Fast | Flow-building rushdown, tricky angles |
| Power | Low | Wins by volume and mixups, not raw damage |
| Flow gain | High | Builds flow fast; EX moves are her damage |

**Moves:**
| Input | Move | Type | Notes |
|-------|------|------|-------|
| L | Quick tap | Toprock | 4f startup, fastest in game, chains L-L-M |
| M | Salsa step kick | Footwork | 8f, slight forward movement |
| H | Cross-step sweep | Power | 12f, knockdown, less damage than Vortex |
| ↓↘→ + S | **Thread Needle** | Special | Low-profile dash, goes under highs, +1 flow |
| ↓↙← + S | **Cartwheel** | Special | Evasive, crossup, can cancel into air attack |
| →↓↘ + H | **Chicken Wing** | Special | Mid, plus on block, her pressure tool |
| SUPER (full meter) | **Cypher Queen** | Super | Full invuln, rapid 8-hit string, ends in freeze |

---

## 5. Stage / Camera

- **Stage:** A cypher circle seen side-view with parallax (floor, wall, crowd silhouettes)
- **Camera:** Mostly static side-view, with:
  - Horizontal push-in on round start and super
  - Vertical lift on big air moves / juggles
  - Screenshake on heavy hits (proportional to damage)
  - Slow-mo (0.3x) for 8 frames on counterhit and on final KO hit
- **Dynamic zoom** is a post-V1 polish target, not blocking

---

## 6. Technical Architecture (Godot 4)

### 6.1 Scene structure
```
project.godot
scenes/
  fighter/
    Fighter.tscn          # base fighter scene (state machine, physics)
    Vortex.tscn           # extends Fighter, Vortex-specific data
    Minx.tscn             # extends Fighter, Minx-specific data
  moves/
    Move.tscn             # base move (hitbox frames, damage, properties)
    moves_data/           # Resource files (.tres) with frame data per move
  stages/
    CypherStage.tscn
  ui/
    HealthBars.tscn
    FlowMeter.tscn
    RoundIntro.tscn
scripts/
  autoload/
    GameManager.gd        # round state, scoring, match flow
    InputBuffer.gd        # global input buffering service
  fighter/
    Fighter.gd            # base: state machine, physics, health
    FighterState.gd       # idle, walk, attack, hitstun, blockstun, etc.
    Vortex.gd
    Minx.gd
  combat/
    Hitbox.gd
    Hurtbox.gd
    FrameData.gd          # Resource: startup/active/recovery, damage, etc.
    CombatResolver.gd     # hit detection, knockback, hitstop
  ai/
    FighterAI.gd          # utility-based: distance, health, flow -> action
```

### 6.2 Key systems
- **State machine** on Fighter: every action is a state; transitions are data-driven
- **Input buffer** (global, ~8f window): reads motions (↓↘→) and stores recent presses so special inputs feel responsive
- **Frame data** as Resources (.tres): all move stats (startup, active, recovery, damage, hitbox shape, flow gain) live in data, not code. This is your balance/support layer.
- **Hitstop**: on hit, freeze both fighters for N frames (more on heavier hits) — this is what makes hits feel impactful
- **Combat resolver**: checks hitbox vs hurtbox overlap each physics frame, applies FrameData

### 6.3 Data-driven balance
All numbers live in `resources/frame_data/*.tres`. Tweaking = editing a resource, not recompiling. This is critical: you'll tune for months.

---

## 7. Art Direction

- **Hand-drawn, frame-by-frame** — high-res authoring (1080p), downsample if needed
- **Silhouette first** — every move must read from its silhouette alone (breaking moves are rotational; silhouette clarity is non-negotiable)
- **Palette:** limited per-character (Vortex = cool blues/purples, Minx = warm reds/oranges), shared neutrals for UI
- **Animation priorities:**
  1. Strong key poses (freeze frames at peak of each move)
  2. Clear anticipation frames (the "wind-up" before a power move)
  3. Follow-through and overshoot (breaking momentum carries past the pose)
- **Hit feedback:** flash white on hit, squash on impact, exaggerated hit reactions

---

## 8. Deployment

- **Primary: HTML5** — Godot export, static host (GitHub Pages / Cloudflare Pages). Share a link, instant play.
- **Secondary: Desktop** — Linux/Windows/Mac export, itch.io.
- **Update cycle:** export HTML5 on each meaningful commit → auto-deploy. Players always get latest.

---

## 9. V1 Milestone Definition

**Shippable slice:** 2 characters (Vortex, Minx), full movelists (L/M/H/S + EX + Super + throw), Flow meter, blocking/parry, local PvP (2 keyboards or keyboard + gamepad), basic AI, 1 stage, HTML5-deployed.

**Not V1:** online netcode, more characters, story mode, ranked, dynamic camera zoom (polish later).

---

## 10. Development Order

1. **Scaffold** — project structure, Fighter state machine, input buffer, FrameData resources, greybox scene
2. **Feel core** — 1 move (Vortex M) with hitstop, screenshake, blockstun. Tune until crisp.
3. **Full greybox** — both characters' full movelists as colored rectangles, all systems (flow, throw, AI, rounds)
4. **Art pass** — replace greybox with hand-drawn, frame-by-frame, starting with Vortex
5. **Ship V1** — Minx art pass, stage, deploy HTML5
6. **Polish** — dynamic camera, VFX, SFX, more stages
