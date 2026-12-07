# Music

One battle theme per Artist (see `docs/vfx/artist_vfx_recipe.md`, section 5).
Each file is an intro played once, then a body that repeats forever: set the
imported OGG's `loop` on and its `loop_offset` to the time below, so after
the first play-through it jumps back to the start of the body, not to 0.
Both are set in the `.ogg.import` files, and each theme is the
`theme_music` of its Artist's `data/artists/<artist>/visuals/visuals.tres`.

| File | Length | Loop offset (seconds) | Loop body |
|---|---|---|---|
| `calligrapher_theme.ogg` | 71.654 s | 11.64966 | 60.004 s (40 bars at 160 BPM) |
| `dancer_theme.ogg` | 80.804 s | 8.80431 | 72.000 s (48 bars at 160 BPM) |

Both are OGG Vorbis, stereo, 44.1 kHz, made with Google Gemini's Create music
tool and looped with the scripts kept in the maintainer's references
(`ReACT VFX references/music/`: `find_loop.py`, `refine.py`, `make_loop.py`).
The last 80 ms before each file's end are blended into the audio just before
the loop offset, so the jump is seamless.
