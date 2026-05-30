import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zariya_app/main.dart'; // use the actual app name, not 'frontend'

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ZariyaApp());
    expect(find.byType(ZariyaApp), findsOneWidget);
  });
}