import 'package:material_ui/material_ui.dart';

////////// Colors Part //////////

/// Default SDK primary color (`nasGreen`).
const Color nasDefaultPrimaryColor = Color(0xff137547);

/// Default SDK secondary color (`nasBlue`).
const Color nasDefaultSecondaryColor = Color(0xff00607a);

/// Central color configuration for `nas_flutter_sdk`.
///
/// Configure via [NasDioConfig.init] or [NasSdkColors.configure].
/// When not provided by the host app, falls back to [defaultPrimary] and [defaultSecondary].
class NasSdkColors {
  static const Color defaultPrimary = nasDefaultPrimaryColor;
  static const Color defaultSecondary = nasDefaultSecondaryColor;

  static Color? primaryColor;
  static Color? secondaryColor;

  /// Returns the app-configured primary color or the SDK default [defaultPrimary].
  static Color get effectivePrimary => primaryColor ?? defaultPrimary;

  /// Returns the app-configured secondary color or the SDK default [defaultSecondary].
  static Color get effectiveSecondary => secondaryColor ?? defaultSecondary;

  /// Configures SDK-wide primary and secondary colors.
  static void configure({Color? primaryColor, Color? secondaryColor}) {
    if (primaryColor != null) NasSdkColors.primaryColor = primaryColor;
    if (secondaryColor != null) NasSdkColors.secondaryColor = secondaryColor;
  }

  /// Resets custom colors back to SDK defaults.
  static void reset() {
    primaryColor = null;
    secondaryColor = null;
  }
}

/// Returns the configured SDK primary color, or the SDK default when unset.
Color nasPrimaryColor([BuildContext? context]) {
  return NasSdkColors.effectivePrimary;
}

/// Returns the configured SDK secondary color, or the SDK default when unset.
Color nasSecondaryColor([BuildContext? context]) {
  return NasSdkColors.effectiveSecondary;
}

const Color nasGreen = nasDefaultPrimaryColor;
const Color nasRed = Color(0xff8d001b);

TextTheme nasTextTheme(BuildContext context) {
  return Theme.of(context).textTheme;
}
