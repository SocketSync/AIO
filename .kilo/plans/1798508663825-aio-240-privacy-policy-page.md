# AIO-240: Add Privacy Policy Page — Implementation Plan

**Branch:** `aio-240-add-privacy-policy-page` (confirmed current via `git rev-parse --abbrev-ref HEAD`)
**Ticket:** AIO-240 "Add privacy policy page"
**Mode:** Plan only — no source files modified yet.

## Pre-flight (do before Act)

1. Branch confirmed as the Jira-created AIO-240 branch.
2. `git fetch origin` / alignment with `origin/main` could NOT be run locally (fetch blocked by repo permission rules). Implementer must run `git fetch origin && git merge-base --is-ancestor origin/main HEAD && git rev-list --left-right --count origin/main...HEAD` and report if behind `origin/main` before merging/rebase work.
3. No `git commit`/`push`/`merge` in this step.

## Repo facts discovered (read-only)

**Flutter (mobile)**
- Routing: named routes in `lib/main.dart` via `onGenerateRoute`; `FinWiseApp.protectedRoutes` (`lib/main.dart:65-75`) guards `/dashboard`, `/budgets`, `/goals`, `/insights`, `/simulator`, `/profile`, `/add-transaction`, `/receipt-scanner`, `/scanner`. Public routes: `/`, `/login`, `/register`, `/forgot-password`.
- Screens: `lib/screens/login_screen.dart`, `lib/screens/profile_screen.dart` (both `Scaffold` + `SafeArea` + `ResponsivePageContainer`).
- Theme tokens: `lib/theme/app_theme.dart` (`AppColors` primary `#00236F`, secondary `#006C49`, surface ramp; `AppTheme.cardDecoration()`, `maxContentWidth=640`, `pageHorizontalPadding=16`, `cardBorderRadius=16`). Typography via `google_fonts` Inter.
- Assets: `assets/FinwiseBigLogo.jpeg`, `assets/FinwiseLogo.jpeg`.
- `lib/widgets/profile/data_privacy_section.dart` exists but is a data-EXPORT card, not a policy page — do not confuse the two.
- `login_screen.dart:913-921` footer: "By signing in, you agree to our Terms and Privacy Policy." (plain text — candidate for a Privacy Policy link).
- Backend: Supabase (`lib/services/supabase_service.dart`, `auth_service.dart`, `database_service.dart`) — the only third-party service found.

**HTML (web/desktop portal)**
- Pages live both at repo root AND mirrored under `public/` (`login.html`, `profile.html`, `register.html`, `dashboard.html`, …). Heads of root vs `public/` copies verified identical; `public/css/` mirrors `css/` minus legacy `style.css`.
- Active stylesheets: `css/finwise-theme.css`, `css/finwise-ui-tokens.css`, `css/global-feedback.css` (root); identical copies under `public/css/`. `css/style.css` is legacy/unused by login/profile.
- Shell pattern: `.fw-shell` (max-width 640px mobile, 880px/1100px desktop via media queries in `profile.html`), sticky header with back arrow + theme toggle, cards `bg-white rounded-2xl border border-border-neutral`, Tailwind via CDN.
- `login.html` includes Supabase JS client + "Supabase Connected" badge. `profile.html` has back button to `dashboard.html` (`profile.html:167`).
- No existing Privacy Policy / Terms / About page in either platform (`glob **/*privacy*`, `**/*terms*`, `**/*about*` all empty). `register.html:204` references "Terms of Service, Privacy Policy" as plain text (out of scope for this ticket).

## 1. Exact files to create / modify

### Flutter
| File | Action | Purpose |
|---|---|---|
| `lib/screens/privacy_policy_screen.dart` | CREATE | New Privacy Policy screen: `Scaffold` + `AppBar` (title "Privacy Policy", auto back), `SafeArea`, `SingleChildScrollView`, `ConstrainedBox(maxWidth: AppTheme.maxContentWidth)`, padding `AppTheme.pageHorizontalPadding`, policy body in `AppTheme.cardDecoration()` cards, `AppColors`/`AppTheme` tokens, `GoogleFonts.interTextTheme()`. |
| `lib/main.dart` | MODIFY | Import `privacy_policy_screen.dart`; add `case '/privacy-policy':` returning `MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())` in `_onGenerateRoute` (public route — do NOT add to `protectedRoutes`). |
| `lib/screens/login_screen.dart` | MODIFY | Convert footer "Privacy Policy" text (line ~913-921) into a `TextButton`/`GestureDetector` that does `Navigator.of(context).pushNamed('/privacy-policy')`. |
| `lib/screens/profile_screen.dart` | MODIFY | Add a "Privacy Policy" entry in the DATA & SECURITY group (next to Account Actions) that `Navigator.of(context).pushNamed('/privacy-policy')`. |

