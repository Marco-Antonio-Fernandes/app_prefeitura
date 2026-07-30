import 'package:flutter_test/flutter_test.dart';
import 'package:paranavai_sem_dor/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ParanavaiSemDorApp());
    await tester.pump();
    expect(find.byType(ParanavaiSemDorApp), findsOneWidget);
  });
}
