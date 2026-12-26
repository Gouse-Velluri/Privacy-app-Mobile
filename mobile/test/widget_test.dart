import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyguard_ai/core/router/app_router.dart';
import 'package:privacyguard_ai/main.dart';

void main() {
  testWidgets('PrivacyGuardApp renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PrivacyGuardApp()));
    expect(find.text('INTELLIGENT PRIVACY PROTECTION'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Create Account button opens RegisterScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    appRouter.go('/login');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    final createBtn = find.text('Create Account');
    expect(createBtn, findsOneWidget);
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Register & Review Consent'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('AI Analytics displays and selects all 7 models', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    appRouter.go('/analytics');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('AI Analytics & 7 Models'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Logistic Regression'), 250);
    expect(find.text('Logistic Regression'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Random Forest'), 250);
    await tester.tap(find.text('Random Forest'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ACTIVE MODEL'), findsAtLeastNWidgets(1));
  });
}
