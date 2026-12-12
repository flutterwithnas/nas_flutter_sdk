import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/nas_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await nasPreLoadSVG();

  NasDioConfig.init(
    baseUrl: 'https://api.example.com',
    language: 'en', // 'en' (default), 'bd' (Bengali, or 'bn' alias), or 'hi' (Hindi)
    primaryColor: const Color(0xff137547),
    secondaryColor: const Color(0xff00607a),
    unauthorizedStatusCodes: const {401, 419},
    isUnauthorizedResponse: (statusCode, responseData) {
      return responseData is Map && responseData['message'] == 'Token expired';
    },
    onUnauthorized: (context, responseData) {
      // Navigate to login screen
    },
  );

  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'nas_flutter_sdk Example',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: NasLoadingOverlay.builder,
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatelessWidget {
  const ExampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('nas_flutter_sdk Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const NasAppVersionChecker(fontSize: 12),
            nasHeight16(),
            NasDioActionButton(text: 'Call Sample API', action: (ctx) async => null, onSuccess: (_) {}),
            nasHeight12(),
            ElevatedButton(
              onPressed: () {
                showNasMaterialAlert(
                  context: context,
                  title: 'Hello',
                  message: 'This is a reusable alert from nas_flutter_sdk.',
                  svgAssetPath: NasSvgAsset.info,
                );
              },
              child: const Text('Show Alert'),
            ),
          ],
        ),
      ),
    );
  }
}
