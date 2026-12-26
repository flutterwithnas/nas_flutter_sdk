# nas_flutter_sdk

<p align="center">
  <a href="https://pub.dev/packages/nas_flutter_sdk"><img src="https://img.shields.io/pub/v/nas_flutter_sdk.svg" alt="pub.dev badge"/></a>
  <a href="https://pub.dev/packages/nas_flutter_sdk/publisher"><img src="https://img.shields.io/badge/publisher-nasdev.site-blue" alt="publisher"/></a>
  <a href="https://sdk.nasdev.site/"><img src="https://img.shields.io/badge/docs-sdk.nasdev.site-137547" alt="Documentation"/></a>
  <a href="https://github.com/flutterwithnas/nas_flutter_sdk/issues"><img src="https://img.shields.io/github/issues/flutterwithnas/nas_flutter_sdk" alt="GitHub issues"/></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License"/></a>
</p>

> **Stop writing the same boilerplate on every screen.**  
> `nas_flutter_sdk` gives you a single function call for API requests — with auth tokens, loading overlays, error alerts, and status pages handled automatically.
>
> 📖 **Full Documentation & Interactive Examples:** [sdk.nasdev.site](https://sdk.nasdev.site/)

---

## What Problem Does This Solve?

Every Flutter screen that talks to an API needs the same repetitive code:

```dart
// ❌ Without nas_flutter_sdk — you write this every time
setState(() => isLoading = true);
try {
  final token = await secureStorage.read(key: 'access_token');
  final res = await dio.post(
    '/profile/update',
    data: {'name': 'Nas'},
    options: Options(headers: {'Authorization': 'Bearer $token'}),
  );
  // Handle success...
} on DioException catch (e) {
  // Show error dialog...
} finally {
  setState(() => isLoading = false);
}
```

```dart
// ✅ With nas_flutter_sdk — one line does it all
await nasExecuteApi(
  context,
  endpoint: '/profile/update',
  body: {'name': 'Nas'},
  onSuccess: (data) => debugPrint('Done: $data'),
);
```

Token injection, global loader, and error alerts are handled **automatically**.

---

## Features

| Category | What You Get |
|---|---|
| 🌐 **Networking** | `nasExecuteApi`, `NasDioService`, `NasDioConfig` |
| 🔄 **State Management** | `NasApiStateMixin`, `NasApiConsumer` (Provider-based) |
| 🧩 **UI Widgets** | `NasDioRequestWidget`, `NasDioActionButton` |
| ⏳ **Loading Overlay** | `NasLoadingOverlay`, `NasGlobalLoader` |
| 📲 **OTP Page** | `NasOtpPageWidget` (6-digit PIN + countdown) |
| 🔔 **Alerts & Status** | `showNasMaterialAlert`, `NasStatusMessagePage` |
| 🎨 **Theming & Helpers** | `NasSdkColors`, `nasHeightXX()`, `nasWidthXX()`, navigation |

---

## Getting Started

Follow these **4 steps** and you're ready to make API calls.

### Step 1 — Install

```bash
flutter pub add nas_flutter_sdk
```

Or add to `pubspec.yaml` manually:

```yaml
dependencies:
  nas_flutter_sdk: ^0.0.20
```

Then run:

```bash
flutter pub get
```

---

### Step 2 — Initialize in `main.dart`

Call `NasDioConfig.init()` **once** at startup with your API `baseUrl`:

```dart
import 'package:flutter/material.dart';
import 'package:nas_flutter_sdk/nas_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload bundled SDK SVG icons (required for alerts & status pages)
  await nasPreLoadSVG();

  NasDioConfig.init(
    baseUrl: 'https://api.yourapp.com', // ← your API base URL
  );

  runApp(const MyApp());
}
```

> **Token handled automatically:** The SDK reads `access_token` (or `token`) from `FlutterSecureStorage` by default and sends it as the `Authorization` header (no `'Bearer '` prefix is added automatically). If your API expects Bearer auth, include `'Bearer '` in `tokenProvider` (e.g. `return token != null ? 'Bearer $token' : null;`) or store the token with `'Bearer '` included.

> **Language handled globally (`'en'` default):** Set `language` once in `NasDioConfig.init()` (or switch at runtime with `NasDioConfig.language = 'bd'`) and the **entire SDK** updates automatically — alerts, HTTP error messages, retry buttons, status pages, and `NasOtpPageWidget`.  
> Supported values: `'en'` (English, default), `'bd'` or `'bn'` (Bengali / বাংলা), and `'hi'` (Hindi / हिन्दी).

<details>
<summary>⚙️ <strong>Optional: Full <code>NasDioConfig.init()</code> options (language, colors, headers, dynamic unauthorized)</strong></summary>

```dart
NasDioConfig.init(
  baseUrl: 'https://api.yourapp.com',
  language: 'en', // 'en' (default), 'bd' / 'bn' for Bengali, or 'hi' for Hindi
  primaryColor: const Color(0xff137547),
  secondaryColor: const Color(0xff00607a),
  extraHeadersProvider: () async => {'X-App-Version': '1.0.0'},
  errorAlertType: NasErrorAlertType.dialog, // default: .dialog (.page, .popup, .none)
  showGlobalLoader: true, // default: true
  showAlertOnError: true, // default: true
  unauthorizedStatusCodes: const {401, 419},
  isUnauthorizedResponse: (statusCode, responseData) {
    return responseData is Map && responseData['message'] == 'Token expired';
  },
  onUnauthorized: (context, responseData) {
    Navigator.pushReplacementNamed(context, '/login');
  },
);
```

</details>

---

### Step 3 — Wrap `MaterialApp` with the Loading Overlay

Add `builder: NasLoadingOverlay.builder` to your `MaterialApp`. This enables the global loading spinner used by `nasExecuteApi`.

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: NasLoadingOverlay.builder,   // ← add this line
      home: const HomePage(),
    );
  }
}
```

---

### Step 4 — Make Your First API Call

```dart
await nasExecuteApi(
  context,
  endpoint: '/profile',
  method: 'GET',
  onSuccess: (data) {
    debugPrint('Profile: $data');
  },
);
```

That's it. ✅

---

## Usage Examples

### API Call with POST body

```dart
await nasExecuteApi(
  context,
  endpoint: '/profile/update',
  method: 'POST',
  loaderMessage: 'Saving...',
  body: {'name': 'Nas Shihab', 'phone': '017XXXXXXXX'},
  errorAlertType: NasErrorAlertType.popup,
  onSuccess: (data) {
    nasPushPage(
      context,
      const NasStatusMessagePage.success(message: 'Profile updated!'),
    );
  },
);
```

---

### Provider Controller (`NasApiStateMixin`)

Use `NasApiStateMixin` inside any `ChangeNotifier` to get built-in `loading` / `success` / `error` states.

```dart
class ProfileController extends ChangeNotifier with NasApiStateMixin {
  Map<String, dynamic>? profile;

