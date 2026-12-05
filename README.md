# Valence

**Valence** is a calm, architectural personal finance mobile application built with Flutter and Dart. Designed around a neutral-first visual system with Indian Rupee (`₹` / `INR`) formatting, it delivers real local cashflow tracking, interactive custom-painted analytics, card controls, savings vaults, and seamless Light, Dark, and System appearance modes.

<p align="center">
  <img src="docs/demo/valence_demo.gif?raw=true" width="320" alt="Valence App Walkthrough" />
</p>
<p align="center">
  <sub>36-second walkthrough (1.8s per screen) across Onboarding, Overview, Activity, Analytics, Wallet, Profile, and Dark Mode.</sub>
</p>

- **Design System Spec**: [`docs/design-system.md`](docs/design-system.md)

---

## Product Walkthrough & Visual Tour

### 1. Onboarding & Authentication

Valence opens with an animated brand splash (`SplashScreen`), transitions into a 3-step geometric onboarding walkthrough (`OnboardingScreen`), and authenticates via email/password validation or one-tap demo sign-in (`LoginScreen`).

| Onboarding | Sign In |
| :---: | :---: |
| ![Onboarding](docs/screenshots/01_onboarding.png) | ![Login](docs/screenshots/02_login.png) |

**Interactive Controls**:
- **Skip**: Jumps directly from any onboarding slide to Sign In.
- **Continue / Get started**: Advances through the 3 onboarding slides with smooth `PageView` transitions.
- **Show / Hide password (`Icons.visibility_outlined`)**: Toggles password masking inside `AppPasswordInput`.
- **Sign in**: Validates email syntax and minimum password length (`>= 6` chars) with inline field errors before entering the app.
- **Continue with Demo Passcode**: Authenticates immediately into the local workspace (`RAM`, `ram@valence.demo`).

---

### 2. Overview Dashboard (`Home`)

The **Overview** screen establishes a single net-worth focal point, instant privacy controls, working transfer/expense flows, weekly cashflow visualization, monthly budget pacing, and recent activity.

| Overview (Light) | Privacy Mask (`Hide`) | Budgets & Recent Activity | Overview (Dark) |
| :---: | :---: | :---: | :---: |
| ![Overview Light](docs/screenshots/03_overview_light.png) | ![Overview Masked](docs/screenshots/04_overview_masked.png) | ![Budgets and Activity](docs/screenshots/07_overview_budgets_activity.png) | ![Overview Dark](docs/screenshots/20_overview_dark.png) |

**Interactive Buttons & Flows**:
- **Hide / Show (`Hide balances` header button & card pill)**: Masks all monetary figures (`₹•••••`, `₹•••• / ₹••••`) across Overview and Wallet.
- **Settings (`Icons.settings_outlined`)**: Opens the Settings screen with native back navigation.
- **Send**: Opens the **Send transfer** bottom sheet (`Send transfer` CTA), deducts from `Checking`, records a transfer row in Activity, and displays a confirmation toast.
- **Expense**: Opens the **Log expense** bottom sheet with category chips (`Dining`, `Groceries`, `Transit`, `Software`), updates monthly budget bars and Analytics totals, and logs the entry.
- **Cards** / **Wallet** / **Details** / **View all**: Navigates directly to the Wallet, Analytics, or Activity tabs.

| Send Transfer Sheet | Log Expense Sheet |
| :---: | :---: |
| ![Send Transfer](docs/screenshots/05_send_transfer_sheet.png) | ![Log Expense](docs/screenshots/06_log_expense_sheet.png) |

---

### 3. Activity Ledger (`Activity`)

A date-grouped transaction ledger (`Today`, `Yesterday`, `Earlier this week`) with live search, type/status filtering, pull-to-refresh skeletons, empty/error recovery states, and interactive receipt inspection.

| Date-Grouped Ledger | Receipt & Recategorize Sheet |
| :---: | :---: |
| ![Activity Light](docs/screenshots/08_activity_light.png) | ![Receipt Sheet](docs/screenshots/09_activity_receipt_sheet.png) |

**Interactive Controls**:
- **Search field (`AppSearchField`)**: Filters live by merchant name, category, or note, with a one-tap clear button and actionable empty state (`Reset filters`).
- **Filter chips (`All`, `Income`, `Expenses`, `Pending`)**: Scopes the grouped ledger immediately.
- **Refresh (`Icons.refresh_rounded` / Pull-to-refresh)**: Displays `AppLoadingSkeleton` shimmers while refreshing the ledger.
- **Transaction Row Tap**: Opens the receipt bottom sheet showing signed tabular amount (`−₹14.80`), `Settled`/`Pending` status badge, reference code (`VLR-1028`), note, and tappable **Category** chips to recategorize any transaction live.

