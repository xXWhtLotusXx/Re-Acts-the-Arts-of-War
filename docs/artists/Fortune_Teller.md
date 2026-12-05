# Fortune_teller (The Fortune Teller)

Source folder: `cards/Fortune_teller/` (25 images viewed: 4 action cards, 12 other card fronts incl. 4 tarot, 8 card backs, 1 Custom_Token).

Icon legend used below: [zone icon] = small square with filled center; [direction icon] = outlined four-point star/diamond with 4 arrow tips; [adjacent icon] = plus/cross made of 4 small filled squares.

## Overview

TTS bag description (from mod tree, not a card): "Difficulty 5/5 | Complexity 3/5 | Motivations ???".

### Playstyle card (card_15314, front)
Components List:
- 30 Action Cards
- 2 Ability Cards
- 3 Masterpiece Cards
- 1 Character Sheet
- 4 Tarot Cards
- 1 Character Tile
- 1 Acrylic Standee (Deluxe Upgrade)

**PLAYSTYLE**
Predicting the future is often a fool's errand, but discerning a person's intentions can be as straightforward as understanding their true nature. As for me, why concern oneself with predicting the future when you can elegantly shape it according to your own will?

### FAQ & TIPS (cardBACK_15314)
You can only play **Intention** cards face down with Fortune Teller's passive, but her **A Intention** can potentially place a **Reaction** card as well.
You recover a tarot card only when you resolve an **Intention**, not a **Reaction**, in the 4th react chain slot. This means **"Bottomless Cup of Fate"** does not recover a tarot card, but the **Intention** that replaces it will.
**"Bottomless Cup of Fate"** discards itself from the react chain to replace it with another action card from your hand. This enables you to use any of your **Intention** cards as a **Reaction**.
**"Fortune Manipulation"** is flexible but relies on your upright tarot cards. Utilize it to push the react chain up, enabling you to trigger your face down cards in the 4th slot.
Once face down cards finish being revealed on the react chain, your opponent always gets the opportunity to react. This is your main vulnerability, but it is entirely eliminated once you've ascended.

## Passive & Setup (reference sheet — card_15208, square)

Title: **The Fortune Teller** (blue four-point-star icon)

**SET UP**
Set the Cup tarot card in the **Upright** position.
Set the remaining 3 tarot cards in the **Reversed** position.

