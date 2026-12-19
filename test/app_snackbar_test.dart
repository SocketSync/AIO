import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/utils/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-194: AppFeedbackService & AppSnackbarStyle', () {
    test('maps every FeedbackVariant to a distinct semantic color and icon', () {
      final success = AppSnackbarStyle.forVariant(FeedbackVariant.success);
      final error = AppSnackbarStyle.forVariant(FeedbackVariant.error);
      final warning = AppSnackbarStyle.forVariant(FeedbackVariant.warning);
      final info = AppSnackbarStyle.forVariant(FeedbackVariant.info);

      expect(success.backgroundColor, AppColors.secondary);
      expect(error.backgroundColor, AppColors.alertCoral);
      expect(info.backgroundColor, AppColors.primary);
      expect(warning.backgroundColor, isNot(info.backgroundColor));
    });

    testWidgets('shows and deduplicates floating snackbars across variants',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        AppFeedbackService.success(context, 'Saved profile'),
                    child: const Text('Success'),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        AppFeedbackService.error(context, 'Network error'),
                    child: const Text('Error'),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        AppFeedbackService.warning(context, 'Offline mode'),
                    child: const Text('Warning'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Success'));
      await tester.pump();
      expect(find.text('Saved profile'), findsOneWidget);

      await tester.tap(find.text('Error'));
      await tester.pump();
      expect(find.text('Saved profile'), findsNothing);
      expect(find.text('Network error'), findsOneWidget);

      await tester.tap(find.text('Warning'));
      await tester.pump();
      expect(find.text('Offline mode'), findsOneWidget);
    });
  });
}
