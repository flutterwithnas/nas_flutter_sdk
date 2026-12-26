# `nas_flutter_sdk` Usage Examples

Complete, copy-pasteable examples for every component in `nas_flutter_sdk`.
All SDK symbols are prefixed with `Nas` / `nas` to prevent name collisions with your existing project files.

---

## 1. Add Dependency (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.11.0
  provider: ^6.1.5+1
  nas_flutter_sdk: ^0.0.21
h```

Or use a local path while developing:

```yaml
dependencies:
  nas_flutter_sdk:
    path: ../nas_flutter_sdk
```

Update anytime with:

```bash
flutter pub upgrade nas_flutter_sdk
```

---

## 2. Initialize SDK in `main.dart`

```dart
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/nas_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload all bundled SDK SVG assets
  await nasPreLoadSVG();

  // Configure SDK networking, colors & behavior once for the entire app
  NasDioConfig.init(
    baseUrl: 'https://api.example.com/v1',
    language: 'en', // 'en' (default), 'bd' / 'bn' for Bengali, or 'hi' for Hindi
    defaultTimeout: const Duration(seconds: 45),
    // Optional: pass your app's primary & secondary colors (omit to use SDK defaults from nas_colors_custom.dart)
    primaryColor: const Color(0xff137547),
    secondaryColor: const Color(0xff00607a),
    // Optional: global default error UI (.dialog by default; .page, .popup, .none)
    errorAlertType: NasErrorAlertType.dialog,
    showGlobalLoader: true,
    showAlertOnError: true,
    extraHeadersProvider: () async => {
      'X-App-Platform': 'mobile',
      'Accept-Language': 'bn',
    },
    // Optional custom token reader (include 'Bearer ' if your API expects it)
    tokenProvider: () async {
      final token =
          await const FlutterSecureStorage().read(key: 'access_token') ??
          await const FlutterSecureStorage().read(key: 'token');
      return token != null ? 'Bearer $token' : null;
    },
    // Optional: customize which status codes / response payloads count as unauthorized
    unauthorizedStatusCodes: const {401, 419},
    isUnauthorizedResponse: (statusCode, responseData) {
      return responseData is Map && responseData['message'] == 'Token expired';
    },
    // Handle unauthorized responses globally
    onUnauthorized: (context, responseData) {
      nasPushAndRemoveAll(context, const LoginPage());
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: MaterialApp(
        title: 'My App',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Mount global loading overlay in one line
        builder: NasLoadingOverlay.builder,
        home: const HomePage(),
      ),
    );
  }
}
```

### If you already have a `Stack` in `MaterialApp.builder`

```dart
MaterialApp(
  builder: (context, child) {
    return Stack(
      children: [
        child ?? const SizedBox.shrink(),
        const GlobalLoadingOverlay(), // your existing app loader (if kept)
        const NasLoadingOverlay(),    // SDK loader (no name conflict!)
      ],
    );
  },
)
```

### Customizing the Global Loader UI (Optional)

```dart
NasGlobalLoader.customLoaderBuilder = (context, message) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const CircularProgressIndicator(color: Colors.white),
      if (message != null) ...[
        nasHeight12(),
        Material(
          color: Colors.transparent,
          child: Text(message, style: const TextStyle(color: Colors.white)),
        ),
      ],
    ],
  );
};
```

> **Note:** Even if an app omits `NasLoadingOverlay` from `MaterialApp.builder`, calling `nasExecuteApi`, `NasDioActionButton`, or `NasDioAction.execute` passes `context` to `NasGlobalLoader.show(message, context)` and automatically falls back to the root `Overlay`.

---

## 3. Imperative API Calls (`nasExecuteApi`)

### Basic POST / GET / Multipart Call

```dart
Future<void> submitProfile(BuildContext context) async {
  await nasExecuteApi(
    context,
    endpoint: '/user/profile/update',
    method: 'POST',
    loaderMessage: 'তথ্য সংরক্ষণ হচ্ছে...',
    body: {
      'name': 'Nas Shihab',
      'phone': '01700000000',
    },
    files: [
      {'key': 'avatar', 'path': '/path/to/avatar.jpg'},
    ],
    status400Message: 'প্রদত্ত তথ্য সঠিক নয়।',
    errorAlertType: NasErrorAlertType.popup,
    onSuccess: (data) {
      nasPushPage(
        context,
        const NasStatusMessagePage.success(
          message: 'প্রোফাইল সফলভাবে হালনাগাদ হয়েছে!',
          buttonTitle: 'ঠিক আছে',
          buttonIcon: Icons.check,
        ),
      );
    },
    onStatus422: (error) {
      debugPrint('Validation failed: ${error.response?.data}');
    },
  );
}
```

### Using a Custom `request` Function or Overriding `customBaseUrl`

```dart
await nasExecuteApi(
  context,
  endpoint: '/external/ping',
  method: 'GET',
  customBaseUrl: 'https://other-service.example.com',
  showGlobalLoader: false,
  onStatus200: (data) => debugPrint('Response: $data'),
  onStatus204: (_) => debugPrint('Deleted / No Content'),
);
```

---

## 4. Provider Controller (`NasApiStateMixin` + `NasApiConsumer`)

### Controller

```dart
class OrderListController extends ChangeNotifier with NasApiStateMixin {
  List<dynamic> orders = [];

