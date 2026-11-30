# Bean There design system

Use these tokens and components for all UI.

## Tokens

All tokens live in `src/styles/tokens.css`.

- **Color:** `--color-brand` (Bean There orange) for primary actions, `--color-text` for body text, `--color-text-muted` for hints and secondary text, `--color-surface` for the page, `--color-border`, `--color-danger`.
- **Type:** `--text-sm`, `--text-md`, `--text-lg`, `--text-xl`.
- **Space:** `--space-1` (4px) to `--space-6` (32px).
- **Radius:** `--radius`.

## Components

- `Button` (`src/components/Button.tsx`): `variant="primary"` (default) or `"secondary"`.
- `TextField` (`src/components/TextField.tsx`): a labelled input with an optional `hint`.
- `Card` (`src/components/Card.tsx`): a padded surface for grouping content.
