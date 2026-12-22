import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/api_config/nas_api_state.dart';
import 'package:nas_flutter_sdk/core/constant/nas_alerts_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_error_message_page.dart';
import 'package:nas_flutter_sdk/core/constant/nas_height_width.dart';
import 'package:nas_flutter_sdk/core/constant/nas_loading_overlay.dart';
import 'package:nas_flutter_sdk/core/constant/nas_navigation_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_sdk_strings.dart';
import 'package:nas_flutter_sdk/core/service/nas_svg_preload.dart';
import 'package:provider/provider.dart';

/// Defines how API error alerts are presented to the user
enum NasErrorAlertType {
  /// Opens full page using [NasStatusMessagePage.error] (default)
  page,

  /// Shows a pop-up dialog using [showNasMaterialAlert]
  popup,

  /// Alias for popup dialog
  dialog,
}

/// Aliases for convenience
typedef NasDioBuilder<T> = NasDioRequestWidget<T>;

/// ─────────────────────────────────────────────────────────────────────────────
/// SDK CONFIGURATION & TIMEOUT SETTINGS
/// ─────────────────────────────────────────────────────────────────────────────
/// Configure once in your app's `main()` before calling any API methods:
/// ```dart
/// NasDioConfig.init(
///   baseUrl: 'https://api.example.com',
///   extraHeadersProvider: () async => {'X-App-Version': '1.0.0'},
///   onUnauthorized: (context, data) => nasPushAndRemoveAll(context, const LoginPage()),
/// );
/// ```
class NasDioConfig {
  /// Default timeout timer for all requests.
  /// If the server does not respond within this duration, a timeout exception is thrown.
  static Duration defaultTimeout = const Duration(seconds: 60);

  /// Default Base URL configured by the host application.
  static String? baseUrl;

  /// Optional primary color used by SDK loaders, refresh indicators, widgets, and default buttons.
  /// Falls back to [NasSdkColors.defaultPrimary] when null.
  static Color? get primaryColor => NasSdkColors.primaryColor;
  static set primaryColor(Color? value) => NasSdkColors.primaryColor = value;

  /// Optional secondary color used by SDK accents and secondary actions.
  /// Falls back to [NasSdkColors.defaultSecondary] when null.
  static Color? get secondaryColor => NasSdkColors.secondaryColor;
  static set secondaryColor(Color? value) => NasSdkColors.secondaryColor = value;

  /// Effective primary color used internally by SDK widgets.
  static Color get effectivePrimaryColor => NasSdkColors.effectivePrimary;

  /// Effective secondary color used internally by SDK widgets.
  static Color get effectiveSecondaryColor => NasSdkColors.effectiveSecondary;

  /// Optional custom auth token resolver.
  /// When null, reads `'access_token'` then `'token'` from [FlutterSecureStorage].
  static Future<String?> Function()? tokenProvider;

  /// Optional default headers appended to every request (e.g. device ID, app version, locale).
  /// Per-request `customHeaders` override values returned by this provider.
  static Future<Map<String, String>> Function()? extraHeadersProvider;

  /// Optional callback executed when a request is considered unauthorized.
  /// Typically clears local credentials and navigates to the login/welcome screen.
  ///
  /// Triggered only when [isUnauthorized] returns `true` (via [unauthorizedStatusCodes]
  /// or [isUnauthorizedResponse] configured in [NasDioConfig.init]).
  static FutureOr<void> Function(BuildContext context, dynamic responseData)? onUnauthorized;

  /// HTTP status codes treated as unauthorized (defaults to `{}` — none).
  /// Pass codes such as `{401}` or `{401, 419}` in [NasDioConfig.init] to opt in.
  static Set<int> unauthorizedStatusCodes = const {};

  /// Optional predicate to dynamically determine if a response is unauthorized
  /// based on its [statusCode] and decoded [responseData] (including HTTP `200`
  /// responses that carry a token-expired/invalid payload).
  static bool Function(int? statusCode, dynamic responseData)? isUnauthorizedResponse;

  /// Returns `true` if the given [statusCode] and [responseData] should trigger [onUnauthorized].
  static bool isUnauthorized(int? statusCode, dynamic responseData) {
    if (statusCode != null && unauthorizedStatusCodes.contains(statusCode)) {
      return true;
    }
    if (isUnauthorizedResponse != null) {
      return isUnauthorizedResponse!(statusCode, responseData);
    }
    return false;
  }

  /// Optional status validator passed to Dio `BaseOptions.validateStatus`.
  /// Defaults to `status != null && status >= 200 && status < 300` (all `2xx` codes).
  static bool Function(int? statusCode)? validateStatus;

  /// Optional extra interceptors added to every Dio client created by [NasDioService.createDio].
  static List<Interceptor> interceptors = [];

  /// Enables or disables request/response logging in [NasDioService].
  static bool enableLogs = true;

  /// Default error alert style used when a request or widget does not specify `errorAlertType`.
  /// Defaults to [NasErrorAlertType.dialog].
  static NasErrorAlertType defaultErrorAlertType = NasErrorAlertType.dialog;

  /// Default value for `showGlobalLoader` when not specified per request/widget.
  static bool defaultShowGlobalLoader = true;

  /// Default value for `showAlertOnError` when not specified per request/widget.
  static bool defaultShowAlertOnError = true;

  /// Active SDK language (`'en'` by default, `'bd'` for Bengali, or `'hi'` for Hindi).
  static String get language => NasSdkLanguage.current;
  static set language(String value) => NasSdkLanguage.configure(value);

  /// Convenience initializer to configure SDK-wide networking behavior, language, and colors in `main()`.
  static void init({
    String? baseUrl,
    String? language,
    Duration? defaultTimeout,
    Color? primaryColor,
    Color? secondaryColor,
    Future<String?> Function()? tokenProvider,
    Future<Map<String, String>> Function()? extraHeadersProvider,
    FutureOr<void> Function(BuildContext context, dynamic responseData)? onUnauthorized,
    Set<int>? unauthorizedStatusCodes,
    bool Function(int? statusCode, dynamic responseData)? isUnauthorizedResponse,
    bool Function(int? statusCode)? validateStatus,
    List<Interceptor>? interceptors,
    bool? enableLogs,
    NasErrorAlertType? errorAlertType,
    bool? showGlobalLoader,
    bool? showAlertOnError,
  }) {
    if (baseUrl != null) NasDioConfig.baseUrl = baseUrl;
    NasSdkLanguage.configure(language);
    if (defaultTimeout != null) NasDioConfig.defaultTimeout = defaultTimeout;
    NasSdkColors.configure(primaryColor: primaryColor, secondaryColor: secondaryColor);
    if (tokenProvider != null) NasDioConfig.tokenProvider = tokenProvider;
    if (extraHeadersProvider != null) NasDioConfig.extraHeadersProvider = extraHeadersProvider;
    if (onUnauthorized != null) NasDioConfig.onUnauthorized = onUnauthorized;
    if (unauthorizedStatusCodes != null) NasDioConfig.unauthorizedStatusCodes = unauthorizedStatusCodes;
    if (isUnauthorizedResponse != null) NasDioConfig.isUnauthorizedResponse = isUnauthorizedResponse;
    if (validateStatus != null) NasDioConfig.validateStatus = validateStatus;
    if (interceptors != null) NasDioConfig.interceptors = interceptors;
    if (enableLogs != null) NasDioConfig.enableLogs = enableLogs;
    if (errorAlertType != null) NasDioConfig.defaultErrorAlertType = errorAlertType;
    if (showGlobalLoader != null) NasDioConfig.defaultShowGlobalLoader = showGlobalLoader;
    if (showAlertOnError != null) NasDioConfig.defaultShowAlertOnError = showAlertOnError;
  }

