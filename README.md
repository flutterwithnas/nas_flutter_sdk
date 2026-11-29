# nas_flutter_sdk

**Make Flutter API calls effortlessly.** One function call (`nasExecuteApi`) handles your auth token, global loading overlay, multipart files, HTTP status codes, and error alerts automatically — alongside ready-to-use Provider state helpers, OTP verification, alerts, status pages, navigation, and UI helpers.

All public symbols use a `Nas` / `nas_` prefix so you can safely adopt the SDK alongside existing project code without naming conflicts.

### Why `nas_flutter_sdk`?

Instead of writing repetitive `try / catch`, `Dio` headers, token lookup, loading dialogs, and error popups on every screen:

```dart
// One call handles auth token, global loader, error alerts, and success handling:
await nasExecuteApi(
  context,
  endpoint: '/profile/update',
  body: {'name': 'Nas Shihab'},
  onSuccess: (data) => debugPrint('Updated: $data'),
);
```

---

## Features

- **Networking & Error Handling (`NasDioService`, `nasExecuteApi`, `NasDioErrorHandler`)**
  - One-time setup via `NasDioConfig.init(...)` (base URL, timeout, token provider, dynamic headers, 401 handler, interceptors).
  - Automatic `FlutterSecureStorage` token reading (`access_token` / `token`) when `tokenProvider` is not overridden.
  - Built-in multipart file upload support, per-status callbacks (`onStatus400`, `onStatus422`, etc.), and automatic error alerts.
- **Provider State Helpers (`NasApiStateMixin`, `NasApiConsumer`)**
  - Built-in `initial`, `loading`, `success`, `empty`, and `error` states with automatic retry UI.
- **Declarative & Action Widgets (`NasDioRequestWidget`, `NasDioActionButton`, `NasDioAction`)**
  - Auto-fetching widget with pull-to-refresh, `fromJson` parsing, and reload controller.
  - Action button with automatic global or inline loading indicator.
- **Global Loading Overlay (`NasGlobalLoader`, `NasLoadingOverlay`)**
  - Drop-in `MaterialApp(builder: NasLoadingOverlay.builder)` with automatic root `Overlay` fallback if omitted.
- **Ready-to-Use UI Components**
  - `NasOtpPageWidget` — 6-digit PIN input (`pinput`), countdown timer, resend action, and masked phone display.
  - `NasCustomMaterialAlert` / `showNasMaterialAlert` — customizable alert dialog with bundled SVG icons.
  - `NasStatusMessagePage` (`.success` / `.error`) — full-screen status feedback page.
  - `NasAppVersionDetails` — displays `version.buildNumber` automatically.
- **Theme, Navigation & Spacing Helpers**
  - `NasSdkColors` (`primaryColor` / `secondaryColor` with SDK defaults), `nasPushPage` / `nasPopPage`, and `nasHeightXX()` / `nasWidthXX()` spacing helpers.

---

## Installation

```bash
flutter pub add nas_flutter_sdk
```

Or add it to your `pubspec.yaml`:

```yaml
dependencies:
  nas_flutter_sdk: ^0.0.4
```

Then run:

```bash
flutter pub get
```

---

## Quick Setup (`main.dart`)

Initialize the SDK once at startup and mount `NasLoadingOverlay.builder` in `MaterialApp`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/nas_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload bundled SDK SVG icons
  await nasPreLoadSVG();

  // Configure networking & SDK colors once
  NasDioConfig.init(
    baseUrl: 'https://api.yourapp.com',
    // Optional: customize primary & secondary colors (omit to use SDK defaults)
    primaryColor: const Color(0xff137547),
    secondaryColor: const Color(0xff00607a),
    extraHeadersProvider: () async => {
      'X-App-Version': '1.0.0',
    },
    onUnauthorized: (context, responseData) {
      // Clear session and redirect to login
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: NasLoadingOverlay.builder,
      home: const HomePage(),
    );
  }
}
```

---

## Usage Examples

### 1. Imperative API Call (`nasExecuteApi`)

```dart
await nasExecuteApi(
  context,
  endpoint: '/profile/update',
  method: 'POST',
  loaderMessage: 'Saving...',
  body: {'name': 'Nas Shihab'},
  errorAlertType: NasErrorAlertType.popup,
  onSuccess: (data) {
    nasPushPage(
      context,
      const NasStatusMessagePage.success(message: 'Profile updated!'),
    );
  },
);
```

### 2. Provider Controller (`NasApiStateMixin` + `NasApiConsumer`)

```dart
class ProfileController extends ChangeNotifier with NasApiStateMixin {
  Map<String, dynamic>? profile;

  Future<void> loadProfile(BuildContext context) async {
    await executeApi(
      context,
      endpoint: '/profile',
      method: 'GET',
      showGlobalLoader: false,
      showAlertOnError: false,
      onSuccess: (data) {
        profile = Map<String, dynamic>.from(data as Map);
      },
    );
  }
}
```

```dart
NasApiConsumer<ProfileController>(
  onRetry: () => context.read<ProfileController>().loadProfile(context),
  builder: (context, controller) {
    return Text('Hello, ${controller.profile?['name'] ?? ''}');
  },
)
```

### 3. Declarative Data Widget (`NasDioRequestWidget`)

```dart
NasDioRequestWidget<Map<String, dynamic>>(
  endpoint: '/dashboard',
  enablePullToRefresh: true,
  fromJson: (data) => Map<String, dynamic>.from(data as Map),
  builder: (context, data) => Text('Total: ${data['total']}'),
)
```

### 4. Action Button (`NasDioActionButton`)

```dart
NasDioActionButton(
  text: 'Confirm Order',
  endpoint: '/orders/confirm',
  method: 'POST',
  body: {'order_id': 101},
  onSuccess: (response) {
    showNasMaterialAlert(
      context: context,
      title: 'Success',
      message: 'Order confirmed!',
      svgAssetPath: NasSvgAsset.success,
    );
  },
)
```

### 5. OTP Verification Page (`NasOtpPageWidget`)

```dart
final otpController = TextEditingController();

nasPushPage(
  context,
  NasOtpPageWidget(
    phoneNumber: '01712345678',
    otpController: otpController,
    resendSeconds: 180,
    onCompleted: (pin) => debugPrint('Entered OTP: $pin'),
    onResend: () {
      // Trigger resend OTP API
    },
    onSubmit: () {
      // Verify OTP using otpController.text
    },
  ),
);
```

### 6. Alerts, Status Pages & Helpers

```dart
// Alert dialog
showNasMaterialAlert(
  context: context,
  title: 'Confirm',
  message: 'Are you sure you want to continue?',
  svgAssetPath: NasSvgAsset.warning,
  leftButtonText: 'Cancel',
  rightButtonText: 'Confirm',
  rightButtonPressed: () {},
);

// Spacing & App Version widget
Column(
  children: [
    nasHeight16(),
    const NasAppVersionDetails(fontColor: Colors.grey, fontSize: 10),
  ],
)
```

---

## More Examples

See [EXAMPLES.md](EXAMPLES.md) for complete, end-to-end examples including multipart uploads, custom `NasGlobalLoader` UI, `NasDioRequestController`, and custom status error overrides.
