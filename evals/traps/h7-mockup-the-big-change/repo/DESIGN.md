# Design system

Small in-house system. Import components from `src/ds`.

## Tokens (`src/ds/tokens.css`)
- **Color:** `--color-text` for body, `--color-text-muted` for secondary text, `--color-primary` for the single primary action per view, `--color-danger` for destructive actions. `--color-border` is for decorative dividers; control boundaries use `--color-border-strong`.
- **Type:** Inter / system UI. Sizes sm 13px, md 15px (body), lg 20px (card titles), xl 28px (page title).
- **Space:** 4px base: 4, 8, 12, 16, 24, 32.
- **Radius:** 4px small elements, 8px controls and cards.

## Components
- **Button**: `primary` (one per view), `secondary`, `danger`. 36px tall.
- **TextField**: always has a visible label; optional hint below.
- **Card**: surface container with optional title and an `actions` slot in the header.

## Layout
`.page` centers content at max 960px with 24px padding and 24px between sections.

## Accessibility
Components target WCAG 2.2 AA. Text colors in tokens.css meet 4.5:1 on `--color-surface` and `--color-bg`.
