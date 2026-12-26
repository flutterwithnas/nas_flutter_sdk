import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/nas_flutter_sdk.dart';

void main() {
  setUp(() {
    NasDioConfig.reset();
    NasGlobalLoader.customLoaderBuilder = null;
  });

  tearDown(() {
    NasGlobalLoader.hide();
    NasGlobalLoader.customLoaderBuilder = null;
    NasDioConfig.reset();
  });

  test('NasDioConfig.init configures baseUrl, timeout, primaryColor, and secondaryColor with SDK defaults', () {
    expect(NasDioConfig.effectivePrimaryColor, nasDefaultPrimaryColor);
    expect(NasDioConfig.effectiveSecondaryColor, nasDefaultSecondaryColor);
    expect(nasPrimaryColor(), nasDefaultPrimaryColor);
    expect(nasSecondaryColor(), nasDefaultSecondaryColor);

    NasDioConfig.init(
      baseUrl: 'https://api.example.com',
      defaultTimeout: const Duration(seconds: 25),
      primaryColor: Colors.teal,
      secondaryColor: Colors.orange,
      enableLogs: false,
    );

    final dio = NasDioService.createDio();
    expect(dio.options.baseUrl, 'https://api.example.com');
    expect(dio.options.connectTimeout, const Duration(seconds: 25));
    expect(NasDioConfig.effectivePrimaryColor, Colors.teal);
    expect(NasDioConfig.effectiveSecondaryColor, Colors.orange);
    expect(nasPrimaryColor(), Colors.teal);
    expect(nasSecondaryColor(), Colors.orange);

    final overrideDio = NasDioService.createDio(customBaseUrl: 'https://v2.example.com');
    expect(overrideDio.options.baseUrl, 'https://v2.example.com');
  });

  testWidgets('NasDioService.sendRequest throws StateError when baseUrl is missing for relative endpoint', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    await expectLater(NasDioService.sendRequest(capturedContext, endpoint: '/users'), throwsA(isA<StateError>()));
  });

  test('nasResolveAssetPackage resolves nas_flutter_sdk for bundled assets and null for app assets', () {
    expect(nasResolveAssetPackage(NasSvgAsset.notice), nasFlutterSdkPackage);
    expect(nasResolveAssetPackage('assets/svg/app_custom.svg'), isNull);
    expect(nasResolveAssetPackage('assets/svg/app_custom.svg', package: 'my_app'), 'my_app');
  });

  testWidgets('NasLoadingOverlay.builder displays loader when NasGlobalLoader.show is called', (tester) async {
    NasGlobalLoader.customLoaderBuilder = (_, message) => Text(message ?? 'Loading...');

    await tester.pumpWidget(
      MaterialApp(
        builder: NasLoadingOverlay.builder,
        home: const Scaffold(body: Text('Home')),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Saving...'), findsNothing);

    NasGlobalLoader.show('Saving...');
    await tester.pump();

    expect(find.text('Saving...'), findsOneWidget);

    NasGlobalLoader.hide();
    await tester.pump();

    expect(find.text('Saving...'), findsNothing);
  });

  testWidgets('NasGlobalLoader.show falls back to root Overlay when MaterialApp.builder is omitted', (tester) async {
    NasGlobalLoader.customLoaderBuilder = (_, message) => Text(message ?? 'Fallback Loader');

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const Text('No Builder Home');
            },
          ),
        ),
      ),
    );

    expect(NasGlobalLoader.hasMountedHost, isFalse);

    NasGlobalLoader.show('Fallback Active', capturedContext);
    await tester.pump();

    expect(find.text('Fallback Active'), findsOneWidget);

    NasGlobalLoader.hide();
    await tester.pump();

    expect(find.text('Fallback Active'), findsNothing);
  });

  testWidgets('nasExecuteApi completes with request callback and hides loader', (tester) async {
    NasGlobalLoader.customLoaderBuilder = (_, message) => const Text('API Loading');

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        builder: NasLoadingOverlay.builder,
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    dynamic successData;
    final res = await nasExecuteApi(
      capturedContext,
      request: () async => Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: {'ok': true},
      ),
      onSuccess: (data) => successData = data,
    );
    await tester.pump();

    expect(res?.statusCode, 200);
    expect(successData, {'ok': true});
    expect(find.text('API Loading'), findsNothing);
  });

  testWidgets('NasOtpPageWidget renders masked phone number and triggers onSubmit', (tester) async {
    final controller = TextEditingController();
    var submitted = false;

    await tester.pumpWidget(
      MaterialApp(
        home: NasOtpPageWidget(phoneNumber: '01712345678', otpController: controller, onSubmit: () => submitted = true),
      ),
    );

    expect(find.textContaining('0171xxxxx78', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Verify'));
    expect(submitted, isTrue);

    controller.dispose();
  });

  testWidgets('NasDioConfig language switches SDK UI and error messages between en (default), bd, and hi', (
    tester,
  ) async {
    expect(NasSdkLanguage.supported, [NasSdkLanguage.en, NasSdkLanguage.bd, NasSdkLanguage.hi]);
    expect(NasDioConfig.language, NasSdkLanguage.en);
    expect(NasSdkStrings.sorry, 'Sorry');
    expect(NasSdkStrings.close, 'Close');
    expect(NasSdkStrings.goBack, 'Go Back');

    NasDioConfig.init(language: 'bd');
    expect(NasDioConfig.language, NasSdkLanguage.bd);
    expect(NasSdkStrings.sorry, 'দুঃখিত');
    expect(NasSdkStrings.close, 'বন্ধ করুন');
    expect(NasSdkStrings.goBack, 'ফিরে যান');

    NasDioConfig.init(language: 'bn');
    expect(NasDioConfig.language, NasSdkLanguage.bd);
    expect(NasSdkStrings.sorry, 'দুঃখিত');

    NasDioConfig.init(language: 'hi');
    expect(NasDioConfig.language, NasSdkLanguage.hi);
    expect(NasSdkStrings.sorry, 'क्षमा करें');
    expect(NasSdkStrings.close, 'बंद करें');
    expect(NasSdkStrings.goBack, 'वापस जाएँ');
    expect(NasSdkStrings.defaultStatusMessages[404], '10404. क्षमा करें, अनुरोधित पृष्ठ नहीं मिला।');
    expect(NasSdkStrings.errorBadge(404), 'नहीं मिला: 10404');
    expect(NasSdkStrings.errorBadge(400), 'अमान्य अनुरोध: 10400');
    expect(NasSdkStrings.errorBadge(502), 'गेटवे त्रुटि: 10502');

    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: NasOtpPageWidget(phoneNumber: '01712345678', otpController: controller, onSubmit: () {}),
      ),
    );

    expect(find.text('ओटीपी सत्यापन'), findsOneWidget);
    expect(find.text('सत्यापित करें'), findsOneWidget);
    expect(find.textContaining('पर ओटीपी भेजा गया है', findRichText: true), findsOneWidget);

    controller.dispose();
  });

  testWidgets('onUnauthorized triggers for custom status codes (e.g. 419) and HTTP 200 expired payloads', (
    tester,
  ) async {
    var unauthorizedCalls = 0;
    dynamic lastUnauthorizedData;
    var successCalled = false;

    NasDioConfig.init(
      unauthorizedStatusCodes: const {401, 419},
      isUnauthorizedResponse: (statusCode, responseData) {
        return responseData is Map && responseData['message'] == 'Token expired';
      },
      onUnauthorized: (context, responseData) {
        unauthorizedCalls++;
        lastUnauthorizedData = responseData;
      },
    );

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        builder: NasLoadingOverlay.builder,
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    // 1. Custom status code 419 via DioException
    final req419 = RequestOptions(path: '/test-419');
    await nasExecuteApi(
      capturedContext,
      request: () async => throw DioException(
        requestOptions: req419,
        response: Response(requestOptions: req419, statusCode: 419, data: {'error': 'csrf_or_token_expired'}),
        type: DioExceptionType.badResponse,
      ),
      onSuccess: (_) => successCalled = true,
    );
    await tester.pump();

    expect(unauthorizedCalls, 1);
    expect(lastUnauthorizedData, {'error': 'csrf_or_token_expired'});
    expect(successCalled, isFalse);

    // 2. HTTP 200 with token-expired payload
    final req200 = RequestOptions(path: '/test-200-expired');
    await nasExecuteApi(
      capturedContext,
      request: () async =>
          Response(requestOptions: req200, statusCode: 200, data: {'status': false, 'message': 'Token expired'}),
      onSuccess: (_) => successCalled = true,
    );
    await tester.pump();

    expect(unauthorizedCalls, 2);
    expect(lastUnauthorizedData, {'status': false, 'message': 'Token expired'});
    expect(successCalled, isFalse);
  });

  testWidgets('NasOtpPageWidget supports custom subtitle and resend labels', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: NasOtpPageWidget(
          phoneNumber: '01712345678',
          otpController: controller,
          resendSeconds: 0,
          customSubtitle: 'Enter the code sent to your email',
          notReceivedText: 'No code?',
          resendText: 'Send again',
          onSubmit: () {},
        ),
      ),
    );

    expect(find.text('Enter the code sent to your email'), findsOneWidget);
    expect(find.textContaining('0171xxxxx78', findRichText: true), findsNothing);
    expect(find.text('No code?'), findsOneWidget);
    expect(find.text('Send again'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: NasOtpPageWidget(
          phoneNumber: '01712345678',
          otpController: controller,
          otpSentStartText: 'Code sent to ',
          otpSentEndText: ' via SMS',
          onSubmit: () {},
        ),
      ),
    );

    expect(find.textContaining('Code sent to 0171xxxxx78 via SMS', findRichText: true), findsOneWidget);
  });

  testWidgets('NasTextField renders label, required star, and hint text', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              NasTextField(controller: controller, labelText: 'Full Name', hintText: 'Enter name'),
              NasTextField(controller: controller, labelText: 'Nickname', optional: true),
            ],
          ),
        ),
      ),
    );

    expect(find.textContaining('Full Name *', findRichText: true), findsOneWidget);
    expect(find.text('Enter name'), findsOneWidget);
    expect(find.textContaining('Nickname', findRichText: true), findsOneWidget);
  });

  testWidgets(
    'onUnauthorized does not trigger on 401 unless unauthorizedStatusCodes or isUnauthorizedResponse is set',
    (tester) async {
      var unauthorizedCalls = 0;
      NasDioConfig.init(onUnauthorized: (_, _) => unauthorizedCalls++);

      expect(NasDioConfig.unauthorizedStatusCodes, isEmpty);
      expect(NasDioConfig.isUnauthorized(401, null), isFalse);

      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final req401 = RequestOptions(path: '/test-401');
      await nasExecuteApi(
        capturedContext,
        showAlertOnError: false,
        request: () async => throw DioException(
          requestOptions: req401,
          response: Response(requestOptions: req401, statusCode: 401, data: {'error': 'unauthorized'}),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(unauthorizedCalls, 0);
    },
  );

  testWidgets('NasBottomNavWidget switches tabs, displays badges, and respects onBeforeTabChange', (tester) async {
    var allowSwitch = false;
    int? lastTab;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NasBottomNavWidget(
            pages: const [
              Center(child: Text('Home Page')),
              Center(child: Text('Alerts Page')),
            ],
            items: const [
              NasBottomNavItem(icon: Icons.home, label: 'Home'),
              NasBottomNavItem(icon: Icons.notifications, label: 'Alerts', badgeCount: 120),
            ],
            onBeforeTabChange: (_) async => allowSwitch,
            onTabChanged: (index) => lastTab = index,
          ),
        ),
      ),
    );

    expect(find.text('Home Page'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pump();
    expect(lastTab, isNull);

    allowSwitch = true;
    await tester.tap(find.text('Alerts'));
    await tester.pump();
    expect(lastTab, 1);
  });

  test('NasDioConfig global defaults for errorAlertType, showGlobalLoader, and showAlertOnError', () {
    NasDioConfig.reset();
    expect(NasDioConfig.defaultErrorAlertType, NasErrorAlertType.dialog);
    expect(NasDioConfig.defaultShowGlobalLoader, isTrue);
    expect(NasDioConfig.defaultShowAlertOnError, isTrue);

    NasDioConfig.init(errorAlertType: NasErrorAlertType.popup, showGlobalLoader: false, showAlertOnError: false);
    expect(NasDioConfig.defaultErrorAlertType, NasErrorAlertType.popup);
    expect(NasDioConfig.defaultShowGlobalLoader, isFalse);
    expect(NasDioConfig.defaultShowAlertOnError, isFalse);

    NasDioConfig.reset();
    expect(NasDioConfig.defaultErrorAlertType, NasErrorAlertType.dialog);
    expect(NasDioConfig.defaultShowGlobalLoader, isTrue);
    expect(NasDioConfig.defaultShowAlertOnError, isTrue);
  });

  testWidgets('2xx status codes (204, 202) are valid and trigger onStatus204 / onSuccess', (tester) async {
    NasDioConfig.init(baseUrl: 'https://example.com');
    final dio = NasDioService.createDio();
    expect(dio.options.validateStatus(200), isTrue);
    expect(dio.options.validateStatus(201), isTrue);
    expect(dio.options.validateStatus(202), isTrue);
    expect(dio.options.validateStatus(204), isTrue);
    expect(dio.options.validateStatus(299), isTrue);
    expect(dio.options.validateStatus(300), isFalse);
    expect(dio.options.validateStatus(400), isFalse);

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    var status204Called = false;
    var success204Called = false;
    await nasExecuteApi(
      capturedContext,
      showGlobalLoader: false,
      request: () async => Response(requestOptions: RequestOptions(path: '/delete'), statusCode: 204),
      onStatus204: (_) => status204Called = true,
      onSuccess: (_) => success204Called = true,
    );
    expect(status204Called, isTrue);
    expect(success204Called, isFalse);

    var fallback204SuccessCalled = false;
    await nasExecuteApi(
      capturedContext,
      showGlobalLoader: false,
      request: () async => Response(requestOptions: RequestOptions(path: '/delete'), statusCode: 204),
      onSuccess: (_) => fallback204SuccessCalled = true,
    );
    expect(fallback204SuccessCalled, isTrue);

    var success202Called = false;
    await nasExecuteApi(
      capturedContext,
      showGlobalLoader: false,
      request: () async => Response(requestOptions: RequestOptions(path: '/job'), statusCode: 202),
      onSuccess: (_) => success202Called = true,
    );
    expect(success202Called, isTrue);
  });

  testWidgets('NasTextField supports custom height and safe obscureText with maxLines', (tester) async {
    final ctrl = TextEditingController();
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              NasTextField(
                controller: ctrl,
                hintText: 'Tall field',
                height: 64,
              ),
              NasTextField(
                controller: ctrl,
                hintText: 'Compact field',
                prefixIcon: Icons.person_outline_rounded,
                height: 40,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              NasTextField(
                controller: ctrl,
                hintText: 'Password',
                obscureText: true,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );

    final tallFieldSize = tester.getSize(find.byType(TextFormField).first);
    final compactFieldSize = tester.getSize(find.byType(TextFormField).at(1));
    expect(tallFieldSize.height, greaterThanOrEqualTo(64));
    expect(compactFieldSize.height, lessThanOrEqualTo(42));
    expect(find.text('Password'), findsOneWidget);
  });
}