  Future<void> fetchOrders(BuildContext context) async {
    await executeApi(
      context,
      endpoint: '/orders',
      method: 'GET',
      showGlobalLoader: false, // Let NasApiConsumer render inline loading UI
      showAlertOnError: false, // Let NasApiConsumer render inline error + Retry
      onSuccess: (data) {
        orders = (data['data'] as List?) ?? [];
        if (orders.isEmpty) {
          setApiEmpty();
        }
      },
    );
  }
}
```

### View

```dart
class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});

  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderListController>().fetchOrders(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: NasApiConsumer<OrderListController>(
        onRetry: () => context.read<OrderListController>().fetchOrders(context),
        emptyBuilder: (context, controller) => const Center(
          child: Text('কোনো অর্ডার পাওয়া যায়নি'),
        ),
        builder: (context, controller) {
          return ListView.builder(
            itemCount: controller.orders.length,
            itemBuilder: (context, index) {
              final item = controller.orders[index];
              return ListTile(title: Text('${item['title']}'));
            },
          );
        },
      ),
    );
  }
}
```

---

## 5. Declarative Data Widget (`NasDioRequestWidget`)

```dart
class DashboardSummaryCard extends StatefulWidget {
  const DashboardSummaryCard({super.key});

  @override
  State<DashboardSummaryCard> createState() => _DashboardSummaryCardState();
}

class _DashboardSummaryCardState extends State<DashboardSummaryCard> {
  final NasDioRequestController _controller = NasDioRequestController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NasDioRequestWidget<Map<String, dynamic>>(
      controller: _controller,
      endpoint: '/dashboard/summary',
      method: 'GET',
      enablePullToRefresh: true,
      fromJson: (data) => Map<String, dynamic>.from(data as Map),
      emptyBuilder: (context) => const Center(child: Text('তথ্য নেই')),
      builder: (context, summary) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Total Sales: ${summary['total_sales'] ?? 0}'),
            nasHeight12(),
            ElevatedButton(
              onPressed: _controller.reload,
              child: const Text('Reload'),
            ),
          ],
        );
      },
    );
  }
}
```

---

## 6. Action Button (`NasDioActionButton`) & Imperative (`NasDioAction.execute`)

### `NasDioActionButton`

```dart
NasDioActionButton(
  text: 'Confirm Order',
  endpoint: '/orders/confirm',
  method: 'POST',
  body: {'order_id': 101},
  loaderMessage: 'অর্ডার কনফার্ম হচ্ছে...',
  errorAlertType: NasErrorAlertType.popup,
  onSuccess: (response) {
    showNasMaterialAlert(
      context: context,
      title: 'সফল!',
      message: 'অর্ডার কনফার্ম হয়েছে।',
      svgAssetPath: NasSvgAsset.success,
    );
  },
)
```

### `NasDioActionButton` with Inline Spinner (No Global Overlay)

```dart
NasDioActionButton(
  text: 'Save Draft',
  endpoint: '/drafts',
  body: {'title': 'Note'},
  showGlobalLoader: false,
  onSuccess: (response) => nasPopPage(context),
)
```

### `NasDioAction.execute`

```dart
await NasDioAction.execute(
  context,
  endpoint: '/orders/101',
  method: 'DELETE',
  onSuccess: (response) => nasPopPage(context),
);
```

---

## 7. Alerts, Status Pages, Navigation, Spacing & App Version

```dart
// 1. Custom Material Alert (uses SDK bundled SVGs or your app's own SVG path)
showNasMaterialAlert(
  context: context,
  title: 'নিশ্চিত করুন',
  message: 'আপনি কি তথ্যটি মুছে ফেলতে চান?',
  svgAssetPath: NasSvgAsset.warning,
  leftButtonText: 'বাতিল',
  rightButtonText: 'হ্যাঁ, মুছুন',
  rightButtonPressed: () {
    // Confirmed action
  },
);

