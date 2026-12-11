# cli design language

The shared look of my terminal tools, compiled from **hug**, **hippo** and
**ula**. Copy `ui.rs` into a new project as `src/ui.rs` and follow the rules
below.

The short version: soft pastel colors on the terminal's own background,
monochrome dingbats instead of emoji, rounded cards, two-space margins, and a
warm lowercase voice. Everything is hand-rolled ANSI - no dependencies.

## palette

Truecolor (`\x1b[38;2;r;g;bm`). Never assume a light or dark background, and
never paint the body text itself - only glyphs, labels and metadata.

| name     | rgb             | hex       | used for                                  |
|----------|-----------------|-----------|-------------------------------------------|
| PINK     | (255, 143, 171) | `#ff8fab` | brand glyphs, section symbols, hearts      |
| LAVENDER | (196, 181, 253) | `#c4b5fd` | labels, attributions, secondary accents    |
| MINT     | (168, 230, 207) | `#a8e6cf` | success, completed things                 |
| BUTTER   | (255, 232, 163) | `#ffe8a3` | rare highlights, level-ups, sparks        |
| RED      | (255, 99, 99)   | `#ff6363` | errors only                               |

## glyphs

Unicode text symbols (dingbats): monochrome, roughly single-width, and they
take the terminal color. No emoji, ever.

| glyph | meaning                    |
|-------|----------------------------|
| `♡`   | brand, affection           |
| `♥`   | something filled / earned  |
| `❝`   | a quote                    |
| `❀`   | a section                  |
| `☙`   | a resource                 |
| `✎`   | an action or challenge     |
| `☾`   | something pending          |
| `★`   | mastery                    |
| `☆`   | mastery, not yet           |
| `✧`   | sparkle, small highlight   |
| `✓`   | done                       |
| `✖`   | error                      |
| `·`   | metadata separator         |

## layout

- Everything hangs off a **two-space left margin**. Nested content indents two
  more.
- **Cards** are rounded (`╭ ╮ ╰ ╯`) and 58-66 columns wide. The header carries a
  painted label on the left and dim metadata on the right; the right border is
  always closed.
- Inside a card: `PAD` (2) columns of padding on each side, and a blank row
  above and below the content.
- Metadata (`· 5h`, `· difficulty 3`, `· hacker`) is always **dim**.
- Labels are **bold**; one accent color per line is enough.
- Attributions are right-aligned and painted lavender: `-- Edsger W. Dijkstra`.
- Errors: `  ✖ message` in red, continuation lines indented four spaces.
- Success: `  ✓ message` in mint.
- Rules are dim `─` runs of a fixed width, not the whole terminal.
- Widths come from `$COLUMNS` when exported, with 80 as the fallback; wrap text
  with `ui::wrap` instead of trusting the terminal.

## color policy

- Detect once: `NO_COLOR` set -> no color; `TERM=dumb` -> no color; stdout not
  a terminal -> no color. Cache it in a `OnceLock`.
- `--no-color` calls `ui::disable()` before anything is painted.
- Output meant for pipes should have a plain mode with no glyphs and no card.

## voice

Lowercase, short, warm. `♡` sparingly. No stacked exclamation marks. Say the
thing, then stop.

## files

- `ui.rs` - the module to copy into `src/ui.rs`
- `DESIGN.md` - this document
