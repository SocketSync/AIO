# FinWise Design System

**Status:** Living documentation for the FinWise Flutter app and the HTML/CSS web portal.
**Scope:** Flutter mobile (`lib/`) and HTML/CSS web (`*.html`, `public/*.html`, `css/`, `js/`).
**Branch:** `aio-150-create-design-system-documentation`, aligned with `origin/main` (0 commits ahead, 0 behind).
**Last verified:** 2026-12-23.

## Source Files Inspected

**Flutter**
- `lib/theme/app_theme.dart` - `AppColors`, `AppTheme`, light/dark `ThemeData`, input and card decoration.
- `lib/providers/theme_provider.dart` - persisted `ThemeMode` (system/light/dark).
- `lib/widgets/account_selector_field.dart` - custom account selector, bank badges, picker sheet.
- `lib/widgets/goal_card.dart` - status cards, badges, progress, currency/date formatting.
- `lib/widgets/ai_purchase_insight_card.dart` - AI insight card, engine badge, text button.
- `lib/widgets/monthly_category_breakdown_card.dart` - summary card, empty/error states, month picker.
- `lib/widgets/responsive_page_container.dart` - 640px content cap and page padding.
- `lib/utils/currency_formatter.dart` - currency metadata and formatting.
- `lib/screens/login_screen.dart`, `profile_screen.dart`, `dashboard_screen.dart`, `budgets_screen.dart`, `add_edit_transaction_dialog.dart`, `receipt_scanner_screen.dart` - button and input usage.
- `lib/widgets/profile/data_privacy_section.dart` - outlined export button and loading state.

**Web**
- `css/style.css` - legacy shared token sheet, linked only by `login.php` and `register.php`.
- `login.html`, `public/index.html`, `public/dashboard.html`, `public/summary.html`, `public/transactions.html` - inline `:root` tokens, Tailwind config, and representative buttons/inputs/cards/icons.
- `js/currency_formatter.js` - browser currency formatter.
- `test/currency_formatter_test.dart` - formatter contract.

There is no `public/css/` directory. The only shared stylesheet is `css/style.css`; static HTML pages inline their tokens and Tailwind configuration instead.

## Parity At a Glance

| Area | Flutter | Web | Gap / action |
|---|---|---|---|
| Colors | 25 `AppColors` tokens | 13 `--fw-*` variables plus a Tailwind color map; `css/style.css` is a subset | Token sets drift; unify through one token source |
| Dark mode | `AppTheme.darkTheme` + `ThemeMode` | Tailwind `darkMode: "class"` configured, but zero `dark:` utilities in HTML | Web dark mode is not implemented |
| Radii | 6, 8, 10, 12, 16, 20, full | 8, 12, 16, full plus `--fw-card-radius: 16px`, `--fw-input-radius: 12px` | Mostly aligned; standardize 6/8/10/12/16/20/full |
| Type | Ad hoc 9-32px | Tailwind 10-30px | Adopt a named type scale |
| Touch targets | 48dp custom, 48dp `IconButton`, 32dp popup menu | 32-50px, commonly 36/40/44 | Use 44px minimum, 48px for primary |
| Currency | Dart formatter exists but widgets use direct `NumberFormat` | JS formatter exists; HTML uses inline `toLocaleString` and hardcoded strings | Centralize formatter usage and add tabular figures |
| Icons | Material Icons (`Icons.*`) | Material Symbols Outlined | Different fonts; standardize one family and size scale |
| Elevation | 2% black, 6 blur, 2 offset, or none | `shadow-xs`/`sm`/`md`/`2xl` utilities | Define numeric elevation tokens |

---

## 1. Color Tokens

### 1.1 Brand, neutral, and surface tokens

| Token | Flutter (`AppColors`) | Web (`--fw`, CSS, or Tailwind) | Primary use |
|---|---|---|---|
| Primary | `#00236F` | `--fw-primary: #00236f`; Tailwind `primary: #00236f` | Primary buttons, links, active navigation, focus borders |
| Primary container | `#1E3A8A` | `--fw-primary-container: #1e3a8a`; Tailwind `primary-container` | Gradient starts, selected surfaces, subtle primary fills |
| On primary | `#FFFFFF` | `--on-primary: #ffffff`; Tailwind `on-primary` | Text and icons on primary |
| Secondary | `#006C49` | `--fw-secondary: #006c49`; Tailwind `secondary: #006c49` | Growth/success accents, deposit buttons, completed states |
| Secondary container | `#6CF8BB` | Tailwind `secondary-container: #6cf8bb` | Secondary badges and highlights |
| Secondary fixed | `#6FFBBE` | `--secondary-fixed: #6ffbbe` (CSS); Tailwind `secondary-fixed` | Status dots, accents, dark-mode secondary |
| On secondary fixed | `#002113` | `--on-secondary-fixed: #002113` (CSS only) | Text on fixed-secondary accents |
| Surface | `#FAF8FF` | `--fw-surface: #faf8ff`; Tailwind `surface`; CSS `--surface` | Page background |
| Surface low | `#F4F3FA` | `--fw-surface-low: #f4f3fa`; Tailwind `surface-container-low`; CSS `--surface-low` | Inset fields, callouts, quiet tiles |
| Surface lowest | `#FFFFFF` | `--fw-card-bg: #ffffff`; Tailwind `surface-container-lowest: #ffffff`; CSS `--surface-lowest` | Cards, inputs, modals |
| Surface container | `#EEEDF4` | Tailwind `surface-container: #eeedf4` | Divider-backed sections, quiet tiles |
| Surface high | `#E9E7EF` | CSS `--surface-high: #e9e7ef`; Tailwind `surface-container-high: #e9e7ef` | Hover tiles, raised quiet surfaces |
| Surface highest | `#E3E1E9` | Tailwind `surface-container-highest: #e3e1e9` | Selected theme/control tracks |
| Text primary | `#0F172A` | `--fw-text-primary: #0F172A`; Tailwind `text-primary: #0F172A` | Headings, amounts, strong labels |
| Text muted | `#64748B` | `--fw-text-muted: #64748B`; Tailwind `text-muted: #64748B`; CSS `--text-muted` | Helper text, metadata, inactive labels |
| On surface | `#1A1B21` | Tailwind `on-surface: #1A1B21`; CSS `--on-surface: #1a1b21` | Default body and app-bar text |
| On surface variant | `#444651` | Tailwind `on-surface-variant: #444651`; CSS `--on-surface-variant: #444651` | Secondary body and supporting copy |
| Border neutral | `#E2E8F0` | `--fw-border: #E2E8F0`; Tailwind `border-neutral: #E2E8F0`; CSS `--border-neutral` | Card and input borders |
| Outline | `#757682` | Tailwind `outline: #757682` | Inactive icons, placeholders, subtle separators |
| Outline variant | `#C5C5D3` | Tailwind `outline-variant: #c5c5d3` | Dividers and inactive controls |
| Growth mint subtle | `#D1FAE5` | `--growth-mint-subtle: #D1FAE5`; Tailwind `growth-mint-subtle` | Completed/success backgrounds |
| Alert coral | `#EF4444` | `--fw-alert-coral: #EF4444`; Tailwind `alert-coral: #EF4444` | Overdue/destructive accents, error icons |
| Alert coral subtle | `#FEE2E2` | Tailwind `alert-coral-subtle: #fee2e2` | Error backgrounds and banners |
| Error | `#BA1A1A` | CSS `--error: #ba1a1a` | Validation text and input error borders |

