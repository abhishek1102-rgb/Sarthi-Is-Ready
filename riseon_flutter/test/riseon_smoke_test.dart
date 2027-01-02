import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riseon/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('profile name supports generic and personalized greeting and persists', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 350));

    final hour = DateTime.now().hour;
    final genericGreeting = hour < 12 ? 'Good Morning! ✨' : hour < 17 ? 'Good Afternoon! ✨' : 'Good Evening! ✨';
    expect(find.text(genericGreeting), findsOneWidget);

    await tapVisible(tester, find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.text('Set your name'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField).last, 'Taylor');
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Today').last);
    await tester.pump(const Duration(milliseconds: 350));
    final greeting = hour < 12 ? 'Good Morning, Taylor! ✨' : hour < 17 ? 'Good Afternoon, Taylor! ✨' : 'Good Evening, Taylor! ✨';
    expect(find.text(greeting), findsOneWidget);
    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('riseon_user_name'), 'Taylor');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(greeting), findsOneWidget);
  });

  testWidgets('RISEON dashboard renders its core daily experience', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('RISEON'), findsWidgets);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Morning routine (meditation / prayer)'), findsOneWidget);
    expect(find.text('Workout / walk (20–30 min)'), findsOneWidget);
  });

  testWidgets('bottom navigation opens habits, journey, insights and life areas', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('Habits').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Your Habits'), findsOneWidget);

    await tapVisible(tester, find.text('Journey').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Your Journey'), findsOneWidget);

    await tester.tap(find.text('Insights').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Insights'), findsWidgets);

    await tapVisible(tester, find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Life Areas'), findsOneWidget);
  });

  testWidgets('Journey roadmap highlights only one upcoming next milestone', (tester) async {
    // Pin the journey start date to today's local date so the expected next
    // milestone is deterministic across CI timezone/date parsing behavior.
    SharedPreferences.setMockInitialValues({
      'riseon_journey_start': dateKey(DateTime.now().subtract(const Duration(days: 29))),
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Journey').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('NEXT MILESTONE'), findsNothing);
    expect(find.text('UPCOMING'), findsWidgets);
  });

  testWidgets('journey date picker and data restore controls are visible', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Journey').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('JOURNEY START DATE'), findsOneWidget);
    expect(find.text('Choose start date'), findsOneWidget);
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Your data & preferences'), findsOneWidget);
    expect(find.text('Restore from backup'), findsOneWidget);
  });


  testWidgets('Life Area intention saves and displays a time horizon', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));

    // Goal details are intentionally shown only for selected life areas.
    await tester.tap(find.byType(Switch).first);
    await tester.pump(const Duration(milliseconds: 300));

    final edit = find.text('Set intention').first;
    await tapVisible(tester, edit);
    await tester.pump(const Duration(milliseconds: 250));

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'Better health and energy');
    await tester.enterText(fields.at(1), '6–12 months');
    await tester.enterText(fields.at(2), 'Walk 5 days a week');
    await tester.enterText(fields.at(3), 'Walk for 20 minutes today');
    await tester.tap(find.text('Save intention'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('6–12 MONTHS'), findsOneWidget);
    expect(find.textContaining('Target  ·  Walk 5 days a week'), findsOneWidget);
    expect(find.textContaining('Next: Walk for 20 minutes today'), findsOneWidget);
    expect(find.textContaining('Your why: Better health and energy'), findsOneWidget);
    expect(find.text('1 of 1 focus areas have a saved intention or milestone. 0 milestones achieved.'), findsOneWidget);

    // Verify SharedPreferences holds every intention field after saving.
    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('riseon_goal_why_0'), 'Better health and energy');
    expect(saved.getString('riseon_goal_horizon_0'), '6–12 months');
    expect(saved.getString('riseon_goal_target_0'), 'Walk 5 days a week');
    expect(saved.getString('riseon_goal_action_0'), 'Walk for 20 minutes today');

    // Mark the milestone complete and verify the new state is persisted.
    // The label is informational; interact with the actual Checkbox control.
    await tester.tap(find.byType(Checkbox).last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(saved.getBool('riseon_goal_milestone_done_0'), true);
    expect(find.textContaining('1 milestones achieved.'), findsOneWidget);
  });

  testWidgets('legacy Life Area intention remains readable without horizon data', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_goal_checks': ['1', '0', '0', '0', '0'],
      'riseon_goal_why_0': 'Legacy saved purpose',
      'riseon_goal_target_0': 'Legacy milestone',
      'riseon_goal_action_0': 'Legacy next action',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Your why: Legacy saved purpose'), findsOneWidget);
    expect(find.textContaining('Target  ·  Legacy milestone'), findsOneWidget);
    expect(find.textContaining('Next: Legacy next action'), findsOneWidget);
    expect(find.text('90 days'), findsNothing);

    // Recreate the app to simulate a relaunch against the same preferences.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Your why: Legacy saved purpose'), findsOneWidget);
    expect(find.text('Target  ·  Legacy milestone'), findsOneWidget);
  });

  testWidgets('fresh install has no developer name and user can personalize profile', (tester) async {
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Abhishek'), findsNothing);

    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.text('Set your name'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.enterText(find.byType(TextField).last, 'Jane');
    await tester.tap(find.text('Save').last);
    // The mascot has a repeating animation; pump a fixed interval instead
    // of pumpAndSettle, which never settles and can destabilize this test.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.textContaining('Your name · Jane'), findsOneWidget);
  });

  testWidgets('Life Area goals remain independent and survive focus toggle and app recreation', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_goal_checks': ['1', '1', '0', '0', '0'],
      'riseon_goal_why_0': 'Energy and wellbeing',
      'riseon_goal_horizon_0': '90 days',
      'riseon_goal_target_0': 'Consistent walking',
      'riseon_goal_action_0': 'Walk today',
      'riseon_goal_why_1': 'Build my skills',
      'riseon_goal_horizon_1': '1–3 years',
      'riseon_goal_target_1': 'Complete a certification',
      'riseon_goal_action_1': 'Study 20 minutes',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));

    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('riseon_goal_why_0'), 'Energy and wellbeing');
    expect(saved.getString('riseon_goal_target_0'), 'Consistent walking');
    expect(saved.getString('riseon_goal_why_1'), 'Build my skills');
    expect(saved.getString('riseon_goal_target_1'), 'Complete a certification');
    expect(find.textContaining('Your why: Energy and wellbeing'), findsOneWidget);
    expect(find.textContaining('Your why: Build my skills'), findsOneWidget);

    // Toggle one Life Area off and on; its goal must remain intact.
    await tester.tap(find.byType(Switch).at(0));
    await tester.pump(const Duration(milliseconds: 250));
    expect(saved.getString('riseon_goal_why_0'), 'Energy and wellbeing');
    await tester.tap(find.byType(Switch).at(0));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('Your why: Energy and wellbeing'), findsOneWidget);
    expect(find.textContaining('Your why: Build my skills'), findsOneWidget);

    // Recreate the app widget tree to verify persisted goals restore.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Your why: Energy and wellbeing'), findsOneWidget);
    expect(find.textContaining('Your why: Build my skills'), findsOneWidget);
  });

  testWidgets('habit check-in persists today log and restores after app recreation', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Morning routine', 'Walk'],
      'riseon_journey_start': dateKey(DateTime.now()),
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Habits').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Morning routine'), findsWidgets);
    expect(find.text('Walk'), findsWidgets);
    final firstCheckbox = find.byType(Checkbox).first;
    await tester.ensureVisible(firstCheckbox);
    await tester.pumpAndSettle();
    await tester.tap(firstCheckbox);
    await tester.pump(const Duration(milliseconds: 300));
    final saved = await SharedPreferences.getInstance();
    final doneKey = 'riseon_done_' + dateKey();
    final countKey = 'riseon_habit_count_' + dateKey();
    final namesKey = 'riseon_habit_names_' + dateKey();
    expect(saved.getStringList(doneKey), ['1', '0']);
    expect(saved.getInt(countKey), 2);
    expect(saved.getStringList(namesKey), ['Morning routine', 'Walk']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Habits').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1 of 2 completed'), findsOneWidget);
    expect(saved.getStringList(doneKey), ['1', '0']);
  });


  testWidgets('all five Life Areas expose independent saved goal fields and milestone status', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_goal_checks': ['1', '1', '1', '1', '1'],
      for (var i = 0; i < 5; i++) 'riseon_goal_why_$i': 'Purpose area $i',
      for (var i = 0; i < 5; i++) 'riseon_goal_horizon_$i': '90 days',
      for (var i = 0; i < 5; i++) 'riseon_goal_target_$i': 'Milestone area $i',
      for (var i = 0; i < 5; i++) 'riseon_goal_action_$i': 'Next action area $i',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 5; i++) {
      expect(find.textContaining('Your why: Purpose area $i'), findsOneWidget);
      expect(find.textContaining('Target  ·  Milestone area $i'), findsOneWidget);
      expect(find.textContaining('Next: Next action area $i'), findsOneWidget);
      expect(find.text('90 DAYS'), findsWidgets);
    }
    final saved = await SharedPreferences.getInstance();
    expect(saved.getStringList('riseon_goal_checks'), ['1', '1', '1', '1', '1']);
    for (var i = 0; i < 5; i++) {
      expect(saved.getString('riseon_goal_why_$i'), 'Purpose area $i');
      expect(saved.getString('riseon_goal_target_$i'), 'Milestone area $i');
      expect(saved.getString('riseon_goal_action_$i'), 'Next action area $i');
    }
  });


  testWidgets('Journey start date requires confirmation and persists selected date', (tester) async {
    final selectedDate = DateTime.now().subtract(const Duration(days: 2));
    final original = selectedDate.subtract(const Duration(days: 10));
    final historicalDay = original.add(const Duration(days: 4));
    final historicalKey = dateKey(historicalDay);
    SharedPreferences.setMockInitialValues({
      'riseon_journey_start': dateKey(original),
      'riseon_done_$historicalKey': ['1', '0'],
      'riseon_habit_count_$historicalKey': 2,
      'riseon_habit_names_$historicalKey': ['Walk', 'Read'],
      'riseon_mood_$historicalKey': 4,
      'riseon_note_$historicalKey': 'Historical reflection',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Journey').last);
    await tester.pump(const Duration(milliseconds: 300));

    await tapVisible(tester, find.text('Choose start date'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Choose your RISEON journey start date'), findsOneWidget);

    // Select today's date in the date picker, then verify the explicit
    // confirmation gate before the persisted start date can change.
    await tester.tap(find.text('${selectedDate.day}').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Set start date'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Update journey start?'), findsOneWidget);
    expect(find.textContaining('Existing habit check-ins'), findsOneWidget);

    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('riseon_journey_start'), dateKey(original));

    await tester.tap(find.text('Update journey'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(saved.getString('riseon_journey_start'), dateKey(selectedDate));
    // Changing the Journey anchor must never rewrite date-keyed history.
    expect(saved.getStringList('riseon_done_$historicalKey'), ['1', '0']);
    expect(saved.getInt('riseon_habit_count_$historicalKey'), 2);
    expect(saved.getStringList('riseon_habit_names_$historicalKey'), ['Walk', 'Read']);
    expect(saved.getInt('riseon_mood_$historicalKey'), 4);
    expect(saved.getString('riseon_note_$historicalKey'), 'Historical reflection');
  });

  testWidgets('cancelling Journey start confirmation leaves saved date unchanged', (tester) async {
    final original = DateTime.now().subtract(const Duration(days: 10));
    SharedPreferences.setMockInitialValues({
      'riseon_journey_start': dateKey(original),
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Journey').last);
    await tester.pump(const Duration(milliseconds: 300));

    await tapVisible(tester, find.text('Choose start date'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('${(DateTime.now().subtract(const Duration(days: 2))).day}').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Set start date'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Keep current date'));
    await tester.pump(const Duration(milliseconds: 350));

    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('riseon_journey_start'), dateKey(original));
  });


  testWidgets('profile name is included in exported RISEON backup', (tester) async {
    SharedPreferences.setMockInitialValues({'riseon_user_name': 'Taylor'});
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.text('View / copy my backup'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('"userName": "Taylor"'), findsOneWidget);
    expect(find.text('Your RISEON backup'), findsOneWidget);
  });


  testWidgets('backup restore preserves reminder and reset-action preferences', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_reminder_enabled': false,
      'riseon_reminder_minutes': 480,
      'riseon_reset_action_${dateKey()}': 'Take a mindful walk',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.text('Restore from backup'));

    final backup = jsonEncode({
      'app': 'RISEON',
      'habits': ['Walk', 'Read'],
      'journeyStart': dateKey(DateTime.now().subtract(const Duration(days: 5))),
      'userName': 'Taylor',
      'reminderEnabled': true,
      'reminderMinutes': 510,
      'resetActionToday': 'Write tomorrow\'s priority',
      'goals': ['Health', 'Career', 'Family', 'Growth', 'Finance'],
      'goalChecks': [1, 0, 0, 0, 0],
      'todayDone': [0, 1],
      'todayMood': 2,
      'todayJournal': '',
      'weightLog': [],
      'dailyHistory': {},
      'goalDetails': [],
    });
    await tester.enterText(find.byType(TextField).last, backup);
    await tester.tap(find.text('Restore'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Replace & restore'));
    await tester.pump(const Duration(milliseconds: 500));

    final saved = await SharedPreferences.getInstance();
    expect(saved.getBool('riseon_reminder_enabled'), isTrue);
    expect(saved.getInt('riseon_reminder_minutes'), 510);
    expect(saved.getString('riseon_reset_action_${dateKey()}'), 'Write tomorrow\'s priority');
  });

  testWidgets('backup restore reinstates stable habit IDs and historical completion links', (tester) async {
    final day = dateKey(DateTime.now().subtract(const Duration(days: 1)));
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Old habit'],
      'riseon_habit_ids': ['old_id'],
      'riseon_done_$day': ['1'],
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tapVisible(tester, find.text('Restore from backup'));
    final backup = jsonEncode({
      'app': 'RISEON',
      'habits': ['Walk', 'Read'],
      'habitIds': ['habit_walk', 'habit_read'],
      'journeyStart': dateKey(DateTime.now().subtract(const Duration(days: 10))),
      'dailyHistory': {
        'riseon_habit_names_$day': ['Walk', 'Read'],
        'riseon_habit_ids_$day': ['habit_walk', 'habit_read'],
        'riseon_done_$day': ['1', '0'],
        'riseon_done_by_id_$day': {'habit_walk': true, 'habit_read': false},
        'riseon_habit_count_$day': 2,
      },
      'goalChecks': [0, 0, 0, 0, 0],
      'weightLog': [],
      'goalDetails': [],
    });
    await tester.enterText(find.byType(TextField).last, backup);
    await tester.tap(find.text('Restore'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Replace & restore'));
    await tester.pump(const Duration(milliseconds: 500));
    final saved = await SharedPreferences.getInstance();
    expect(saved.getStringList('riseon_habits'), ['Walk', 'Read']);
    expect(saved.getStringList('riseon_habit_ids'), ['habit_walk', 'habit_read']);
    expect(jsonDecode(saved.getString('riseon_done_by_id_$day')!), {
      'habit_walk': true,
      'habit_read': false,
    });
    expect(saved.getStringList('riseon_habit_ids_$day'), ['habit_walk', 'habit_read']);
    expect(saved.getInt('riseon_habit_count_$day'), 2);
  });

  testWidgets('invalid reminder preference is rejected without replacing local data', (tester) async {
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Existing habit'],
      'riseon_reminder_enabled': false,
      'riseon_reminder_minutes': 600,
    });
    await tester.pumpWidget(const RiseOnApp());
    // The home screen has a repeating animation; settle is not appropriate.
    await tester.pump(const Duration(milliseconds: 500));
    final saved = await SharedPreferences.getInstance();
    await saved.setStringList('riseon_habits', ['Existing habit']);
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.text('Restore from backup'));
    final backup = jsonEncode({
      'app': 'RISEON',
      'habits': ['Replacement habit'],
      'reminderEnabled': true,
      'reminderMinutes': 1440,
    });
    await tester.enterText(find.byType(TextField).last, backup);
    await tester.tap(find.text('Restore'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(saved.getStringList('riseon_habits'), ['Existing habit']);
    expect(saved.getBool('riseon_reminder_enabled'), isFalse);
    expect(saved.getInt('riseon_reminder_minutes'), 600);
  });


  testWidgets('backup exports reminder and reset preferences', (tester) async {
    final todayKey = dateKey();
    SharedPreferences.setMockInitialValues({
      'riseon_reminder_enabled': true,
      'riseon_reminder_minutes': 510,
      'riseon_reset_action_$todayKey': 'Take a mindful walk',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tapVisible(tester, find.text('View / copy my backup'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('"reminderEnabled": true'), findsOneWidget);
    expect(find.textContaining('"reminderMinutes": 510'), findsOneWidget);
    expect(find.textContaining('"resetActionToday": "Take a mindful walk"'), findsOneWidget);
  });

  testWidgets('backup restore restores reminder and reset preferences', (tester) async {
    final todayKey = dateKey();
    SharedPreferences.setMockInitialValues({
      'riseon_reminder_enabled': false,
      'riseon_reminder_minutes': 1200,
      'riseon_reset_action_$todayKey': 'Old action',
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tapVisible(tester, find.text('Restore from backup'));
    await tester.pump(const Duration(milliseconds: 250));

    final backup = jsonEncode({
      'app': 'RISEON',
      'habits': ['Walk', 'Read'],
      'journeyStart': dateKey(),
      'reminderEnabled': true,
      'reminderMinutes': 510,
      'resetActionToday': 'Take a mindful walk',
    });
    await tester.enterText(find.byType(TextField).last, backup);
    await tester.tap(find.text('Restore'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Replace & restore'));
    await tester.pump(const Duration(milliseconds: 500));

    final saved = await SharedPreferences.getInstance();
    expect(saved.getBool('riseon_reminder_enabled'), isTrue);
    expect(saved.getInt('riseon_reminder_minutes'), 510);
    expect(saved.getString('riseon_reset_action_$todayKey'), 'Take a mindful walk');
  });

  testWidgets('existing habits receive stable unique IDs without changing saved history', (tester) async {
    final key = dateKey();
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Walk', 'Read'],
      'riseon_done_$key': ['1', '0'],
      'riseon_habit_names_$key': ['Walk', 'Read'],
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 500));
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('riseon_habit_ids');
    expect(ids, isNotNull);
    expect(ids, hasLength(2));
    expect(ids!.toSet(), hasLength(2));
    expect(prefs.getStringList('riseon_done_$key'), ['1', '0']);
    expect(prefs.getStringList('riseon_habit_names_$key'), ['Walk', 'Read']);
    expect(prefs.getStringList('riseon_habit_ids_$key'), isNull);
  });

  testWidgets('daily completion migrates to stable habit ID records', (tester) async {
    final key = dateKey();
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Walk', 'Read'],
      'riseon_habit_ids': ['habit_walk', 'habit_read'],
      'riseon_habit_ids_$key': ['habit_walk', 'habit_read'],
      'riseon_done_$key': ['1', '0'],
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 500));
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('riseon_done_by_id_$key')!), {
      'habit_walk': true,
      'habit_read': false,
    });
  });

  testWidgets('backup exports stable habit IDs and ID-based daily history', (tester) async {
    final key = dateKey();
    SharedPreferences.setMockInitialValues({
      'riseon_habits': ['Walk', 'Read'],
      'riseon_habit_ids': ['habit_walk', 'habit_read'],
      'riseon_habit_ids_$key': ['habit_walk', 'habit_read'],
      'riseon_done_$key': ['1', '0'],
      'riseon_done_by_id_$key': jsonEncode({'habit_walk': true, 'habit_read': false}),
    });
    await tester.pumpWidget(const RiseOnApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('You').last);
    await tester.pump(const Duration(milliseconds: 250));
    await tapVisible(tester, find.text('View / copy my backup'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('"habitIds": ['), findsOneWidget);
    expect(find.textContaining('"riseon_done_by_id_$key"'), findsOneWidget);
    expect(find.textContaining('habit_walk'), findsOneWidget);
  });

  test('legacy habit IDs are reproducible and distinguish duplicate names', () {
    expect(legacyHabitId(0, 'Walk'), legacyHabitId(0, 'Walk'));
    expect(legacyHabitId(0, 'Walk'), isNot(legacyHabitId(1, 'Walk')));
    expect(restoredHabitIds(null, ['Walk', 'Read']), [
      legacyHabitId(0, 'Walk'),
      legacyHabitId(1, 'Read'),
    ]);
  });

  test('history key parser prioritizes ID-based records over legacy prefix', () {
    expect(historyDateFromKey('riseon_done_by_id_2027-01-01'), '2027-01-01');
    expect(historyDateFromKey('riseon_done_2027-01-01'), '2027-01-01');
    expect(historyDateFromKey('riseon_habit_ids_2027-01-01'), '2027-01-01');
    expect(historyDateFromKey('unrelated_key'), isNull);
  });

  test('backup history rejects mismatched habit identity records', () {
    expect(
      () => validateHabitHistoryIdentity({
        'riseon_habit_names_2027-01-01': ['Walk', 'Read'],
        'riseon_habit_ids_2027-01-01': ['habit_walk'],
      }),
      throwsFormatException,
    );
    expect(
      () => validateHabitHistoryIdentity({
        'riseon_habit_names_2027-01-01': ['Walk'],
        'riseon_habit_ids_2027-01-01': ['habit_walk'],
        'riseon_done_by_id_2027-01-01': {'habit_other': true},
      }),
      throwsFormatException,
    );
    expect(
      () => validateHabitHistoryIdentity({
        'riseon_done_by_id_2027-01-01': {'habit_walk': true},
      }),
      throwsFormatException,
    );
  });

  test('backup history accepts matching stable IDs and legacy positional records', () {
    expect(
      () => validateHabitHistoryIdentity({
        'riseon_habit_names_2027-01-01': ['Walk', 'Read'],
        'riseon_habit_ids_2027-01-01': ['habit_walk', 'habit_read'],
        'riseon_done_2027-01-01': ['1', '0'],
        'riseon_done_by_id_2027-01-01': {'habit_walk': true, 'habit_read': false},
      }),
      returnsNormally,
    );
    expect(
      () => validateHabitHistoryIdentity({
        'riseon_done_2026-12-31': ['1', '0'],
      }),
      returnsNormally,
    );
  });

  test('backup stable IDs preserve identity and reject invalid mappings', () {
    expect(
      restoredHabitIds(['id_walk', 'id_read'], ['Walk', 'Read']),
      ['id_walk', 'id_read'],
    );
    expect(
      restoredHabitIds(null, ['Walk', 'Read']),
      hasLength(2),
    );
    expect(
      () => restoredHabitIds(['same', 'same'], ['Walk', 'Read']),
      throwsFormatException,
    );
    expect(
      () => restoredHabitIds(['id_walk'], ['Walk', 'Read']),
      throwsFormatException,
    );
  });

}
