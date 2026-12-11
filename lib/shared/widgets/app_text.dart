import 'package:flutter/material.dart';

enum _AppTextVariant { heading, title, body, caption, label }

class AppText extends StatelessWidget {
  /// Inherits parent [DefaultTextStyle] (safe inside buttons, AppBar, chips).
  const AppText(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = null;

  const AppText.heading(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = _AppTextVariant.heading;

  const AppText.title(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = _AppTextVariant.title;

  const AppText.body(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = _AppTextVariant.body;

  const AppText.caption(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = _AppTextVariant.caption;

  const AppText.label(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.softWrap,
    this.fontStyle,
    this.decoration,
    this.decorationColor,
  }) : _variant = _AppTextVariant.label;

  final String text;
  final _AppTextVariant? _variant;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final FontStyle? fontStyle;
  final TextDecoration? decoration;
  final Color? decorationColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final baseStyle = switch (_variant) {
      null => DefaultTextStyle.of(context).style,
      _AppTextVariant.heading => textTheme.headlineMedium,
      _AppTextVariant.title => textTheme.titleMedium,
      _AppTextVariant.body => textTheme.bodyMedium,
      _AppTextVariant.caption => textTheme.bodySmall?.copyWith(
        color: color ?? theme.colorScheme.onSurfaceVariant,
      ),
      _AppTextVariant.label => textTheme.labelLarge,
    };

    return Text(
      text,
      style: (baseStyle ?? const TextStyle()).copyWith(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        decoration: decoration,
        decorationColor: decorationColor,
      ),
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
      softWrap: softWrap,
    );
  }
}
