## 0.0.21

* Improved `NasTextField` compact `height` support (`< 48px`): added proportional `prefixIcon` and `suffixIcon` sizing (`compactIconSize`), tighter `prefixIconConstraints`/`suffixIconConstraints`, and zero vertical padding on single-line fields when `contentPadding` is omitted.

## 0.0.20

* Added adjustable `height` and `textAlignVertical` support to `NasTextField`.
* Fixed `NasTextField` `obscureText` + `maxLines` assertion crash, added `disabledBorder`, set `MainAxisSize.min` on outer `Column`, and removed trailing space on optional labels.

## 0.0.19

* Added full `2xx` (`200`–`299`) status support in default `validateStatus` (including `204 No Content`, `202 Accepted`, etc.).
* Added `onStatus204` callback across `NasDioService.sendRequest`, `NasDioService.executeApi`, `nasExecuteApi`, `NasDioRequestWidget`, `NasDioActionButton`, and `NasDioAction.execute` (falls back to `onSuccess` when omitted).

## 0.0.18

* Fixed top-level `nasExecuteApi()` so `errorAlertType`, `showGlobalLoader`, and `showAlertOnError` also fall back to `NasDioConfig.init()` defaults (`NasErrorAlertType.dialog`, `true`, `true`).

## 0.0.17

* Changed default `errorAlertType` from `NasErrorAlertType.page` to `NasErrorAlertType.dialog`.
* Added `errorAlertType`, `showGlobalLoader`, and `showAlertOnError` global defaults to `NasDioConfig.init()`.
* Updated `README.md`, `EXAMPLES.md`, and `https://sdk.nasdev.site/` documentation for `tokenProvider` (`Bearer `) and global `NasDioConfig.init()` options.

## 0.0.16

* **BREAKING CHANGE / Upgrade Warning:** The SDK no longer automatically prepends `'Bearer '` to the `Authorization` header. `NasDioService` now sends the exact value returned by `tokenProvider` (or read from `FlutterSecureStorage`).
  * If upgrading from `<= 0.0.15` and your API expects Bearer auth, either include `'Bearer '` in `tokenProvider` (e.g. `return token != null ? 'Bearer $token' : null;`) or store the token with `'Bearer '` included.

## 0.0.15

* Added `'bn'` alias support for Bengali (`language: 'bn'` or `'bd'`) across all 3 supported SDK languages (`'en'`, `'bd'`/`'bn'`, `'hi'`).
* Added `NasSdkLanguage.supported` exposing the supported canonical language codes.

## 0.0.14

* Added Hindi (`'hi'`) language support across SDK strings and `NasOtpPageWidget` (`language: 'hi'`).
* Added `https://sdk.nasdev.site/` documentation link in `pubspec.yaml` and `README.md`.
* Updated documentation with 10-prefixed status and error codes.

## 0.0.13

* Added `NasBottomNavWidget`, `NasBottomNavBar`, and `NasBottomNavItem` for reusable bottom navigation with badge counts, tab-change guards (`onBeforeTabChange`), and `onTabChanged` callbacks.
* Updated documentation with `NasBottomNavWidget` examples and preview screenshot.

## 0.0.12

* Made unauthorized status handling opt-in by default (`unauthorizedStatusCodes` defaults to `{}` unless configured in `NasDioConfig.init()`).

## 0.0.11

* Added `NasTextField` widget with top label, required indicator, soft shadow container, and SDK theme defaults.
* Updated documentation with `NasTextField` examples and preview screenshot.

## 0.0.10

* Added optional `otpSentStartText`, `otpSentEndText`, `customSubtitle`, `subtitleWidget`, `notReceivedText`, and `resendText` customization parameters to `NasOtpPageWidget`.
* Updated documentation with inline widget screenshots, a bundled SVG gallery preview, and complete public API coverage.

## 0.0.9

* Added dynamic unauthorized response detection in `NasDioConfig.init()`:
  * `unauthorizedStatusCodes` (defaults to `{401}`) to support custom status codes like `419`.
  * `isUnauthorizedResponse` callback to detect unauthorized responses from any status code or response payload (including HTTP `200` responses with expired/invalid token messages).
* Skipped redundant default error alerts when `onUnauthorized` handles the session expiration.

## 0.0.8

* Switched all default SDK UI text, alerts, OTP screen, and error messages to English (`'en'`).
* Added `language` option in `NasDioConfig.init()` to support English (`'en'`, default) and Bengali (`'bd'`).

## 0.0.7

* Removed support section from README.

## 0.0.6

* Fixed Buy Me a Coffee button not showing on pub.dev.

## 0.0.5

* Completely rewrote `README.md` to be more user-friendly and beginner-accessible.
* Added a "Before / After" comparison showing the boilerplate problem this SDK solves.
* Added a 4-step Getting Started guide (install → init → wrap MaterialApp → first API call).
* Added a full Public API Reference table listing every symbol, its type, and purpose.
* Added pub.dev, publisher, issues, and license badges.
* Added a Buy Me a Coffee support link.
* Added a humble "Got a Suggestion?" section linking to GitHub Issues.
* Extended `nasHeightXX()` / `nasWidthXX()` spacing helpers from 30 up to 60.
* Cleaned unused color constants from `nas_colors_custom.dart`.
* Added `doc/screenshots/` with error popup, error page, and success page PNG previews.

## 0.0.4

* Removed private GitHub repository links from `pubspec.yaml` and `EXAMPLES.md`.

## 0.0.3

* Updated `README.md` installation version to `^0.0.3`.

## 0.0.2

* Updated `README.md` with `pub.dev` installation instructions.

## 0.0.1

* Initial SDK release with `NasDioConfig`, `NasDioService`, `nasExecuteApi`, `NasApiStateMixin`, `NasApiConsumer`, `NasDioRequestWidget`, `NasDioActionButton`, `NasDioAction`, `NasGlobalLoader` / `NasLoadingOverlay`, `NasCustomMaterialAlert`, `NasStatusMessagePage`, `NasOtpPageWidget`, `NasAppVersionDetails`, `NasSdkColors`, navigation/spacing/color helpers, and bundled SVG/Lottie assets.
