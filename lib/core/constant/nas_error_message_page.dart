import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/constant/nas_app_version_checker.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_height_width.dart';
import 'package:nas_flutter_sdk/core/constant/nas_sdk_strings.dart';
import 'package:nas_flutter_sdk/core/service/nas_svg_preload.dart';

class NasStatusMessagePage extends StatelessWidget {
  const NasStatusMessagePage({
    super.key,
    required this.message,
    this.isSuccess = false,
    this.svg,
    this.svgPackage,
    this.buttonTitle,
    this.buttonIcon = Icons.arrow_back,
    this.buttonColor,
    this.onPressed,
  });

  const NasStatusMessagePage.error({
    super.key,
    required this.message,
    this.svg,
    this.svgPackage,
    this.buttonTitle,
    this.buttonIcon = Icons.arrow_back,
    this.buttonColor,
    this.onPressed,
  }) : isSuccess = false;

  const NasStatusMessagePage.success({
    super.key,
    required this.message,
    this.svg,
    this.svgPackage,
    this.buttonTitle,
    this.buttonIcon = Icons.arrow_back,
    this.buttonColor,
    this.onPressed,
  }) : isSuccess = true;

  final String message;
  final bool isSuccess;
  final String? svg;
  final String? svgPackage;
  final String? buttonTitle;
  final IconData? buttonIcon;
  final Color? buttonColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final Color themeColor = isSuccess ? NasSdkColors.effectivePrimary : nasRed;
    final String assetSvg = svg ?? (isSuccess ? NasSvgAsset.success : NasSvgAsset.notice);
    final double iconSize = isSuccess ? 60 : 50;
    final Color effectiveButtonColor = buttonColor ?? themeColor;

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [themeColor.withValues(alpha: 0.15), Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon inside circle
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.3), blurRadius: 15, spreadRadius: 3)],
                    ),
                    child: nasSvgAsset(assetSvg, package: svgPackage, height: iconSize, width: iconSize),
                  ),
                  nasHeight5(),
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: NasAppVersionChecker(fontColor: Colors.grey),
                  ),
                  nasHeight15(),

                  // Message card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.3), blurRadius: 15, spreadRadius: 3)],
                      border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      message,
                      style: TextStyle(fontSize: isSuccess ? 20 : 18, fontWeight: FontWeight.bold, color: themeColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  nasHeight40(),

                  // Single action button
                  ElevatedButton.icon(
                    onPressed: onPressed ?? () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                      backgroundColor: effectiveButtonColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 5,
                      shadowColor: effectiveButtonColor.withValues(alpha: 0.4),
                    ),
                    icon: buttonIcon != null
                        ? Icon(buttonIcon, size: 20, color: Colors.white)
                        : const SizedBox.shrink(),
                    label: Text(
                      buttonTitle ?? NasSdkStrings.goBack,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
