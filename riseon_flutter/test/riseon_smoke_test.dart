import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riseon/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('RISEON dashboard renders its core daily experience', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('RISEON'), findsWidgets);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Morning routine (meditation / prayer)'), findsOneWidget);
    expect(find.text('Workout / walk (20–30 min)'), findsOneWidget);
  });

  testWidgets('bottom navigation opens habits, journey, insights and life areas', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.text('Habits').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Your daily habits'), findsOneWidget);

    await tester.tap(find.text('Journey').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Your 1,095-day journey'), findsOneWidget);

    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Your consistency, made visible'), findsOneWidget);

    await tester.tap(find.text('You').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Life Areas'), findsOneWidget);
  });
}