---

### 4. Analytics (`Analytics`)

Custom-painted interactive data visualizations (`AppCashflowChart` and `AppCategoryChart`) paired with timeframe switching and concise tabular summaries.

| Cashflow Trend (`6 Months`) | Spending Breakdown Ring |
| :---: | :---: |
| ![Analytics Trend](docs/screenshots/10_analytics_light.png) | ![Category Breakdown](docs/screenshots/11_analytics_categories.png) |

**Interactive Controls**:
- **Timeframe Segmented Control (`Week`, `6 Months`, `Quarterly`)**: Switches period datasets and recalculates `Income`, `Expenses`, and `Net saved` totals.
- **Cashflow Bar Chart (`AppCashflowChart`)**: Tap or drag horizontally across any period bar to update the live `In` / `Out` / `Net` readout banner.
- **Category Ring & Legend (`AppCategoryChart`)**: Tap any category row (`Housing`, `Software`, `Groceries`, `Dining`, `Wellness`, `Transit`) to emphasize its arc segment and inspect its percentage share in the center readout.

---

### 5. Wallet & Savings Goals (`Wallet`)

Manages physical and virtual cards, security controls, spending limits, and circular savings vaults.

| Wallet Overview (Light) | Frozen Card Warning | Goal Deposit Sheet | Wallet (Dark) |
| :---: | :---: | :---: | :---: |
| ![Wallet Light](docs/screenshots/12_wallet_light.png) | ![Wallet Frozen](docs/screenshots/13_wallet_frozen.png) | ![Deposit Sheet](docs/screenshots/14_wallet_deposit_sheet.png) | ![Wallet Dark](docs/screenshots/19_wallet_dark.png) |

**Interactive Controls**:
- **Card Switcher (`Valence ••4812`, `Virtual ••9034`)**: Switches between the physical `Valence Obsidian` card and `Virtual Subscriptions` card.
- **Freeze card (`Switch.adaptive`)**: Instantly freezes/unfreezes the active card, updating the card status badge to `Frozen` and surfacing an inline warning banner (`AppNotificationBanner`).
- **Monthly limit (`Slider`)**: Adjusts the card's monthly spending cap (`₹500`–`₹10,000`) and updates `% of limit` in real time.
- **Add (`Savings goals`)**: Opens the **Deposit to \<Goal\>** bottom sheet, validates against available checking balance, transfers funds into the goal's `Treasury Vault`, updates the circular `AppProgressIndicator`, and logs the internal transfer in Activity.

---

### 6. Profile & Settings (`Profile` / `Settings`)

Organized personal account hub and a clean grouped-list Settings screen supporting **System**, **Light**, and **Dark** appearance modes.

| Profile (`RAM`) | Edit Profile Sheet | Settings (Light) | Settings (Dark) |
| :---: | :---: | :---: | :---: |
| ![Profile Light](docs/screenshots/15_profile_light.png) | ![Edit Profile](docs/screenshots/16_profile_edit_sheet.png) | ![Settings Light](docs/screenshots/17_settings_light.png) | ![Settings Dark](docs/screenshots/18_settings_dark.png) |

**Interactive Controls**:
- **Edit (`Icons.edit_outlined`) / Phone number row**: Opens the **Edit profile** bottom sheet to update full name, email, and phone across the app.
- **Settings & appearance**: Pushes `SettingsScreen` with Android back-button support.
- **Theme mode (`System`, `Light`, `Dark`)**: Switches appearance cleanly across the entire app via `ThemeExtension<AppTheme>`.
- **Mask balances / Activity alerts / Haptic feedback / Passcode lock switches**: Configures privacy and interaction preferences.
- **Sign out**: Opens an accessible confirmation dialog (`showAppConfirmationDialog`) before returning to Sign In.

---

## Design & Technical Architecture

### Colour Architecture (`AppColors`)

Approximately **80% neutral canvas/surfaces**, **15% supporting borders and tonal containers**, and **5% primary indigo accent**:

| Token | Light Theme | Dark Theme |
|---|---|---|
| Primary / Pressed / Subtle | `#635BDB` / `#5148C7` / `#EEECFF` | `#A39BFF` (onPrimary `#0D111A`) / `#8C82F8` / `#232140` |
| Background | `#F5F6F8` | `#0D111A` |
| Surface / Elevated Surface | `#FFFFFF` / `#FFFFFF` | `#161C27` / `#202838` |
| Text (Primary / Secondary / Muted) | `#182230` / `#667085` / `#98A2B3` | `#F5F7FA` / `#A6B0C0` / `#78869B` |
| Border / Divider | `#E4E7EC` / `#EAECF0` | `#2C3545` / `#222A39` |
| Success / Warning / Error / Info | `#16865C` / `#B76E00` / `#D92D20` / `#2563EB` | `#6DD5A2` / `#F4B860` / `#FF8585` / `#7AA7FF` |

