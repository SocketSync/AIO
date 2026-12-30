import 'dart:math' as math;

class MathEvalResult {
  final bool ok;
  final double value;
  final bool hasOperator;
  final String? error;

  const MathEvalResult({
    required this.ok,
    this.value = 0,
    this.hasOperator = false,
    this.error,
  });
}

class ParsedPaybackTerm {
  final double amount;
  final String expr;

  const ParsedPaybackTerm({
    required this.amount,
    this.expr = '',
  });
}

class ParsedPaybackResult {
  final bool ok;
  final List<ParsedPaybackTerm> terms;
  final double total;
  final String? error;

  const ParsedPaybackResult({
    required this.ok,
    this.terms = const [],
    this.total = 0,
    this.error,
  });
}

/// Safe recursive-descent arithmetic evaluator (no eval).
/// Supports +, -, *, /, ×, ÷, decimals, unary +/-, and parentheses.
class MathExpressionParser {
  static const int maxLength = 120;

  static double round2(double value) {
    if (!value.isFinite) return 0;
    return (value * 100).roundToDouble() / 100;
  }

  static double round4(double value) {
    if (!value.isFinite) return 0;
    return (value * 10000).roundToDouble() / 10000;
  }

  static String _normalize(String raw) {
    return raw
        .replaceAll(RegExp(r'[×xX]'), '*')
        .replaceAll('÷', '/')
        .replaceAll(RegExp(r'[−–—]'), '-')
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s+'), '');
  }

  static MathEvalResult evaluate(String rawInput, {int decimals = 2}) {
    final raw = rawInput.trim();
    if (raw.isEmpty) {
      return const MathEvalResult(ok: false, error: 'Enter a number or calculation.');
    }
    if (raw.length > maxLength) {
      return const MathEvalResult(ok: false, error: 'Expression is too long.');
    }
    final expr = _normalize(raw);
    if (expr.isEmpty || !RegExp(r'^[0-9+\-*/().]+$').hasMatch(expr)) {
      return const MathEvalResult(
        ok: false,
        error: 'Only numbers and + - * / ( ) are allowed.',
      );
    }

    final hasOperator = RegExp(r'[+\-*/()]').hasMatch(expr);
    int pos = 0;

    String peek() => pos < expr.length ? expr[pos] : '';

    double parseNumber() {
      final start = pos;
      int dots = 0;
      while (pos < expr.length && RegExp(r'[0-9.]').hasMatch(expr[pos])) {
        if (expr[pos] == '.') {
          dots += 1;
          if (dots > 1) throw const FormatException('Invalid number format.');
        }
        pos += 1;
      }
      final tok = expr.substring(start, pos);
      if (tok.isEmpty || tok == '.') {
        throw const FormatException('Expected a number.');
      }
      final v = double.tryParse(tok);
      if (v == null || !v.isFinite) {
        throw const FormatException('Number out of range.');
      }
      return v;
    }

    late double Function() parseExpr;

    double parsePrimary() {
      if (peek() == '(') {
        pos += 1;
        final inner = parseExpr();
        if (peek() != ')') {
          throw const FormatException('Missing closing parenthesis.');
        }
        pos += 1;
        return inner;
      }
      return parseNumber();
    }

    double parseFactor() {
      if (peek() == '+') {
        pos += 1;
        return parseFactor();
      }
      if (peek() == '-') {
        pos += 1;
        return -parseFactor();
      }
      return parsePrimary();
    }

    double parseTerm() {
      var left = parseFactor();
      while (pos < expr.length) {
        final op = peek();
        if (op != '*' && op != '/') break;
        pos += 1;
        final right = parseFactor();
        if (op == '*') {
          left *= right;
        } else {
          if (right.abs() < 1e-12) {
            throw const FormatException('Cannot divide by zero.');
          }
          left /= right;
        }
        if (!left.isFinite) {
          throw const FormatException('Result out of range.');
        }
      }
      return left;
    }

    parseExpr = () {
      var left = parseTerm();
      while (pos < expr.length) {
        final op = peek();
        if (op != '+' && op != '-') break;
        pos += 1;
        final right = parseTerm();
        left = op == '+' ? left + right : left - right;
        if (!left.isFinite) {
          throw const FormatException('Result out of range.');
        }
      }
      return left;
    };

    try {
      final result = parseExpr();
      if (pos != expr.length) {
        return const MathEvalResult(ok: false, error: 'Invalid expression syntax.');
      }
      if (!result.isFinite) {
        return const MathEvalResult(ok: false, error: 'Invalid numeric result.');
      }
      final factor = math.pow(10, decimals).toDouble();
      final rounded = (result * factor).roundToDouble() / factor;
      return MathEvalResult(
        ok: true,
        value: rounded,
        hasOperator: hasOperator,
      );
    } on FormatException catch (e) {
      return MathEvalResult(ok: false, error: e.message);
    } catch (_) {
      return const MathEvalResult(ok: false, error: 'Invalid expression.');
    }
  }

  static List<String> _splitTopLevelPlus(String str) {
    final parts = <String>[];
    int depth = 0;
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final ch = str[i];
      if (ch == '(') {
        depth += 1;
      } else if (ch == ')' && depth > 0) {
        depth -= 1;
      }
      if (ch == '+' && depth == 0) {
        final part = buf.toString().trim();
        if (part.isNotEmpty) parts.add(part);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    final last = buf.toString().trim();
    if (last.isNotEmpty) parts.add(last);
    return parts;
  }

  static ParsedPaybackResult parsePaybackEntries(String rawInput) {
    final raw = rawInput.trim();
    if (raw.isEmpty) {
      return const ParsedPaybackResult(ok: false, error: 'Enter a payback amount.');
    }

    final segments = _splitTopLevelPlus(raw);
    if (segments.length >= 2) {
      final terms = <ParsedPaybackTerm>[];
      bool allPositiveOk = true;
      for (final seg in segments) {
        final evalRes = evaluate(seg);
        if (!evalRes.ok || evalRes.value <= 0) {
          allPositiveOk = false;
          break;
        }
        terms.add(
          ParsedPaybackTerm(
            amount: evalRes.value,
            expr: evalRes.hasOperator ? seg.replaceAll(RegExp(r'\s+'), '') : '',
          ),
        );
      }
      if (allPositiveOk && terms.length >= 2) {
        final total = round2(terms.fold<double>(0, (s, t) => s + t.amount));
        return ParsedPaybackResult(ok: true, terms: terms, total: total);
      }
    }

    final whole = evaluate(raw);
    if (!whole.ok) {
      return ParsedPaybackResult(ok: false, error: whole.error);
    }
    if (whole.value <= 0) {
      return const ParsedPaybackResult(
        ok: false,
        error: 'Payback amount must be greater than 0.',
      );
    }
    return ParsedPaybackResult(
      ok: true,
      terms: [
        ParsedPaybackTerm(
          amount: whole.value,
          expr: whole.hasOperator ? raw.replaceAll(RegExp(r'\s+'), '') : '',
        ),
      ],
      total: whole.value,
    );
  }
}
