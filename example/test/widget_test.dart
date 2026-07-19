import 'package:flutter_test/flutter_test.dart';

import 'package:firebase_phone_number_verification_example/main.dart';

void main() {
  testWidgets('App renders the demo page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Firebase PNV Example'), findsOneWidget);
    expect(find.text('Get verified phone number'), findsOneWidget);
  });
}