  /// Resets all configuration back to defaults. Useful for tests.
  static void reset() {
    defaultTimeout = const Duration(seconds: 60);
    baseUrl = null;
    NasSdkLanguage.reset();
    NasSdkColors.reset();
    tokenProvider = null;
    extraHeadersProvider = null;
    onUnauthorized = null;
    unauthorizedStatusCodes = const {};
    isUnauthorizedResponse = null;
    validateStatus = null;
    interceptors = [];
    enableLogs = true;
    defaultErrorAlertType = NasErrorAlertType.dialog;
    defaultShowGlobalLoader = true;
    defaultShowAlertOnError = true;
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// STANDALONE DIO SERVICE
/// ─────────────────────────────────────────────────────────────────────────────
class NasDioService {
  static void _log(String message) {
    if (NasDioConfig.enableLogs) {
      log(message);
    }
  }

  /// Creates a Dio client with configurable timeout and base URL.
  static Dio createDio({Duration? timeoutDuration, String? customBaseUrl}) {
    final timeout = timeoutDuration ?? NasDioConfig.defaultTimeout;
    final resolvedBaseUrl = customBaseUrl ?? NasDioConfig.baseUrl ?? '';

    final dio = Dio(
      BaseOptions(
        baseUrl: resolvedBaseUrl,
        followRedirects: true,
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
        validateStatus:
            NasDioConfig.validateStatus ??
            (status) {
              return status != null && status >= 200 && status < 300;
            },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _log('API Hit: [${options.method}] ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _log('Request URL: ${response.requestOptions.uri} : ${response.statusCode}');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _log('Request URL: ${error.requestOptions.uri} : ${error.response?.statusCode ?? error.message}');
          return handler.next(error);
        },
      ),
    );

    if (NasDioConfig.interceptors.isNotEmpty) {
      dio.interceptors.addAll(NasDioConfig.interceptors);
    }

    return dio;
  }

  /// Sends a request with automatic headers (Token, Extra Headers),
  /// multipart file support, and custom timeout duration.
  static Future<Response?> sendRequest(
    BuildContext context, {
    required String endpoint,
    String method = 'GET',
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    List<Map<String, String>>? files,
    dynamic rawData,
    Map<String, String>? customHeaders,
    Duration? timeoutDuration,
    String? customBaseUrl,
    ProgressCallback? onReceiveProgress,
    bool token = true,
  }) async {
    final resolvedBaseUrl = customBaseUrl ?? NasDioConfig.baseUrl ?? '';
    final isAbsoluteUrl = endpoint.startsWith('http://') || endpoint.startsWith('https://');
    if (resolvedBaseUrl.isEmpty && !isAbsoluteUrl) {
      throw StateError(
        'NasDioConfig.baseUrl is not configured. Call NasDioConfig.init(baseUrl: ...) in main(), '
        'pass customBaseUrl, or use a full URL endpoint.',
      );
    }

    final dio = createDio(timeoutDuration: timeoutDuration, customBaseUrl: customBaseUrl);

    String? authToken;
    if (token) {
      try {
        if (NasDioConfig.tokenProvider != null) {
          authToken = await NasDioConfig.tokenProvider!();
        } else {
          authToken =
              await const FlutterSecureStorage().read(key: 'access_token') ??
              await const FlutterSecureStorage().read(key: 'token');
        }
      } catch (_) {}
    }

    Map<String, String> extraHeaders = const {};
    if (NasDioConfig.extraHeadersProvider != null) {
      try {
        extraHeaders = await NasDioConfig.extraHeadersProvider!();
      } catch (_) {}
    }

    final Map<String, dynamic> headers = {
      "Accept": "application/json",
      ...extraHeaders,
      if (token && authToken != null) "Authorization": authToken,
    };

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    if (!headers.containsKey("Content-Type")) {
      if (rawData != null || method.toUpperCase() == 'GET') {
        headers["Content-Type"] = "application/json";
      } else {
        headers["Content-Type"] = "multipart/form-data";
      }
    }

    final options = Options(headers: headers);

    // 2. Prepare payload
    dynamic finalData;
    if (rawData != null) {
      finalData = rawData;
    } else if (method.toUpperCase() != 'GET') {
      final formData = FormData();
      if (body != null) {
        formData.fields.addAll(body.entries.map((e) => MapEntry(e.key, e.value.toString())));
      }
      if (files != null && files.isNotEmpty) {
        for (final file in files) {
          final key = file["key"];
          final path = file["path"];
          if (key != null && path != null && path.trim().isNotEmpty) {
            final fileName = path.split(RegExp(r'[/\\]')).last;
            formData.files.add(MapEntry(key, await MultipartFile.fromFile(path, filename: fileName)));
          }
        }
      }
      finalData = formData;
    }

    // 3. Execute
    try {
      final upperMethod = method.toUpperCase();
      final Response response;
      switch (upperMethod) {
        case 'GET':
          response = await dio.get(
            endpoint,
            queryParameters: queryParameters,
            options: options,
            onReceiveProgress: onReceiveProgress,
          );
        case 'PUT':
          response = await dio.put(endpoint, data: finalData, options: options, onReceiveProgress: onReceiveProgress);
        case 'PATCH':
          response = await dio.patch(endpoint, data: finalData, options: options, onReceiveProgress: onReceiveProgress);
        case 'DELETE':
          response = await dio.delete(endpoint, data: finalData, options: options);
        case 'POST':
        default:
          response = await dio.post(endpoint, data: finalData, options: options, onReceiveProgress: onReceiveProgress);
      }

      if (NasDioConfig.isUnauthorized(response.statusCode, response.data)) {
        if (context.mounted) {
          await handleUnauthorizedIfNeeded(
            context,
            statusCode: response.statusCode,
            data: response.data,
            requestOptions: response.requestOptions,
          );
        }
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'Unauthorized response (${response.statusCode})',
        );
      }

      return response;
    } on DioException catch (e) {
      if (context.mounted) {
        await handleUnauthorizedIfNeeded(
          context,
          statusCode: e.response?.statusCode,
          data: e.response?.data,
          requestOptions: e.requestOptions,
        );
      }
      rethrow;
    }
  }

  static const String _unauthorizedHandledKey = '_nasUnauthorizedHandled';

  /// Checks [NasDioConfig.isUnauthorized] and invokes [handleUnauthorized] at most
  /// once per request. Returns `true` if the response was unauthorized.
  static Future<bool> handleUnauthorizedIfNeeded(
    BuildContext context, {
    required int? statusCode,
    required dynamic data,
    RequestOptions? requestOptions,
  }) async {
    if (!NasDioConfig.isUnauthorized(statusCode, data)) return false;

    final alreadyHandled = requestOptions?.extra[_unauthorizedHandledKey] == true;
    if (!alreadyHandled) {
      if (requestOptions != null) {
        requestOptions.extra[_unauthorizedHandledKey] = true;
      }
      if (context.mounted) {
        await handleUnauthorized(context, data);
      }
    }
    return true;
  }

  /// Handles unauthorized responses (401 by default, or custom status/payload rules).
  static Future<void> handleUnauthorized(BuildContext context, dynamic responseData) async {
    if (NasDioConfig.onUnauthorized != null) {
      await NasDioConfig.onUnauthorized!(context, responseData);
      return;
    }

    if (responseData is Map && responseData['error'] == 'invalid token') {
      await const FlutterSecureStorage().deleteAll();
    }
  }

  /// Low-code API executor with built-in timer, automatic 400, 404, 429 error handling,
  /// and direct endpoint or request support.
  static Future<Response?> executeApi(
    BuildContext context, {
    String? endpoint,
    String method = 'POST',
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    List<Map<String, String>>? files,
    dynamic rawData,
    Map<String, String>? customHeaders,
    Duration? timeoutDuration,
    String? customBaseUrl,
    bool token = true,
    Future<Response?> Function()? request,
    FutureOr<void> Function(dynamic data)? onSuccess,
    FutureOr<void> Function(dynamic data)? onStatus200,
    FutureOr<void> Function(dynamic data)? onStatus201,
    FutureOr<void> Function(dynamic data)? onStatus204,
    void Function(DioException error)? onError,
    void Function(DioException error)? onStatus400,
    void Function(DioException error)? onStatus401,
    void Function(DioException error)? onStatus403,
    void Function(DioException error)? onStatus404,
    void Function(DioException error)? onStatus405,
    void Function(DioException error)? onStatus409,
    void Function(DioException error)? onStatus422,
    void Function(DioException error)? onStatus429,
    void Function(DioException error)? onStatus500,
    void Function(DioException error)? onStatus502,
    void Function(DioException error)? onStatus503,
    void Function(DioException error)? onStatus504,
    String? status200Message,
    String? status201Message,
    String? status400Message,
    String? status401Message,
    String? status403Message,
    String? status404Message,
    String? status409Message,
    String? status422Message,
    String? status429Message,
    String? status500Message,
    String? status502Message,
    String? status503Message,
    String? status504Message,
    Map<int, String>? customErrorMessages,
    bool? showGlobalLoader,
    String? loaderMessage,
    bool? showAlertOnError,
    NasErrorAlertType? errorAlertType,
    NasApiStateMixin? stateMixin,
    bool notify = true,
  }) async {
    assert(endpoint != null || request != null, 'Either endpoint or request must be provided to nasExecuteApi');
    showGlobalLoader ??= NasDioConfig.defaultShowGlobalLoader;
    showAlertOnError ??= NasDioConfig.defaultShowAlertOnError;

    stateMixin?.setApiLoading(notify: notify);

    if (showGlobalLoader) {
      NasGlobalLoader.show(loaderMessage, context);
    }

    try {
      final Response? response;
      if (request != null) {
        response = await request();
        if (response != null) {
          _log('Request URL: ${response.requestOptions.uri} : ${response.statusCode}');
        }
      } else {
        response = await NasDioService.sendRequest(
          context,
          endpoint: endpoint!,
          method: method,
          body: body,
          queryParameters: queryParameters,
          files: files,
          rawData: rawData,
          customHeaders: customHeaders,
          timeoutDuration: timeoutDuration,
          customBaseUrl: customBaseUrl,
          token: token,
        );
      }

      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }

      if (response == null) {
        stateMixin?.setApiError(message: NasSdkStrings.requestNotCompleted, notify: notify);
        return null;
      }

      if (context.mounted &&
          await NasDioService.handleUnauthorizedIfNeeded(
            context,
            statusCode: response.statusCode,
            data: response.data,
            requestOptions: response.requestOptions,
          )) {
        stateMixin?.setApiError(
          message: NasSdkStrings.defaultStatusMessages[401] ?? NasSdkStrings.fallbackTryAgain,
          code: response.statusCode,
          notify: notify,
        );
        return null;
      }

      stateMixin?.setApiSuccess(code: response.statusCode, notify: notify);

      if (response.statusCode == 200) {
        if (onStatus200 != null) {
          await onStatus200.call(response.data);
        } else {
          await onSuccess?.call(response.data);
        }
      } else if (response.statusCode == 201) {
        if (onStatus201 != null) {
          await onStatus201.call(response.data);
        } else if (onSuccess != null) {
          await onSuccess.call(response.data);
        } else {
          // 201 was NOT handled manually: show default message like others
          final backendMsg = NasDioErrorHandler.extractBackendMessageFromData(response.data);
          final msg =
              status201Message ??
              (backendMsg != null && backendMsg.trim().isNotEmpty
                  ? (backendMsg.startsWith('10201.') ? backendMsg : '10201. $backendMsg')
                  : NasDioErrorHandler.defaultStatusMessages[201]!);

          if (context.mounted) {
            if (showAlertOnError) {
              showNasMaterialAlert(
                context: context,
                title: NasSdkStrings.success201Title,
                message: msg,
                svgAssetPath: NasSvgAsset.noticeYellow,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
            }
          }
        }
      } else if (response.statusCode == 204) {
        if (onStatus204 != null) {
          await onStatus204.call(response.data);
        } else {
          await onSuccess?.call(response.data);
        }
      } else {
        await onSuccess?.call(response.data);
      }

      return response;
    } on DioException catch (e) {
      if (request != null) {
        _log('Request URL: ${e.requestOptions.uri} : ${e.response?.statusCode ?? e.message}');
      }
      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }

      final code = e.response?.statusCode;
      final unauthorizedHandled = context.mounted
          ? await NasDioService.handleUnauthorizedIfNeeded(
              context,
              statusCode: code,
              data: e.response?.data,
              requestOptions: e.requestOptions,
            )
          : NasDioConfig.isUnauthorized(code, e.response?.data);

      NasDioErrorHandler.dispatchStatusCallbacks(
        e,
        onError: onError,
        onStatus400: onStatus400,
        onStatus401: onStatus401,
        onStatus403: onStatus403,
        onStatus404: onStatus404,
        onStatus405: onStatus405,
        onStatus409: onStatus409,
        onStatus422: onStatus422,
        onStatus429: onStatus429,
        onStatus500: onStatus500,
        onStatus502: onStatus502,
        onStatus503: onStatus503,
        onStatus504: onStatus504,
      );

      final msg = NasDioErrorHandler.getErrorMessage(
        e,
        status200Message: status200Message,
        status201Message: status201Message,
        status400Message: status400Message,
        status401Message: status401Message,
        status403Message: status403Message,
        status404Message: status404Message,
        status409Message: status409Message,
        status422Message: status422Message,
        status429Message: status429Message,
        status500Message: status500Message,
        status502Message: status502Message,
        status503Message: status503Message,
        status504Message: status504Message,
        customMessages: customErrorMessages,
      );

      stateMixin?.setApiError(message: msg, code: code, exception: e, notify: notify);

      if (showAlertOnError && context.mounted && !(unauthorizedHandled && NasDioConfig.onUnauthorized != null)) {
        NasDioErrorHandler.showDefaultErrorAlert(
          context,
          error: e,
          alertType: errorAlertType,
          status400Message: status400Message,
          status401Message: status401Message,
          status403Message: status403Message,
          status404Message: status404Message,
          status409Message: status409Message,
          status422Message: status422Message,
          status429Message: status429Message,
          status500Message: status500Message,
          status502Message: status502Message,
          status503Message: status503Message,
          status504Message: status504Message,
          customMessages: customErrorMessages,
        );
      }

      return null;
    } catch (e, stackTrace) {
      _log('nasExecuteApi Error: $e\n$stackTrace');
      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }
      if (e is StateError) rethrow;

      final fallbackMsg = NasSdkStrings.fallbackTryAgain;
      stateMixin?.setApiError(message: fallbackMsg, notify: notify);

      if (showAlertOnError && context.mounted) {
        if ((errorAlertType ?? NasDioConfig.defaultErrorAlertType) == NasErrorAlertType.page) {
          nasPushPage(context, NasStatusMessagePage.error(message: fallbackMsg));
        } else {
          showNasMaterialAlert(context: context, message: fallbackMsg);
        }
      }
      return null;
    }
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// INDEPENDENT TOP-LEVEL API EXECUTOR
/// ─────────────────────────────────────────────────────────────────────────────
/// Low-code API executor with built-in timer, automatic 400, 404, 429 error handling,
/// global loader, and direct endpoint or request support.
/// Can be invoked independently from anywhere (widgets, helper functions, controllers).
Future<Response?> nasExecuteApi(
  BuildContext context, {
  String? endpoint,
  String method = 'POST',
  Map<String, dynamic>? body,
  Map<String, dynamic>? queryParameters,
  List<Map<String, String>>? files,
  dynamic rawData,
  Map<String, String>? customHeaders,
  Duration? timeoutDuration,
  String? customBaseUrl,
  bool token = true,
  Future<Response?> Function()? request,
  FutureOr<void> Function(dynamic data)? onSuccess,
  FutureOr<void> Function(dynamic data)? onStatus200,
  FutureOr<void> Function(dynamic data)? onStatus201,
  FutureOr<void> Function(dynamic data)? onStatus204,
  void Function(DioException error)? onError,
  void Function(DioException error)? onStatus400,
  void Function(DioException error)? onStatus401,
  void Function(DioException error)? onStatus403,
  void Function(DioException error)? onStatus404,
  void Function(DioException error)? onStatus405,
  void Function(DioException error)? onStatus409,
  void Function(DioException error)? onStatus422,
  void Function(DioException error)? onStatus429,
  void Function(DioException error)? onStatus500,
  void Function(DioException error)? onStatus502,
  void Function(DioException error)? onStatus503,
  void Function(DioException error)? onStatus504,
  String? status200Message,
  String? status201Message,
  String? status400Message,
  String? status401Message,
  String? status403Message,
  String? status404Message,
  String? status409Message,
  String? status422Message,
  String? status429Message,
  String? status500Message,
  String? status502Message,
  String? status503Message,
  String? status504Message,
  Map<int, String>? customErrorMessages,
  bool? showGlobalLoader,
  String? loaderMessage,
  bool? showAlertOnError,
  NasErrorAlertType? errorAlertType,
  NasApiStateMixin? stateMixin,
  bool notify = true,
}) {
  return NasDioService.executeApi(
    context,
    endpoint: endpoint,
    method: method,
    body: body,
    queryParameters: queryParameters,
    files: files,
    rawData: rawData,
    customHeaders: customHeaders,
    timeoutDuration: timeoutDuration,
    customBaseUrl: customBaseUrl,
    token: token,
    request: request,
    onSuccess: onSuccess,
    onStatus200: onStatus200,
    onStatus201: onStatus201,
    onStatus204: onStatus204,
    onError: onError,
    onStatus400: onStatus400,
    onStatus401: onStatus401,
    onStatus403: onStatus403,
    onStatus404: onStatus404,
    onStatus405: onStatus405,
    onStatus409: onStatus409,
    onStatus422: onStatus422,
    onStatus429: onStatus429,
    onStatus500: onStatus500,
    onStatus502: onStatus502,
    onStatus503: onStatus503,
    onStatus504: onStatus504,
    status200Message: status200Message,
    status201Message: status201Message,
    status400Message: status400Message,
    status401Message: status401Message,
    status403Message: status403Message,
    status404Message: status404Message,
    status409Message: status409Message,
    status422Message: status422Message,
    status429Message: status429Message,
    status500Message: status500Message,
    status502Message: status502Message,
    status503Message: status503Message,
    status504Message: status504Message,
    customErrorMessages: customErrorMessages,
    showGlobalLoader: showGlobalLoader,
    loaderMessage: loaderMessage,
    showAlertOnError: showAlertOnError,
    errorAlertType: errorAlertType,
    stateMixin: stateMixin,
    notify: notify,
  );
}

/// ─────────────────────────────────────────────────────────────────────────────
/// PROVIDER ARCHITECTURE MIXIN
/// ─────────────────────────────────────────────────────────────────────────────
mixin NasApiStateMixin on ChangeNotifier {
  NasApiState apiState = NasApiState.initial;
  String? errorMessage;
  int? statusCode;
  DioException? dioException;

  bool get isLoading => apiState == NasApiState.loading;
  bool get hasError => apiState == NasApiState.error;
  bool get isSuccess => apiState == NasApiState.success;
  bool get isEmpty => apiState == NasApiState.empty;

  /// Resets state back to initial
  void resetApiState({bool notify = true}) {
    apiState = NasApiState.initial;
    errorMessage = null;
    statusCode = null;
    dioException = null;
    if (notify) notifyListeners();
  }

  /// Sets state to empty
  void setApiEmpty({bool notify = true}) {
    apiState = NasApiState.empty;
    errorMessage = null;
    if (notify) notifyListeners();
  }

  /// Sets state to loading
  void setApiLoading({bool notify = true}) {
    apiState = NasApiState.loading;
    errorMessage = null;
    statusCode = null;
    dioException = null;
    if (notify) notifyListeners();
  }

  /// Sets state to success
  void setApiSuccess({int? code, bool notify = true}) {
    apiState = NasApiState.success;
    errorMessage = null;
    statusCode = code;
    dioException = null;
    if (notify) notifyListeners();
  }

  /// Sets state to error
  void setApiError({String? message, int? code, DioException? exception, bool notify = true}) {
    apiState = NasApiState.error;
    errorMessage = message;
    statusCode = code;
    dioException = exception;
    if (notify) notifyListeners();
  }

  /// Low-code API executor with built-in timer, automatic 400, 404, 429 error handling,
  /// and direct endpoint or request support. Automatically updates [NasApiStateMixin] state.
  Future<Response?> executeApi(
    BuildContext context, {
    String? endpoint,
    String method = 'POST',
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    List<Map<String, String>>? files,
    dynamic rawData,
    Map<String, String>? customHeaders,
    Duration? timeoutDuration,
    String? customBaseUrl,
    bool token = true,
    Future<Response?> Function()? request,
    FutureOr<void> Function(dynamic data)? onSuccess,
    FutureOr<void> Function(dynamic data)? onStatus200,
    FutureOr<void> Function(dynamic data)? onStatus201,
    FutureOr<void> Function(dynamic data)? onStatus204,
    void Function(DioException error)? onError,
    void Function(DioException error)? onStatus400,
    void Function(DioException error)? onStatus401,
    void Function(DioException error)? onStatus403,
    void Function(DioException error)? onStatus404,
    void Function(DioException error)? onStatus405,
    void Function(DioException error)? onStatus409,
    void Function(DioException error)? onStatus422,
    void Function(DioException error)? onStatus429,
    void Function(DioException error)? onStatus500,
    void Function(DioException error)? onStatus502,
    void Function(DioException error)? onStatus503,
    void Function(DioException error)? onStatus504,
    String? status200Message,
    String? status201Message,
    String? status400Message,
    String? status401Message,
    String? status403Message,
    String? status404Message,
    String? status409Message,
    String? status422Message,
    String? status429Message,
    String? status500Message,
    String? status502Message,
    String? status503Message,
    String? status504Message,
    Map<int, String>? customErrorMessages,
    bool? showGlobalLoader,
    String? loaderMessage,
    bool? showAlertOnError,
    NasErrorAlertType? errorAlertType,
    bool notify = true,
  }) {
    return NasDioService.executeApi(
      context,
      endpoint: endpoint,
      method: method,
      body: body,
      queryParameters: queryParameters,
      files: files,
      rawData: rawData,
      customHeaders: customHeaders,
      timeoutDuration: timeoutDuration,
      customBaseUrl: customBaseUrl,
      token: token,
      request: request,
      onSuccess: onSuccess,
      onStatus200: onStatus200,
      onStatus201: onStatus201,
      onStatus204: onStatus204,
      onError: onError,
      onStatus400: onStatus400,
      onStatus401: onStatus401,
      onStatus403: onStatus403,
      onStatus404: onStatus404,
      onStatus405: onStatus405,
      onStatus409: onStatus409,
      onStatus422: onStatus422,
      onStatus429: onStatus429,
      onStatus500: onStatus500,
      onStatus502: onStatus502,
      onStatus503: onStatus503,
      onStatus504: onStatus504,
      status200Message: status200Message,
      status201Message: status201Message,
      status400Message: status400Message,
      status401Message: status401Message,
      status403Message: status403Message,
      status404Message: status404Message,
      status409Message: status409Message,
      status422Message: status422Message,
      status429Message: status429Message,
      status500Message: status500Message,
      status502Message: status502Message,
      status503Message: status503Message,
      status504Message: status504Message,
      customErrorMessages: customErrorMessages,
      showGlobalLoader: showGlobalLoader,
      loaderMessage: loaderMessage,
      showAlertOnError: showAlertOnError,
      errorAlertType: errorAlertType,
      stateMixin: this,
      notify: notify,
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// API CONSUMER WIDGET (PROVIDER + CONSUMER PATTERN)
/// ─────────────────────────────────────────────────────────────────────────────
class NasApiConsumer<T extends ChangeNotifier> extends StatelessWidget {
  final Widget Function(BuildContext context, T controller) builder;
  final VoidCallback? onRetry;
  final Widget Function(BuildContext context, T controller)? loadingBuilder;
  final Widget Function(BuildContext context, T controller)? emptyBuilder;
  final Widget Function(BuildContext context, T controller, String errorMessage, VoidCallback? retry)? errorBuilder;

  final String? status400Message;
  final String? status401Message;
  final String? status403Message;
  final String? status404Message;
  final String? status409Message;
  final String? status422Message;
  final String? status429Message;
  final String? status500Message;
  final String? status502Message;
  final String? status503Message;
  final String? status504Message;
  final Map<int, String>? customErrorMessages;

  final bool Function(T controller)? isLoading;
  final bool Function(T controller)? hasError;
  final String? Function(T controller)? errorMessage;
  final int? Function(T controller)? statusCode;

  const NasApiConsumer({
    super.key,
    required this.builder,
    this.onRetry,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.status400Message,
    this.status401Message,
    this.status403Message,
    this.status404Message,
    this.status409Message,
    this.status422Message,
    this.status429Message,
    this.status500Message,
    this.status502Message,
    this.status503Message,
    this.status504Message,
    this.customErrorMessages,
    this.isLoading,
    this.hasError,
    this.errorMessage,
    this.statusCode,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<T>(
      builder: (context, controller, child) {
        bool loading = false;
        bool error = false;
        bool empty = false;
        String? errText;
        int? code;
        DioException? dioEx;

        if (controller is NasApiStateMixin) {
          final mixin = controller as NasApiStateMixin;
          loading = mixin.isLoading;
          error = mixin.hasError;
          empty = mixin.isEmpty;
          errText = mixin.errorMessage;
          code = mixin.statusCode;
          dioEx = mixin.dioException;
        }

        if (isLoading != null) loading = isLoading!(controller);
        if (hasError != null) error = hasError!(controller);
        if (errorMessage != null) errText = errorMessage!(controller);
        if (statusCode != null) code = statusCode!(controller);

        // 1. Loading State
        if (loading) {
          if (loadingBuilder != null) {
            return loadingBuilder!(context, controller);
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: CircularProgressIndicator(color: NasDioConfig.effectivePrimaryColor),
            ),
          );
        }

        // 2. Error State (handled by default with Retry)
        if (error) {
          String finalMsg = errText ?? NasSdkStrings.fallbackTryAgain;
          if (code == 400 && status400Message != null) {
            finalMsg = status400Message!;
          } else if (code == 401 && status401Message != null) {
            finalMsg = status401Message!;
          } else if (code == 403 && status403Message != null) {
            finalMsg = status403Message!;
          } else if (code == 404 && status404Message != null) {
            finalMsg = status404Message!;
          } else if (code == 409 && status409Message != null) {
            finalMsg = status409Message!;
          } else if (code == 422 && status422Message != null) {
            finalMsg = status422Message!;
          } else if (code == 429 && status429Message != null) {
            finalMsg = status429Message!;
          } else if (code == 500 && status500Message != null) {
            finalMsg = status500Message!;
          } else if (code == 502 && status502Message != null) {
            finalMsg = status502Message!;
          } else if (code == 503 && status503Message != null) {
            finalMsg = status503Message!;
          } else if (code == 504 && status504Message != null) {
            finalMsg = status504Message!;
          } else if (code != null && customErrorMessages != null && customErrorMessages!.containsKey(code)) {
            finalMsg = customErrorMessages![code]!;
          }

          if (errorBuilder != null) {
            return errorBuilder!(context, controller, finalMsg, onRetry);
          }

          return NasDioDefaultErrorWidget(error: dioEx, message: finalMsg, statusCode: code, onRetry: onRetry ?? () {});
        }

        // 3. Empty State
        if (empty && emptyBuilder != null) {
          return emptyBuilder!(context, controller);
        }

        // 4. Success State
        return builder(context, controller);
      },
    );
  }
}

/// Controller for programmatically triggering reloads on [NasDioRequestWidget]
class NasDioRequestController extends ChangeNotifier {
  VoidCallback? _reloadCallback;

  void attach(VoidCallback callback) {
    _reloadCallback = callback;
  }

  void detach() {
    _reloadCallback = null;
  }

  void reload() {
    _reloadCallback?.call();
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// CENTRALIZED ERROR HANDLER
/// ─────────────────────────────────────────────────────────────────────────────
class NasDioErrorHandler {
  /// Standard user-facing message for server errors (500 and higher).
  /// Backend technical details/exceptions are never shown to the end-user.
  static String get serverErrorMessage => NasSdkStrings.serverErrorMessage;

  /// Dispatches per-status and generic error callbacks for a [DioException].
  static void dispatchStatusCallbacks(
    DioException error, {
    void Function(DioException error)? onError,
    void Function(DioException error)? onStatus400,
    void Function(DioException error)? onStatus401,
    void Function(DioException error)? onStatus403,
    void Function(DioException error)? onStatus404,
    void Function(DioException error)? onStatus405,
    void Function(DioException error)? onStatus409,
    void Function(DioException error)? onStatus422,
    void Function(DioException error)? onStatus429,
    void Function(DioException error)? onStatus500,
    void Function(DioException error)? onStatus502,
    void Function(DioException error)? onStatus503,
    void Function(DioException error)? onStatus504,
  }) {
    final statusMap = <int, void Function(DioException)? Function()>{
      400: () => onStatus400,
      401: () => onStatus401,
      403: () => onStatus403,
      404: () => onStatus404,
      405: () => onStatus405,
      409: () => onStatus409,
      422: () => onStatus422,
      429: () => onStatus429,
      500: () => onStatus500,
      502: () => onStatus502,
      503: () => onStatus503,
      504: () => onStatus504,
    };

    final code = error.response?.statusCode;
    if (code != null) {
      statusMap[code]?.call()?.call(error);
    }
    onError?.call(error);
  }

  static String? extractBackendMessage(DioException error) {
    return extractBackendMessageFromData(error.response?.data);
  }

  static String? extractBackendMessageFromData(dynamic data) {
    if (data == null) return null;

    if (data is String && data.trim().isNotEmpty) {
      if (!data.trim().startsWith('<')) {
        return data.trim();
      }
    }

    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['msg'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }

      if (data['errors'] != null) {
        final bullets = formatBulletPoints(data, parameter: 'errors');
        if (bullets != 'Sorry! Please try again') return bullets;
      }

      final err = data['error'];
      if (err != null && err.toString().trim().isNotEmpty) {
        return err.toString().trim();
      }

      final genericBullets = formatBulletPoints(data);
      if (genericBullets != 'Sorry! Please try again') {
        return genericBullets;
      }
    }

    return null;
  }

  /// Convert error JSON to bullet points
  static String formatBulletPoints(Map<String, dynamic> jsonMap, {String? parameter}) {
    final data = parameter != null
        ? jsonMap[parameter]
        : (jsonMap['data'] ?? jsonMap['message'] ?? jsonMap['errors'] ?? jsonMap);

    if (data == null) return 'Sorry! Please try again';
    if (data is String) return data;

    if (data is Map<String, dynamic>) {
      final buffer = StringBuffer();
      data.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          buffer.writeln("• ${value[0]}");
        } else if (value is String) {
          buffer.writeln("• $value");
        }
      });
      return buffer.toString();
    }

    return 'Sorry! Please try again';
  }

  /// Standard default status messages mapped to 10xxx error codes.
  static Map<int, String> get defaultStatusMessages => NasSdkStrings.defaultStatusMessages;

  /// Resolves the final error message with automatic defaults for all status codes.
  static String getErrorMessage(
    DioException? error, {
    String? status200Message,
    String? status201Message,
    String? status400Message,
    String? status401Message,
    String? status403Message,
    String? status404Message,
    String? status409Message,
    String? status422Message,
    String? status429Message,
    String? status500Message,
    String? status502Message,
    String? status503Message,
    String? status504Message,
    Map<int, String>? customMessages,
    String? fallbackMessage,
  }) {
    final String defaultUnmatchedMessage = NasSdkStrings.fallbackTryAgain;

    if (error == null) {
      return fallbackMessage ?? defaultUnmatchedMessage;
    }

    final statusCode = error.response?.statusCode;
    final backendMsg = extractBackendMessage(error);

    // 1. Direct status override parameters
    if (statusCode == 200 && status200Message != null) return status200Message;
    if (statusCode == 201 && status201Message != null) return status201Message;
    if (statusCode == 400 && status400Message != null) return status400Message;
    if (statusCode == 401 && status401Message != null) return status401Message;
    if (statusCode == 403 && status403Message != null) return status403Message;
    if (statusCode == 404 && status404Message != null) return status404Message;
    if (statusCode == 409 && status409Message != null) return status409Message;
    if (statusCode == 422 && status422Message != null) return status422Message;
    if (statusCode == 429 && status429Message != null) return status429Message;
    if (statusCode == 500 && status500Message != null) return status500Message;
    if (statusCode == 502 && status502Message != null) return status502Message;
    if (statusCode == 503 && status503Message != null) return status503Message;
    if (statusCode == 504 && status504Message != null) return status504Message;

    // 2. Custom status messages map override
    if (statusCode != null && customMessages != null && customMessages.containsKey(statusCode)) {
      return customMessages[statusCode]!;
    }

    // 3. 500++ Series (Server Errors):
    if (statusCode != null && statusCode >= 500) {
      return '10$statusCode. $serverErrorMessage';
    }

    // 4. If backend returned a specific message, prefix it with 10xxx code
    if (statusCode != null && backendMsg != null && backendMsg.trim().isNotEmpty) {
      final codePrefix = '10$statusCode.';
      if (backendMsg.startsWith(codePrefix) || backendMsg.startsWith('$statusCode.')) {
        return backendMsg;
      }
      return '$codePrefix $backendMsg';
    }

    // 5. Default message from our standard 400 series map
    if (statusCode != null && defaultStatusMessages.containsKey(statusCode)) {
      return defaultStatusMessages[statusCode]!;
    }

    // 6. Timeouts (Connection, Receive, Send timers)
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return NasSdkStrings.connectionTimeoutMessage;
    }

    // 7. Connection Error (Offline)
    if (error.type == DioExceptionType.connectionError) {
      return NasSdkStrings.noInternetMessage;
    }

    if (backendMsg != null) {
      return backendMsg;
    }

    // 8. If status code is not matched or unknown error
    return fallbackMessage ?? defaultUnmatchedMessage;
  }

  /// Show default error alert using [NasStatusMessagePage.error] (page) or [showNasMaterialAlert] (popup)
  static void showDefaultErrorAlert(
    BuildContext context, {
    required DioException error,
    NasErrorAlertType? alertType,
    String? status400Message,
    String? status401Message,
    String? status403Message,
    String? status404Message,
    String? status409Message,
    String? status422Message,
    String? status429Message,
    String? status500Message,
    String? status502Message,
    String? status503Message,
    String? status504Message,
    Map<int, String>? customMessages,
    String? customTitle,
    VoidCallback? onDismiss,
  }) {
    final message = getErrorMessage(
      error,
      status400Message: status400Message,
      status401Message: status401Message,
      status403Message: status403Message,
      status404Message: status404Message,
      status409Message: status409Message,
      status422Message: status422Message,
      status429Message: status429Message,
      status500Message: status500Message,
      status502Message: status502Message,
      status503Message: status503Message,
      status504Message: status504Message,
      customMessages: customMessages,
    );

    if (!context.mounted) return;

    if ((alertType ?? NasDioConfig.defaultErrorAlertType) == NasErrorAlertType.page) {
      nasPushPage(
        context,
        NasStatusMessagePage.error(
          message: message,
          onPressed: () {
            Navigator.pop(context);
            onDismiss?.call();
          },
        ),
      );
    } else {
      String title = customTitle ?? NasSdkStrings.sorryExclamation;
      String svgAsset = NasSvgAsset.notice;

      showNasMaterialAlert(
        context: context,
        title: title,
        message: message,
        svgAssetPath: svgAsset,
        leftButtonText: NasSdkStrings.close,
        leftButtonPressed: onDismiss,
      );
    }
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// DIO REQUEST WIDGET (DATA-FETCHING WIDGET)
/// ─────────────────────────────────────────────────────────────────────────────
class NasDioRequestWidget<T> extends StatefulWidget {
  final String? endpoint;
  final String method;
  final Map<String, dynamic>? queryParameters;
  final Map<String, dynamic>? body;
  final dynamic rawData;
  final Map<String, String>? customHeaders;
  final Duration? timeoutDuration;
  final String? customBaseUrl;
  final bool token;
  final Future<dynamic> Function(BuildContext context)? request;
  final T Function(dynamic data)? fromJson;
  final Widget Function(BuildContext context, T data) builder;
  final Widget Function(BuildContext context)? loadingBuilder;
  final Widget Function(BuildContext context)? emptyBuilder;
  final Widget Function(BuildContext context, DioException? error, VoidCallback retry)? errorBuilder;
  final NasDioRequestController? controller;
  final bool enablePullToRefresh;
  final bool showErrorDialog;
  final String? status400Message;
  final String? status401Message;
  final String? status403Message;
  final String? status404Message;
  final String? status409Message;
  final String? status422Message;
  final String? status429Message;
  final String? status500Message;
  final String? status502Message;
  final String? status503Message;
  final String? status504Message;
  final Map<int, String>? customErrorMessages;
  final void Function(DioException error)? onStatus400;
  final void Function(DioException error)? onStatus401;
  final void Function(DioException error)? onStatus403;
  final void Function(DioException error)? onStatus404;
  final void Function(DioException error)? onStatus405;
  final void Function(DioException error)? onStatus409;
  final void Function(DioException error)? onStatus422;
  final void Function(DioException error)? onStatus429;
  final void Function(DioException error)? onStatus500;
  final void Function(DioException error)? onStatus502;
  final void Function(DioException error)? onStatus503;
  final void Function(DioException error)? onStatus504;
  final void Function(DioException error)? onError;
  final void Function(T data)? onSuccess;
  final void Function(dynamic data)? onStatus200;
  final void Function(dynamic data)? onStatus201;
  final void Function(dynamic data)? onStatus204;
  final T? initialData;
  final bool autoFetch;

  const NasDioRequestWidget({
    super.key,
    this.endpoint,
    this.method = 'GET',
    this.queryParameters,
    this.body,
    this.rawData,
    this.customHeaders,
    this.timeoutDuration,
    this.customBaseUrl,
    this.token = true,
    this.request,
    this.fromJson,
    required this.builder,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.controller,
    this.enablePullToRefresh = false,
    this.showErrorDialog = false,
    this.status400Message,
    this.status401Message,
    this.status403Message,
    this.status404Message,
    this.status409Message,
    this.status422Message,
    this.status429Message,
    this.status500Message,
    this.status502Message,
    this.status503Message,
    this.status504Message,
    this.customErrorMessages,
    this.onStatus400,
    this.onStatus401,
    this.onStatus403,
    this.onStatus404,
    this.onStatus405,
    this.onStatus409,
    this.onStatus422,
    this.onStatus429,
    this.onStatus500,
    this.onStatus502,
    this.onStatus503,
    this.onStatus504,
    this.onError,
    this.onSuccess,
    this.onStatus200,
    this.onStatus201,
    this.onStatus204,
    this.initialData,
    this.autoFetch = true,
  }) : assert(
         endpoint != null || request != null,
         'Either endpoint or request must be provided to NasDioRequestWidget',
       );

  @override
  State<NasDioRequestWidget<T>> createState() => _NasDioRequestWidgetState<T>();
}

class _NasDioRequestWidgetState<T> extends State<NasDioRequestWidget<T>> {
  bool _isLoading = false;
  T? _data;
  DioException? _dioException;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _data = widget.initialData;
    widget.controller?.attach(_fetchData);

    if (widget.autoFetch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchData();
      });
    }
  }

