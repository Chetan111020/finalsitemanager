import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siteapp/login_page.dart';

void main() {
  testWidgets('LoginPage loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    ));

    // Example checks: Verify if LoginPage widgets exist.
    expect(find.byType(LoginPage), findsOneWidget);

    // If LoginPage has a "Login" button or text, check it.
    expect(find.text('Login'), findsOneWidget);
  });
}