  Future<void> load(BuildContext context) async {
    await executeApi(
      context,
      endpoint: '/profile',
      method: 'GET',
      showGlobalLoader: false,  // manage state manually via NasApiConsumer
      showAlertOnError: false,
      onSuccess: (data) {
        profile = Map<String, dynamic>.from(data as Map);
      },
    );
  }
}
```

Then use `NasApiConsumer` in your UI — it automatically handles empty / loading / error / success states and shows a retry button on error:

```dart
NasApiConsumer<ProfileController>(
  onRetry: () => context.read<ProfileController>().load(context),
  builder: (context, controller) {
    return Text('Hello, ${controller.profile?['name'] ?? ''}');
  },
)
```

---

### Auto-Fetching Widget (`NasDioRequestWidget`)

Fetches data when the widget mounts, parses JSON, and supports pull-to-refresh — no `initState` needed.

```dart
NasDioRequestWidget<Map<String, dynamic>>(
  endpoint: '/dashboard',
  enablePullToRefresh: true,
  fromJson: (data) => Map<String, dynamic>.from(data as Map),
  builder: (context, data) => Text('Total orders: ${data['total']}'),
)
```

> Automatic error card shown on failure (also used by `NasApiConsumer`):
>
> | API Retry Error Card |
> | :---: |
> | <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/dio_error_widget.png" width="220" alt="API Retry Error Card" /> |

---

### Action Button (`NasDioActionButton`)

A button that fires an API call on tap, shows inline loading while it runs, and calls `onSuccess` when done.

```dart
NasDioActionButton(
  text: 'Confirm Order',
  endpoint: '/orders/confirm',
  method: 'POST',
  body: {'order_id': 101},
  onSuccess: (response) {
    showNasMaterialAlert(
      context: context,
      title: 'Order Placed!',
      message: 'Your order has been confirmed.',
      svgAssetPath: NasSvgAsset.success,
    );
  },
)
```

---

### OTP Verification Page

A complete, ready-to-use OTP screen with a 6-digit input, masked phone display, and a countdown resend timer.

```dart
nasPushPage(
  context,
  NasOtpPageWidget(
    phoneNumber: '017XXXXXXXX',
    otpController: TextEditingController(),
    onCompleted: (pin) => debugPrint('Pin entered: $pin'),
    onResend: () {
      // Call your resend OTP API here
    },
    onSubmit: () {
      // Call your verify OTP API here
    },
  ),
);
```

| OTP Verification Page |
| :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/otp_page.png" width="220" alt="OTP Verification Page" /> |

All default OTP labels automatically follow `NasDioConfig.language` (`'en'`, `'bd'`/`'bn'`, `'hi'`), or you can override any text manually below.

<details>
<summary>⚙️ <strong>Optional: Custom OTP text &amp; resend labels</strong></summary>

```dart
NasOtpPageWidget(
  phoneNumber: '017XXXXXXXX',
  otpController: otpController,
  resendSeconds: 180,
  otpSentStartText: 'Code sent to ',
  otpSentEndText: ' via SMS',
  // Or replace the whole subtitle:
  // customSubtitle: 'Enter the code sent to your email',
  notReceivedText: 'No code?',
  resendText: 'Send again',
  onSubmit: () {},
)
```

</details>

---

### Alerts & Status Pages

**Dialog alert:**
```dart
showNasMaterialAlert(
  context: context,
  title: 'Delete Account?',
  message: 'This action cannot be undone.',
  svgAssetPath: NasSvgAsset.warning,
  leftButtonText: 'Cancel',
  rightButtonText: 'Delete',
  rightButtonPressed: () { /* confirm */ },
);
```

**Full-screen status pages:**
```dart
// Success page
nasPushPage(context, const NasStatusMessagePage.success(message: 'Payment complete!'));

