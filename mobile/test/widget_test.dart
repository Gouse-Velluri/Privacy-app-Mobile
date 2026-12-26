import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyguard_ai/main.dart';

void main() {
  testWidgets('PrivacyGuardApp renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PrivacyGuardApp()));
    expect(find.text('PRIVACY AI'), findsOneWidget);
    expect(find.text('INTELLIGENT PRIVACY PROTECTION'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
