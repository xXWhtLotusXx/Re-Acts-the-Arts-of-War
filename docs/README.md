# Re;ACT – The Arts of War: Design Reference

This is the source material for the licensed digital adaptation of Brother Ming Games' board game. The Godot importer skips this folder because it contains a `.gdignore` file.

- [`rules/core-rules.md`](rules/core-rules.md): the complete core rules from the official rulebook, plus open questions for the digital version.
- [`rules/rulings.md`](rules/rulings.md): answers to those open questions and other rulings, each citing a designer, the official video, BoardGameGeek or the official Discord.
- [`artists/`](artists/): a verbatim transcription of every card for all 11 Artists in the Tabletop Simulator mod (Steam Workshop 2875236678). Each file covers the passive and setup, the Ability card's Normal and Ascended sides, other Ability cards, the Action deck with copy counts, the Masterpiece order, tokens and tiles, playstyle and FAQ text, and an Uncertainties section.

## Roster

Difficulty and complexity ratings come from the Tabletop Simulator mod's bag descriptions. No card prints them.

| Artist | Difficulty | Complexity | Deck? | Core mechanic |
|---|---|---|---|---|
| [Painter](artists/Painter.md) | 1 | 2 | No: 8 dice (Sword/Bow/Shield faces); drawing gains a die instead | Holy Shield block token; 3 Armament summons; Ascends **permanently** into Gabriel, who has his own Artist card |
| [Dancer](artists/Dancer.md) | 2 | 1 | Yes | Leaves Scale tokens when moving; Frenzy tokens; Jump; Dancing Fish summons |
| [Storyteller](artists/Storyteller.md) | 2 | 3 | Yes | Wonderland zone tiles; Chapter cards that flip in sequence; can swap Masterpiece cards |
| [Songstress](artists/Songstress.md) | 2 | 3 | Yes | Songs that resolve on SING!; Jailbird tiles; Shadow summon. *hololive collab character (© COVER); Brother Ming Games approved her use* |
| [Tagger](artists/Tagger.md) | 3 | 1 | Yes | Power, Healing and Journey Mural zone tiles; damage only through the Power Mural; built-in dodge |
| [DJ](artists/DJ.md) | 3 | 1 | Yes | Left and Right Speaker summons; Beat discs with segment counts and On Start / On End effects |
| [Animator](artists/Animator.md) | 3 | 2 | No: 9 Frame tokens (Running ×5, Punching ×3, Throwing ×1) laid out as an animation track | 12-FPS Chan, 24-FPS Kun and 60-FPS Sama summons |
| [Tattooist](artists/Tattooist.md) | 3 | 3 | Yes | Can't take damage herself; win by destroying her 3 Bunnies; Velocity, Menace and Intensity Tattoos |
| [Sculptor](artists/Sculptor.md) | 3 | 4 | Yes | Claybud tiles; 3 Giant Buddy cards; Block tokens |
| [Calligrapher](artists/Calligrapher.md) | 4 | 3 | Yes | 20 Ink tokens; 4 Sealbrush Spirit summons; forced movement |
| [Fortune Teller](artists/Fortune_Teller.md) | 5 | 3 | Yes | 4 Tarot cards (Cup, Pentacle, Sword, Wand) that are upright or reversed; Fortune Manipulation reactions |

All 30-card decks contain 4 distinct cards, usually split 8/8/8/6. The DJ's deck is 9/8/7/6.

## Known Data Issues and Open Questions
- **Masterpiece order** was inferred from the cards' art and frame corners, since no card prints a number. The order is high-confidence for all 11 Artists, but it's still worth confirming with the publisher. Calligrapher: the order is fixed, but which card gets placed first isn't printed.
- **Count mismatches between printed text and the mod:**
  - Dancer: the passive says 25 Scale tokens; the components list says 30.
  - Songstress: the sheet says 20 Jailbird tiles; the mod has 18.
  - Calligrapher: Sheathing Respite's cost says "from 1 zone"; the reference card says "from a unit".
- **Unprinted values:** Bunny HP (Tattooist); the costs on the Animator's "Back to the Drawing Board" bars, which are blank.
- **Possible typos:** Sculptor's Ability card reaction wording is flagged in that file.
- **The Tabletop Simulator mod may be newer or older than the retail print run.** Ask the publisher for their official card list (spreadsheet or print files) as the authoritative source.

## Development
- Coding rules, project layout and how to test are in the repository's [`CLAUDE.md`](../CLAUDE.md).
- Run the full test suite: `powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1` (exit code 0 means everything passed).
- Engine: Godot 4.7.2, standard (non-.NET) build. Tests use the vendored GUT 9.7.1 in `addons/gut/`.
