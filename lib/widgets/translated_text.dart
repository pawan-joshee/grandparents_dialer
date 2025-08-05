import 'package:flutter/material.dart';
import 'package:grandparents_dialer/services/service_locator.dart';

/// A widget that displays translated text
/// This widget automatically rebuilds when the language changes
class TranslatedText extends StatelessWidget {
  final String translationKey;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TranslatedText(
    this.translationKey, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: translationService,
      builder: (context, child) {
        return Text(
          translationService.translate(translationKey),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// Helper extension for easier translation access
extension TranslationExtension on String {
  String get tr => translationService.translate(this);
}
