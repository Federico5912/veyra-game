# VEYRA: The Game

A narrative-driven game about understanding complex political and economic systems through investigation, dialogue, and decision-making.

## Status

🔨 **Phase 1: Core Systems Development**

- [x] Project structure
- [x] Game state architecture
- [x] Dialogue system
- [x] Notebook system
- [x] Relationship tracking
- [x] Consequence system
- [ ] First playable (hours 0-2)
- [ ] Narrative integration
- [ ] UI implementation

## Core Concept

The player arrives in **Veyra**, a city in crisis, as a newly hired inspection auxiliary. Over 25 hours, they learn to think systematically by:

1. **Hours 0-1:** Observing data (medición, incertidumbre, hipótesis)
2. **Hours 1-3:** Interpreting information (encuadre, fuentes, inferencia)
3. **Hours 3-11:** Understanding multiple perspectives (Tomás, Elia, Adrián, Mara)
4. **Hours 11-25:** Discovering that rationality doesn't guarantee solutions

## Project Structure

- `src/core/` — Core game systems
- `src/systems/` — Game mechanics (dialogue, notebook, etc.)
- `data/` — Game content (dialogue, facts, characters)
- `scenes/` — Godot scenes
- `tests/` — Unit tests

## Getting Started

See [SETUP.md](SETUP.md) for installation instructions.

## Development

Developed with Godot 4.2 + GDScript.

### Key Systems

- **GameState:** Tracks player knowledge, relationships, decisions
- **DialogueSystem:** Manages branching conversations
- **NotebookSystem:** Records observations and hypotheses
- **RelationshipSystem:** Tracks trust and information flow
- **ConsequenceSystem:** Triggers delayed events based on decisions

## Architecture

All systems are decoupled and communicate via signals. Game state is persistent and can be saved/loaded.

See `src/core/game_state.gd` for the data model.