`css/style.css` defines a subset of the web tokens. It is missing `secondary-container`, `primary-fixed-dim`, `surface-container`, `surface-container-highest`, `outline`, `outline-variant`, and `alert-coral-subtle`. The static HTML pages use `--fw-*` names and a Tailwind color map, while `css/style.css` uses unprefixed `--*` names. This is a naming and coverage gap, not a color-value gap for the shared tokens.

### 1.2 Semantic and status tokens

| Meaning | Flutter | Web | Notes |
|---|---|---|---|
| Success | `secondary` `#006C49` on `growthMintSubtle` `#D1FAE5` | `text-secondary` on `bg-growth-mint-subtle` | Completed goals, savings, positive deltas. Contrast: 5.71:1 |
| Warning | No dedicated warning token. Overdue uses `alertCoral` `#EF4444` | Receipt tips use Tailwind amber-50/amber-200/amber-900; negative KPIs use `rose-300` | Warning is not centralized. Recommended target: `#B45309` text on `#FEF3C7` background |
| Error | `error` `#BA1A1A` for validation text and input borders; `alertCoral` `#EF4444` for destructive/overdue accents | `alert-coral` `#EF4444`, `rose-300` for negative values, red-50/red-200 banners | Recommended: `#BA1A1A` for text, borders, and white-text destructive fills; `#EF4444` for icons and large graphics only |
| Info | `primary` `#00236F` and `primaryFixedDim` `#B6C4FF` | Blue-600/blue-900 actions, indigo/violet AI surfaces, `primary-fixed-dim` | Recommended: `#1D4ED8` text on `#EFF6FF` |

`#EF4444` on white measures 3.76:1, which fails WCAG AA for normal text (it passes only the 3:1 large-text/graphics threshold). Use it for icons, charts, and large graphics; use `#BA1A1A` (6.46:1 on white) for text and borders.

### 1.3 Light and dark mode

**Flutter**
- Light: scaffold `#FAF8FF`, cards `#FFFFFF`, borders `#E2E8F0`, text `#1A1B21`/`#0F172A`.
- Dark: scaffold and surface `#0F172A`, cards `#1E293B`, borders `Colors.white` at 12% opacity, primary `#B6C4FF`, secondary `#6FFBBE`, app-bar text white.
- `ThemeProvider` persists `profile_theme_preference` as `light`, `dark`, or `system`; the default is `ThemeMode.system`.
- Known issue: `darkTheme` reuses `inputDecorationTheme` from the light theme, so dark inputs remain white with `#E2E8F0` borders. Recommended dark input fill: `#1E293B`; border: `rgba(255,255,255,0.12)`; hint/label: `#CBD5E1`.

**Web**
- The Tailwind config sets `darkMode: "class"`, but the inspected pages contain no `dark:` utilities and no dark token overrides. The portal is light-only in practice.
- Recommended dark web tokens: surface `#0F172A`, surface container `#1E293B`, border `rgba(255,255,255,0.12)`, text `#FFFFFF`, muted `#CBD5E1`, primary `#B6C4FF`, secondary `#6FFBBE`, error `#FCA5A5`, error subtle `#7F1D1D`.

### 1.4 WCAG 2.1 AA contrast notes

Ratios were computed from the sRGB values above. AA normal text requires 4.5:1; AA large text requires 3:1; AAA normal text requires 7:1.

| Foreground | Background | Ratio | Result |
|---|---|---:|---|
| `#FFFFFF` | `#00236F` | 14.29 | AAA |
| `#0F172A` | `#FAF8FF` | 16.95 | AAA |
| `#64748B` | `#FAF8FF` | 4.52 | AA (normal) |
| `#64748B` | `#FFFFFF` | 4.76 | AA (normal) |
| `#006C49` | `#D1FAE5` | 5.71 | AA (normal) |
| `#BA1A1A` | `#FFFFFF` | 6.46 | AA (normal) |
| `#BA1A1A` | `#FEE2E2` | 5.29 | AA (normal) |
| `#EF4444` | `#FFFFFF` | 3.76 | Large text/graphics only |
| `#757682` | `#FFFFFF` | 4.50 | AA (normal) |
| `#1A1B21` | `#FFFFFF` | 17.18 | AAA |
| `#444651` | `#FFFFFF` | 9.37 | AAA |
| `#B6C4FF` | `#0F172A` | 10.48 | AAA |
| `#6FFBBE` | `#0F172A` | 13.79 | AAA |
| `#FFFFFF` | `#0F172A` | 17.85 | AAA |
| `#FFFFFF` | `#1E293B` | 14.63 | AAA |