// Error page
nasPushPage(context, const NasStatusMessagePage.error(message: 'Something went wrong.'));
```

| Error Alert Popup | Error Status Page | Success Status Page |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/error_popup.png" width="220" alt="Error Alert Popup" /> | <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/error_page.png" width="220" alt="Error Status Page" /> | <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/success_page.png" width="220" alt="Success Status Page" /> |

> **Status & Error Code Format (`10` Prefix):**  
> User-facing messages in `nas_flutter_sdk` prefix **`10`** before the actual HTTP status code (or internal network code) so support teams can quickly identify the exact error:
> - `10001.` → Connection timed out
> - `10002.` → No internet connection
> - `10200.` / `10201.` → HTTP `200` / `201`
> - `10400.` / `10401.` / `10404.` / `10422.` → HTTP `400` / `401` / `404` / `422`
> - `10500.` → HTTP `500` (and `10<statusCode>.` for any other status code)

---

### Styled Text Field (`NasTextField`)

A form field with a top label, required `*` indicator, soft shadow container, and SDK theme colors:

```dart
NasTextField(
  controller: nameController,
  labelText: 'Full Name',
  hintText: 'Enter your name',
  prefixIcon: Icons.person_outline,
)
```

| `NasTextField` (Normal & Custom) |
| :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/nas_text_field.png" width="320" alt="NasTextField Normal and Custom" /> |

<details>
<summary>⚙️ <strong>Optional: Styling &amp; validation options</strong></summary>

```dart
NasTextField(
  controller: notesController,
  labelText: 'Notes',
  hintText: 'Optional notes...',
  optional: true, // hides the red * indicator
  height: 52, // adjustable field height (compact or tall)
  maxLines: 3,
  borderRadius: 12,
  borderColor: Colors.teal,
  fillColor: Colors.white,
  textAlignVertical: TextAlignVertical.center,
  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
)
```

</details>

---

### Bottom Navigation (`NasBottomNavWidget`)

A reusable bottom navigation shell with badge support — no `Provider` or `setState` needed:

```dart
NasBottomNavWidget(
  pages: const [HomePage(), AlertsPage(), ProfilePage()],
  items: const [
    NasBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
    NasBottomNavItem(icon: Icons.notifications_rounded, label: 'Alerts', badgeCount: 5),
    NasBottomNavItem(icon: Icons.person_rounded, label: 'Profile'),
  ],
)
```

| `NasBottomNavWidget` |
| :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/nas_bottom_nav.png" width="320" alt="NasBottomNavWidget" /> |

<details>
<summary>⚙️ <strong>Optional: Tab click callbacks, tab guard, programmatic switch &amp; colors</strong></summary>

```dart
final tabController = ValueNotifier<int>(0);

