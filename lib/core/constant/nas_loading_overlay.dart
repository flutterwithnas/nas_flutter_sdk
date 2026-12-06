import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/service/nas_svg_preload.dart';

class NasGlobalLoader {
  static final ValueNotifier<bool> isLoading = ValueNotifier(false);
  static final ValueNotifier<String?> loadingMessage = ValueNotifier(null);

  /// Optional custom loader widget builder configured by the host application.
  static Widget Function(BuildContext context, String? message)? customLoaderBuilder;

  /// Optional custom Lottie asset path/package when using the default loader.
  static String defaultLottieAsset = 'assets/lottie/loading_2.json';
  static String? defaultLottiePackage = nasFlutterSdkPackage;

  static int _mountedHostCount = 0;
  static int _loaderEpoch = 0;
  static OverlayEntry? _fallbackEntry;

  static bool get hasMountedHost => _mountedHostCount > 0;

  static void _runSafely(VoidCallback action) {
    final phase = WidgetsBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks ||
        phase == SchedulerPhase.transientCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => action());
      WidgetsBinding.instance.ensureVisualUpdate();
    } else {
      action();
    }
  }

  /// Shows the global loading overlay.
  ///
  /// When [NasLoadingOverlay] is mounted in `MaterialApp.builder` (via
  /// `NasLoadingOverlay.builder`), updates its state directly.
  /// If no host is mounted and [context] is provided, automatically falls back
  /// to inserting an [OverlayEntry] on the root [Overlay].
  static void show([String? message, BuildContext? context]) {
    final epoch = ++_loaderEpoch;
    _runSafely(() {
      if (epoch != _loaderEpoch) return;
      loadingMessage.value = message;
      isLoading.value = true;
      if (_mountedHostCount == 0 && context != null && context.mounted) {
        _insertFallbackOverlay(context);
      }
    });
  }

  /// Hides the global loading overlay and removes any fallback [OverlayEntry].
  static void hide() {
    final epoch = ++_loaderEpoch;
    _runSafely(() {
      if (epoch != _loaderEpoch) return;
      isLoading.value = false;
      loadingMessage.value = null;
      _removeFallbackOverlay();
    });
  }

  static void _registerHost() {
    _mountedHostCount++;
    _removeFallbackOverlay();
  }

  static void _unregisterHost() {
    if (_mountedHostCount > 0) {
      _mountedHostCount--;
    }
  }

  static void _insertFallbackOverlay(BuildContext context) {
    if (_fallbackEntry != null) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _fallbackEntry = OverlayEntry(
      builder: (_) => const _NasLoadingContent(),
    );
    overlay.insert(_fallbackEntry!);
  }

  static void _removeFallbackOverlay() {
    _fallbackEntry?.remove();
    _fallbackEntry = null;
  }
}

/// Hosts the global loading overlay inside `MaterialApp.builder` or a `Stack`.
///
/// Recommended setup in the host app:
/// ```dart
/// MaterialApp(
///   builder: NasLoadingOverlay.builder,
/// )
/// ```
class NasLoadingOverlay extends StatefulWidget {
  final Widget? child;

  const NasLoadingOverlay({super.key, this.child});

  /// Drop-in `TransitionBuilder` for `MaterialApp(builder: NasLoadingOverlay.builder)`.
  static Widget builder(BuildContext context, Widget? child) {
    return NasLoadingOverlay(child: child ?? const SizedBox.shrink());
  }

  @override
  State<NasLoadingOverlay> createState() => _NasLoadingOverlayState();
}

class _NasLoadingOverlayState extends State<NasLoadingOverlay> {
  @override
  void initState() {
    super.initState();
    NasGlobalLoader._registerHost();
  }

  @override
  void dispose() {
    NasGlobalLoader._unregisterHost();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.child == null) {
      return const _NasLoadingContent();
    }
    return Stack(
      children: [
        widget.child!,
        const _NasLoadingContent(),
      ],
    );
  }
}

class _NasLoadingContent extends StatelessWidget {
  const _NasLoadingContent();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: NasGlobalLoader.isLoading,
      builder: (context, loading, child) {
        if (!loading) return const SizedBox.shrink();

        return Stack(
          children: [
            ModalBarrier(color: Colors.black.withValues(alpha: 0.7), dismissible: false),
            Center(
              child: ValueListenableBuilder<String?>(
                valueListenable: NasGlobalLoader.loadingMessage,
                builder: (context, message, _) {
                  final customBuilder = NasGlobalLoader.customLoaderBuilder;
                  if (customBuilder != null) {
                    return customBuilder(context, message);
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.4), shape: BoxShape.circle),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Lottie.asset(
                              NasGlobalLoader.defaultLottieAsset,
                              package: NasGlobalLoader.defaultLottiePackage,
                              width: 80,
                              height: 80,
                              fit: BoxFit.fill,
                            ),
                          ],
                        ),
                      ),
                      if (message != null && message.isNotEmpty) ...[
                        const SizedBox(height: 15),
                        Material(
                          color: Colors.transparent,
                          child: Text(
                            message,
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
