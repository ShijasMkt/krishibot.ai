import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:krishibot_app/main.dart';

void main() {
  testWidgets('app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'KrishiBot');
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