Notes:
- `#64748B` is just above the AA normal-text threshold on both surface and card white. Do not use it for small text over tinted or image backgrounds without re-checking.
- `#757682` meets AA exactly at 4.50:1. Avoid reducing its weight or size for essential labels.
- Do not place white text on `#EF4444` for normal-size labels; use `#BA1A1A` for destructive fills or reserve `#EF4444` for icons/graphics.
- All dark-mode pairs above exceed AAA. Verify any new dark surface pairing before use.

---

## 2. Typography Scale

### 2.1 Font family and fallbacks

- **Flutter:** Google Fonts Inter via `GoogleFonts.interTextTheme()` in both `AppTheme.lightTheme` and `AppTheme.darkTheme`. The app comment states Inter is applied app-wide. Fallback is the platform/Material font stack supplied by Google Fonts.
- **Web:** Google Fonts Inter with weights 400, 500, 600, 700, and 800, loaded from `fonts.googleapis.com`. Fallback stack is `Inter, sans-serif` (some pages add system-ui/BlinkMacSystemFont via `css/style.css` and `-apple-system`/`BlinkMacSystemFont`). Material Symbols Outlined is loaded separately for icons.
- No serif, monospace, or display font is used in the inspected surfaces.

### 2.2 Observed and recommended type scale

The repo does not define named type tokens. The table records observed usages and a recommended target so the next pass can converge on one scale. Values are `size / weight / letterSpacing / lineHeight`.

| Role | Flutter current | Web current | Recommended target |
|---|---|---|---|
| Display | 32 / 700 / -0.5 / 1.1 (balance and hero figures) | 30 / 700 (`text-3xl`); 24 for compact heroes | 32 / 700 / -0.5 / 1.1 |
| H1 | 24 / 700 / -0.4 / 1.2; 28 / 800 / -0.5 / 1.1 for profile names | 24 / 700 (`text-2xl`) | 24 / 700 / -0.4 / 1.2 |
| H2 | 20 / 700 / -0.3 / 1.25; 18 / 700 / -0.2 / 1.3 | 18-24 / 700 (`text-lg` to `text-2xl`) | 20 / 700 / -0.3 / 1.25 |
| Title | 16 / 700 / 0 / 1.35; 18 / 700 | 16-18 / 600-700 (`text-base`/`text-lg`) | 18 / 700 / -0.2 / 1.3 |
| Body large | 16 / 400-600 / 0 / 1.45 | 16 / 400 (`text-base`) | 16 / 400 / 0 / 1.5 |
| Body | 14 / 400-600 / 0 / 1.45 | 14 / 400 (`text-sm`) | 14 / 400 / 0 / 1.5 |
| Body small | 13 / 400-600 / 0 / 1.4 | 12 / 400 (`text-xs`) or 14 | 13 / 400 / 0 / 1.4 |
| Label | 12 / 600 / 0 / 1.3 | 12 / 600 (`text-xs`) | 12 / 600 / 0 / 1.3 |
| Caption | 11 / 500 / 0.5 / 1.3 | 11-12 / 500 (`text-[11px]`/`text-xs`) | 11 / 500 / 0.5 / 1.3 |
| Micro / uppercase | 9-10 / 700-800 / 0.5-1 / 1.2 | 10 / 700 (`text-[10px]`) | 10 / 700 / 0.5 / 1.2 |

Observed weights: 400 (normal), 500, 600, 700, and 800 (bank monograms). Observed letter spacing: -0.5, -0.4, -0.3, -0.2, 0.5, 0.6, 1, 1.1, and 1.5. Observed line heights: 1.2, 1.3, 1.38, 1.4, 1.45, and 1.5.

Web line height comes from Tailwind's size-paired defaults (for example `text-xs` 12/1rem, `text-sm` 14/1.25rem, `text-base` 16/1.5rem, `text-lg` 18/1.5rem, `text-2xl` 24/2rem). A few pages use explicit `leading-relaxed`. Flutter sets `height` explicitly on most body/copy styles.

Do not use 12px (`text-xs`) for primary body copy. Use 14px for body and reserve 12px for helpers, metadata, and captions.

### 2.3 Numeric and currency formatting

**Formatter behavior**

| Currency | Symbol | Decimals |
|---|---|---:|
| MYR (default) | `RM` | 2 |
| USD | `$` | 2 |
| SGD | `S$` | 2 |
| EUR | `€` | 2 |
| GBP | `£` | 2 |
| JPY | `¥` | 0 |

Both `lib/utils/currency_formatter.dart` and `js/currency_formatter.js` implement the same contract: default to MYR, accept a currency code, clamp invalid/non-finite input to zero, use `-` for negatives, group thousands with commas, and return `RM 1,234.56` for 1234.56 MYR. The Dart test asserts exactly that output.

**Current usage gap**
- `formatCurrency` has no call sites in `lib/`. Widgets instead use `NumberFormat.currency(symbol: 'RM ', decimalDigits: 2)` directly in `goal_card.dart`, `monthly_category_breakdown_card.dart`, `dashboard_screen.dart`, and `transaction_card.dart`, which produces the same `RM 1,234.56` shape for RM amounts.
- HTML uses inline `toLocaleString("en-MY", { minimumFractionDigits: 2, maximumFractionDigits: 2 })` in `dashboard.html`, `public/dashboard.html`, `insights.html`, `public/insights.html`, `summary.html`, and `public/summary.html`, plus hardcoded strings such as `RM 0.00`, `+RM 0`, `RM 3,900`, and `RM 7.00`. Some values are rounded to whole ringgit, while others use two decimals.
- `js/currency_formatter.js` exists but the inspected pages do not consistently call it.

