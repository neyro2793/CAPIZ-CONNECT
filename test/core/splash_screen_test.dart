import 'package:capiz_connect/core/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('branded startup screen shows identity and loading progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CapizConnectSplashApp());

    expect(find.text('CAPIZ CONNECT'), findsOneWidget);
    expect(find.text('Preparing your local guide…'), findsOneWidget);
    expect(find.text('Made for Capiz • Developed by Neyro'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