**PASSIVE**
I have 4 **Tarot Cards**. Each card can either be **Upright** or **Reversed**. **Upright** cards can be **Reversed** as a cost for some of my abilities.
On my turn, when I play an **Intention** card from my hand, I may choose to play it face down in the 3rd or 4th slot on the **React Chain** instead of playing it normally (the slot must be empty).
Whenever I play a card face down to the **React Chain**, I target a zone [zone icon] and choose a direction [direction icon] as its cost (regardless of what the card's actual costs are).
**Reactions** cannot be played in response to me playing a card face down, and I can look at my face down cards at any time.
Whenever I resolve an **Intention** card in the 4th slot of the **React Chain**, I get to turn an **Reversed** Tarot Card back to its **Upright** position.
When all the slots on the **React Chain** before a face down card is filled, immediately flip the face down card face up. After a face down card is revealed (and there is not another face down card to reveal immediately after), the opportunity to play **Reactions** is always then passed to my opponent.

Back (cardBACK_15208): generic back — Fortune Teller key art (torii gate) with "Re;Act THE ARTS OF WAR" logo.

## Artist Ability Card (normal side) — card_19600

Title: **The Fortune Teller** (blue top-hat icon)

- **INTENTION** — cost bar: "EXHAUST ME" — label **A**
  Look at the top card of my deck, then play it face down in the **React Chain's** 3rd or 4th slot or discard it.
  As its cost, target a zone [zone icon] and choose a direction [direction icon].
- **INTENTION** — cost bar: "EXHAUST ME" — label **B**
  Progress my **Masterpiece**.
  Return all of my face down cards on the **React Chain** back to your hand.
  Discard down to 6 cards in your hand.

## Ascended side — cardBACK_19600

Title: **The Fortune Teller Ascended** (yellow/orange top-hat icon)

- **INTENTION** — cost bar: "EXHAUST ME" (no A/B label)
  Look at the top card of my deck, then play it face down in the **React Chain's** 3rd or 4th slot or discard it.
  As its cost, target a zone [zone icon] and choose a direction [direction icon].
- **REACTION** — cost bar: "EXHAUST ME / THIS CAN BE A 6TH REACTION"
  Re-choose the target zones [zone icon] and/or choosen directions [direction icon] for ALL reaction chain tokens that have them, then **Descend** me.
  (sic: "choosen" as printed)

## Other Ability Cards (extras, tarot)

### Fortune Manipulation — card_19601 (orange four-point-star icon)
- **REACTION** — cost bar: "REVERSE AN UPRIGHT SWORD / TARGET ANY 1 ZONE [zone icon]" — label **A**
  If I am in or adjacent [adjacent icon] to the target zone [zone icon], deal 1 damage to it.
- **REACTION** — cost bar: "REVERSE AN UPRIGHT WAND / CHOOSE A DIRECTION [direction icon]" — label **B**
  I move 1 space in the chosen direction [direction icon].
- **REACTION** — cost bar: "REVERSE AN UPRIGHT PENTACLE" — label **C**
  I draw 1 card.
- **REACTION** — cost bar: "REVERSE AN UPRIGHT CUP" — label **D**
  Turn any **reversed tarot card** that is not **THE CUP** upright.

Back (cardBACK_19601): art back (sword, golden snake, wand, cup, Fortune Teller reaching up) with "Re;Act THE ARTS OF WAR" logo, no text.

### Tarot Cards (4) — card_13000..13003
Tall narrow cards, art only, **no printed text** on any of them. No separate back images were in the folder (Upright/Reversed is presumably the card's physical orientation — rotated 180°; not printed).
| Id | Suit (identified from art) | Art description |
|---|---|---|
| card_13000 | **Cup** | Golden chalice with a dark starry pillar/ribbon pouring into it, red liquid, branches above, starry red pool below |
| card_13001 | **Pentacle** | Golden five-point star/pentacle shape with a pale yellow coiled snake over dark mountains, red river ribbons |
| card_13002 | **Sword** | Golden blade with a snake coiled around the hilt, red ribbon arc, stylised grey wave pattern below |
| card_13003 | **Wand** | Black snake coiled around a gold-tipped wand/staff on a branch with red plum blossoms, dark hill with gold asanoha pattern |
Suit identification is inferred from art matched against the action card art (Pentacle's Wavering = golden snake/star; Wand's Uncertainty = black snake staff; Sword's Resolution = golden snake sword; Bottomless Cup = chalice). Confidence: high.

Note: "2 Ability Cards" in the components list = The Fortune Teller + Fortune Manipulation.

## Action Deck (30 cards)

All Action cards: art credit "ART BY LOXTIX" (except #04, see below).

| # | Name | Copies | Icon | Effects (type, cost, text) | Footer |
|---|---|---|---|---|---|
| 19604 | **Pentacle's Wavering** | 6 | blue four-point star (Intention card) | **INTENTION** — "TARGET ANY 1 ZONE [zone icon]": Swap 2 **Units** that are in or adjacent to the target zone [zone icon]. If this is 4th on the **React Chain**: Swap any 2 **Units** that are outside of the target zone [zone icon] instead. | FORTUNE #01 (6/30) — ART BY LOXTIX |
| 19605 | **Wand's Uncertainty** | 8 | blue four-point star | **INTENTION** — "CHOOSE A DIRECTION [direction icon]": I move 1 space in the chosen direction [direction icon]. If this is 4th on the **React Chain**: Move any 1 **Unit** up to 2 spaces in the chosen direction [direction icon] instead. | FORTUNE #02 (8/30) — ART BY LOXTIX |
| 19606 | **Sword's Resolution** | 8 | blue four-point star | **INTENTION** — "TARGET ANY 1 ZONE [zone icon]": If I am in or adjacent [adjacent icon] to the target zone [zone icon], deal 1 damage to it. If this is 4th on the **React Chain**: Deal 1 damage to the target zone [zone icon] regardless of my location instead. | FORTUNE #03 (8/30) — ART BY LOXTIX |
| 19607 | **Bottomless Cup of Fate** | 8 | orange circular-arrows (refresh) icon (Reaction card) | **REACTION** — "CHOOSE A DIRECTION [direction icon] / TARGET ANY 1 ZONE [zone icon]": Turn **THE CUP** tarot card upright. Discard this card from the **React Chain** and replace it with an **Intention** from your hand. Resolve the new card with this card's target zone [zone icon] and chosen direction [direction icon]. | FORTUNE #04 (8/30) — no art credit printed |

Total: 6 + 8 + 8 + 8 = 30.

## Masterpiece Cards (names, order)

Three MP cards, art only, no names/numbers/text. Backs are the grayscale damage side (same art in grayscale).

| Card | Art | Border marks |
|---|---|---|
| card_19608 | Fortune Teller lying/falling diagonally, white sleeve extending off right edge, red slash ribbon, dark background | Gold frame corner ornaments on the **LEFT** (top-left & bottom-left), left vertical line segments; top/bottom double lines continue off right edge |
| card_19609 | White sleeve tip holding a small golden cup (continues from 19608), golden snake loops, golden sword blade and black-snake wand on a big orange pentacle star | Only top/bottom gold double lines, **no side borders** |
| card_19610 | Golden snake coils, golden sword hilt with snake (blade continues from 19609's right edge), red slash, pentacle background | Gold frame corner ornaments on the **RIGHT** (top-right & bottom-right), right vertical line segments |

**Inferred order (left → right): 19608 → 19609 → 19610.** Confidence: high — split gold frame (left corners / none / right corners) and continuous art (the sleeve from 19608 runs into 19609; the sword blade and snake on 19609's right edge continue into 19610).

## Summons / Tokens / Tiles

- No summons.
- Custom_Token_F203C08A: 1 blank dark-gray rounded pill/oval token, no text or symbol (generic shared token present in every artist's bag; purpose not printed — likely the unit/standee marker).
- No character tile image was present in this folder (components list mentions 1 Character Tile).

## Opponent reference card

### FORTUNE TELLER REFERENCE (card_15315, front)
◊ **[Passive]**: Fortune Teller can play her cards face down on the 3rd or 4th react chain slots. These flip over the moment the chain reaches that slot as if they were just played.
◊ **Fortune Teller [Intent A]**: Look and place the top card of her deck face down.
◊ **Fortune Teller [Intent B]**: Return all of her face down cards back to her hand and progress her MP.
◊ **Fortune Manipulation [Reaction Ability]**: Reverse an upright tarot card for a corresponding effect. **Sword** attacks a target zone if she's adjacent to it at resolution. **Wand** moves her 1 space in a pre-chosen direction. **Pentacle** draws her 1 card. And **Cup** turns another tarot card upright.
◊ **Bottomless Cup of Fate [React]**: Discards itself to play another card from her hand. Turns the Cup tarot upright.
◊ **Wand's Uncertainty [Intent]**: Moves 1 space in a pre-chosen direction. If on 4th, moves 2 spaces instead.
◊ **Pentacle's Wavering [Intent]**: Swaps 2 units in or adjacent to a target zone. If on 4th, swaps any 2 instead.
◊ **Sword's Resolution [Intent]**: Attacks a target zone if she's adjacent to it at resolution. If on 4th, attacks it regardless of her location.

### FACING THE FORTUNE TELLER (cardBACK_15315)
The Fortune Teller is a cunning and intricate character with a wide range of options. Her "Fortune Manipulation" reaction boasts four different effects based on the upright tarot cards she possesses, and her face down cards on the react chain can compel you into making misplays.
She possesses few weaknesses and can adapt to both fast-paced and slow-paced playstyles. It's crucial to remain vigilant regarding her available "Fortune Manipulation" reactions and not be deterred by her face down intentions.
Reserve your best **Reactions** to play in the 5th slot since you always have the opportunity to play after her face down card on the 4th slot flips.
Her Masterpiece ability is formidable and can lead to second-guessing your moves once it's active. The key is to exert pressure on her to use it with minimal resources, thereby eliminating it from her options as swiftly as possible.

## Uncertainties
- Tarot cards carry no text; suit names are inferred from art (high confidence). No back/reversed images exist in the folder; Upright vs Reversed is presumably physical rotation.
- The MP cards carry no ability text; the Masterpiece ability itself is not printed on any card in this folder (the Ascended side gives the "re-choose targets/directions" reaction, which the opponent card calls her formidable Masterpiece ability — inferred).
- Bottomless Cup of Fate (#04) shows no "ART BY" credit in the footer.
- Wand's Uncertainty's 4th-slot text on the card says "Move any 1 **Unit** up to 2 spaces" while the reference card says "moves 2 spaces instead" (card text transcribed as printed).
- Pentacle's Wavering's 4th-slot text says "outside of the target zone" (as printed).
- Purpose of the blank gray pill token not printed.
