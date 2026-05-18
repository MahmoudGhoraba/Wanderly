import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wanderly/core/l10n/l10n.dart';
import 'package:wanderly/core/services/translation_service.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';

class TranslatedText extends ConsumerStatefulWidget {
  const TranslatedText({
    super.key,
    required this.text,
    required this.targetLanguage,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final String targetLanguage;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  ConsumerState<TranslatedText> createState() => _TranslatedTextState();
}

class _TranslatedTextState extends ConsumerState<TranslatedText> {
  String? _translated;
  bool _showTranslated = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant TranslatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.targetLanguage != widget.targetLanguage) {
      _load();
    }
  }

  Future<void> _load() async {
    final text = widget.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _translated = null;
      _showTranslated = false;
      _hasError = false;
    });

    final result = await ref.read(translationServiceProvider).translate(
          text: text,
          targetLanguage: widget.targetLanguage,
        );
    if (!mounted) return;

    setState(() {
      _translated = result.translatedText;
      _hasError = result.hadError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final hasTranslation =
        _translated != null && _translated != widget.text;
    final displayText =
        _showTranslated && hasTranslation ? _translated! : widget.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayText,
          style: widget.style,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
          textAlign: widget.textAlign,
        ),
        if (hasTranslation)
          const SizedBox(height: WanderlySpacing.xs),
        if (hasTranslation)
          GestureDetector(
            onTap: () => setState(() => _showTranslated = !_showTranslated),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _showTranslated ? l10n.showOriginal : l10n.showTranslation,
                style: tt.labelSmall?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          )
        else if (_hasError) ...[
          const SizedBox(height: WanderlySpacing.xs),
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 14, color: cs.onSurfaceVariant),
              const SizedBox(width: WanderlySpacing.xs),
              Text(
                l10n.translationUnavailable,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