  @override
  void didUpdateWidget(covariant NasDioRequestWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      widget.controller?.attach(_fetchData);
    }

    if (oldWidget.endpoint != widget.endpoint ||
        oldWidget.method != widget.method ||
        oldWidget.queryParameters != widget.queryParameters ||
        oldWidget.body != widget.body ||
        oldWidget.timeoutDuration != widget.timeoutDuration ||
        oldWidget.customBaseUrl != widget.customBaseUrl) {
      _fetchData();
    }
  }

  @override
  void dispose() {
    widget.controller?.detach();
    super.dispose();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _dioException = null;
      _errorMessage = null;
    });

    try {
      dynamic rawResult;

      if (widget.request != null) {
        rawResult = await widget.request!(context);
      } else if (widget.endpoint != null) {
        rawResult = await NasDioService.sendRequest(
          context,
          endpoint: widget.endpoint!,
          method: widget.method,
          queryParameters: widget.queryParameters,
          body: widget.body,
          rawData: widget.rawData,
          customHeaders: widget.customHeaders,
          timeoutDuration: widget.timeoutDuration,
          customBaseUrl: widget.customBaseUrl,
          token: widget.token,
        );
      }

      if (!mounted) return;

      if (rawResult == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = NasSdkStrings.requestNotCompleted;
        });
        return;
      }

      final dynamic responseData = rawResult is Response ? rawResult.data : rawResult;
      final int? statusCode = rawResult is Response ? rawResult.statusCode : null;
      final RequestOptions? reqOptions = rawResult is Response ? rawResult.requestOptions : null;

      if (await NasDioService.handleUnauthorizedIfNeeded(
        context,
        statusCode: statusCode,
        data: responseData,
        requestOptions: reqOptions,
      )) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = NasSdkStrings.defaultStatusMessages[401] ?? NasSdkStrings.fallbackTryAgain;
        });
        return;
      }
      if (!mounted) return;

      final T parsedData;
      if (widget.fromJson != null) {
        parsedData = widget.fromJson!(responseData);
      } else {
        parsedData = responseData as T;
      }

      setState(() {
        _data = parsedData;
        _isLoading = false;
        _errorMessage = null;
        _dioException = null;
      });

      if (rawResult is Response) {
        if (rawResult.statusCode == 200) {
          widget.onStatus200?.call(responseData);
        } else if (rawResult.statusCode == 201) {
          widget.onStatus201?.call(responseData);
        } else if (rawResult.statusCode == 204) {
          widget.onStatus204?.call(responseData);
        }
      }

      widget.onSuccess?.call(parsedData);
    } on DioException catch (e) {
      if (!mounted) return;
      await _handleDioError(e);
    } catch (e, stackTrace) {
      NasDioService._log('NasDioRequestWidget Error: $e\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = NasSdkStrings.fallbackTryAgain;
      });
    }
  }

  Future<void> _handleDioError(DioException error) async {
    final unauthorizedHandled = await NasDioService.handleUnauthorizedIfNeeded(
      context,
      statusCode: error.response?.statusCode,
      data: error.response?.data,
      requestOptions: error.requestOptions,
    );
    if (!mounted) return;

    NasDioErrorHandler.dispatchStatusCallbacks(
      error,
      onError: widget.onError,
      onStatus400: widget.onStatus400,
      onStatus401: widget.onStatus401,
      onStatus403: widget.onStatus403,
      onStatus404: widget.onStatus404,
      onStatus405: widget.onStatus405,
      onStatus409: widget.onStatus409,
      onStatus422: widget.onStatus422,
      onStatus429: widget.onStatus429,
      onStatus500: widget.onStatus500,
      onStatus502: widget.onStatus502,
      onStatus503: widget.onStatus503,
      onStatus504: widget.onStatus504,
    );

    final resolvedMessage = NasDioErrorHandler.getErrorMessage(
      error,
      status400Message: widget.status400Message,
      status401Message: widget.status401Message,
      status403Message: widget.status403Message,
      status404Message: widget.status404Message,
      status409Message: widget.status409Message,
      status422Message: widget.status422Message,
      status429Message: widget.status429Message,
      status500Message: widget.status500Message,
      status502Message: widget.status502Message,
      status503Message: widget.status503Message,
      status504Message: widget.status504Message,
      customMessages: widget.customErrorMessages,
    );

    setState(() {
      _isLoading = false;
      _dioException = error;
      _errorMessage = resolvedMessage;
    });

    if (widget.showErrorDialog && mounted && !(unauthorizedHandled && NasDioConfig.onUnauthorized != null)) {
      NasDioErrorHandler.showDefaultErrorAlert(
        context,
        error: error,
        alertType: NasErrorAlertType.popup,
        status400Message: widget.status400Message,
        status401Message: widget.status401Message,
        status403Message: widget.status403Message,
        status404Message: widget.status404Message,
        status409Message: widget.status409Message,
        status422Message: widget.status422Message,
        status429Message: widget.status429Message,
        status500Message: widget.status500Message,
        status502Message: widget.status502Message,
        status503Message: widget.status503Message,
        status504Message: widget.status504Message,
        customMessages: widget.customErrorMessages,
      );
    }
  }

  bool _isDataEmpty(dynamic data) {
    if (data == null) return true;
    if (data is List) return data.isEmpty;
    if (data is Map) return data.isEmpty;
    return false;
  }

  Widget _buildContent() {
    if (_isLoading && _data == null) {
      if (widget.loadingBuilder != null) {
        return widget.loadingBuilder!(context);
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: CircularProgressIndicator(color: NasDioConfig.effectivePrimaryColor),
        ),
      );
    }

    if (_errorMessage != null && _data == null) {
      if (widget.errorBuilder != null) {
        return widget.errorBuilder!(context, _dioException, _fetchData);
      }
      return NasDioDefaultErrorWidget(
        error: _dioException,
        message: _errorMessage!,
        onRetry: _fetchData,
        statusCode: _dioException?.response?.statusCode,
      );
    }

    if (_isDataEmpty(_data) && widget.emptyBuilder != null) {
      return widget.emptyBuilder!(context);
    }

    if (_data != null) {
      return widget.builder(context, _data as T);
    }

    return Center(child: CircularProgressIndicator(color: NasDioConfig.effectivePrimaryColor));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.enablePullToRefresh) {
      return RefreshIndicator(color: NasDioConfig.effectivePrimaryColor, onRefresh: _fetchData, child: _buildContent());
    }
    return _buildContent();
  }
}

