import 'package:flutter_test/flutter_test.dart';
import 'package:voz_do_povo/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const VozDoPovoApp());
    await tester.pump();
    expect(find.byType(VozDoPovoApp), findsOneWidget);
  });
}
