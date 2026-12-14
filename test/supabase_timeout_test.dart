import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/services/supabase_timeout.dart';

void main() {
  test('AIO-135: SupabaseQueryHelper returns value when query completes before timeout', () async {
    final result = await SupabaseQueryHelper.runWithTimeout<String>(
      () async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return 'ok';
      },
      timeout: const Duration(milliseconds: 250),
      operation: 'Fetch transactions',
    );

    expect(result, 'ok');
  });

  test('AIO-135: SupabaseQueryHelper throws SupabaseTimeoutException when request stalls', () async {
    expect(
      () => SupabaseQueryHelper.runWithTimeout<String>(
        () => Completer<String>().future,
        timeout: const Duration(milliseconds: 30),
        operation: 'Load savings goals',
      ),
      throwsA(
        isA<SupabaseTimeoutException>()
            .having((e) => e.operation, 'operation', 'Load savings goals')
            .having((e) => e.userMessage, 'userMessage', contains('timed out')),
      ),
    );
  });
}
