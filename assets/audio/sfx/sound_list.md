# Planned sound effects

The plan for every sound effect the game needs now (the Calligrapher and the
Dancer). The sounds themselves are not made yet. Style rules come from
`docs/vfx/artist_vfx_recipe.md`, section 6: one shared style (crisp, punchy,
like an anime fighting game), each Artist's own material inside it, and
sounds of the same kind matching in length and peak moment.

## Timing by kind

The peak is the loudest moment. It lands on the visual effect's impact flash,
at about 15 % of a 0.65 s effect.

| Kind | Length | Peak | Shape |
|---|---|---|---|
| Impact, summon, card effect | 0.65 s | 0.10 s | a short gather (0–0.09 s), the hit, a tail that thins out |
| Move | 0.40 s | 0.16 s | swells in and out, with no hard hit |
| Jump | 0.65 s | 0.10 s take-off | take-off at 0.10 s, a smaller landing at 0.42 s |
| Big (Masterpiece, Ascend, Ascended reactions) | 1.5 s | 0.22 s | a longer rise, a heavier hit, a gold tail |
| Awakening sting | 6.0 s | beats below | follows the Ascension splash (recipe, section 4) |
| Interface | under 0.4 s | the first 5 ms | no lead-in |

The awakening sting has the same beats for every Artist:

| Time | Beat |
|---|---|
| 0.0–0.3 s | wipe whoosh |
| 0.3–1.2 s | the signature forms (the ensō brushed, the whirlpool rising) |
| 2.0 s | the character lands |
| 2.2 s | the eyes ignite (a "shing" and a high bell) |
| 2.6 s | the banner slams down (the shared impact, a gong, a gold chord) |
| 3.6–4.6 s | the hold, which keeps moving |
| 4.6–5.0 s | a rising whoosh into the white-gold flash |
| 5.0–6.0 s | the gold column erupts |

Loudness targets: about -16 LUFS for impacts, summons, card effects and big
sounds; about -22 LUFS for moves, tokens and interface sounds. All files are
mono, 44.1 kHz, OGG Vorbis at quality 5.

## Shared (`shared/`)

The material is neutral: punch, crack, sub-bass, glass, gold. Gold (a major
chord with a bell shimmer) is used only for Masterpiece, Ascend and winning.

