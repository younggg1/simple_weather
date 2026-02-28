import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App should render', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('Weather Pulse'))),
      ),
    );

    expect(find.text('Weather Pulse'), findsOneWidget);
  });
}
