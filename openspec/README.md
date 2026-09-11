# Break Fight — OpenSpec

This directory contains the complete specification for **Break Fight**, a 1v1 fighting game where the battling is the breaking. Specs are written in the [OpenSpec](https://github.com/fission-ai/openspec) format.

## Structure

```
openspec/
├── openspec.yaml          # Project config
├── README.md              # This file
├── specs/                 # Live, current specifications
│   ├── game-conventions/  # Global rules that apply everywhere
│   ├── fighter-state-machine/
│   ├── input-buffer/
│   ├── combat-resolution/
│   ├── frame-data/
│   ├── flow-meter/
│   ├── hitbox-hurtbox/
│   ├── game-manager/
│   ├── ai-controller/
│   ├── character-vortex/
│   ├── character-minx/
│   ├── controls/
│   ├── stage-cypher/
│   ├── ui-hud/
│   ├── art-direction/
│   └── audio-design/
└── changes/               # In-flight and archived changes
    └── archive/           # Completed changes
```

## How to Read a Spec

Each spec is a plain Markdown file with this structure:

- **Purpose** — what the system is and why it exists
- **Requirements** — what the system SHALL do (normative)
- **Scenarios** — concrete examples in WHEN/THEN (or GIVEN/WHEN/THEN) format

Requirements use SHALL (required) or SHOULD (recommended) per RFC 2119.

## How to Propose a Change

To modify or add a system, create a change folder:

```
openspec/changes/<change-name>/
├── proposal.md    # Why and what's changing
├── specs/         # Delta specs (ADDED/MODIFIED/REMOVED requirements)
├── design.md      # Technical approach
└── tasks.md       # Implementation checklist
```

See the [OpenSpec repo](https://github.com/fission-ai/openspec) for the full workflow.

## Current Status

| System | Status | Spec |
|--------|--------|------|
| Game conventions | ✅ Specified | `specs/game-conventions/` |
| Fighter state machine | ✅ Specified | `specs/fighter-state-machine/` |
| Input buffer | ✅ Specified | `specs/input-buffer/` |
| Combat resolution | ✅ Specified | `specs/combat-resolution/` |
| Frame data | ✅ Specified | `specs/frame-data/` |
| Flow meter | ✅ Specified | `specs/flow-meter/` |
| Hitbox / Hurtbox | ✅ Specified | `specs/hitbox-hurtbox/` |
| Game manager | ✅ Specified | `specs/game-manager/` |
| AI controller | ✅ Specified | `specs/ai-controller/` |
| Character: Vortex | ✅ Specified | `specs/character-vortex/` |
| Character: Minx | ✅ Specified | `specs/character-minx/` |
| Controls | ✅ Specified | `specs/controls/` |
| Stage: Cypher | ✅ Specified | `specs/stage-cypher/` |
| UI / HUD | ✅ Specified | `specs/ui-hud/` |
| Art direction | ✅ Specified | `specs/art-direction/` |
| Audio design | ✅ Specified | `specs/audio-design/` |

## Companion Documents

- [`../docs/GAME_DESIGN_DOCUMENT.md`](../docs/GAME_DESIGN_DOCUMENT.md) — Full Game Design Document (narrative format)
- [`../DESIGN_SPEC.md`](../DESIGN_SPEC.md) — Original design overview
