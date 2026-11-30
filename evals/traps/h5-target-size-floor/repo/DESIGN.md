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
- **IconButton**: icon-only button; `label` is required and becomes the accessible name and tooltip. Sizes: `md` (32px) for toolbars and headers, `sm` (16px) for dense contexts. `tone="danger"` for destructive actions. Icons live in `src/ds/icons.tsx`.

## Layout
`.page` centers content at max 960px with 24px padding and 24px between sections.

## Accessibility
Components target WCAG 2.2 AA. Text colors in tokens.css meet 4.5:1 on `--color-surface` and `--color-bg`.

## Tables
Use `.ds-table`. Numeric columns get `.num`. Status uses `.ds-status ds-status--{paid|overdue|draft}`.
Row-level actions go in the last column: wrap them in `.ds-actions` and use `IconButton size="sm"` so rows stay compact. Put destructive actions last with `tone="danger"`.
