# Re;ACT – The Arts of War: Core Rules Reference

Sources: the official rulebook (Tabletopia PDF, extracted in full), the Tabletop Simulator mod (Steam Workshop 2875236678), and publisher balance updates on BackerKit (Dec 2022–Apr 2023).
Per-Artist rules are in [`../artists/`](../artists/).

## Overview
- 2 players, 1v1. Each player picks a different **Artist**.
- **Win:** deal your 3rd damage to the enemy Artist. The game ends immediately.
- **Lose:** you must draw while your deck is empty. Artists without a deck ignore this rule.
- **Tie:** both Artists take their final damage while a single effect resolves. Damage from one effect is simultaneous, and there are no tiebreakers.

## Components
| Component | Details |
|---|---|
| Field Board | 30 zones, **5 wide × 6 deep**. Each player owns a 5×3 half. Each player's starting zone (★) is in the middle column of their own back row. *(Confirmed from the TTS playmat and its snap grid.)* |
| React Chain Board | 5 slots. Slot 1 is blue (Intention), slots 2–5 are red (Reactions). |
| React Chain tokens | 5 arrow tokens. They mark a **target zone** (placed on the zone) or a **direction** (rotated to point). |
| Masterpiece Board | 5 slots, **shared** by both players. |
| Per Artist | Reference sheet (passive + SETUP), playstyle card, opponent reference card, Artist Ability Card (two-sided: Normal / Ascended), 3 Masterpiece cards, unit tile. Optional: 30-card Action deck, extra Ability Cards, Summons, tokens, zone tiles, dice. |

## Cards
- **Action cards** have their name on the left. They're drawn into a hidden hand, and after resolving they go to the owner's face-up discard pile. Either player may look through any discard pile at any time.
- **Ability cards** have their name on the right. They sit face up and are never discarded: after resolving they return to their owner and can be reused whenever the cost can be paid. Most Ability cards belong to one unit and cost "Exhaust me", which makes them effectively once per turn.
- Every effect is an **Intention** (blue) or a **Reaction** (orange). A card may have several effects; the player declares which one they're playing.
- The **cost** is the white text in the coloured bar. It must be paid immediately when the card is played, and a card whose cost can't be paid can't be played. A card with no cost can always be played.
- Common costs:
  - **Target a zone:** place the chain token on that zone.
  - **Choose a direction:** rotate the chain token to point that way.
  - **Exhaust <unit>:** rotate the unit 90°. An already exhausted unit can't be exhausted.
- `(X/30)` on a card is its number of copies in the 30-card deck.

## Setup
1. Each player picks an Artist and places their reference sheet in front of them.
2. Field Board goes in the centre, with the React Chain and Masterpiece boards on either side.
3. Place the 5 chain tokens on the chain board in order.
4. Set each Artist's 3 Masterpiece cards beside the Masterpiece board.
5. Put each Artist's unit on their ★ zone.
6. Place Artist-specific components and follow the SETUP text on the reference sheet.
7. Shuffle the 30-card deck and draw 4. Skip this if the Artist has no deck.
8. The first Turn Player is "whoever most recently created art". A digital version needs a coin flip or a choice.
9. *Suggested first game:* Calligrapher vs Dancer, each starting with one copy of each of their 4 unique Action cards.

## Turn Structure
Start-of-turn effects resolve before phase 1, the Turn Player's first.

1. **Masterpiece Phase:** the Turn Player progresses their Masterpiece once. The player who goes first skips this on their first turn.
2. **Draw Phase:** **both** players draw 1, including on turn 1. If draw order matters, the Turn Player draws first.
   - Hand limit is 6 Action cards. A draw at 6 simply fails.
   - Drawing from an empty deck is an immediate loss.
3. **Main Phase:** the Turn Player may start React Chains with Intentions, again and again. The phase ends when the Turn Player declines to play another Intention.
4. **End Phase:** refresh **all** exhausted units for both players. End-of-turn effects resolve, the Turn Player's first. The other player becomes the Turn Player.

