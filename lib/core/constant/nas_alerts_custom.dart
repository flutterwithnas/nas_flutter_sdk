import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/constant/nas_app_version_checker.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';
import 'package:nas_flutter_sdk/core/constant/nas_height_width.dart';
import 'package:nas_flutter_sdk/core/constant/nas_sdk_strings.dart';
import 'package:nas_flutter_sdk/core/service/nas_svg_preload.dart';

class NasCustomMaterialAlert extends StatelessWidget {
  final String? title;
  final String message;
  final String? svgAssetPath;
  final String? svgPackage;
  final VoidCallback? rightButtonPressed;
  final VoidCallback? leftButtonPressed;
  final String? rightButtonText;
  final String? leftButtonText;
  final TextAlign? messageAlign;
  final Color? leftButtonColor;
  final Color? rightButtonColor;

  const NasCustomMaterialAlert({
    super.key,
    this.title,
    required this.message,
    this.svgAssetPath,
    this.svgPackage,
    this.rightButtonPressed,
    this.leftButtonPressed,
    this.rightButtonText,
    this.leftButtonText,
    this.messageAlign,
    this.leftButtonColor,
    this.rightButtonColor,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), // Rounded corners
      contentPadding: const EdgeInsets.all(20),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentGeometry.centerRight,
              child: NasAppVersionChecker(fontColor: Colors.grey.shade400),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: nasSvgAsset(svgAssetPath ?? NasSvgAsset.notice, package: svgPackage, height: 50, width: 50),
            ),
            Text(
              title ?? NasSdkStrings.sorry,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const Divider(color: Colors.black45, thickness: 1, indent: 40, endIndent: 40),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              textAlign: messageAlign ?? TextAlign.center,
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        _buildButton(
          context: context,
          text: leftButtonText ?? NasSdkStrings.close,
          color: leftButtonColor ?? nasRed,
          onPressed: leftButtonPressed,
        ),
        if (rightButtonPressed != null && rightButtonText != null) ...[
          nasWidth5(),
          _buildButton(
            context: context,
            text: rightButtonText!,
            color: rightButtonColor ?? NasSdkColors.effectivePrimary,
            onPressed: rightButtonPressed,
          ),
        ],
      ],
    );
  }

  Widget _buildButton({
    required BuildContext context,
    required String text,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return TextButton(
      onPressed: () {
        Navigator.pop(context);
        onPressed?.call();
      },
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

void showNasMaterialAlert({
  required BuildContext context,
  String? title,
  required String message,
  String? svgAssetPath,
  String? svgPackage,
  VoidCallback? leftButtonPressed,
  VoidCallback? rightButtonPressed,
  String? rightButtonText,
  String? leftButtonText,
  TextAlign? messageAlign,
  Color? leftButtonColor,
  Color? rightButtonColor,
}) {
  showDialog(
    context: context,
    builder: (context) => NasCustomMaterialAlert(
      title: title,
      message: message,
      svgAssetPath: svgAssetPath,
      svgPackage: svgPackage,
      rightButtonPressed: rightButtonPressed,
      rightButtonText: rightButtonText,
      leftButtonPressed: leftButtonPressed,
      leftButtonText: leftButtonText,
      messageAlign: messageAlign,
      leftButtonColor: leftButtonColor,
      rightButtonColor: rightButtonColor,
    ),
  );
}
