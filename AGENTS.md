This repo holds **Homeplus Express**, the customer shopping app (App B in the ERP plan), written in **Flutter**. The app lives in `apps/shop/`. The Expo/React Native version was removed in commit `1c93956`. Its code is still in git history at `bdd7dc8` (`apps/shop`, `packages/core`, `packages/i18n`), and it remains the reference for API calls, screen flows and translations.

## Sources of truth

- **Product plan:** `../terp-be/docs/erp/homeplus/analysis/app/01_KeHoachPhatTrien_App.md` (phases A1–A6, backend gaps AP-nn, open questions AQ-nn) and the original plan `docs/core/analysis/erp/analysis/app/01_KeHoachPhatTrien_App.md` (codes C-nn).
- **Backend contract:** the `terp-be` repo. Endpoints the app uses are listed in the `homeplus-api` skill.
- **Architecture template:** 6amMart Vendor app, at `docs/core/analysis/erp/template/Vendor app/`. It is a licensed commercial template. Copy its structure and helpers, but never its secrets: its `main.dart` hardcodes a Firebase API key.
- **Course notes:** `docs/AI_Playbook/FlutterDart_*.md` and `CompleteFlutterGuide_*.md`. Each has a "Những gì đã lỗi thời so với 2026" section listing what is outdated.

## Flutter has changed: do not trust your training data

Local toolchain: **Flutter 3.50.x / Dart 3.14** (stable). Before using an API you are unsure of:
1. Check `apps/shop/pubspec.yaml` for the package version.
2. Read the docs on pub.dev / api.flutter.dev / docs.flutter.dev (Context7 if it is signed in, otherwise WebSearch or WebFetch).

Facts already checked on 2026-12-05:
- Material 3 is the default, and `primarySwatch` is ignored. Use `ColorScheme.fromSeed`.
- Use `Color.withValues(alpha:)`, not `withOpacity`.
- Use `MediaQuery.sizeOf(context)`.
- Use `PopScope`, not `WillPopScope`.
- Use `RadioGroup` (3.35+).
- Flutter 3.50 needs AGP ≥ 9.1.1, Gradle ≥ 9.3.1 and JDK 17.
- Google Play requires target API 36 from 2026-08-31.

## Commands (run from `apps/shop/`)

```bash
flutter pub get
flutter pub add <package>      # then check the version on pub.dev
flutter analyze                # must be clean
flutter test
dart format lib test
flutter run -d <device> --dart-define-from-file=env/dev.json
python -X utf8 e2e/appium_smoke.py   # device E2E: emulator + Appium 3 (uiautomator2) on :4723
```

Run `flutter analyze` and `flutter test` before declaring any task done (see the `flutter-verify` skill).

## Architecture (from the Vendor app template)

- **State, DI and routing use GetX** (`get`), like the template: `GetxController` + `GetBuilder`, DI in `lib/helper/get_di.dart`, routes in `lib/helper/route_helper.dart`, translations in `lib/util/messages.dart`.
- **Feature folders**: `lib/features/<feature>/{controllers,domain/{models,repositories,services},screens,widgets}`. A repository talks to `ApiClient`; a service holds business rules; a controller holds UI state. Each repository and service has an `*_interface.dart`.
- **Shared code**: `lib/api/` (ApiClient, ApiChecker), `lib/common/` (models, widgets), `lib/helper/`, `lib/theme/`, `lib/util/` (AppConstants, Dimensions, Styles, Images).
- **Follow the `homeplus-feature` skill** when adding a screen or feature.

## Rules

- Every backend response is the `ApiMessage` envelope `{result, code, data, message, errors}`. Unwrap `data` in the repository, and surface `code`/`message` through `ApiChecker`.
- **Auth**: Keycloak realm `erp-customer`, public client `erp-shop-app`, PKCE S256, redirect `homeplus-express://callback`. Store tokens in `flutter_secure_storage`, never in SharedPreferences. There are no client secrets in the app.
- **Config** comes from `--dart-define` (`API_URL`, `KEYCLOAK_URL`, `SHOP_SLUG`). There are no hardcoded hosts or keys. Firebase options come from `flutterfire configure`, never pasted by hand.
- **Language**: default **ko**, also **en** and **vi** (AQ-07). Every user-visible string goes through `.tr` keys present in all three files.
- **Coupons (P8)**: cart preview and checkout send `walletCouponId` (a wallet entry id from `GET /me/coupons` or the cart's `coupons`). Never send `couponCode`: the backend returns 400 `CPN_018`. The plan document calls it `customerCouponId`, but the API field is `walletCouponId`.
- `apps/shop/android/` and `apps/shop/ios/` are committed (Flutter, not Expo CNG). Keep native edits minimal and explain them.
- Import Material through `package:homeplus_express/util/material.dart`, never `package:flutter/material.dart` or `package:material_ui` directly. Flutter 3.50's `flutter create` uses `material_ui`, whose types don't match GetX 4.7; the shim re-exports the framework copy.
- **Test credentials:** the root `.env` (gitignored) holds ERP **staff** accounts (`HOMEPLUS_*_USER`, realm `erp`) and `HOMEPLUS_FE_*`, which is a real **production** Homeplus account. Never use `HOMEPLUS_FE_*`, and never print `.env` values. The only customer test account is the one created by terp-be `e2e/customer-client.mjs` on the local Keycloak, and it must be created with the user's approval. See the `flutter-verify` skill, step 6.
- **Keycloak login language:** the app sends `ui_locales`, but realm `erp-customer` has i18n off, so the login page stays English. The fix is backend-side: `internationalizationEnabled`, `supportedLocales` [ko, en, vi] and `defaultLocale` ko in terp-be `deploy/keycloak/erp-customer-realm.json`. Until then, `e2e/appium_smoke.py` reports 4/5.
- Do not log tokens or personal data (`debugPrint` of headers is forbidden; the template does it, ours must not).