### HTML (web/desktop)
| File | Action | Purpose |
|---|---|---|
| `privacy_policy.html` | CREATE | New Privacy Policy page at repo root, mirroring `login.html`/`profile.html` shell: Tailwind CDN + `css/finwise-theme.css` + `css/finwise-ui-tokens.css` + `css/global-feedback.css`, `.fw-shell`, sticky header with back arrow + theme toggle, policy content cards, dark-mode class support via `theme-manager.js`. |
| `public/privacy_policy.html` | CREATE | Mirrored copy under `public/` (same as root, relative asset paths `css/…`, `FinwiseBigLogo.jpeg`, `theme-manager.js` all resolve identically). |
| `login.html` | MODIFY | Add "Privacy Policy" link in the footer disclaimer area → `href="privacy_policy.html"`. |
| `profile.html` | MODIFY | Add "Privacy Policy" link in the Account Actions / security area → `href="privacy_policy.html"`. |

No stylesheet edits required: reuse `finwise-theme.css` / `finwise-ui-tokens.css` tokens + inline component styles.

## 2. Shared policy content outline (dual-platform parity, identical on both)

Headings and body text identical in Flutter and HTML (no backend/CMS):

1. **Last Updated Date** — "Last Updated: December 2026" (static date; implementer picks the date).
2. **Introduction** — one line: FinWise is an independent personal financial management app.
3. **Data We Collect** — name, email, profile, currency, budget, transactions, savings goals, avatars; auth via Google OAuth.
4. **How We Use Your Data** — provide financial tracking, sync across devices, AI insights/alerts (local), authentication.
5. **Data Storage & Security** — stored on-device (Flutter `shared_preferences`) and Synced to Supabase (Supabase Auth + PostgreSQL); 256-bit AES / TLS; no sale of data.
6. **Third-Party Services** — grounded only in repo findings:
   - **Supabase** (Supabase Auth + PostgreSQL): user sessions, profiles, cloud sync.
   - **Google OAuth**: sign-in with Google accounts.
   - **Google Fonts (Inter)**: typography only (no user data).
   Statement: no other third-party processors; analytics/ads not used.
7. **Your Rights & Contact** — access/export/delete account data (see Profile → Export / Delete), contact email placeholder `privacy@finwise-app.xyz`, how to request deletion.

## 3. Navigation & edge cases

- **Flutter:** `/privacy-policy` is public (not in `protectedRoutes`), so it opens from Login or Profile without an auth session. `Navigator.push` from either screen; `AppBar` leading back arrow / `Navigator.pop()` returns cleanly to Login or Profile. No auth state touched — session preserved.
- **HTML:** `<a href="privacy_policy.html">` from `login.html` and `profile.html`. Privacy page back button: `window.history.back()` when a history entry exists, falling back to `login.html` (so direct/deep-link opens don't strand the user). No logout, no `localStorage`/`sessionStorage` clearing — auth session untouched.
- **Responsive:** Flutter `ConstrainedBox(maxWidth: 640)` + `SingleChildScrollView`; HTML `.fw-shell` max-width 640px mobile / 880–1100px desktop, readable line length (~65–85 chars), `overflow-y: auto`, safe-area padding (`pb-safe`/`pt-safe`). No overflow.
- **Offline/static:** Pure HTML/CSS + local Dart; no CMS, no backend calls, works offline (Supabase SDK scripts load from CDN only when online — page itself is static).

## 4. Verification commands & checklist (Act phase)

- `flutter analyze` (flutter_lints per `analysis_options.yaml`) — zero new lints.
- Flutter: open Privacy Policy from Login → back returns to Login; open from Profile → back returns to Profile; auth session still valid (dashboard accessible).
- HTML: open `privacy_policy.html` directly and from login/profile; back button returns correctly; dark/light theme toggle works; mobile portrait (≈390–430px) and desktop widescreen render without overflow; DevTools console shows no errors.
- Content parity: same section headings and dates on both platforms.
- Checklist: [ ] screen/page created, [ ] route registered, [ ] login link added, [ ] profile link added, [ ] HTML mirror in `public/`, [ ] `flutter analyze` clean, [ ] dual-platform back navigation verified, [ ] offline static render verified.

## 5. Out of scope (confirmed)

- NO blocking consent modals, cookie banners, or GDPR consent UI.
- NO CMS backend, no dynamic content, no server route.
- NO changes to `register.html` (it has plain-text "Terms of Service, Privacy Policy" reference — left untouched).
- NO Terms of Service page, no About page, no unrelated refactors.
- NO `git commit/push/merge`.

## Open questions (none blocking)

None. The plan is implementation-ready: branch confirmed, no existing policy page to reconcile, single third-party service (Supabase) identified, reuse existing theme tokens/stylesheets on both platforms.