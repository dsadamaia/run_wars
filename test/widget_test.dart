import 'package:flutter_test/flutter_test.dart';
import 'package:run_wars/main.dart';

void main() {
  testWidgets('RunWars inicia corretamente', (WidgetTester tester) async {
    await tester.pumpWidget(const RunWarsApp());

    expect(find.text('RUN WARS'), findsOneWidget);
  });
}