import 'package:flutter_test/flutter_test.dart';
import 'package:drivox/app.dart';

void main() {
  testWidgets('HUD Screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DrivoxApp());

    // Verify that the camera initialization text is shown initially
    expect(find.text('INITIALIZING CAMERA...'), findsOneWidget);
  });
}