/// Default inline error widget
class NasDioDefaultErrorWidget extends StatelessWidget {
  final DioException? error;
  final String message;
  final VoidCallback onRetry;
  final int? statusCode;

  const NasDioDefaultErrorWidget({
    super.key,
    this.error,
    required this.message,
    required this.onRetry,
    this.statusCode,
  });

  @override
  Widget build(BuildContext context) {
    final status = statusCode ?? error?.response?.statusCode;

    Color badgeColor = Colors.red.shade700;
    Color badgeBg = Colors.red.shade50;
    final String badgeText = NasSdkStrings.errorBadge(status);
    String svgAsset = NasSvgAsset.notice;

    if (status == 404) {
      badgeColor = Colors.orange.shade800;
      badgeBg = Colors.orange.shade50;
      svgAsset = NasSvgAsset.noticeYellow;
    } else if (status == 429) {
      badgeColor = Colors.amber.shade900;
      badgeBg = Colors.amber.shade50;
      svgAsset = NasSvgAsset.noticeYellow;
    } else if (status == 400) {
      badgeColor = Colors.red.shade800;
      badgeBg = Colors.red.shade50;
      svgAsset = NasSvgAsset.notice;
    } else if (status == 401 || status == 403) {
      badgeColor = Colors.blueGrey.shade800;
      badgeBg = Colors.blueGrey.shade50;
      svgAsset = NasSvgAsset.notice;
    } else if (status == 409 || status == 422) {
      badgeColor = Colors.deepOrange.shade800;
      badgeBg = Colors.deepOrange.shade50;
      svgAsset = NasSvgAsset.notice;
    } else if (status != null && status >= 500) {
      badgeColor = Colors.red.shade900;
      badgeBg = Colors.red.shade50;
      svgAsset = NasSvgAsset.notice;
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 0.8),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              nasSvgAsset(svgAsset, height: 48, width: 48),
              nasHeight12(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: badgeColor),
                ),
              ),
              nasHeight12(),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade800, height: 1.4),
              ),
              nasHeight16(),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(NasSdkStrings.tryAgain, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NasDioConfig.effectivePrimaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A low-code reusable button for POST / PUT / PATCH / DELETE actions.
class NasDioActionButton extends StatefulWidget {
  final String? text;
  final Widget? child;
  final String? endpoint;
  final String method;
  final Map<String, dynamic>? body;
  final List<Map<String, String>>? files;
  final dynamic rawData;
  final Map<String, String>? customHeaders;
  final Duration? timeoutDuration;
  final String? customBaseUrl;
  final bool token;
  final Future<Response?> Function(BuildContext context)? action;
  final void Function(Response response)? onSuccess;
  final void Function(Response response)? onStatus200;
  final void Function(Response response)? onStatus201;
  final void Function(Response response)? onStatus204;
  final void Function(DioException error)? onError;
  final void Function(DioException error)? onStatus400;
  final void Function(DioException error)? onStatus401;
  final void Function(DioException error)? onStatus403;
  final void Function(DioException error)? onStatus404;
  final void Function(DioException error)? onStatus405;
  final void Function(DioException error)? onStatus409;
  final void Function(DioException error)? onStatus422;
  final void Function(DioException error)? onStatus429;
  final void Function(DioException error)? onStatus500;
  final void Function(DioException error)? onStatus502;
  final void Function(DioException error)? onStatus503;
  final void Function(DioException error)? onStatus504;
  final String? status400Message;
  final String? status401Message;
  final String? status403Message;
  final String? status404Message;
  final String? status409Message;
  final String? status422Message;
  final String? status429Message;
  final String? status500Message;
  final String? status502Message;
  final String? status503Message;
  final String? status504Message;
  final Map<int, String>? customErrorMessages;
  final bool? showGlobalLoader;
  final String? loaderMessage;
  final bool? showAlertOnError;
  final NasErrorAlertType? errorAlertType;
  final ButtonStyle? style;
  final bool enabled;

  const NasDioActionButton({
    super.key,
    this.text,
    this.child,
    this.endpoint,
    this.method = 'POST',
    this.body,
    this.files,
    this.rawData,
    this.customHeaders,
    this.timeoutDuration,
    this.customBaseUrl,
    this.token = true,
    this.action,
    this.onSuccess,
    this.onStatus200,
    this.onStatus201,
    this.onStatus204,
    this.onError,
    this.onStatus400,
    this.onStatus401,
    this.onStatus403,
    this.onStatus404,
    this.onStatus405,
    this.onStatus409,
    this.onStatus422,
    this.onStatus429,
    this.onStatus500,
    this.onStatus502,
    this.onStatus503,
    this.onStatus504,
    this.status400Message,
    this.status401Message,
    this.status403Message,
    this.status404Message,
    this.status409Message,
    this.status422Message,
    this.status429Message,
    this.status500Message,
    this.status502Message,
    this.status503Message,
    this.status504Message,
    this.customErrorMessages,
    this.showGlobalLoader,
    this.loaderMessage,
    this.showAlertOnError,
    this.errorAlertType,
    this.style,
    this.enabled = true,
  }) : assert(endpoint != null || action != null, 'Either endpoint or action must be provided to NasDioActionButton');

  @override
  State<NasDioActionButton> createState() => _NasDioActionButtonState();
}

class _NasDioActionButtonState extends State<NasDioActionButton> {
  bool _isLocalLoading = false;

  Future<void> _handlePress() async {
    if (!widget.enabled || _isLocalLoading) return;

    if ((widget.showGlobalLoader ?? NasDioConfig.defaultShowGlobalLoader)) {
      NasGlobalLoader.show(widget.loaderMessage, context);
    } else {
      setState(() => _isLocalLoading = true);
    }

    try {
      final Response? response;
      if (widget.action != null) {
        response = await widget.action!(context);
      } else {
        response = await NasDioService.sendRequest(
          context,
          endpoint: widget.endpoint!,
          method: widget.method,
          body: widget.body,
          files: widget.files,
          rawData: widget.rawData,
          customHeaders: widget.customHeaders,
          timeoutDuration: widget.timeoutDuration,
          customBaseUrl: widget.customBaseUrl,
          token: widget.token,
        );
      }

      if ((widget.showGlobalLoader ?? NasDioConfig.defaultShowGlobalLoader)) {
        NasGlobalLoader.hide();
      } else if (mounted) {
        setState(() => _isLocalLoading = false);
      }

      if (response != null && mounted) {
        if (await NasDioService.handleUnauthorizedIfNeeded(
          context,
          statusCode: response.statusCode,
          data: response.data,
          requestOptions: response.requestOptions,
        )) {
          return;
        }
        if (!mounted) return;
        if (response.statusCode == 200) {
          widget.onStatus200?.call(response);
        } else if (response.statusCode == 201) {
          widget.onStatus201?.call(response);
        } else if (response.statusCode == 204) {
          widget.onStatus204?.call(response);
        }
        widget.onSuccess?.call(response);
      }
    } on DioException catch (e) {
      if ((widget.showGlobalLoader ?? NasDioConfig.defaultShowGlobalLoader)) {
        NasGlobalLoader.hide();
      } else if (mounted) {
        setState(() => _isLocalLoading = false);
      }

      final unauthorizedHandled = mounted
          ? await NasDioService.handleUnauthorizedIfNeeded(
              context,
              statusCode: e.response?.statusCode,
              data: e.response?.data,
              requestOptions: e.requestOptions,
            )
          : NasDioConfig.isUnauthorized(e.response?.statusCode, e.response?.data);

      NasDioErrorHandler.dispatchStatusCallbacks(
        e,
        onError: widget.onError,
        onStatus400: widget.onStatus400,
        onStatus401: widget.onStatus401,
        onStatus403: widget.onStatus403,
        onStatus404: widget.onStatus404,
        onStatus405: widget.onStatus405,
        onStatus409: widget.onStatus409,
        onStatus422: widget.onStatus422,
        onStatus429: widget.onStatus429,
        onStatus500: widget.onStatus500,
        onStatus502: widget.onStatus502,
        onStatus503: widget.onStatus503,
        onStatus504: widget.onStatus504,
      );

      if ((widget.showAlertOnError ?? NasDioConfig.defaultShowAlertOnError) && mounted && !(unauthorizedHandled && NasDioConfig.onUnauthorized != null)) {
        NasDioErrorHandler.showDefaultErrorAlert(
          context,
          error: e,
          alertType: widget.errorAlertType,
          status400Message: widget.status400Message,
          status401Message: widget.status401Message,
          status403Message: widget.status403Message,
          status404Message: widget.status404Message,
          status409Message: widget.status409Message,
          status422Message: widget.status422Message,
          status429Message: widget.status429Message,
          status500Message: widget.status500Message,
          status502Message: widget.status502Message,
          status503Message: widget.status503Message,
          status504Message: widget.status504Message,
          customMessages: widget.customErrorMessages,
        );
      }
    } catch (e) {
      if ((widget.showGlobalLoader ?? NasDioConfig.defaultShowGlobalLoader)) {
        NasGlobalLoader.hide();
      } else if (mounted) {
        setState(() => _isLocalLoading = false);
      }
      if (e is StateError) rethrow;

      if ((widget.showAlertOnError ?? NasDioConfig.defaultShowAlertOnError) && mounted) {
        if ((widget.errorAlertType ?? NasDioConfig.defaultErrorAlertType) == NasErrorAlertType.page) {
          nasPushPage(context, NasStatusMessagePage.error(message: NasSdkStrings.fallbackTryAgain));
        } else {
          showNasMaterialAlert(context: context, message: NasSdkStrings.fallbackTryAgain);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: widget.enabled && !_isLocalLoading ? _handlePress : null,
      style:
          widget.style ??
          ElevatedButton.styleFrom(
            backgroundColor: NasDioConfig.effectivePrimaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
      child: _isLocalLoading
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : (widget.child ??
                Text(widget.text ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
    );
  }
}

/// Static imperative helper
class NasDioAction {
  static Future<Response?> execute(
    BuildContext context, {
    String? endpoint,
    String method = 'POST',
    Map<String, dynamic>? body,
    List<Map<String, String>>? files,
    dynamic rawData,
    Map<String, String>? customHeaders,
    Duration? timeoutDuration,
    String? customBaseUrl,
    bool token = true,
    Future<Response?> Function()? request,
    void Function(Response response)? onSuccess,
    void Function(Response response)? onStatus200,
    void Function(Response response)? onStatus201,
    void Function(Response response)? onStatus204,
    void Function(DioException error)? onError,
    void Function(DioException error)? onStatus400,
    void Function(DioException error)? onStatus401,
    void Function(DioException error)? onStatus403,
    void Function(DioException error)? onStatus404,
    void Function(DioException error)? onStatus405,
    void Function(DioException error)? onStatus409,
    void Function(DioException error)? onStatus422,
    void Function(DioException error)? onStatus429,
    void Function(DioException error)? onStatus500,
    void Function(DioException error)? onStatus502,
    void Function(DioException error)? onStatus503,
    void Function(DioException error)? onStatus504,
    String? status400Message,
    String? status401Message,
    String? status403Message,
    String? status404Message,
    String? status409Message,
    String? status422Message,
    String? status429Message,
    String? status500Message,
    String? status502Message,
    String? status503Message,
    String? status504Message,
    Map<int, String>? customErrorMessages,
    bool? showGlobalLoader,
    String? loaderMessage,
    bool? showAlertOnError,
    NasErrorAlertType? errorAlertType,
  }) async {
    assert(endpoint != null || request != null, 'Either endpoint or request must be provided to NasDioAction.execute');
    showGlobalLoader ??= NasDioConfig.defaultShowGlobalLoader;
    showAlertOnError ??= NasDioConfig.defaultShowAlertOnError;

    if (showGlobalLoader) {
      NasGlobalLoader.show(loaderMessage, context);
    }

    try {
      final Response? response;
      if (request != null) {
        response = await request();
        if (response != null) {
          NasDioService._log('Request URL: ${response.requestOptions.uri} : ${response.statusCode}');
        }
      } else {
        response = await NasDioService.sendRequest(
          context,
          endpoint: endpoint!,
          method: method,
          body: body,
          files: files,
          rawData: rawData,
          customHeaders: customHeaders,
          timeoutDuration: timeoutDuration,
          customBaseUrl: customBaseUrl,
          token: token,
        );
      }

      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }

      if (response != null && context.mounted) {
        if (await NasDioService.handleUnauthorizedIfNeeded(
          context,
          statusCode: response.statusCode,
          data: response.data,
          requestOptions: response.requestOptions,
        )) {
          return null;
        }
        if (!context.mounted) return null;
        if (response.statusCode == 200) {
          onStatus200?.call(response);
        } else if (response.statusCode == 201) {
          onStatus201?.call(response);
        } else if (response.statusCode == 204) {
          onStatus204?.call(response);
        }
        onSuccess?.call(response);
      }
      return response;
    } on DioException catch (e) {
      if (request != null) {
        NasDioService._log('Request URL: ${e.requestOptions.uri} : ${e.response?.statusCode ?? e.message}');
      }
      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }

      final unauthorizedHandled = context.mounted
          ? await NasDioService.handleUnauthorizedIfNeeded(
              context,
              statusCode: e.response?.statusCode,
              data: e.response?.data,
              requestOptions: e.requestOptions,
            )
          : NasDioConfig.isUnauthorized(e.response?.statusCode, e.response?.data);

      NasDioErrorHandler.dispatchStatusCallbacks(
        e,
        onError: onError,
        onStatus400: onStatus400,
        onStatus401: onStatus401,
        onStatus403: onStatus403,
        onStatus404: onStatus404,
        onStatus405: onStatus405,
        onStatus409: onStatus409,
        onStatus422: onStatus422,
        onStatus429: onStatus429,
        onStatus500: onStatus500,
        onStatus502: onStatus502,
        onStatus503: onStatus503,
        onStatus504: onStatus504,
      );

      if (showAlertOnError && context.mounted && !(unauthorizedHandled && NasDioConfig.onUnauthorized != null)) {
        NasDioErrorHandler.showDefaultErrorAlert(
          context,
          error: e,
          alertType: errorAlertType,
          status400Message: status400Message,
          status401Message: status401Message,
          status403Message: status403Message,
          status404Message: status404Message,
          status409Message: status409Message,
          status422Message: status422Message,
          status429Message: status429Message,
          status500Message: status500Message,
          status502Message: status502Message,
          status503Message: status503Message,
          status504Message: status504Message,
          customMessages: customErrorMessages,
        );
      }
      return null;
    } catch (e) {
      if (showGlobalLoader) {
        NasGlobalLoader.hide();
      }
      if (e is StateError) rethrow;

      if (showAlertOnError && context.mounted) {
        if ((errorAlertType ?? NasDioConfig.defaultErrorAlertType) == NasErrorAlertType.page) {
          nasPushPage(context, NasStatusMessagePage.error(message: NasSdkStrings.fallbackTryAgain));
        } else {
          showNasMaterialAlert(context: context, message: NasSdkStrings.fallbackTryAgain);
        }
      }
      return null;
    }
  }
}