**Rules**
- Default to MYR with two decimals and an `RM ` prefix and a space: `RM 1,234.56`.
- Use the currency metadata for non-MYR; JPY uses zero decimals.
- Prefix negatives with `-`; do not use parentheses or a localized minus sign unless the platform requires it.
- Use the same formatter on both platforms. Add unit tests for zero, negative, JPY, and unknown currency fallback to MYR.
- Apply tabular figures to numeric/amount surfaces: CSS `font-variant-numeric: tabular-nums;` and Flutter `FontFeature.tabularFigures()`. Neither is currently used anywhere in the inspected code.

---

## 3. Spacing & Layout

### 3.1 Grid and spacing scale

- Web base grid is 4px (`0.25rem`), matching the Tailwind spacing scale. `css/style.css` does not define a spacing variable, so spacing is expressed with utility classes.
- Flutter spacing is empirical: 4, 8, 10, 12, 14, 16, 20, and 24 are used. There is no centralized spacing constant besides the page/card/section values below.

| Token | Value | Flutter usage | Web usage |
|---|---:|---|---|
| xs | 4px | Tight icon/label gaps | `p-1`, `gap-1`, `space-y-1` |
| sm | 8px | `SizedBox(width/height: 8)` | `p-2`, `gap-2`, `p-2.5` is 10px |
| md | 12px | `SizedBox` 12, input vertical padding 14 | `p-3`, `gap-3` |
| lg | 16px | `AppTheme.cardPadding`, `sectionSpacing`, page horizontal padding | `p-4`, `gap-4`, `px-4` |
| xl | 20px | Modal/sheet padding where used | `p-5` |
| 2xl | 24px | Screen section breaks | `p-6`, `px-6` at `sm` |

Page and component constants in Flutter:
- `AppTheme.maxContentWidth` = 640
- `AppTheme.pageHorizontalPadding` = 16
- `AppTheme.pageVerticalPadding` = 12
- `AppTheme.sectionSpacing` = 16
- `AppTheme.cardPadding` = 16
- `AppTheme.inputBorderRadius` = 12
- `AppTheme.cardBorderRadius` = 16
- `AppTheme.pillBorderRadius` = 20

Web equivalents:
- `--fw-shell-max-width: 640px`
- `--fw-card-radius: 16px`
- `--fw-input-radius: 12px`
- Page padding: `px-4` (16) by default, `sm:px-6` (24) at small breakpoints; safe-area bottom fallback 16px via `.pb-safe`.
- Component gaps: `gap-1.5` (6), `gap-2` (8), `gap-2.5` (10), `gap-3` (12), `gap-4` (16). The quick-services grid uses `gap-0.625rem` (10).

### 3.2 Radii, borders, and elevation

| Token | Flutter | Web |
|---|---|---|
| Small / bank badge | 6 (bank monogram) | `--radius-sm: 0.5rem` (8); `rounded-md` |
| Medium / input | 12 (`AppTheme.inputBorderRadius`) | `--radius-md: 0.75rem` (12); `--fw-input-radius: 12px`; `rounded-xl` |
| Large / card | 16 (`AppTheme.cardBorderRadius`) | `--radius-lg: 1rem` (16); `--fw-card-radius: 16px`; `rounded-2xl` |
| Pill / badge | 20 (`AppTheme.pillBorderRadius`); 10 for small badges | `rounded-full` (9999px); `rounded-lg` for small pills |
| Sheet / dialog top | 20 (`Radius.circular(20)` on bottom sheets and dialogs) | Modal shells use `rounded-2xl` (16); some popups use `rounded-xl` (12) |
| Full | `BorderRadius.circular(9999)` equivalents | `--radius-full: 9999px`; `rounded-full` |

Standard card border: 1px `#E2E8F0` in Flutter and `border-border-neutral` in web. Input border: 1px neutral by default, 1.2px error, 1.5px primary focus. Flutter cards use `boxShadow: Colors.black.withValues(alpha: 0.02)`, `blurRadius: 6`, `offset: Offset(0, 2)`, and `elevation: 0` in `ThemeData`. Web uses Tailwind `shadow-xs`, `shadow-sm`, `shadow-md`, and `shadow-2xl`; there is no numeric elevation token. Recommended target: elevation 0 (border only), 1 (1px/2% blur), 2 (6/2), and 3 (modal/dialog).

### 3.3 Breakpoints and responsive behavior

- Web defines one explicit breakpoint: `@media (min-width: 520px)` in `dashboard.html` and `public/dashboard.html`, which changes the quick-services grid from 2 to 3 columns and makes a wide service card span one column. Tailwind CDN defaults also provide `sm` 640, `md` 768, `lg` 1024, `xl` 1280, and `2xl` 1536.
- Flutter uses a single content cap of 640 via `ResponsivePageContainer` and a single scrolling column; it does not define named viewport breakpoints. The legacy `css/style.css` `.mobile-screen` caps at 430px for the embedded mobile wrapper.
- Safe areas: web uses `env(safe-area-inset-bottom, 16px)` and `env(safe-area-inset-top, 16px)` through `.pb-safe`/`.pt-safe`; Flutter uses `SafeArea` in the account picker and system insets in scaffolds.

---

## 4. Button Styles

### 4.1 Flutter implementations

