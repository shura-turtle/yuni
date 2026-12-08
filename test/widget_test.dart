import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yuni/main.dart';

void main() {
  testWidgets('Yuni login preserves pixel courtyard & 3-step create account UI',
      (WidgetTester tester) async {
    await tester.pumpWidget(const YuniApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('yuni'), findsOneWidget);
    expect(find.text('Tap pet to say hi ♥'), findsOneWidget);
    expect(find.text('Student sign-in'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    // Tap Create account -> shows Email-only step
    final createBtn = find.text('Create account');
    await tester.ensureVisible(createBtn);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(createBtn);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Step 1 of 3 · Enter your email'), findsOneWidget);
    expect(find.text('Send OTP →'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
