# FitStreak design system: Graphite & Flame

The UI was redesigned to look calm and deliberate: one accent colour,
one type family, flat surfaces, hairline edges. Behaviour is unchanged.
Only tokens, shared widgets and screen layouts moved.

## Principles

1. **Monochrome chrome, one hot colour.** Buttons, the selected tab, focused
   fields and segmented controls are *ink* (the theme's own text colour).
   **Flame** (`colors.accent`) is reserved for progress: the step ring, the
   streak flame, today's bar. **Water** blue marks the water metric. Nothing
   else is coloured. Habit swatches are user data and were left as they were.
2. **Depth from planes, not shadows.** A card is a slightly lighter (dark
   mode) or whiter (light mode) plane with a one-pixel border. Shadows are
   only for things that genuinely float, like sheets and the segmented thumb.
3. **Group, don't stack.** Related rows share one card with inset hairline
   dividers (`GroupedList`, `StatGrid`), instead of a separate card per row.
4. **Numbers are the interface.** Barlow Semi Condensed, tabular, large:
   64px for the step count, 40px for water.

## Tokens (`lib/core/design/`)

| Token | Dark | Light |
|---|---|---|
| background | `#0B0B0C` | `#F5F4F0` |
| surface | `#141416` | `#FFFFFF` |
| border | `#26262A` | `#E3E1DB` |
| textPrimary / primary (ink) | `#F4F4F1` | `#121212` |
| textSecondary | `#A0A0A6` (6.5:1+) | `#63625D` (5.2:1+) |
| accent (flame) | `#FF5B1F` | `#EE4F17` |
| water | `#4C9AFF` | `#2A72E8` |

Every `*Text` variant clears 4.5:1 on every surface of its theme; fills
clear 3:1. Ratios are noted next to each value in `palette.dart`.

**Type:** Barlow for UI text, Barlow Semi Condensed for numerals and
headlines. Both are bundled in `assets/google_fonts/` (OFL), so a release
build never fetches fonts at runtime.

**Shape:** radii 12 (controls) / 20 (cards) / 28 (sheets); buttons and chips
are pills. Page gutter and card padding are both 20.

## Shared widgets added in the redesign

- `ProgressBar`: the thin linear counterpart to `ProgressRing`.
- `GroupedList`: rows on one card, divided by inset hairlines.
- `StatBlock` / `StatGrid`: a metric without its own card, and a 2-up grid
  of them on one card.
- `AppButtonVariant.dangerGhost`: a red text button for secondary
  destructive actions such as "Delete habit" and "Sign out".
- `ScreenHeader.eyebrow`: the small all-caps line above a title (the date
  on Today).
