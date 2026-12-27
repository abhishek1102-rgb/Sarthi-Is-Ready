import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riseon/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  // RISEON has intentional repeating mascot/background animations. Avoid
  // pumpAndSettle, which waits forever for those animations to stop.
  Future<void> renderFrame(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('RISEON dashboard renders its core daily experience', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await renderFrame(tester);

    expect(find.text('RISEON'), findsWidgets);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Morning routine (meditation / prayer)'), findsOneWidget);
    expect(find.text('Workout / walk (20–30 min)'), findsOneWidget);
  });

  testWidgets('bottom navigation opens habits, journey, insights and life areas', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await renderFrame(tester);

    await tester.tap(find.text('Habits').last);
    await renderFrame(tester);
    expect(find.text('Your daily habits'), findsOneWidget);

    await tester.tap(find.text('Journey').last);
    await renderFrame(tester);
    expect(find.text('Your 1,095-day journey'), findsOneWidget);

    await tester.tap(find.text('Insights').last);
    await renderFrame(tester);
    expect(find.text('Your consistency, made visible'), findsOneWidget);

    await tester.tap(find.text('You').last);
    await renderFrame(tester);
    expect(find.text('Life Areas'), findsOneWidget);
  });
}