### Typography (`AppTypography`)

Locally bundled variable fonts (`assets/fonts/Manrope.ttf` and `assets/fonts/Inter.ttf`) with explicit `FontVariation.weight(...)`:
- **Manrope**: Branding wordmark, Display (`40sp` bold), Large Title (`32sp` bold), Screen Title (`26sp` semibold), Section Heading (`20sp` semibold), Component Heading (`16sp` semibold), and tabular financial figures (`FontFeature.tabularFigures()`).
- **Inter**: Body Large (`16sp`), Body Medium (`14sp`), Supporting Text (`12sp`), forms, and Navigation Labels (`11.5sp` medium).

### Folder Structure

```text
lib/
├── app/
│   ├── app.dart                         # Root MaterialApp, Light/Dark themes & auth routing
│   ├── configuration/app_preferences.dart
│   └── router/app_shell.dart            # Adaptive AppBottomNav / AppNavRail shell
├── core/
│   ├── design_system/
│   │   ├── animations/                  # StaggeredEntrance, AnimatedNumberText, AppPageRoute
│   │   ├── components/                  # Buttons, inputs, selection, charts, feedback, overlays
│   │   ├── icons/                       # VeloraBrandMark & VeloraWordmark
│   │   ├── layouts/                     # ResponsiveFrame & ResponsiveLayoutBuilder
│   │   ├── theme/                       # AppTheme ThemeExtension, light_theme, dark_theme
│   │   └── tokens/                      # app_colors, typography, spacing, radius, motion, elevation, breakpoints
│   ├── models/finance_models.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   └── finance_service.dart
│   └── utilities/currency_formatter.dart
├── features/
│   ├── auth/                            # SplashScreen, OnboardingScreen, LoginScreen
│   ├── dashboard/                       # Overview screen + Send / Expense sheets
│   ├── activity/                        # Date-grouped ledger, search, filters, receipt sheet
│   ├── analytics/                       # Timeframe selector, cashflow & category charts
│   ├── wallet/                          # Card deck, freeze switch, limit slider, goal deposits
│   ├── profile/                         # Profile header, edit sheet, sign out
│   └── settings/                        # System/Light/Dark appearance, preferences, About
└── main.dart
```

### Responsive Strategy & Motion System

- **Responsive Breakpoints (`AppBreakpoints`)**:
  - `compact` (`<= 599dp`): Single-column layout with anchored `AppBottomNav` and `20dp` horizontal padding.
  - `medium` (`600–839dp`): Constrained editorial frame with `AppNavRail` and `24dp` horizontal padding.
  - `expanded` (`>= 840dp`): Two-column desktop/tablet layouts on Overview and Analytics with `AppNavRail` and `32dp` horizontal padding.
- **Motion (`AppMotion`)**: Micro-interactions (`150ms`), component transitions (`220ms`), page routes (`300ms`), and chart animations (`480ms`) automatically resolve to `Duration.zero` when OS reduced motion (`disableAnimations` / `accessibleNavigation`) is active.

---

## Testing & Verification Results

- `flutter pub get`: Succeeded (`0` errors).
- `flutter analyze`: **No issues found**.
- `flutter test` ([`test/widget_test.dart`](test/widget_test.dart) & [`test/golden_test.dart`](test/golden_test.dart)): **10/10 passed** (colour & WCAG AA contrast checks, Manrope/Inter & `₹` formatting, Splash → Onboarding → Login → Dashboard flow, 5-tab navigation, Settings System/Light/Dark switching, Activity search & empty state, Wallet card freeze, compact/landscape/tablet responsiveness, `1.5x` accessibility text scaling, reduced motion, and 3 golden tests).
- `flutter build apk --debug`: Built `build\app\outputs\flutter-apk\app-debug.apk`.
- **Android Emulator Verification (`Medium_Phone_API_37.0` / `emulator-5554`)**: Inspected all 20 screenshots and [the recorded 22s demo video](docs/demo/valence_demo.mp4) across Light and Dark modes.

---

## Known Limitations

- All balances, cards, and transactions are fictional local in-memory simulations in [`FinanceService`](lib/core/services/finance_service.dart) with no network persistence or real banking APIs.
- Android adaptive icon XML (`mipmap-anydpi-v26`) was omitted to avoid a SystemUI starting-window animation hang observed on the API 37 emulator; custom density-specific `ic_launcher.png` icons are provided across `mdpi` through `xxxhdpi`.