| Variant | Implementation | Appearance | Size / padding | States |
|---|---|---|---|---|
| Primary filled | `ElevatedButton`/`FilledButton` with `backgroundColor: AppColors.primary`, `foregroundColor: AppColors.onPrimary` | Navy `#00236F` fill, white text, 12 radius | 48dp height for submit/full-width actions; 24/12 padding on profile confirm; 14/700 label | M3 state overlay; disabled when `onPressed` is null; loading uses a 18px spinner with 2 stroke in the transaction dialog and data-privacy export |
| Secondary outlined | `OutlinedButton.icon` with 1px or 1.2px `AppColors.borderNeutral`, white/`surfaceContainerLowest` fill, 12 radius | Neutral border, primary icon/label, 18 icon | 48dp minimum; 16/12 padding; 14/600 label | Default neutral; primary hover via M3; disabled state from `onPressed` null |
| Text / ghost | `TextButton` and `TextButton.icon` | No fill or border; primary or `onSurfaceVariant` label; 17-20 icon | Label 13-14; 8px icon gap | M3 state overlay; used for "Generate insight", "Refresh insight", "Retry", and "Clear Filter" |
| Destructive | `FilledButton`/`ElevatedButton` with `AppColors.alertCoral` or `AppColors.error` | `#EF4444` or `#BA1A1A` fill, white text, 12 radius | 48dp full-width where used | Destructive confirmation dialogs and reset actions; loading state where export/action is in progress |
| Loading / disabled | `onPressed: null` plus `CircularProgressIndicator` (18dp, 2 stroke) or `SizedBox` placeholder | Preserved container size; spinner replaces label/content | Same as parent | Prevent double submit; spinner is white on primary |

Examples: `login_screen.dart:157-171` (primary sign-in), `profile_screen.dart:100-108` (primary confirm, 24/12 padding), `add_edit_transaction_dialog.dart:535-563` (48dp primary submit with spinner), `budgets_screen.dart:710-728` (48dp outlined add-goal), `login_screen.dart:739-759` (48dp outlined email/password entry), `profile_screen.dart:603-605` (coral destructive action), `dashboard_screen.dart:130` (error-filled action), `ai_purchase_insight_card.dart:164-178` and `monthly_category_breakdown_card.dart:247` (text buttons).

### 4.2 Web implementations

| Variant | Implementation | Appearance | Size / padding | States |
|---|---|---|---|---|
| Primary | `bg-primary text-white rounded-lg` or `rounded-xl`, `font-bold`, `shadow-md` | `#00236F` fill, white text, 8 or 12 radius | `min-h-[48px]` or `min-h-[50px]`; `px-4`/`px-3`; `text-sm` (14) or `text-xs` (12) | `hover:bg-primary-container` (`#1E3A8A`), `active:scale-[0.99]`/`[0.98]`, focus via parent `focus-within`/ring |
| Secondary / outline | `border border-slate-200/300 bg-white or bg-surface-container-low text-text-primary rounded-lg or xl` | Neutral border, neutral/primary text, 8 or 12 radius | `h-9` (36), `h-10` (40), or `px-3.5 py-2`; `text-xs` (12) | `hover:bg-surface-container`, `hover:border-primary`, `focus:border-primary` |
| Ghost / text | `text-text-muted hover:text-text-primary bg-transparent rounded-full` | Transparent, muted label/icon | `p-1.5` icon toggles; `text-[11px]` links | `hover:text-text-primary`, `transition-colors` |
| Destructive | `bg-alert-coral text-white`, `border-alert-coral`, or `bg-alert-coral-subtle/50 text-alert-coral` | Coral fill or subtle coral fill with coral text | `px-3 py-2`/`py-2`, `rounded-xl`, `text-xs` (12) | Hover/subtle variants; selected expense/income type toggles use 2px borders |
| Loading / disabled | No shared loading style observed; disabled state not standardized | Spinner or label change only | Preserves height where used | Recommend spinner + `aria-busy` + disabled attribute; do not collapse height |

Examples: `login.html:201` (48dp primary submit), `login.html:137` (50dp white Google button), `summary.html:209` (36px primary Add Goal), `summary.html:343-344` (40px Cancel/Save), `transactions.html:233-237` (secondary Show All Months and primary Add New Transaction), `summary.html:272` (full-width outline view-all), `login.html:184` (20px password toggle with `p-1.5`).

### 4.3 States and touch targets

- **Hover:** web uses `hover:bg-primary-container`, `hover:bg-surface-container`, `hover:text-text-primary`, and `hover:bg-primary/5`. Flutter relies on M3 state layers; custom containers use `InkWell` ripples where interactive.
- **Pressed/active:** web uses `active:scale-[0.99]`, `[0.98]`, or `[0.95]`. Flutter uses M3 pressed state; the transaction dialog does not add a custom scale.
- **Focus:** web uses `focus-within:border-primary` on composite login fields and `focus:border-primary` plus `focus:ring-2 focus:ring-primary/10` on modal inputs. Flutter uses 1.5px primary borders and M3 focus states.
- **Disabled:** Flutter uses `onPressed: null`; the monthly card disables the next-month arrow when the selected month is current. Web has no shared disabled token in the inspected markup; use native `disabled`/`aria-disabled` plus a muted fill and 38-50% opacity.
- **Loading:** Flutter uses a 18dp spinner with a 2 stroke in the transaction submit and data export. Web has no shared loading button style; recommend preserving the button's min-height and swapping the label for a spinner with `aria-busy="true"`.
- **Touch targets:** Flutter custom buttons are 48dp, `IconButton` defaults to 48dp, and the goal popup menu is constrained to 32x32. Web ranges from 32px (month nav and password toggle) to 50px (Google button), with 36/40px secondary actions. Recommended minimum: 44x44 for all icons and secondary actions, 48x48 for primary actions; expand hit areas with padding rather than enlarging visible icons.

---

## 5. Input States

### 5.1 Flutter

