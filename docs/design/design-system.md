# My Wardrobe — Dark Minimalist Design System

## Design Philosophy

My Wardrobe uses a refined dark minimalist visual language where garment photography is the visual hero and chrome remains calm, tactile, and legible.

## Color Tokens (`AppColors`)

| Token             | Hex       | Usage                                                 |
| ----------------- | --------- | ----------------------------------------------------- |
| `background`      | `#0B0B0D` | Primary scaffold canvas                               |
| `surface`         | `#141418` | Cards, sheets, navigation bar                         |
| `surfaceElevated` | `#1C1C22` | Elevated surfaces, inputs, chips                      |
| `surfaceSubtle`   | `#24242C` | Hover/pressed fills, subtle badges                    |
| `border`          | `#2B2B35` | Hairline dividers and outlines                        |
| `borderFocused`   | `#E8E4DC` | Active focus ring                                     |
| `textPrimary`     | `#F5F4F0` | Headings and primary copy (AAA contrast on `#0B0B0D`) |
| `textSecondary`   | `#A6A6B2` | Metadata, helper text, secondary labels               |
| `textTertiary`    | `#6F6F7D` | Placeholders, disabled captions                       |
| `accent`          | `#E8E4DC` | Warm alabaster primary actions                        |
| `accentOn`        | `#0B0B0D` | Text/icons on primary buttons                         |
| `success`         | `#34C789` | Synced / verified states                              |
| `warning`         | `#E5A93C` | Pending / offline / conflict notices                  |
| `danger`          | `#E55B5B` | Validation errors, destructive actions                |

## Spacing (`AppSpacing`)

4pt base grid: `xxs=4`, `xs=8`, `sm=12`, `md=16`, `lg=24`, `xl=32`, `xxl=48`.

## Radii (`AppRadius`)

`sm=8`, `md=12`, `lg=16`, `xl=24`, `pill=999`.

## Accessibility & Touch Targets

- All interactive controls (`AppButton`, `AppIconButton`, navigation items, text fields) enforce a minimum hit target of **48×48dp** (`AppSizes.minTouchTarget = 48.0`).
- Layouts use `LayoutBuilder` and `SafeArea` to adapt cleanly across compact (360dp), standard (390dp), and large (430dp+) phone viewports.
