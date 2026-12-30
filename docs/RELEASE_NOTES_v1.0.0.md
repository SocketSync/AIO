# FinWise v1.0.0 — Final Release Notes

**Ticket:** AIO-274  
**Tag:** `v1.0.0`  
**Release Date:** 27 December 2026  
**Production URL:** `https://www.finwise-app.xyz`  

## 1. Version Alignment
- `pubspec.yaml`: `version: 1.0.0+1`
- `package.json`: `"version": "1.0.0"`
- Git Release Tag: `v1.0.0` (annotated tag)

## 2. Highlights
- **Smart Budgeting & Planning**: Category spending trends (3-month comparison with sufficient-data filtering), budget threshold warnings/exceeded banners, and weekly/monthly savings goal completion forecasting.
- **Safer, Transparent AI**: 14-day AI purchase insight history (local, up to 20 items) and server + client AI response safety review filtering unsupported certainty, sensitive assumptions, and high-risk recommendations.
- **Production Readiness & Security**: Terms of Use (`/terms`), verified end-to-end account deletion (`public.delete_user_account()`), zero-runtime-dep serverless API with full input validation, dependency audit, secret-leak scanner, and ordered DB migration verifier.
- **Quality & Stability**: Restored missing Flutter feedback/error-mapper modules, fixed `ProfileScreen` provider & `Material` assertions, fixed `check:parity` CLI script, and stabilized web/API test suites.

## 3. Release Verification & Tagging Commands
```bash
# Tag creation (annotated)
git tag -a v1.0.0 -m "FinWise v1.0.0 Final Release (AIO-274)"
git push origin v1.0.0

# Confirm tag locally and remotely
git tag -n v1.0.0
git ls-remote --tags origin v1.0.0
```
