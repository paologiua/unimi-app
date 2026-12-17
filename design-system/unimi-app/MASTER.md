# Unimi App — Design System Master

> Generated with the `ui-ux-pro-max` skill (`--design-system`, "university student companion app playful
> professional", motion 4, density 5) and adapted by hand to a Flutter mobile app.
>
> **Page overrides:** before building a page, check `design-system/unimi-app/pages/<page>.md`; if it exists,
> its rules override this file.
>
> **Source of truth in code:** `lib/design_system/tokens/`. Keep this file and the tokens in step.

## Personality

Playful but professional enough: an app for university students, not for kids. Warm orange, trust blue, soft
"clay" surfaces, rounded type for titles. Personality comes from colour, shape and motion; the copy stays clear
and friendly (Italian, informal "tu").

## Colour tokens (`AppColors`)

| Token | Light | Dark | Use |
|---|---|---|---|
| background | `#FFF7ED` | `#1A1410` | Page |
| card | `#FFFFFF` | `#261D17` | Surfaces on the page |
| foreground | `#1C1917` | `#FAF5EF` | Body text |
| heading | `#9A3412` | `#FFEDD5` | Display titles, emphasis only |
| primary / onPrimary | `#F97316` / `#0F172A` | `#FB923C` / `#1A1410` | Main actions (never white text on orange) |
| primaryText | `#C2410C` | `#FB923C` | Orange as text or small icon (≥ 4.5:1 on background) |
| primarySoft / onPrimarySoft | `#FFEDD5` / `#9A3412` | `#3D2A1C` / `#FED7AA` | Secondary buttons |
| accent / onAccent | `#2563EB` / `#FFFFFF` | `#60A5FA` / `#0F172A` | Links, progress, secondary CTA |
| muted / mutedForeground | `#F5EFE8` / `#57534E` | `#2E241D` / `#CFC6BD` | Quiet surfaces, secondary text |
| border | `#FED7AA` | `#4A3426` | Hairlines |
| destructive | `#DC2626` | `#F87171` | Logout, errors |
| tints orange/blue/green/purple | pastel bg + dark fg | deep bg + light fg | Stat cards, badges, icon tiles |

Rules: no raw hex in widgets (`context.colors`); text ≥ 4.5:1, icons ≥ 3:1 in both modes.

## Typography (`AppTypography`)

Fredoka (500–700) for display and titles, Nunito (400–800) for everything you read. Fonts are bundled in
`assets/fonts/` (OFL), not fetched at runtime.

| Style | Font | Size / line height |
|---|---|---|
| displayLarge | Fredoka 600 | 32 / 1.15 |
| headline | Fredoka 600 | 24 / 1.2 |
| title | Fredoka 600 | 20 / 1.25 |
| metric | Fredoka 700 | 30 / 1.05 |
| subtitle | Nunito 700 | 17 / 1.35 |
| body / bodyStrong | Nunito 400 / 700 | 16 / 1.5 |
| bodySmall | Nunito 400 | 14 / 1.45 |
| label / caption | Nunito 700 / 600 | 13 / 1.3 |

## Shape, space, depth

- Spacing 4-based: 4 · 8 · 12 · 16 · 24 · 32 · 48; page padding 20; touch targets ≥ 44.
- Radii: 10 · 14 · 20 · 24 · pill. Cards use 20.
- "Clay" shadow: wide warm glow (y 8, blur 24, spread −6, 10% of `#9A3412`) + contact shadow (y 2, blur 4, 6%).
  In dark mode both are black and stronger. No thick 3–4px borders: a 1px border at 60% only on white cards.

## Motion (`AppMotion`)

- Press: scale 0.97 in 150ms, release with a light overshoot; haptic selection click.
- Entrances: fade + 6% lift in 320ms `easeOutCubic`, stagger 60ms between sections (max 8).
- Exits faster than entrances. Overshoot never on dense data.
- `MediaQuery.disableAnimations` → no scale and no entrance; skeletons stop pulsing.

## Icons

Remix Icons only (`remixicon` package), through `AppIcons`: `_line` by default, `_fill` for the selected tab.
forui's own icons are mapped to Remix too (`AppIcons.forui`). Decorative icons are excluded from semantics;
icon-only buttons need a label.

## Architecture

- `design_system/primitives/` — thin wrappers over forui (button, tile, header, nav bar, text field, dialog,
  progress…) plus the few surfaces forui doesn't have (clay card, skeleton, pressable).
- `design_system/components/` — compositions reused across flows (stat card, quick action, states,
  info group, async view, logo, appear).
- `features/<flow>/` — screens, with `widgets/` for widgets used only by that flow.
- Features import only `design_system/design_system.dart`, never forui directly.

## Anti-patterns

- Emoji as icons; mixed icon sets.
- White text on orange; orange `primary` as small text on cream (use `primaryText`).
- Placeholder-only labels; errors shown only in a dialog when they belong to a field.
- Instant state changes; animations that ignore reduced motion.
- Invented data in the UI: show real data or an empty state.

## Pre-delivery checklist

- [ ] Light and dark: text 4.5:1, icons 3:1
- [ ] Touch targets ≥ 44, 8px+ between them
- [ ] Safe areas respected (headers and nav bar handle them)
- [ ] Loading = skeleton, error = retry, empty = friendly message
- [ ] Reduced motion respected
- [ ] Text scale 1.3 without overflow
