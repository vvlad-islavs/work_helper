// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:work_helper/app.dart';
import 'package:work_helper/core/core.dart';

void main() {
  testWidgets('App renders tabs scaffold', (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await setupServiceLocator(options: const ServiceLocatorOptions(enableObjectBox: false));

    await tester.pumpWidget(WorkHelperApp(router: sl<AppRouter>()));
    await tester.pumpAndSettle();

    expect(find.text('Задачи'), findsWidgets);
  });
}
