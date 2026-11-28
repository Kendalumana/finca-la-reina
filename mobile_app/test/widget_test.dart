import 'package:flutter_test/flutter_test.dart';
import 'package:finca_la_reina/main.dart';

void main() {
  testWidgets('App arranca correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const FincaLaReinaApp());
    expect(find.text('FINCA LA REINA'), findsOneWidget);
  });
}
