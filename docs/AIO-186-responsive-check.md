# AIO-186 Responsive Layout — Verification Record

**Status:** Local verification complete (read-only audit + fixes applied).  
**Manual visual confirmation still required:** see "DevTools checks & screenshots to capture" below.

## Tested widths
`375px`, `390px`, `768px`, `1024px`, `1280px+`

## Parity table (HTML vs Flutter)

| Page | Width | Horizontal overflow | Header/navbar overlap | Modal clipping | Wide/filter lists | Desktop shell alignment (Flutter ↔ HTML) |
|------|-------|---------------------|------------------------|----------------|-------------------|-------------------------------------------|
| dashboard | 375px | [ ] | [ ] | [ ] | [ ] | [ ] |
| dashboard | 390px | [ ] | [ ] | [ ] | [ ] | [ ] |
| dashboard | 768px | [ ] | [ ] | [ ] | [ ] | [ ] |
| dashboard | 1024px | [ ] | [ ] | [ ] | [ ] | [ ] |
| dashboard | 1280px+ | [ ] | [ ] | [ ] | [ ] | [ ] |
| profile | 375px | [ ] | [ ] | [ ] | [ ] | [ ] |
| profile | 390px | [ ] | [ ] | [ ] | [ ] | [ ] |
| profile | 768px | [ ] | [ ] | [ ] | [ ] | [ ] |
| profile | 1024px | [ ] | [ ] | [ ] | [ ] | [ ] |
| profile | 1280px+ | [ ] | [ ] | [ ] | [ ] | [ ] |
| summary | 375px | [ ] | [ ] | [ ] | [ ] | [ ] |
| summary | 390px | [ ] | [ ] | [ ] | [ ] | [ ] |
| summary | 768px | [ ] | [ ] | [ ] | [ ] | [ ] |
| summary | 1024px | [ ] | [ ] | [ ] | [ ] | [ ] |
| summary | 1280px+ | [ ] | [ ] | [ ] | [ ] | [ ] |

**[ ] = pending manual DevTools confirmation**

## Fixes applied

### HTML (`dashboard.html`, `profile.html`, `summary.html` + `public/` mirrors)
- Added `@media (max-width: 480px)` — shell/bottom-nav max-width 100%; month pill `min-width` reduced to 110px.
- Added `@media (min-width: 768px)` — shell max-width 880px.
- Added `@media (min-width: 1280px)` — shell max-width 1100px; bottom nav converted from fixed mobile bar to static desktop bar.
- `summary.html`: removed duplicate `<main>` tag; savings-goals grid changed to `grid-cols-1 sm:grid-cols-2 lg:grid-cols-3`.
- `profile.html`: preset avatar grid changed to `grid-cols-2 sm:grid-cols-3 lg:grid-cols-6`; hero avatar `w-24 h-24` → `w-20 h-20 sm:w-24 sm:h-24`.

### Flutter (`lib/widgets/responsive_page_container.dart`, `lib/screens/dashboard_screen.dart`)
- `ResponsivePageContainer`: `effectiveMaxWidth()` returns 880px at ≥768px, 1100px at ≥1280px, else configured maxWidth.
- `dashboard_screen.dart`: Quick-action GridView uses 4 columns ≥768px, 3 columns ≥480px, 2 columns below.
- `dashboard_screen.dart`: Month-filter "All" button hidden below 480px width.

### `dart analyze`
- `lib/widgets/responsive_page_container.dart`: no issues.
- `lib/screens/dashboard_screen.dart`: no issues.

### HTML ↔ public/ mirror parity
- `dashboard.html` ↔ `public/dashboard.html`: MATCH
- `profile.html` ↔ `public/profile.html`: MATCH
- `summary.html` ↔ `public/summary.html`: MATCH

## DevTools checks & screenshots to capture (before opening PR)

Capture one screenshot per page per breakpoint (Mobile / Tablet / Desktop) and paste here:

1. **Mobile (375px / 390px):**
   - [ ] dashboard.html — month pill + greeting not clipped
   - [ ] profile.html — hero avatar not oversized; avatar preset grid not cramped
   - [ ] summary.html — no horizontal overflow; month pill fits
   - [ ] Flutter dashboard/profile — match HTML layout

2. **Tablet (768px / 1024px):**
   - [ ] shell expands to ~880px (no awkward narrow centering)
   - [ ] bottom nav static (not a floating mobile bar)
   - [ ] Flutter `ResponsivePageContainer` width matches HTML

3. **Desktop (1280px+):**
   - [ ] shell expands to ~1100px
   - [ ] bottom nav full-width static bar with bottom border
   - [ ] savings-goals grid 3 columns (summary)
   - [ ] avatar grid 6 columns (profile)
   - [ ] no horizontal overflow on any page

4. **Parity spot-checks:**
   - [ ] root HTML file identical to `public/` mirror (diff clean)
   - [ ] Flutter screen shell width equals HTML shell width at each breakpoint
