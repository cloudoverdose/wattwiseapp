import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wattwise/main.dart';

void main() {
  testWidgets('WattWiseApp renders empty window', (WidgetTester tester) async {
    await tester.pumpWidget(const WattWiseApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