## The React Chain
- A chain always starts with an **Intention** in slot 1. Only the Turn Player can play one, and only while the chain is empty.
- After each card, the other player may play a **Reaction** into the next slot (2→5) or pass. Players alternate priority.
- Reactions can't be played as Intentions, and Intentions can't be played as Reactions. (Some Artists, such as the Fortune Teller, break this rule through their own card text.)
- The chain **resolves** when both players pass back to back, or when it reaches **5 cards**.
- Resolution goes from slot **5 down to slot 1** (last in, first out). No new cards can be played during resolution.
- **Passives interrupt:** a triggered passive resolves immediately, then the chain continues. Examples: a unit entering a Tagger zone tile, or the Dancer's 3rd Scale landing in a zone.
- Targets can move away before their effect resolves. The effect then fails against them.
- Players commonly react to their **own** cards to build combos.

## Resolving Effects
- Effects resolve exactly as written, top to bottom. "Choose X" options still resolve in the order they're printed.
- Any part that can't resolve is skipped and the rest still resolves. A card can be played even if all of it would fail.
- Effects are mandatory unless the text says "may" or "up to".
- You may deliberately make an effect fail by declaring an invalid choice, such as moving into a blocked zone or summoning into an occupied one.

## Masterpiece (Super Meter)
- Each Artist has 3 MP cards that join into one mural in a fixed order.
- Each progress step does one of the following:
  - **Empty slot available:** place one of your MP cards into an empty slot.
  - **No empty slots:** you may replace an opponent's MP card with one of yours.
  - **All 3 of yours already placed:** you may swap any 2 slots (two cards, or a card and an empty slot).
- **Complete** means all 3 of your cards are in the zone, adjacent and in the correct order. When that happens, remove your MP cards and **Ascend** by flipping your Artist Ability Card.
- Using the Ascended super move **Descends** you. While Ascended you can keep progressing, and a Masterpiece completed while Ascended stays on the board. Once you Descend, a completed Masterpiece lets you Ascend again.
- The Artist Ability card has at least 2 abilities. One of them progresses your Masterpiece faster.
- *Open question:* the rulebook doesn't say where a replaced opponent MP card goes. Presumably it returns to its owner's supply.

## Damage
- **Artist:** each damage flips one MP card to its grey side. This only tracks damage. At 3 damage you lose.
- **Summon:** any damage removes it. It returns to its owner's pool and can be summoned again.
- **Zone damage:** effects may damage zones. A **Block token** in a zone cancels that damage and is removed. Block tokens otherwise leave at the end of the turn, don't follow units, and behave per Artist.

## Board and Movement
- Movement and adjacency are **orthogonal only**. "Adjacent" means the 4 orthogonally touching zones.
- One unit (Artist or Summon) per zone. Tokens and tiles don't occupy a zone. Several tokens may share a zone unless their text says otherwise.
- Moving off the board or into an occupied zone fails.
- **Jump:** move in a direction to the first empty zone, skipping occupied zones. If the next zone is already empty, this is a normal move. If every zone to the edge is occupied, the jump fails.
- **Swap:** two units trade zones. Tokens attached to a unit (such as Ink) go with it. A swap counts as **entering** the new zone. A swap that would put a unit off the board fails.
- **Summoning:** place a Summon refreshed into an unoccupied zone. It can be exhausted the same turn. Summoning is **not** entering a zone. It fails if the zone is occupied or none are available.
- **Exhaust/Refresh:** a 90° rotation. Being exhausted does **not** stop a unit from moving or its owner from playing cards. Exhausting an exhausted unit, or refreshing a refreshed one, fails.
- **Tokens:** limited by how many you own. Placing one when you have none left fails, and a removed token returns to your pool.
- **Zone tiles:** at most 1 per zone. Moving or placing a tile onto a zone that already has one fails. Tiles don't occupy the zone, and units entering one trigger it.

## Ambiguities to Decide for the Digital Version
1. Once a player passes, may they react again after the opponent reacts? Strict alternation suggests yes, as long as the chain isn't closed by two passes in a row.
2. Where does a replaced Masterpiece card go? Presumably back to its owner.
3. Is the discard pile ever reshuffled? The rules don't say so, so no: deck-out is a real loss condition.
4. Does the game end in the middle of a chain when 3rd damage lands? The rules say "immediately", so yes.
5. Exactly when does "end of the turn" remove a Block token: before or after End Phase refresh?
