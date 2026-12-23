import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/utils/currency_formatter.dart';

void main() {
  test('basic', () {
    expect(formatCurrency(1234.56, 'MYR'), 'RM 1,234.56');
  });
}
" filePath="C:\Users\ching\Documents\GitHub\AIO\test\currency_formatter_test.dart