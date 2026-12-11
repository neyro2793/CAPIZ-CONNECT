import 'package:capiz_connect/core/widgets/app_status_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Loading status exposes progress and descriptive text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppStatusView(
            status: AppStatus.loading,
            title: 'Loading content',
            message: 'Please wait.',
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading content'), findsOneWidget);
  });

  testWidgets('Error status invokes the supplied retry action', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppStatusView(
            status: AppStatus.error,
            title: 'Something went wrong',
            message: 'Try again.',
            retryLabel: 'Retry',
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Retry'));
    expect(retries, 1);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('Offline and empty statuses use their distinct icons', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppStatusView(
                status: AppStatus.offline,
                title: 'Offline',
                message: 'Cached content only.',
              ),
              AppStatusView(
                status: AppStatus.empty,
                title: 'Empty',
                message: 'No records.',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
  });
}
