// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:w3dating_app/main.dart';
import 'package:w3dating_app/services/api_service.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame. Use the app entrypoint widget.
    final apiService = ApiService();
    await tester.pumpWidget(W3DatingApp(apiService: apiService));
    // Basic smoke check: onboarding contains a button labeled 'Find Someone'
    expect(find.text('Find Someone'), findsOneWidget);
  });
}