The central `AppTheme.inputDecorationTheme` applies to `TextField`s that do not override their decoration:
- Fill: always true, `AppColors.surfaceContainerLowest` (`#FFFFFF`).
- Content padding: 16 horizontal, 14 vertical.
- Label and hint: 14px, `AppColors.textMuted` (`#64748B`).
- Error/helper text: 12px; error color `AppColors.error` (`#BA1A1A`).
- Border radius: 12 (`AppTheme.inputBorderRadius`).
- Default/enabled: 1px `#E2E8F0`.
- Focused: 1.5px `#00236F`.
- Error: 1.2px `#BA1A1A`; focused error: 1.5px `#BA1A1A`.
- Effective height is approximately 50dp with 14px text (14 top/bottom padding + line height + border).

The `AccountSelectorField` is a custom input-like control:
- 12 radius, white fill, 1px neutral border (1.2px when `errorText` is set).
- 16/14 padding, 20px leading icon, 12px gap to the value.
- Selected value 14/500 in `onSurface`; placeholder 14/normal in `textMuted`.
- Selected account-type chip: 11/600 primary on primary at 8% opacity, 8 radius, 8/2 padding.
- Chevron 20px `textMuted`; error helper 12px `AppColors.error`, 6px gap and 12px left inset.
- The picker sheet uses a 20px top-radius modal, 16/12/16 padding, 40x4 handle, and 14/16 titles.

The search field inside the bank picker uses a plain `TextField` with a search prefix and clear button; it inherits the central input theme unless overridden.

### 5.2 Web

| Surface | Implementation | Default | Focused | Filled | Error | Disabled / read-only |
|---|---|---|---|---|---|---|
| Login composite | Outer white `rounded-lg` (8), 1px neutral border, `shadow-sm`, `focus-within:border-primary`; inner `py-3 text-sm` (14), `pl-10 pr-4` | White field, muted placeholder (`text-outline`) | Border turns primary; shadow/transition | White | No field-level error border observed; form errors use alert banners | Not observed |
| Modal/summary inputs | `h-11` (44), `rounded-xl` (12), 1px neutral border, `px-3 text-sm` (14), `focus:border-primary focus:ring-2 focus:ring-primary/10` | White or transparent on surface | Primary border + ring | White | No standardized field error border; error banners use `bg-alert-coral-subtle text-alert-coral rounded-lg px-3 py-2 text-xs` | Not observed |
| Transactions search | `py-2 text-xs` (12), `rounded-xl` (12), `bg-surface-container-low`, `border-slate-200`, `pl-9 pr-8` | Surface-low fill, slate placeholder | `focus:border-primary`, `focus:bg-white` | Surface-low | Not observed | Not observed |
| Date/number/category/account pickers | `h-11` or `py-2.5`, `rounded-xl` (12), neutral border, `text-sm`/`text-xs` | White or surface-low | Primary border/ring | White/surface-low | Not observed | Not observed |

Web error presentation is mostly banner-based (for example `summary.html` form error boxes and `transactions.html` alert banners) rather than a consistent field border/helper pairing. Placeholder colors vary between `text-outline` (`#757682`) and default browser/slate grays.

### 5.3 Parity notes

- Flutter has explicit default, focused, error, and focused-error borders plus 12px helper text. Web has focus and filled states but an inconsistent error treatment and no read-only/disabled standard.
- Radius differs inside the login composite: 8px outer shell versus 12px on modal and transaction inputs. Recommended unified input radius is 12px.
- Height differs: the login composite and modal inputs are about 44px, while the transactions search is about 38px. Recommended minimum is 44px for all inputs and 48px for primary search/amount fields.
- Recommended unified spec: white (or `#1E293B` dark) fill, 12 radius, 1px neutral border, 16/14 padding, 14px label/value, 12px helper/error, 1.5px primary focus, 1.2/1.5px error border, inline error text plus an error banner for form-level failures, disabled at 38-50% opacity with `not-allowed` cursor, and read-only with `surface-low` fill and no editable caret.

---

## 6. Card Styles

### 6.1 Flutter

| Variant | Background | Border | Radius | Padding | Elevation / shadow | Notes |
|---|---|---|---|---|---:|---|
| Standard | `#FFFFFF` (`surfaceContainerLowest`) | 1px `#E2E8F0` | 16 | 16 | Elevation 0; black 2% alpha, 6 blur, 2 offset | `AppTheme.cardDecoration()` is configurable for color, border, radius, and width |
| Interactive / status | GoalCard: white for in-progress, `#D1FAE5` for completed, `#FEE2E2` for overdue | 1.2px; neutral for in-progress, secondary 40% for completed, coral 50% for overdue | 16 | 16 | Same subtle shadow | 40x40 accent tile at 10-12% accent, 10 radius; 8px progress track with 8 radius; status badge 11/700 on 10 radius |
| AI / summary data | `#FFFFFF` | 1px neutral | 16 | 16 | Border only (no shadow) | `AiPurchaseInsightCard` and `MonthlyCategoryBreakdownCard` use white, border, 16 radius, 16 padding |
| Summary / highlight | Gradient from `primaryContainer` to `primary` in dashboard surfaces | Usually none or a subtle border | 16 | 16 | Elevation 0 or subtle shadow | White display text, 32px figures with -0.5 tracking |
| Empty | `#FFFFFF` or `surfaceContainerLow` | 1px neutral | 16 | 24 vertical | None | 34px muted pie/chart icon at 70% opacity, 13px muted message |
| Error | Card background | Neutral or error accent | 16 | 16-20 vertical | None | `cloud_off_outlined` in `AppColors.error`, 13px muted text, Retry text button |

`GoalCard` adds a 40x40 icon tile, 10 radius, 12% accent fill, 22px accent icon, and an 8px progress bar. `MonthlyCategoryBreakdownCard` uses 36x36 category tiles, 18px icons, 6px progress, and 24px vertical empty state.

### 6.2 Web

