# Mobile Viewport Layout & Responsive Testing Report (AIO-217)

## Overview
Automated widget regression coverage in [`test/mobile_viewport_layout_test.dart`](../test/mobile_viewport_layout_test.dart) verifies that FinWise's core authentication, navigation, budgeting, AI insights, receipt scanning, simulator, and profile views render without `RenderFlex` overflow or layout `FlutterError` exceptions across narrow and standard mobile viewports and elevated accessibility text scaling.

## Viewports & Text Scaling Matrix
| Profile | Logical Dimensions | Text Scale | Targets Verified |
| :--- | :--- | :--- | :--- |
| Small Portrait Phone | `320 x 568` | `1.0x` | All 13 core screen states |
| Standard Android Phone | `360 x 740` | `1.0x` | `GoalCard` responsive card layout |
| Accessibility Text Scale | `390 x 844` | `1.25x` | All 13 core screen states |
| Large Portrait Phone | `430 x 932` | `1.0x` | `GoalCard` responsive card layout |

## Screens & States Covered
1. `LoginScreen`
2. `RegisterScreen`
3. `MainNavigationShell`
4. `DashboardScreen`
5. `BudgetsScreen` (Tab 0 — Overview & Tab 1 — Savings Goals)
6. `InsightsScreen`
7. `SimulatorScreen`
8. `AddTransactionScreen`
9. `ReceiptScannerScreen` (idle, preview, and retry/error states)
10. `ProfileScreen`
11. `GoalCard` (dedicated narrow/wide card sizing checks at `360x740` and `430x932`)

## Issues Found & Fixes Applied

### 1. `lib/screens/login_screen.dart`
- **Issue**: `RenderFlex` right overflow (`57px`) on `320x568` caused by the title row and the `'Sign in with Email & Password'` `OutlinedButton.icon` label.
- **Fix**: Replaced the title `Row` with a wrapping `Wrap` layout and wrapped the `'Sign in with Email & Password'` `OutlinedButton.icon` label in `FittedBox(fit: BoxFit.scaleDown)`.

### 2. `lib/screens/register_screen.dart`
- **Issue**: Four `RenderFlex` right overflows (`53px`, `12px`, `103px`, `130px`) on `320x568` across the onboarding progress header, manual-profile divider text, submit CTA button, and login footer link.
- **Fix**:
  - Replaced the onboarding progress `Row` (`SMART ONBOARDING` + `Step 1 of 2`) with `Wrap` and constrained the inner badge `Row` with `mainAxisSize: MainAxisSize.min` and `Flexible`.
  - Wrapped `'Or create manual profile'` in `Flexible(flex: 8)` with `FittedBox(fit: BoxFit.scaleDown)` between `Expanded(flex: 1, child: Divider)` widgets.
  - Added `mainAxisSize: MainAxisSize.min` to the `'Instant Perks'` badge `Row`.
  - Wrapped the submit button label (`'Continue to Dashboard'` / `'Setting up Vault...'`) in `Flexible` + `FittedBox(fit: BoxFit.scaleDown)`.
  - Replaced the `'Already have an account?'` + `' Log In'` footer `Row` with `Wrap`.

## Verification
- `flutter test --no-pub test/mobile_viewport_layout_test.dart`: Passed (`1/1` suite passing, 0 `RenderFlex` or layout errors).
- `flutter analyze --no-pub lib/screens/login_screen.dart lib/screens/register_screen.dart test/mobile_viewport_layout_test.dart`: Passed with 0 analyzer issues.