| File | Plays on | Length | Peak | Sound |
|---|---|---|---|---|
| `hit_on_artist.ogg` | `ARTIST_DAMAGED` | 0.65 s | 0.10 s | suck-in, a sharp crack, a pitch-dropping body thump, a short gritty tail; the heaviest hit |
| `block_shatter.ogg` | `HIT_PREVENTED` | 0.65 s | 0.10 s | a lighter hit and glass shards scattering |
| `hit_on_empty_zone.ogg` | `HIT_ON_EMPTY_ZONE` | 0.65 s | 0.10 s | a whoosh that misses into a dull thud on wood, a little dust |
| `summon_appear.ogg` | `UNIT_SUMMONED` (generic layer under the Artist's own summon) | 0.65 s | 0.10 s | a rising shimmer, a pop, a bright arpeggio sparkle |
| `summon_vanish.ogg` | `UNIT_REMOVED` | 0.65 s | 0.10 s | a poof with a falling tone |
| `masterpiece_progressed.ogg` | `MASTERPIECE_CARD_PLACED` | 1.5 s | 0.22 s | a card slap, a gold chord, sparkle |
| `masterpiece_returned.ogg` | `MASTERPIECE_CARD_RETURNED` | 0.65 s | 0.10 s | a falling card slap, a soft minor chord |
| `masterpiece_slots_swapped.ogg` | `MASTERPIECE_SLOTS_SWAPPED` | 0.40 s | 0.16 s | two card slides crossing |
| `ascend.ogg` | `ARTIST_ASCENDED` (on the table, after the splash) | 1.5 s | 0.22 s | a riser into the heaviest hit, a gong, a gold chord, sparkle |
| `descend.ogg` | `ARTIST_DESCENDED` | 0.9 s | 0.10 s | a falling whoosh, a low thump, a fading bell |
| `card_played.ogg` | `CARD_PLAYED_TO_CHAIN` | 0.35 s | 0.08 s | a card swished and slapped onto the table |
| `check_your_controller.ogg` | the "check your controller" banner | 0.8 s | 0.0 s | a bright two-note chime that rises a fifth |
| `turn_start.ogg` | `TURN_STARTED` | 1.0 s | 0.0 s | a taiko-like drum and a two-chord brass stab |
| `game_won.ogg` | `GAME_ENDED` (for the winner, on the table) | 2.6 s | 0.45 s | three rising stabs into a gold chord |
| `game_lost.ogg` | `GAME_ENDED` (for the loser, on the phone) | 2.0 s | 0.0 s | a low thump and three falling minor chords |

## Interface (`interface/`)

| File | Plays on | Length | Sound |
|---|---|---|---|
| `select.ogg` | moving the focus on the phone or the table menus | 0.08 s | a tiny high tick |
| `confirm.ogg` | confirming a choice | 0.25 s | two notes rising |
| `back.ogg` | cancelling, going back | 0.25 s | two notes falling |
| `error.ogg` | an illegal choice | 0.3 s | a short double buzz |
| `player_joined.ogg` | a phone joins the lobby | 0.6 s | a three-note rising chime |
| `card_drawn.ogg` | `CARD_DRAWN` | 0.3 s | a card slid off the deck |
| `card_discarded.ogg` | `CARD_DISCARDED` | 0.35 s | a card tossed down |
| `draw_failed_hand_full.ogg` | `DRAW_FAILED_HAND_FULL` | 0.3 s | a short slide cut off by the buzz |
| `priority_passed.ogg` | `PRIORITY_PASSED` | 0.25 s | a soft whoosh and tick |
| `chain_resolution_started.ogg` | `CHAIN_RESOLUTION_STARTED` | 0.6 s | a rising metallic "shing" |
| `unit_exhausted.ogg` | `UNIT_EXHAUSTED` | 0.35 s | a card turned sideways and set down |
| `unit_refreshed.ogg` | `UNIT_REFRESHED` | 0.45 s | a card turned upright, a bright three-note sparkle |
| `unit_move_failed.ogg` | `UNIT_MOVE_FAILED` | 0.3 s | a dull bonk |

`MATCH_STARTED` can use `turn_start.ogg` or the theme's first bar.
`FIRST_PLAYER_CHOSEN` can use `confirm.ogg`. `PHASE_CHANGED`,
`TURN_ENDING`, `CHAIN_SLOT_RESOLVED`, `CHAIN_CLEARED` and `DRAW_REPLACED`
stay silent: they are bookkeeping, or another sound already covers them.

## The Calligrapher (`calligrapher/`)

Her material: brush swishes with bristle grain, paper, wooden seal knocks,
wet ink splats. Her hit signature is the seal stamp, a hard wooden knock.

| File | Plays on | Kind | Sound |
|---|---|---|---|
| `step.ogg` | `UNIT_MOVED` / `UNITS_SWAPPED` for the Calligrapher or a Sealbrush Spirit; Sealbrush Spirit A ("I move 1 space", `sealbrush_spirit_move`) | move | a brush dragged across paper, ending in a light tap |
| `ink_placed.ogg` | `TOKENS_ADDED` (Ink) | move-loud, 0.4 s | a flick and a wet splat |
| `ink_removed.ogg` | `TOKENS_REMOVED` (Ink) | 0.35 s | the brush lifted, a small suck |
| `brush_stroke.ogg` | Flowing Ink (`flowing_ink`), Closing Ink (`closing_ink`) | card effect | the brush loaded, one confident stroke with a dry streaky tail |
| `seal_knock.ogg` | Aligning Ink (`aligning_ink`) | card effect | a short stroke sealed with a hard wooden stamp and a smaller echo knock |
| `ink_every_unit.ogg` | The Calligrapher A ("I Ink every single Artist and Summon", `ink_every_unit`) | card effect, 0.7 s | a wide sweep and a rapid run of splats over the board |
| `summon_spirit.ogg` | The Calligrapher B, Summoning Ink (`progress_and_summon_spirit`, `summoning_ink`); her `UNIT_SUMMONED` | summon | a brush flourish, a seal stamp, a paper unfurl, a soft three-note bell |
| `spirit_strike.ogg` | Sealbrush Spirit B ("deal 1 damage to the target zone", `sealbrush_spirit_strike`) | impact | a brush slash, a heavy seal stamp, an ink spray |
| `detonate_inked_spirits.ogg` | The Calligrapher Ascended's reaction (`detonate_inked_spirits`) | big | three seal blasts in a chain, then a low ink boom |
| `sheathing_respite.ogg` | Sheathing Respite (`sheathing_respite`) | card effect | a blade sliding home, the guard's click, two cards drawn |
| `awakening.ogg` | the Ascension splash | awakening | the wipe; the ensō brushed in one long stroke; a seal stamp landing; the banner; the gold column with a final stamp |

## The Dancer (`dancer/`)

His material: water splashes, flowing whooshes, glassy chimes (the Scales),
fish tail flicks. His hit signature is a splash crown.

| File | Plays on | Kind | Sound |
|---|---|---|---|
| `step.ogg` | `UNIT_MOVED` / `UNITS_SWAPPED` for the Dancer or a Dancing Fish | move | a gliding water whoosh with a few bubbles and a lap |
| `water_jump.ogg` | The Dancer A and B (`double_jump`, `progress_and_jump`): one per Jump | jump | a whoosh up, a take-off splash, a landing splash |
| `scale_placed.ogg` | `TOKENS_ADDED` (Scale) | 0.3 s | a single glassy tink with a drip |
| `scales_burst.ogg` | three Scales burst in a zone (`TOKENS_REMOVED` from his passive) | impact | three rising tinks into a splash |
| `pivoting_step.ogg` | Pivoting Step (`pivoting_step`); once per swap | card effect | two swirls crossing, a chime as they pass |
| `diving_step.ogg` | Diving Step (`diving_step`) | card effect | a plunge, a rush underwater, a small surfacing splash |
| `calling_step.ogg` | Calling Step (`calling_step`) | card effect, jump | a beckoning two-note chime, the pull, a splash, a landing |
| `converging_step.ogg` | Converging Step (`converging_step`) | card effect | Scale tinks swept together into a splash and a fish flick |
| `summon_fish.ogg` | his `UNIT_SUMMONED` (a Dancing Fish) | summon | a splash, a tail flick, a rising chime |
| `fish_jump.ogg` | Dancing Fish ("I Jump once", `dancing_fish_golden` / `_magenta` / `_cyan`) | jump | a tail flick take-off, a whoosh, a landing splash |
| `fish_strike.ogg` | Dancing Fish spends Frenzy ("deal 1 damage to an adjacent zone") | impact | a tail slap on the shared punch, a splash crown |
| `frenzy.ogg` | The Dancer Ascended (`dancer_ascended`): three Frenzy tokens, then Descend | big | a surge into three splashes with rising crimson chimes |
| `awakening.ogg` | the Ascension splash | awakening | the wipe; the whirlpool swirling up with bubbles; a splash landing; the banner; the gold column erupting in spray |

## Combining sounds

- A card effect plays its own sound at the visual's start. The engine events
  it causes (moves, hits, tokens) then play their own sounds at their own
  visual moments. Where a card effect already contains that motion (for
  example `water_jump.ogg` inside The Dancer A), the matching `step.ogg` is
  not played as well.
- On a hit, the Artist's signature (`spirit_strike.ogg`, `fish_strike.ogg`)
  plays at the moment of the strike, and `hit_on_artist.ogg`,
  `block_shatter.ogg` or `hit_on_empty_zone.ogg` plays at the impact.