NasBottomNavWidget(
  controller: tabController, // switch tabs anywhere: tabController.value = 1
  initialIndex: 0,
  keepPagesAlive: true,
  backgroundColor: const Color(0xff137547),
  selectedColor: Colors.yellow,
  unselectedColor: Colors.white70,

  // 1. Run a check before switching (return false to block switching)
  onBeforeTabChange: (newIndex) async {
    if (newIndex == 2 && !isLoggedIn) {
      nasPushPage(context, const LoginPage());
      return false;
    }
    return true;
  },

  // 2. Trigger any function when the user switches to a tab
  onTabChanged: (index) {
    if (index == 1) {
      fetchNotifications(); // e.g. refresh tab data
    }
  },

  pages: const [HomePage(), AlertsPage(), ProfilePage()],
  items: const [
    NasBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
    NasBottomNavItem(icon: Icons.notifications_rounded, label: 'Alerts', badgeCount: 5),
    NasBottomNavItem(icon: Icons.person_rounded, label: 'Profile'),
  ],
)
```

Need **only the bar** (without `pages`)? Use `NasBottomNavBar(currentIndex: ..., onTap: ..., items: ...)`.

</details>

---

### Spacing Helpers

Replace `SizedBox` with readable named helpers (`nasHeight8()` = `SizedBox(height: 8)`):

```dart
Column(
  children: [
    const Text('Username'),
    nasHeight8(),
    const TextField(),
    nasHeight16(),
    ElevatedButton(onPressed: () {}, child: const Text('Login')),
  ],
)
```

Available: `nasHeight1()` → `nasHeight60()` and `nasWidth1()` → `nasWidth60()`.

---

### Global Loader & Custom Loader (`NasGlobalLoader`)

Show or hide the global loading overlay anywhere, or replace the default Lottie loader with your own widget or Lottie asset:

```dart
// Show / hide manually
NasGlobalLoader.show('Loading...', context);
NasGlobalLoader.hide();

// Use your own custom loader widget
NasGlobalLoader.customLoaderBuilder = (context, message) {
  return Center(child: Text(message ?? 'Please wait...'));
};

// Or use your app's own Lottie asset
NasGlobalLoader.defaultLottieAsset = 'assets/lottie/my_loader.json';
NasGlobalLoader.defaultLottiePackage = null; // null = load from your app
```

| Global Loader |
| :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/global_loader.png" width="220" alt="Global Loader" /> |

---

### SVG Asset Helpers (`NasSvgAsset` & `nasSvgAsset`)

Use any of the 45+ bundled SDK SVGs (`NasSvgAsset.*`) or pass your own app's SVG path:

```dart
// Bundled SDK SVG (resolves package automatically)
nasSvgAsset(NasSvgAsset.success, height: 48, width: 48);

// Your app's own SVG asset
nasSvgAsset('assets/svg/my_icon.svg', height: 48, width: 48);

