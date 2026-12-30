import 'dart:convert';
import 'package:flutter/material.dart';

/// Sanitizes AI responses, transaction titles/notes, and receipt items so raw
/// HTML tags, internal `[[fw_acc:...]]` metadata tags, code fences, or unparsed
/// JSON envelopes never leak into plain Flutter text widgets.
class TextSanitizer {
  static const List<String> multilingualFontFallback = <String>[
    'Noto Sans SC',
    'PingFang SC',
    'Hiragino Sans GB',
    'Microsoft YaHei',
    'Apple Color Emoji',
    'Segoe UI Emoji',
    'Noto Color Emoji',
  ];

  static final RegExp _fwAccTagRe = RegExp(r'\n?\[\[fw_acc:.*?\]\]', dotAll: true);
  static final RegExp _brTagRe = RegExp(r'<br\s*/?>|</p>|</li>|</div>', caseSensitive: false);
  static final RegExp _htmlTagRe = RegExp(r'<[^>]+>');
  static final RegExp _codeFenceRe = RegExp(r'^```[a-zA-Z0-9_-]*\s*|\s*```$');
  static final RegExp _multiBlankRe = RegExp(r'\n{3,}');

  /// Cleans raw text by unwrapping accidental JSON envelopes, removing
  /// `[[fw_acc:...]]` tags, stripping HTML tags, and decoding common entities.
  static String clean(String? raw) {
    if (raw == null) return '';
    var text = raw.trim();
    if (text.isEmpty) return '';

    // Unwrap accidental JSON reply/insight payload strings
    if (text.startsWith('{') && text.endsWith('}')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map) {
          final extracted = decoded['reply'] ??
              decoded['insight'] ??
              decoded['summary'] ??
              decoded['message'] ??
              decoded['text'];
          if (extracted is String && extracted.trim().isNotEmpty) {
            text = extracted.trim();
          }
        }
      } catch (_) {
        // Keep original text if not valid JSON
      }
    }

    text = text
        .replaceAll(_codeFenceRe, '')
        .replaceAll(_fwAccTagRe, '')
        .replaceAll(_brTagRe, '\n')
        .replaceAll(_htmlTagRe, '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('\r\n', '\n')
        .replaceAll(_multiBlankRe, '\n\n')
        .trim();

    return text;
  }

  /// Strips Markdown markers for compact single-line labels (titles, cards).
  static String toPlainText(String? raw) {
    return clean(raw)
        .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
        .replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1')
        .replaceAll(RegExp(r'__(.+?)__'), r'$1')
        .replaceAll(RegExp(r'`([^`]+)`'), r'$1')
        .replaceAll(RegExp(r'^\s*[-*•]\s+', multiLine: true), '')
        .trim();
  }
}

/// Renders AI responses cleanly in Flutter with Markdown headings, bullet lists,
/// inline bold/code spans, HTML/metadata stripping, and CJK + Emoji fallbacks.
class FormattedAiText extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;
  final Color? accentColor;

  const FormattedAiText({
    super.key,
    required this.text,
    this.baseStyle,
    this.accentColor,
  });

  List<InlineSpan> _parseInlineSpans(
    String line,
    TextStyle normalStyle,
    TextStyle boldStyle,
    TextStyle codeStyle,
  ) {
    final spans = <InlineSpan>[];
    final tokenRe = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');
    int lastIndex = 0;

    for (final match in tokenRe.allMatches(line)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: line.substring(lastIndex, match.start),
          style: normalStyle,
        ));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(text: match.group(1), style: boldStyle));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(text: match.group(2), style: codeStyle));
      }
      lastIndex = match.end;
    }

    if (lastIndex < line.length) {
      spans.add(TextSpan(text: line.substring(lastIndex), style: normalStyle));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultColor = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A1B21);
    final boldColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final bulletColor = accentColor ?? (isDark ? const Color(0xFF93C5FD) : theme.colorScheme.primary);

    final normalStyle = (baseStyle ?? const TextStyle(fontSize: 13, height: 1.45)).copyWith(
      color: baseStyle?.color ?? defaultColor,
      fontFamilyFallback: TextSanitizer.multilingualFontFallback,
    );
    final boldStyle = normalStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: boldColor,
    );
    final headingStyle = normalStyle.copyWith(
      fontSize: (normalStyle.fontSize ?? 13) + 1,
      fontWeight: FontWeight.w800,
      color: boldColor,
      height: 1.35,
    );
    final codeStyle = normalStyle.copyWith(
      fontFamily: 'monospace',
      fontWeight: FontWeight.w600,
      backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
    );

    final cleaned = TextSanitizer.clean(text);
    if (cleaned.isEmpty) return const SizedBox.shrink();

    final lines = cleaned.split('\n');
    final widgets = <Widget>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      final headingMatch = RegExp(r'^#{1,6}\s+(.+)$').firstMatch(line);
      if (headingMatch != null) {
        widgets.add(Padding(
          padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 6, bottom: 2),
          child: Text.rich(
            TextSpan(
              children: _parseInlineSpans(
                headingMatch.group(1)!,
                headingStyle,
                headingStyle,
                codeStyle,
              ),
            ),
          ),
        ));
        continue;
      }

      final bulletMatch = RegExp(r'^[-*•]\s+(.+)$').firstMatch(line);
      if (bulletMatch != null) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 2, left: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5, right: 8),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: bulletColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: _parseInlineSpans(
                      bulletMatch.group(1)!,
                      normalStyle,
                      boldStyle,
                      codeStyle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
        continue;
      }

      widgets.add(Padding(
        padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 4),
        child: Text.rich(
          TextSpan(
            children: _parseInlineSpans(line, normalStyle, boldStyle, codeStyle),
          ),
        ),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}