| Variant | Background | Border | Radius | Padding | Shadow | Notes |
|---|---|---|---|---|---|---|
| Standard | `#FFFFFF` | 1px `border-border-neutral` (`#E2E8F0`) | 16 (`rounded-2xl`) | 16 (`p-4`) | `shadow-sm` | Modals use 16 radius (`rounded-2xl`), 20 padding (`p-5`), `shadow-2xl`, and 1px `border-slate-200` |
| Interactive / hover | Same white surface | Same neutral border | 16 | 14-16 (`p-3.5`/`p-4`) | `shadow-sm` -> `hover:shadow-md`, `transition-all` | Transaction rows, goal cards, and list cards lift on hover; menu popups use 12 radius, 16 padding, `shadow-xl` |
| Summary / highlight | Gradient `from-primary-container to-primary`, white text | None or subtle | 16 | 16 | `shadow-md` | Inner stat tiles use `bg-white/10`, `backdrop-blur-sm`, 12 radius, 10 padding |
| Empty | `#FFFFFF` or `bg-surface-container-low` | 1px neutral | 16 (`rounded-2xl`) or 12 (`rounded-xl`) | 28-32 (`py-7`/`p-8`) | None or `shadow-sm` | Transactions empty: 56x56 slate-100 tile, 28px icon, 12px gap, 14px/700 heading, 12px body. Summary goals empty: 12 radius, 28 vertical padding, 36px icon at 30% primary, 14px/700 message plus 12px subtext |
| Error | `#FFFFFF` or alert subtle | Neutral or coral border | 12-16 | 12-16 | None | Alert banners use `bg-alert-coral-subtle`, `text-alert-coral`, 12 radius, 12/8 padding, 12px semibold |

Examples: `public/summary.html:120` (month selector card), `:136` (gradient KPI), `:165` (budget card), `:198` (goals card), `:220`/`:237`/`:254` (breakdown/AI cards), `:310` (modal), `:574` (empty goals), `:599` (interactive goal card). `public/transactions.html:121` (search/filter card), `:226` (empty state), `:1230` (interactive transaction row).

### 6.3 Parity notes

- Flutter's standard card shadow is extremely subtle (2% black, 6 blur, 2 offset) and many data cards omit shadow entirely. Web's `shadow-sm`/`md`/`2xl` scale is stronger and more varied.
- Flutter status cards tint the whole card background; web cards usually stay white and tint only the icon tile, with a status-colored border. This is a real visual difference for completed/overdue goals.
- Flutter modals/sheets use 20 radius; web modals use 16 radius in the inspected markup. Recommended unified card radius: 16 for standard/data cards, 20 for modals/sheets, 12 for inputs/popups, full for pills.
- Recommended unified card spec: white (or `#1E293B` dark) fill, 1px neutral border, 16 radius, 16 padding, elevation 0 for standard and elevation 1/2 for interactive hover, with a separate 20 radius and 20 padding for modals.

---

## 7. Icon Rules

### 7.1 Library and styles

- **Flutter:** Material Icons via `Icons.*`. The codebase mixes outlined and rounded styles, for example `payments_outlined`, `account_balance_outlined`, `savings_rounded`, `check_circle_rounded`, `warning_rounded`, `auto_awesome`, `more_vert`, and `chevron_right`.
- **Web:** Material Symbols Outlined via the Google Fonts stylesheet (`opsz,wght,FILL,GRAD` axes). Inspected usage is predominantly outlined; the stylesheet exposes FILL/GRAD axes but classes do not set filled variants.
- The two platforms use different icon fonts. Glyph shapes, weights, and optical sizing are not guaranteed to match.

### 7.2 Sizes, color, and spacing

| Context | Flutter | Web |
|---|---|---|
| Standard UI icon | 18-22px (18 menu/tiles, 20 account/chevron, 22 goal/insight) | 16-24px (`text-[16px]` to `text-[24px]`); 18 common, 20 for search/tiles, 22 for navigation, 24 for headers |
| Small / badge icon | 14-18px | 14-17px |
| Empty state | 34px pie/chart icon | 28-36px (28px receipt icon in transactions empty; 36px savings icon in summary empty) |
| Color pairing | Primary for active/selected/insight; `textMuted` for inactive/metadata; secondary/coral for status; white on primary; `onSurface` for headings | Same semantic pairing; white on primary, muted for inactive, primary on 8-12% tinted tiles, secondary/coral for status |
| Background | 8-12% accent tint on 36-40px tiles; 12% primary for chips | `bg-primary/10`, `bg-secondary/10`, `bg-alert-coral/10`, `bg-white/10` on gradients |
| Spacing with text | 8-12px gaps (`SizedBox` 8/10/12); 10px after a 20px icon | `gap-1.5` (6), `gap-2` (8), `gap-2.5` (10), `gap-3` (12); input left padding 10-12px with icon at 12-16px |
| Bank monogram | 34x24 tile, 6 radius, 9/800, -0.2 tracking | Not applicable (logo images instead) |

### 7.3 Touch targets and parity

- Flutter `IconButton` defaults to a 48dp touch target; the goal popup menu is constrained to 32x32, and some custom icons are 17-22px inside larger tap areas.
- Web navigation buttons are 44px high with 22px icons; month-nav and password-toggle controls are 32px or `p-1.5`. Recommended minimum: 44x44 for all icon buttons, 48x48 for primary/destructive icons, with an invisible hit-area padding when the visible icon is smaller.
- Recommended icon scale: 16px badges/metadata, 18px dense controls, 20px standard, 24px headers/empty, 34px empty-state illustration. Use one family across platforms if possible; otherwise document the mapping and avoid assuming pixel-identical glyphs.

---

## Parity Gaps and Recommended Unified Targets