// Preload your app's SVGs at startup
await nasPreloadSvgAssets(['assets/svg/my_icon.svg']);
```

When passing your own SVG to `NasOtpPageWidget`, `NasStatusMessagePage`, or `showNasMaterialAlert`, set `svgPackage: ''` to load from your app root.

<img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/svg_gallery.png" width="680" alt="Bundled NasSvgAsset Icons (46)" />

---

### Navigation Helpers

Platform-adaptive route transitions (`CupertinoPageRoute` on iOS, slide transition on Android):

```dart
nasPushPage(context, const DetailsPage());
nasPushReplacementPage(context, const HomePage());
nasPushAndRemoveAll(context, const LoginPage());
nasPopPage(context);
```

---

### Theme & Colors

```dart
final primary = nasPrimaryColor();
final secondary = nasSecondaryColor();
```

---

### App Version Display

```dart
const NasAppVersionChecker(fontColor: Colors.grey, fontSize: 12)
```

Reads `version` and `buildNumber` from your `pubspec.yaml` automatically and renders them as `version.buildNumber` (for example, `version: 1.2.4+42` displays **`1.2.4.42`**, where `1.2.4` is the **Version** and `42` is the **Build Number**).

| `NasAppVersionChecker` (Default, Custom & Branded) |
| :---: |
| <img src="https://raw.githubusercontent.com/flutterwithnas/nas_flutter_sdk/main/doc/screenshots/nas_app_version_checker.png" width="340" alt="NasAppVersionChecker Default, Custom, and Branded" /> |

---

## Public API Reference

| Symbol | Type | Description |
|---|---|---|
| `NasDioConfig.init()` | Setup | Configure base URL, language, colors, headers, unauthorized rules |
| `nasExecuteApi()` | Function | Imperative API call with auto token + loader + alerts |
| `NasDioService` | Class | Low-level Dio wrapper (GET / POST / PUT / DELETE / multipart) |
| `NasApiStateMixin` | Mixin | Adds `executeApi()` + loading/success/error states to any `ChangeNotifier` |
| `NasApiConsumer<T>` | Widget | Builds UI for each API state; shows retry button on error |
| `NasDioRequestWidget<T>` | Widget | Declarative fetch widget with pull-to-refresh and JSON parsing |
| `NasDioRequestController` | Controller | Programmatically `.reload()` a `NasDioRequestWidget` |
| `NasDioActionButton` | Widget | Tap-to-call-API button with inline or global loading |
| `NasDioAction.execute()` | Function | Programmatic action call without a button widget |
| `NasDioErrorHandler` | Class | Centralized status message mapping and error alert helper |
| `NasDioDefaultErrorWidget` | Widget | Default error card with status badge and retry button |
| `NasLoadingOverlay` | Widget | Global loading overlay; mount via `MaterialApp(builder:)` |
| `NasGlobalLoader` | Class | Show/hide loader, or set `customLoaderBuilder` / `defaultLottieAsset` |
| `NasOtpPageWidget` | Widget | Full OTP screen with PIN input, timer, and resend |
| `NasTextField` | Widget | Styled form field with top label, `*` indicator, and shadow |
| `NasBottomNavWidget` / `NasBottomNavBar` / `NasBottomNavItem` | Widgets | Bottom navigation shell with badges and optional tab guard |
| `showNasMaterialAlert()` / `NasCustomMaterialAlert` | Function / Widget | Customizable alert dialog with an SVG icon |
| `NasStatusMessagePage` | Widget | Full-screen `.success` or `.error` status page |
| `NasAppVersionChecker` | Widget | Displays app `version.buildNumber` |
| `NasSdkLanguage` / `NasSdkStrings` | Class | Global SDK language (`'en'` default, `'bd'`/`'bn'` Bengali, `'hi'` Hindi) |
| `NasSdkColors` / `nasPrimaryColor()` / `nasSecondaryColor()` | Class / Functions | Store and read app primary & secondary colors |
| `nasPushPage()` / `nasPushReplacementPage()` / `nasPushAndRemoveAll()` / `nasPopPage()` | Functions | Platform-adaptive navigation helpers |
| `nasHeightXX()` / `nasWidthXX()` | Functions | Spacing helpers (`1`–`30`, then `+5` up to `60`) |
| `NasSvgAsset` / `nasSvgAsset()` / `nasPreLoadSVG()` / `nasPreloadSvgAssets()` | Class / Functions | Bundled SDK SVGs, custom app SVG rendering, and preloading |

---

## Links

- 🌐 [Documentation Website](https://sdk.nasdev.site/)
- 📦 [pub.dev package](https://pub.dev/packages/nas_flutter_sdk)
- 🐛 [Report an issue](https://github.com/flutterwithnas/nas_flutter_sdk/issues)
- 📖 [Full examples (EXAMPLES.md)](EXAMPLES.md)

---

## Got a Suggestion?

I built this package to make my own Flutter work easier — and I hope it helps yours too.

If something feels confusing, missing, or could work better, I'd genuinely love to hear from you. No suggestion is too small. Whether it's a new widget, a better API design, a docs fix, or just a "hey, this would be nice" idea — please share it.

👉 [Open an issue on GitHub](https://github.com/flutterwithnas/nas_flutter_sdk/issues) — I read every one.

Thank you for taking the time to use this package. It truly means a lot. 🙏

---

## License

[MIT License](LICENSE) © 2026 Nas Shihab
