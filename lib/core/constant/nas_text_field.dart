import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';

/// Reusable styled text field with an optional top label, required `*` indicator,
/// soft shadow container, and SDK theme color defaults.
class NasTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final void Function()? onTap;
  final int? maxLines;
  final int? minLines;
  final bool enabled;
  final bool readOnly;
  final Color? prefixIconColor;
  final Color? fillColor;
  final Color? borderColor;
  final double? borderRadius;
  final double? height;
  final EdgeInsetsGeometry? contentPadding;
  final TextAlignVertical? textAlignVertical;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;
  final List<BoxShadow>? boxShadow;
  final List<TextInputFormatter>? inputFormatters;
  final InputDecoration? inputDecoration;
  final AutovalidateMode autovalidateMode;
  final bool optional;

  const NasTextField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.readOnly = false,
    this.prefixIconColor,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.height,
    this.contentPadding,
    this.textAlignVertical,
    this.labelStyle,
    this.hintStyle,
    this.textStyle,
    this.boxShadow,
    this.inputFormatters,
    this.inputDecoration,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? 16;
    final primary = NasSdkColors.effectivePrimary;
    final bodyMedium = nasTextTheme(context).bodyMedium;
    final bodySmall = nasTextTheme(context).bodySmall;

    final effectiveMaxLines = obscureText ? 1 : maxLines;
    final effectivePadding =
        contentPadding ??
        (height != null
            ? EdgeInsets.symmetric(horizontal: 12, vertical: effectiveMaxLines == 1 ? 0 : 10)
            : const EdgeInsets.all(10));
    final double? compactIconSize = height != null
        ? (height! < 36 ? 16 : (height! < 44 ? 18 : (height! < 48 ? 20 : null)))
        : null;
    final iconBox = height != null
        ? BoxConstraints(
            minWidth: height! < 40 ? 36 : height!,
            minHeight: height!,
          )
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text.rich(
            TextSpan(
              text: optional ? labelText : '$labelText ',
              style: labelStyle ?? bodyMedium,
              children: [
                if (!optional)
                  TextSpan(
                    text: '*',
                    style: (labelStyle ?? bodyMedium)?.copyWith(color: Colors.red, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: fillColor ?? Colors.white,
            borderRadius: BorderRadius.circular(radius),
            boxShadow:
                boxShadow ?? [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: TextFormField(
            autofocus: false,
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
            onTap: onTap,
            autovalidateMode: autovalidateMode,
            maxLines: effectiveMaxLines,
            minLines: obscureText ? 1 : minLines,
            enabled: enabled,
            readOnly: readOnly,
            textAlignVertical:
                textAlignVertical ?? (height != null && effectiveMaxLines == 1 ? TextAlignVertical.center : null),
            inputFormatters: inputFormatters,
            style: textStyle ?? bodyMedium,
            decoration:
                inputDecoration ??
                InputDecoration(
                  isDense: height != null && height! < 48,
                  constraints: height != null ? BoxConstraints(minHeight: height!) : null,
                  prefixIconConstraints: iconBox,
                  suffixIconConstraints: iconBox,
                  hintText: hintText,
                  labelStyle: labelStyle ?? bodySmall,
                  hintStyle: hintStyle ?? bodySmall?.copyWith(color: Colors.grey),
                  prefixIcon: prefixIcon != null
                      ? Icon(
                          prefixIcon,
                          color: prefixIconColor ?? primary,
                          size: compactIconSize,
                        )
                      : null,
                  suffixIcon: suffixIcon != null
                      ? (compactIconSize != null
                          ? IconTheme.merge(
                              data: IconThemeData(size: compactIconSize),
                              child: suffixIcon!,
                            )
                          : suffixIcon)
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: borderColor != null
                        ? BorderSide(color: borderColor!)
                        : BorderSide(color: Colors.grey.withValues(alpha: .3)),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: borderColor != null
                        ? BorderSide(color: borderColor!.withValues(alpha: .5))
                        : BorderSide(color: Colors.grey.withValues(alpha: .2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: BorderSide(color: borderColor ?? primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: const BorderSide(color: Colors.red, width: 1),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(radius),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: fillColor ?? Colors.white,
                  contentPadding: effectivePadding,
                ),
          ),
        ),
      ],
    );
  }
}