| Gap | Current state | Recommended unified target | Files / notes |
|---|---|---|---|
| Dark mode | Flutter has a full dark theme; web has `darkMode: "class"` but no dark utilities | Add dark tokens and `dark:` variants; mirror `AppTheme.darkTheme`; include dark input fill/border | `lib/theme/app_theme.dart`, `lib/providers/theme_provider.dart`; all HTML |
| Shared stylesheet | `css/style.css` is linked only by `login.php`/`register.php`; static HTML duplicates tokens and Tailwind config | Create one stylesheet with CSS variables, link it from every page, and mirror the same values in `AppColors` | `css/style.css`, `login.html`, `public/*.html` |
| Token coverage | `css/style.css` lacks 7 tokens used by Flutter/Tailwind | Add `secondary-container`, `primary-fixed-dim`, `surface-container`, `surface-container-highest`, `outline`, `outline-variant`, `alert-coral-subtle` | `css/style.css` |
| Input radius and height | Login composite uses 8px; other web inputs use 12px; search is about 38px | 12px radius, 44px minimum height (48px for primary search/amount) | `login.html`, `public/summary.html`, `public/transactions.html`, `lib/theme/app_theme.dart` |
| Button heights | Web 32-50px; Flutter 40-48dp custom with 32dp popup | 44px minimum, 48px primary; 48dp Flutter; expand popup hit area to 44/48 | `login.html`, `summary.html`, `transactions.html`, `lib/widgets/goal_card.dart` |
| Type scale | Ad hoc 9-32px Flutter, 10-30px web | Named tokens: display 32, H1 24, H2 20, title 18, body large 16, body 14, body small 13, label 12, caption 11, micro 10 | `lib/theme/app_theme.dart`, inline HTML styles |
| Currency | Dart/JS formatters exist; widgets use direct `NumberFormat`; HTML uses inline `toLocaleString`/hardcoded strings; `formatCurrency` has no call sites | Route all amounts through one formatter; keep 2 decimals for MYR and 0 for JPY; add tabular figures | `lib/utils/currency_formatter.dart`, `js/currency_formatter.js`, `test/currency_formatter_test.dart`, HTML/widget call sites |
| Icons | Material Icons vs Material Symbols Outlined | Standardize one family or document a precise mapping; use 16/18/20/24/34 scale and 44/48 hit areas | `lib/widgets/**`, HTML `material-symbols-outlined` usage |
| Elevation | Flutter 2% black/6/2 or none; web `shadow-xs` through `shadow-2xl` | Define elevation 0-3 with consistent blur/offset; use elevation 0 for standard cards, 1-2 for hover, 3 for modals | `AppTheme.cardDecoration`, Tailwind shadow utilities |
| Error semantics | `#BA1A1A` for validation, `#EF4444` for destructive/overdue; web uses alert-coral and rose-300 | Use `#BA1A1A` for text, borders, and white-text fills; reserve `#EF4444` for accents/icons/graphics; use `#FEE2E2` for error surfaces | `AppColors`, `login.html`, `summary.html`, `transactions.html` |
| Warning semantics | No central warning token; amber/rose classes used ad hoc | Add `#B45309` on `#FEF3C7` (or the chosen brand amber pair) as the warning token | Web receipt/insight banners; Flutter overdue behavior |
| Dark input theme | Dark theme reuses light input fill/border | Dark fill `#1E293B`, border `rgba(255,255,255,0.12)`, hint/label `#CBD5E1` | `AppTheme.darkTheme`/`inputDecorationTheme` |

---

## Do / Don't

### Do

- Use token constants instead of hardcoded values:
  - Flutter: `backgroundColor: AppColors.primary`, `color: AppColors.textMuted`, `border: Border.all(color: AppColors.borderNeutral)`, `borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius)`.
  - Web: `bg-primary`, `text-text-muted`, `border-border-neutral`, `rounded-2xl`, and the CSS variables `--fw-primary`, `--fw-card-radius`, and `--fw-input-radius`.
- Reuse shared builders: `AppTheme.cardDecoration()` for standard cards, `AppTheme.inputDecoration()` for simple fields, and `ResponsivePageContainer` for 640px content.
- Keep form-level errors in a banner and field-level errors in the input border/helper pairing:
  - Flutter: `errorBorder`/`focusedErrorBorder` at 1.2/1.5px `#BA1A1A`, 12px helper text.
  - Web: `bg-alert-coral-subtle text-alert-coral rounded-lg px-3 py-2 text-xs` plus an inline field message.
- Use the currency formatter for new code: `formatCurrency(1234.56, 'MYR')` returns `RM 1,234.56`; preserve JPY zero decimals and the negative prefix.
- Use tabular figures for amount tables and dashboards: `font-variant-numeric: tabular-nums` in CSS, `FontFeature.tabularFigures()` in Flutter.
- Use 44px minimum hit areas for icon buttons; expand the tap area with padding rather than enlarging the visible glyph.

### Don't

- Don't hardcode `Color(0xFF00236F)` or `#00236f` in widgets/pages when a token exists.
- Don't use arbitrary values like `bg-[#00236f]` or `rounded-[13px]`; use the token scale (8/12/16/20/full).
- Don't use `text-xs` (12px) for primary body copy; use 14px body or 16px large body.
- Don't use `slate-900`/`slate-800` for product cards; reserve those for shell/canvas/dialog backgrounds (for example the public auth card).
- Don't treat a 32px icon button as a sufficient touch target; the month-nav and password-toggle controls need a larger hit area.
- Don't assume web dark mode is active: the Tailwind config enables class-based dark mode, but the inspected pages contain no dark utilities.
- Don't assume `css/style.css` is shared by static HTML: only `login.php` and `register.php` link it.
- Don't use white text on `#EF4444` for normal-size labels; use `#BA1A1A` for destructive fills or keep `#EF4444` for icons/graphics.
- Don't mix `NumberFormat.currency` and `formatCurrency` in the same surface; choose one formatter and test zero, negative, JPY, and unknown-currency fallback.
