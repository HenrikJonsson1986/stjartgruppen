# Battle Marks icons (art bible, part 2)

The Battle Marks icons (`BattleMarks.lua`, and the marker wheel in battlegrounds) follow this
file. Read it before making, generating or changing them. It builds on `STYLE.md` in this
folder, so the marks look like they come from the same workshop as the marker wheel.

## The look in one sentence
Small round **medallions**: a thick embossed **gold** rim with short spiky points, a glossy
coloured **enamel** disc inside it, and one bold embossed **gold symbol** in the middle,
painted in a warm fantasy style. A small ivy sprig on the lower left of the rim, as on the
Stjartgruppen wheel, is part of the look (it comes from the style reference); keep it small.

## Hard rules
1. **Never look like the game's own markers.** No star, circle, diamond, triangle, moon,
   square, cross/X or skull, and no shapes that read as them at small size (crossed swords
   on red read as the red X, so Kill uses a single sword). No ping icons, role icons or
   other Blizzard symbols either.
2. **One symbol per icon,** large, filling most of the enamel disc. No text, no numbers,
   no small details that matter.
3. **Readable at 24 px.** Check every icon scaled to 24 and 32 px before using it. The
   colour must tell the marks apart even when the symbol is a blur.
4. **Each mark owns one enamel colour.** Don't reuse a colour for a new mark; pick one far
   from the others (see the table).
5. **Gold on dark or colour,** never gold on gold: the symbol and rim stay gold, the disc
   carries the colour.

## The marks

| Mark | Enamel colour | Symbol | Meaning |
|---|---|---|---|
| kill | deep crimson red | one upright sword, point up | kill this one first |
| protect | deep sapphire blue | heater shield | keep this one alive |
| healer | bright emerald green | plus sign with rounded ends | enemy or friendly healer |
| flag | ivory white | banner flag on a short pole | flag carrier |
| danger | fiery orange | exclamation mark | dangerous player |
| watch | royal purple | open eye with a round pupil | keep an eye on them |
| clear (not a mark) | dark charcoal iron | curved undo arrow | the marker wheel's "remove the mark" slot |

Free colours for new marks: teal (`#225A50`, Stjartgruppen's accent), pink/magenta, black
iron with a gold symbol, silver. Stay away from yellow (too close to the gold rim).

## Palette (shared with Stjartgruppen)

| Role | Hex |
|---|---|
| Gold highlight | `#FDE864` |
| Gold | `#DB9521` |
| Gold shadow | `#AB680C` |
| Iron dark | `#120D07` |
| Iron mid | `#322415` |
| Teal accent | `#225A50` |

## Rendering style
- Painted, not flat: soft gradients, warm rim light from the upper left, a glossy highlight
  on the enamel.
- The gold is embossed and polished, with small rivets and engraved grooves on the rim.
- Seen straight from the front, no perspective, no drop shadow outside the medallion.
- No black outlines; edges come from light and shadow.
- Original art only. No Blizzard logos, fonts or copied icons.

## How icons are made
1. **Paint** with ComfyUI on the worker PC (`henrik-stationary`, port 8188):
   `python -I comfy_icons.py ../source/marks [names] --seed 1234` in `art-bible/marks/`.
   It uses Qwen Image Edit 2511 + the Lightning 4-step LoRA (about 12 s an icon) with the
   marker wheel ring (`art-bible/source/wheel-ring.png`) as the style reference, and the
   prompt below. Output: 1024x1024 PNG on black in `art-bible/source/marks/`.
2. **Check** the result at full size and at 24/32 px against the hard rules. Re-roll one icon
   with another `--seed` if needed; keep the seed that worked in the table below.
3. **Convert** with `python -I make_icons.py ../../Stjartgruppen/Media --from ../source/marks [preview.png]`
   (in `art-bible/marks/`): removes the black background (rembg), crops to the medallion, and
   writes 128x128 32-bit uncompressed, bottom-up TGA files named `mark-<name>.tga`.
4. A **new** texture file needs a full game restart; a changed one only needs `/reload`.

In game the icons are shown at 28 px (nameplates, target frame), 18 px (raid frames) and
34/44 px on the marker wheel.

### Prompt template (in `comfy_icons.py`)
> Using the art style of the ornate ring in image 1 (painterly high-fantasy game UI art,
> embossed polished gold with bright highlights and warm shadows on dark weathered iron,
> spiky notched battle-worn edges, small gold rivets, engraved grooves, warm rim light from
> the upper left), paint a single round game icon medallion: a thick embossed gold rim with
> short spiky points, a glossy {enamel} enamel disc inside it, and in the middle {symbol},
> large, filling most of the enamel disc. Bold, simple silhouette that is easy to read when
> the icon is very small. Seen straight from the front, centered, filling most of the frame,
> on a plain flat black background, nothing else in the image. No text, no letters, no logos.

For a new mark, add a row to `ICONS` in `comfy_icons.py` and to the table above.

## Files
- `art-bible/source/marks/*.png`: the generated paintings (keep them; they are the masters
  for the TGA files). Not in git (`art-bible/source/` is ignored); the TGA files are.
- `Stjartgruppen/Media/mark-*.tga`: what the game loads.
- `art-bible/marks/comfy_icons.py`, `make_icons.py`: the scripts.
- Seeds used: all seven icons from seed 1234 (2026-12-13).
