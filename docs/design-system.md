# Valence Design System

Valence is a personal finance application built on a restrained, neutral-first visual architecture: approximately **80% neutral canvas and surface structure**, **15% supporting tonal containers and hairlines**, and **5% primary indigo accent**.

## 1. Brand Identity

- **Application Name**: Valence
- **Brand Symbol**: `VeloraBrandMark` (`lib/core/design_system/icons/velora_brand_mark.dart`) — an original geometric "V" emblem composed of two chamfered precision ribbons rendered via `CustomPainter` and mirrored in the Android `ic_launcher.png` launcher icons.
- **Wordmark**: `VeloraWordmark` — `VeloraBrandMark` paired with bold `Manrope` typography (`-0.4` letter spacing).

## 2. Colour Architecture (`AppColors`)

Defined in `lib/core/design_system/tokens/app_colors.dart` and injected via `AppTheme` (`ThemeExtension<AppTheme>`). Direct hex literals are forbidden inside feature screens; all widgets read `context.colors`.

### Light Theme

| Token | Hex | Purpose |
|---|---|---|
| `primary` | `#635BDB` | Primary actions, active navigation, chart income series |
| `primaryPressed` | `#5148C7` | Pressed/interactive accent state |
| `primarySubtle` | `#EEECFF` | Selected nav pill, chip fill, subtle badge surface |
| `background` | `#F5F6F8` | Page canvas |
| `surface` / `elevatedSurface` | `#FFFFFF` | Cards, navigation surfaces, bottom sheets |
| `primaryText` | `#182230` | Headlines, primary labels, balances |
| `secondaryText` | `#667085` | Subtitles, supporting copy |
| `mutedText` | `#98A2B3` | Placeholder text, subtle inactive cues |
| `border` | `#E4E7EC` | Card and input outlines |
| `divider` | `#EAECF0` | List hairlines and chart grid rules |
| `success` | `#16865C` | Positive deltas and settled income |
| `warning` | `#B76E00` | Pending items, frozen card alerts, budget warnings |
| `error` | `#D92D20` | Validation errors, sign-out and error recovery |
| `information` | `#2563EB` | Informational banners |

### Dark Theme

| Token | Hex | Purpose |
|---|---|---|
| `primary` | `#A39BFF` | Primary actions (`onPrimary: #0D111A` for >= 4.5:1 contrast) |
| `background` | `#0D111A` | Page canvas |
| `surface` | `#161C27` | Standard cards, navigation surfaces |
| `elevatedSurface` | `#202838` | Featured surfaces, active segmented control pill |
| `primaryText` | `#F5F7FA` | Headlines, primary labels, balances |
| `secondaryText` | `#A6B0C0` | Subtitles, supporting copy |
| `mutedText` | `#78869B` | Placeholder hints, inactive ticks |
| `border` | `#2C3545` | Card and input outlines |
| `success` | `#6DD5A2` | Positive deltas and settled income |
| `warning` | `#F4B860` | Pending alerts and frozen card status |
| `error` | `#FF8585` | Validation errors and destructive actions |

### User Appearance Controls

Users select only **System**, **Light**, or **Dark** appearance modes in **Settings**. All developer-facing color customization and Color Architect UI have been removed.

## 3. Typography (`AppTypography`)

Defined in `lib/core/design_system/tokens/app_typography.dart` using locally bundled variable fonts (`assets/fonts/Manrope.ttf` and `assets/fonts/Inter.ttf`) with explicit `FontVariation.weight(...)` mapping:

| Role | Font Family | Size / Weight | Line Height | Usage |
|---|---|---|---|---|
| `display` | Manrope | 40sp Bold (700) | 1.12 | Editorial hero statements |
| `largeTitle` | Manrope | 32sp Bold (700) | 1.16 | Onboarding & auth screen titles |
| `screenTitle` | Manrope | 26sp SemiBold (600) | 1.22 | Top-level `AppHeader` titles |
| `sectionHeading` | Manrope | 20sp SemiBold (600) | 1.28 | Major section titles |
| `componentHeading` | Manrope | 16sp SemiBold (600) | 1.32 | Card titles and row headings |
| `bodyLarge` | Inter | 16sp Regular (400) | 1.50 | Primary prose and form inputs |
| `bodyMedium` | Inter | 14sp Regular (400) | 1.46 | Secondary descriptions, buttons, chips |
| `supportingText` | Inter | 12sp Regular (400) | 1.40 | Timestamps, metadata, helper/error copy |
| `navLabel` | Inter | 11.5sp Medium (500) | 1.20 | Bottom navigation & rail labels |
| `figureHero` / `figureLarge` / `figureMedium` / `figureRow` | Manrope | 36 / 24 / 18 / 15sp | 1.12–1.30 | Monetary figures with `FontFeature.tabularFigures()` |

## 4. Spacing, Radii, Elevation & Breakpoints

- **Spacing (`AppSpacing`)**: 4dp grid (`4, 8, 12, 16, 20, 24, 32, 40, 48`), horizontal page padding `20dp` (`compact`), `24dp` (`medium`), `32dp` (`expanded`), minimum interactive touch target `48dp`.
- **Corner Radii (`AppRadius`)**: `8dp` chips, `12dp` inputs, `14dp` buttons, `16dp` standard cards, `24dp` featured balance/debit card vessels, `999dp` pills.
- **Elevation (`AppElevation`)**: Border-first hierarchy (`1px` `border` strokes) with minimal low-alpha shadows on featured vessels.
- **Responsive Strategy (`AppBreakpoints`)**:
  - `compact` (`<= 599dp`): Single-column layout + anchored `AppBottomNav`.
  - `medium` (`600–839dp`): Constrained editorial frame + `AppNavRail`.
  - `expanded` (`>= 840dp`): Two-column split layouts (e.g., Dashboard balance/budgets alongside cashflow/activity; Analytics charts side-by-side) + `AppNavRail`.

## 5. Motion & Accessibility (`AppMotion`)

- **Durations**: `micro` (`150ms`), `component` (`220ms`), `page` (`300ms`), `chart` (`480ms`), `shimmer` (`1300ms`).
- **Reduced Motion**: `AppMotion.resolve(context, duration)` returns `Duration.zero` whenever `MediaQuery.disableAnimations` or `accessibleNavigation` is enabled.
- **Text Scaling & Screen Readers**: All rows use `Expanded` / `Flexible` / `Wrap` constraints to support `1.5x+` text scaling without `RenderFlex` overflow, and all interactive controls declare `Semantics` labels and minimum `48dp` hit targets.