// 2. Full-Screen Status Pages
nasPushPage(
  context,
  const NasStatusMessagePage.error(
    message: 'সার্ভারের সাথে সংযোগ করা সম্ভব হয়নি।',
  ),
);

nasPushReplacementPage(
  context,
  const NasStatusMessagePage.success(
    message: 'নিবন্ধন সম্পন্ন হয়েছে!',
    buttonTitle: 'হোমে যান',
    buttonIcon: Icons.home,
  ),
);

// 3. Spacing, Colors & App Version Widget
Column(
  children: [
    Text('Welcome', style: TextStyle(color: nasGreen)),
    nasHeight16(),
    const NasAppVersionChecker(fontColor: Colors.grey, fontSize: 10),
  ],
)
```

---

## 8. Reusable OTP Verification Page (`NasOtpPageWidget`)

```dart
final otpController = TextEditingController();

nasPushPage(
  context,
  NasOtpPageWidget(
    phoneNumber: '01712345678',
    otpController: otpController,
    resendSeconds: 180,
    // Optional: customize the 3-part subtitle (start + masked phone + end) or labels
    otpSentStartText: 'Code sent to ',
    otpSentEndText: ' via SMS',
    // Or replace the subtitle completely: customSubtitle / subtitleWidget
    // notReceivedText: 'No code?',
    // resendText: 'Send again',
    onCompleted: (pin) => debugPrint('Entered PIN: $pin'),
    onResend: () {
      // Trigger resend OTP API
    },
    onSubmit: () {
      // Verify OTP API
    },
  ),
);
```

---

## 9. Styled Text Field (`NasTextField`)

```dart
final nameController = TextEditingController();

NasTextField(
  controller: nameController,
  labelText: 'Full Name',
  hintText: 'Enter your full name',
  height: 52,
  prefixIcon: Icons.person_outline,
  validator: (value) => (value == null || value.trim().isEmpty) ? 'Name is required' : null,
)
```

---

## 10. Bottom Navigation (`NasBottomNavWidget`)

```dart
final tabController = ValueNotifier<int>(0);

NasBottomNavWidget(
  controller: tabController,
  pages: const [HomePage(), AlertsPage(), ProfilePage()],
  items: const [
    NasBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
    NasBottomNavItem(icon: Icons.notifications_rounded, label: 'Alerts', badgeCount: 5),
    NasBottomNavItem(icon: Icons.person_rounded, label: 'Profile'),
  ],
  onBeforeTabChange: (newIndex) async {
    if (newIndex == 2 && !isLoggedIn) {
      nasPushPage(context, const LoginPage());
      return false; // cancel tab switch
    }
    return true;
  },
  onTabChanged: (index) {
    if (index == 1) {
      // Trigger API refresh when Alerts tab is clicked
    }
  },
)
```
