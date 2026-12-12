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

5. **Pre-Publish Checklist**:
   - **NEVER run `flutter pub publish` unless the user explicitly tells you to publish.**
   - **Version numbering:** Increment patch versions normally (`0.0.11`, `0.0.12`, `0.0.13`, ...; no leading zeros).
   - Before publishing a new version, verify the new version number is updated everywhere: `pubspec.yaml`, `CHANGELOG.md`, `README.md`, `EXAMPLES.md`, and `~/.gemini/config/skills/nas-flutter-sdk/SKILL.md`.
   - Keep `CHANGELOG.md` entries short and user-facing (no internal implementation notes).


6. **Website Sync (required for every release)**:
   - After the user approves a publish, follow `.gemini/skills/nasdev-site-sync/SKILL.md` to update the docs website at `/Users/spectrum/StudioProjects/nasdev.site` (version, changelog, new feature docs, screenshots) and **commit + push it to git**. A release is not complete until this is done.
