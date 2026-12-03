
import 'package:flutter_test/flutter_test.dart';
import 'package:health_check/app.dart';

void main() {
  testWidgets('Health Check launches successfully',
      (WidgetTester tester) async {

    await tester.pumpWidget(const HealthCheckApp());

    expect(find.text('Ваше здоровье'), findsOneWidget);
    expect(find.text('Ближайшие события'), findsOneWidget);
    expect(find.text('Семейный профиль'), findsOneWidget);
  });
}
