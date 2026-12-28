import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_3/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_3/main.dart';

void main() {
  testWidgets('Проверка запуска приложения', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    await tester.pumpWidget(const TodoApp());
    await tester.pumpAndSettle();
    expect(find.text('Список задач'), findsOneWidget);
  });
}
