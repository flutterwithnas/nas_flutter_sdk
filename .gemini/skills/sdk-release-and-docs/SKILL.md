---
name: sdk-release-and-docs
description: >-
  Project-local skill for `nas_flutter_sdk`. Triggered whenever any `.svg` file is added,
  renamed, or modified in `assets/svg/`, or when `NasSvgAsset` in
  `lib/core/service/nas_svg_preload.dart` changes. Automatically syncs `NasSvgAsset` and
  regenerates `doc/screenshots/svg_gallery.png`.
---

# SVG Gallery Sync (`nas_flutter_sdk`)

Whenever a new or updated `.svg` is detected in `assets/svg/`:

1. **Register in `NasSvgAsset`** ([lib/core/service/nas_svg_preload.dart](lib/core/service/nas_svg_preload.dart)):
   - Add `static const String <camelName> = 'assets/svg/<file>.svg';`
   - Add `<camelName>` to `NasSvgAsset.all`.

2. **Regenerate `doc/screenshots/svg_gallery.png`**:
   - Create a temporary `test/svg_gallery_test.dart` that loads `Roboto` from Flutter's `material_fonts` cache and renders all `NasSvgAsset` entries in a 6-column `GridView` (adjust `physicalSize` height if rows > 8).
   - Run:
     ```bash
     flutter test --update-goldens test/svg_gallery_test.dart
     ```
   - Inspect `doc/screenshots/svg_gallery.png` to confirm no icons or labels are clipped.
   - Delete `test/svg_gallery_test.dart`.

3. **Verify**:
   ```bash
   flutter analyze && flutter test
   ```

4. **Feature & Docs Sync**:
   - Whenever any user-facing feature, widget, or parameter is added or changed, update `README.md` and `EXAMPLES.md` (for pub.dev) so users know how to use it.
   - **Keep `README.md` beginner-friendly:** Always show the **simplest** minimal snippet first, and put optional/advanced parameters in a collapsible `<details><summary>Optional: ...</summary>...</details>` block right below it.

5. **Language Coverage Rule:**
   - **Every `language` option and built-in user-facing string in the SDK must cover all supported SDK languages** — currently `'en'` (default), `'bd'` (Bengali, with `'bn'` accepted as an alias), and `'hi'` (Hindi), defined in `NasSdkLanguage.supported`.
   - Whenever a new language is added or any widget/API/string introduces or uses a `language` option:
     1. Update `NasSdkLanguage` (`supported`, constants, `configure()`) and every localized string/map/badge in `NasSdkStrings` (respecting language grammar such as Hindi SOV via `otpSentPrefix` + `otpSentSuffix`).
     2. Update tests in `test/nas_flutter_sdk_test.dart` to verify all languages in `NasSdkLanguage.supported`.
     3. Sync all language docs in `README.md`, `EXAMPLES.md`, `example/lib/main.dart`, `nasdev.site/index.html`, and `~/.gemini/config/skills/nas-flutter-sdk/SKILL.md`.

6. **Pre-Publish Checklist:**
   - **NEVER run `flutter pub publish` unless the user explicitly tells you to publish.**
   - **Verify every signature & default across `lib/`:** Whenever changing any parameter default or global `NasDioConfig` option (e.g. `errorAlertType`, `showGlobalLoader`, `showAlertOnError`), run `grep -rn` across all of `lib/` (regardless of indentation — e.g. both 2-space top-level functions like `nasExecuteApi` and 4-space class methods/widgets) to confirm zero stale defaults remain, and add a unit test covering the new default.
   - **Version numbering:** Increment patch versions normally (`0.0.11`, `0.0.12`, `0.0.13`, ...; no leading zeros).
   - Before publishing a new version, verify the new version number is updated everywhere: `pubspec.yaml`, `CHANGELOG.md`, `README.md`, `EXAMPLES.md`, and `~/.gemini/config/skills/nas-flutter-sdk/SKILL.md`.
   - Keep `CHANGELOG.md` entries short and user-facing (no internal implementation notes).

7. **Website Sync (required for every release):**
   - After the user approves a publish, follow `.gemini/skills/nasdev-site-sync/SKILL.md` to update the docs website at `/Users/spectrum/StudioProjects/nasdev.site` (version, changelog, new feature docs, screenshots) and **commit + push it to git**. A release is not complete until this is done.
