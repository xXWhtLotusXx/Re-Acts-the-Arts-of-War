# Re;ACT – The Arts of War (Godot 4.7, typed GDScript)

A licensed digital version of Brother Ming Games' Re;ACT. A shared 3D table runs on a computer or TV, and each player plays from an Android phone app that joins the table by QR code or 4-digit code. There is also a computer opponent. The full plan and its decisions live outside the repository, in the campaign plan the maintainer keeps.

## Code style
- **Typed GDScript everywhere.** Every variable, parameter and return has a type. Untyped declarations are compile errors in project code (add-ons are excluded).
- **No abbreviations.** Spell every word out: `operation`, not `op`; `next_step_index`, not `pc`; Masterpiece, not MP; random number generator, not RNG; computer opponent, not AI; interface, not UI. The only exception is `id`, along with Godot's own built-in names.
- **One class per file.** `class_name` goes on every reusable script. Files are `snake_case.gd`, classes `PascalCase`, constants `UPPER_SNAKE_CASE`.
- **Enums, never strings, for discriminators** (phase, effect type, direction, question kind).
- **Program to interfaces.**
  - Every behaviour sits behind an `@abstract` class whose methods are all abstract.
  - Consumers know only the interface types.
  - Concrete classes are created (`.new()`) only in a composition root (`table/table_composition_root.gd`, `phone/phone_composition_root.gd`, a tool's entry script) or in tests. Anything needed per use comes from an injected factory.
  - No autoload singletons. No static functions that carry behaviour.
    - The one exception is `_mcp_game_helper` in `project.godot`. The Godot AI editor add-on (a development tool, committed in `addons/godot_ai/` at a pinned version so every clone can resolve this autoload) re-adds it on every editor start, so it can screenshot and drive the running game. Its export plugin strips the autoload from every exported build. Telemetry stays off through `GODOT_AI_DISABLE_TELEMETRY=true`.
- **Pure rules.** The rules engine takes the old state and returns a new one; it never changes its input. Plain data (state, commands, events) stays as simple value classes.
- **`engine/` is pure and deterministic.**
  - `RefCounted` only: no `Node`, no scene tree, no `await`.
  - No global random functions (`randi`, `randf`, `shuffle`, `pick_random`…). Use the game's `SeededRandomNumberGenerator`.
  - No time functions, and no floats in state.
- **Everything lives where it makes the most sense.** Static content is typed `.tres` Resources (cards, Artist sheets, visuals). Behaviour is GDScript classes; a card's effect is a behaviour Resource embedded in its card. No JSON or other ad-hoc data files.
- **Comments are for what the code can't say:** a non-obvious reason, a trap, a ruling source. Never restate the code.
- **Stubs come first.** A new feature opens with a stub commit. Every stub body is numbered plain-English steps of how it will work, followed by `assert(false, "not implemented: step X")`. Every test stub has a requirement comment, a given/when/then story, and `fail_test("not implemented: step X")`.

## Rules source of truth
- `docs/rules/core-rules.md`: the official rules.
- `docs/rules/rulings.md`: designer and community rulings, each with its source.
- `docs/artists/*.md`: verbatim transcriptions of every card.
- When a rule is unclear, research it (rulebook, official how-to-play video, BoardGameGeek rules forum, the Brother Ming Games Discord) before asking, and add the ruling with its source to `rulings.md`.

## Tests
- **Run:** `powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1`. Exit code 0 means everything passed.
- **What the runner checks:** it imports the project, runs GUT headless, and fails on any failed, pending, assertion-free or skipped test, on any script or engine error in the logs, and on orphans.
- **Engine behaviour** is tested in `tests/engine/` with effects built inside each test. Engine tests never load card data.
- **Card behaviour** is tested separately in `tests/cards/<artist>/`. Each test quotes the card's printed text and includes a case where the card should *not* do something.
- **Test style:** a requirement comment and a given/when/then story. Assertion messages say what *should* happen. No mocks: use the real engine and real connections.
- **When adding a guard,** break-check it once: plant a violation from a scratch backup, watch the guard fail, then restore.
