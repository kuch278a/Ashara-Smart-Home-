import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_life_app/main.dart';

void main() {
  testWidgets('SmartLifeApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartLifeApp()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SmartLifeApp), findsOneWidget);
  });
}
