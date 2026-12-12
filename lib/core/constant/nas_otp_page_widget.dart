import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_sdk_strings.dart';
import 'package:nas_flutter_sdk/core/service/nas_svg_preload.dart';
import 'package:pinput/pinput.dart';

// ════════════════════════════════════════════════
//  Reusable OTP Page
//  Required params: phoneNumber, otpController, onSubmit
//  Optional params: resendSeconds, onResend, onCompleted
// ════════════════════════════════════════════════

class NasOtpPageWidget extends StatefulWidget {
  final String phoneNumber;
  final TextEditingController otpController;
  final VoidCallback onSubmit;
  final int resendSeconds;
  final VoidCallback? onResend;
  final ValueChanged<String>? onCompleted;
  final String? title;
  final String? submitText;
  final String? otpSentStartText;
  final String? otpSentEndText;
  final String? customSubtitle;
  final Widget? subtitleWidget;
  final String? notReceivedText;
  final String? resendText;
  final int pinLength;
  final String? svgAssetPath;
  final String? svgPackage;

  const NasOtpPageWidget({
    super.key,
    required this.phoneNumber,
    required this.otpController,
    required this.onSubmit,
    this.resendSeconds = 260,
    this.onResend,
    this.onCompleted,
    this.title,
    this.submitText,
    this.otpSentStartText,
    this.otpSentEndText,
    this.customSubtitle,
    this.subtitleWidget,
    this.notReceivedText,
    this.resendText,
    this.pinLength = 6,
    this.svgAssetPath,
    this.svgPackage,
  });

  @override
  State<NasOtpPageWidget> createState() => _NasOtpPageWidgetState();
}

class _NasOtpPageWidgetState extends State<NasOtpPageWidget> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.resendSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _onResendTapped() {
    setState(() => _secondsLeft = widget.resendSeconds);
    _startTimer();
    widget.onResend?.call();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = nasPrimaryColor(context);
    final secondary = nasSecondaryColor(context);
    final themeText = nasTextTheme(context);

    final defaultTheme = PinTheme(
      width: 48,
      height: 52,
      textStyle: themeText.titleMedium,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: .5), width: 1.5),
      ),
    );

    final focusedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary, width: 2),
      ),
    );

    final submittedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withValues(alpha: .5), width: 1.5),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: Text(widget.title ?? NasSdkStrings.otpTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              nasSvgAsset(
                widget.svgAssetPath ?? NasSvgAsset.otp,
                package: widget.svgPackage,
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              if (widget.subtitleWidget != null)
                widget.subtitleWidget!
              else if (widget.customSubtitle != null)
                Text(
                  widget.customSubtitle!,
                  textAlign: TextAlign.center,
                  style: themeText.bodyMedium?.copyWith(color: Colors.blueGrey),
                )
              else
                Builder(
                  builder: (context) {
                    final effectiveEndText = widget.otpSentEndText ??
                        (widget.otpSentStartText == null ? NasSdkStrings.otpSentSuffix : null);
                    return RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: themeText.bodyMedium,
                        children: [
                          TextSpan(
                            text: widget.otpSentStartText ?? NasSdkStrings.otpSentPrefix,
                            style: themeText.bodyMedium?.copyWith(color: Colors.blueGrey),
                          ),
                          TextSpan(
                            text: maskPhoneNumber(widget.phoneNumber),
                            style: themeText.bodyMedium?.copyWith(color: primary, fontWeight: FontWeight.w600),
                          ),
                          if (effectiveEndText != null && effectiveEndText.isNotEmpty)
                            TextSpan(
                              text: effectiveEndText,
                              style: themeText.bodyMedium?.copyWith(color: Colors.blueGrey),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 40),
              LayoutBuilder(
                builder: (context, constraints) {
                  final boxSize = ((constraints.maxWidth - ((widget.pinLength - 1) * 8)) / widget.pinLength)
                      .clamp(40.0, 64.0);
                  final dynamicTheme = defaultTheme.copyWith(width: boxSize, height: boxSize + 4);
                  return Pinput(
                    length: widget.pinLength,
                    controller: widget.otpController,
                    keyboardType: TextInputType.number,
                    defaultPinTheme: dynamicTheme,
                    focusedPinTheme: focusedTheme.copyWith(width: boxSize, height: boxSize + 4),
                    submittedPinTheme: submittedTheme.copyWith(width: boxSize, height: boxSize + 4),
                    separatorBuilder: (index) => const SizedBox(width: 8),
                    hapticFeedbackType: HapticFeedbackType.lightImpact,
                    closeKeyboardWhenCompleted: true,
                    onCompleted: widget.onCompleted,
                  );
                },
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_secondsLeft > 0) ...[
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 44,
                          width: 44,
                          child: CircularProgressIndicator(
                            value: widget.resendSeconds > 0 ? _secondsLeft / widget.resendSeconds : 0.0,
                            valueColor: AlwaysStoppedAnimation(primary),
                            backgroundColor: secondary.withValues(alpha: 0.2),
                            strokeWidth: 4,
                          ),
                        ),
                        Text(
                          _formatTime(_secondsLeft),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primary),
                        ),
                      ],
                    ),
                  ] else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.notReceivedText ?? NasSdkStrings.otpNotReceived, style: themeText.bodyMedium),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _onResendTapped,
                          child: Text(
                            widget.resendText ?? NasSdkStrings.otpResend,
                            style: themeText.bodyMedium?.copyWith(color: secondary, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: widget.onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(widget.submitText ?? NasSdkStrings.otpVerify),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String maskPhoneNumber(String phoneNumber) {
    final clean = phoneNumber.trim();
    if (clean.isEmpty || clean.length < 6) {
      return clean;
    }
    if (clean.length == 11) {
      return clean.replaceRange(4, clean.length - 2, 'xxxxx');
    }
    if (clean.length > 11) {
      return clean.replaceRange(6, clean.length - 2, 'xxxxx');
    } else {
      final maskLen = (clean.length - 5).clamp(1, 6);
      return clean.replaceRange(3, clean.length - 2, 'x' * maskLen);
    }
  }
}
