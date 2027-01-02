import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final riseNotifications = FlutterLocalNotificationsPlugin();
Future<void> initRiseNotifications() async {
  tzdata.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  const settings = InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'));
  await riseNotifications.initialize(settings);
}
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mount the UI immediately. Notification/time-zone setup is optional and
  // runs after first frame so a plugin stall or exception cannot blank startup.
  runApp(const RiseOnApp());
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await initRiseNotifications();
    } catch (error, stackTrace) {
      debugPrint('RISEON notification initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  });
}

const coral = Color(0xFFE85B5B);
const teal = Color(0xFF20A879);
const ink = Color(0xFF18233B);
const canvas = Color(0xFFF8F5F6);

String dateKey([DateTime? date]) {
  final d = date ?? DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// FNV-1a keeps legacy IDs reproducible across app launches and runtimes.
// Include the original position so duplicate habit names remain distinct.
String legacyHabitId(int index, String name) {
  var hash = 0x811c9dc5;
  for (final unit in name.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return 'habit_legacy_${index}_${hash.toRadixString(16).padLeft(8, '0')}';
}

// Restore stable IDs from modern backups. Older backups without IDs receive
// reproducible legacy IDs so their positional history remains readable.
List<String> restoredHabitIds(Object? rawIds, List<String> restoredHabits) {
  if (rawIds == null) {
    return List<String>.generate(
      restoredHabits.length,
      (i) => legacyHabitId(i, restoredHabits[i]),
    );
  }
  if (rawIds is! List ||
      rawIds.length != restoredHabits.length ||
      rawIds.any((id) => id is! String || id.trim().isEmpty) ||
      rawIds.toSet().length != rawIds.length) {
    throw const FormatException('Invalid stable habit IDs');
  }
  return rawIds.cast<String>();
}

// Validate cross-record identity links before a backup is allowed to mutate
// local preferences. Legacy positional-only history remains supported.
void validateHabitHistoryIdentity(Map history) {
  final dates = <String>{};
  for (final entry in history.entries) {
    final key = entry.key.toString();
    for (final prefix in ['riseon_habit_names_', 'riseon_habit_ids_', 'riseon_done_by_id_', 'riseon_done_']) {
      if (key.startsWith(prefix)) dates.add(key.substring(prefix.length));
    }
  }
  for (final day in dates) {
    final names = history['riseon_habit_names_$day'];
    final ids = history['riseon_habit_ids_$day'];
    final positional = history['riseon_done_$day'];
    final byId = history['riseon_done_by_id_$day'];
    if (ids == null) {
      // Legacy backups may contain positional history only.
      if (byId != null) throw const FormatException('ID-based history is missing its ID snapshot');
      continue;
    }
    if (ids is! List || ids.any((v) => v is! String || v.trim().isEmpty) ||
        ids.toSet().length != ids.length || ids.length > 100) {
      throw const FormatException('Invalid historical habit IDs');
    }
    if (names is! List || names.length != ids.length ||
        names.any((v) => v is! String || v.trim().isEmpty)) {
      throw const FormatException('Historical habit names do not match IDs');
    }
    if (positional != null && (positional is! List || positional.length != ids.length ||
        positional.any((v) => v != '0' && v != '1'))) {
      throw const FormatException('Historical positional log does not match IDs');
    }
    if (byId != null && (byId is! Map || byId.length != ids.length ||
        byId.keys.any((id) => !ids.contains(id)) ||
        byId.values.any((value) => value is! bool))) {
      throw const FormatException('Historical completion does not match habit IDs');
    }
  }
}

class JourneyMountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6D87A5), Color(0xFFFAAE79), Color(0xFFFFD99C)]).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);
    final sun = Paint()..color = const Color(0xFFFFE5A3).withOpacity(.95);
    canvas.drawCircle(Offset(size.width*.76,size.height*.12), size.height*.12, sun);
    final far = Paint()..color = const Color(0xFF9BA9B2).withOpacity(.85);
    final mid = Paint()..color = const Color(0xFF647D91);
    final near = Paint()..color = const Color(0xFF354F65);
    Path p = Path()..moveTo(0,size.height*.7)..lineTo(size.width*.18,size.height*.24)..lineTo(size.width*.34,size.height*.58)..lineTo(size.width*.53,size.height*.12)..lineTo(size.width*.78,size.height*.66)..lineTo(size.width,size.height*.3)..lineTo(size.width,size.height)..lineTo(0,size.height)..close();
    canvas.drawPath(p,far);
    p = Path()..moveTo(0,size.height*.82)..lineTo(size.width*.32,size.height*.42)..lineTo(size.width*.48,size.height*.7)..lineTo(size.width*.73,size.height*.28)..lineTo(size.width,size.height*.73)..lineTo(size.width,size.height)..lineTo(0,size.height)..close();
    canvas.drawPath(p,mid);
    p = Path()..moveTo(0,size.height*.9)..lineTo(size.width*.28,size.height*.66)..lineTo(size.width*.48,size.height*.78)..lineTo(size.width*.72,size.height*.51)..lineTo(size.width,size.height*.83)..lineTo(size.width,size.height)..lineTo(0,size.height)..close();
    canvas.drawPath(p,near);
    // Warm summit trail, flag and a small hiker silhouette on the ridge.
    final trail = Paint()..color = const Color(0xFFFFD39B)..strokeWidth=3..strokeCap=StrokeCap.round;
    canvas.drawLine(Offset(size.width*.66,size.height*.8),Offset(size.width*.79,size.height*.55),trail);
    final person = Paint()..color = const Color(0xFF24364A)..strokeWidth=5..strokeCap=StrokeCap.round;
    final hx=size.width*.79, hy=size.height*.53;
    canvas.drawCircle(Offset(hx,hy-size.height*.055),size.height*.027,person);
    canvas.drawLine(Offset(hx,hy),Offset(hx-size.width*.015,hy+size.height*.1),person);
    canvas.drawLine(Offset(hx,hy+size.height*.025),Offset(hx+size.width*.045,hy+size.height*.08),person);
    canvas.drawLine(Offset(hx-size.width*.015,hy+size.height*.1),Offset(hx-size.width*.04,hy+size.height*.17),person);
    canvas.drawLine(Offset(hx-size.width*.015,hy+size.height*.1),Offset(hx+size.width*.035,hy+size.height*.16),person);
    final flag=Paint()..color=const Color(0xFFE85B5B);
    canvas.drawLine(Offset(size.width*.86,size.height*.32),Offset(size.width*.86,size.height*.48),Paint()..color=const Color(0xFF354F65)..strokeWidth=2);
    canvas.drawPath(Path()..moveTo(size.width*.86,size.height*.32)..lineTo(size.width*.94,size.height*.35)..lineTo(size.width*.86,size.height*.4)..close(),flag);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class HabitDonutPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;
  HabitDonutPainter(this.values, this.colors);
  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;
    final rect = Offset.zero & size;
    var start = -pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * pi;
      final paint = Paint()..color = colors[i % colors.length]..style = PaintingStyle.stroke..strokeWidth = 17..strokeCap = StrokeCap.round;
      canvas.drawArc(rect.deflate(10), start, max(0, sweep - .025), false, paint);
      start += sweep;
    }
    final center = Paint()..color = const Color(0xFF18233B);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 2.5, center);
  }
  @override
  bool shouldRepaint(covariant HabitDonutPainter oldDelegate) => oldDelegate.values != values || oldDelegate.colors != colors;
}

class WeightTrendPainter extends CustomPainter {
  final List<double> values;
  WeightTrendPainter(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final minV = values.reduce(min) - .8, maxV = values.reduce(max) + .8;
    final range = max(1.0, maxV - minV);
    final line = Paint()..color = teal..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final fill = Paint()..color = teal.withOpacity(.10)..style = PaintingStyle.fill;
    final points = List<Offset>.generate(values.length, (i) => Offset(values.length == 1 ? size.width/2 : i/(values.length-1)*size.width, size.height - ((values[i]-minV)/range*size.height)));
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) path.lineTo(p.dx,p.dy);
    final area = Path.from(path)..lineTo(points.last.dx,size.height)..lineTo(points.first.dx,size.height)..close();
    canvas.drawPath(area,fill); canvas.drawPath(path,line);
    final dot=Paint()..color=coral;
    for(final p in points) canvas.drawCircle(p,3.5,dot);
  }
  @override
  bool shouldRepaint(covariant WeightTrendPainter oldDelegate) => oldDelegate.values != values;
}

class RiseOnApp extends StatelessWidget {
  const RiseOnApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'RISEON — Rise Every Day',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: canvas,
          colorScheme: ColorScheme.fromSeed(seedColor: coral),
          fontFamily: 'Roboto',
        ),
        home: const RiseHome(),
      );
}

class RiseMascot extends StatefulWidget {
  final int progress;
  final int journeyDay;
  const RiseMascot({super.key, required this.progress, required this.journeyDay});
  @override
  State<RiseMascot> createState() => _RiseMascotState();
}

class _RiseMascotState extends State<RiseMascot> with TickerProviderStateMixin {
  int cheer = 0;
  late final AnimationController floatMotion = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100))..repeat(reverse: true);
  late final AnimationController celebrate = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..value = 1;
  @override
  void didUpdateWidget(covariant RiseMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress >= 100 && oldWidget.progress < 100) celebrate.forward(from: 0);
    if (widget.progress > oldWidget.progress && widget.progress < 100) floatMotion.forward(from: 0);
    if (widget.journeyDay != oldWidget.journeyDay && widget.journeyDay % 30 == 0) celebrate.forward(from: 0);
  }
  @override
  void dispose() { floatMotion.dispose(); celebrate.dispose(); super.dispose(); }

  String get message {
    if (widget.progress >= 100) return 'You did it! Today’s promises kept. I’m so proud of you! 🎉';
    if (widget.progress >= 75) return 'Look at you—almost there! One last little step. 🌟';
    if (widget.progress >= 40) return 'You’re building momentum. Keep that beautiful streak going! 💪';
    if (widget.progress > 0) return 'A great start! Every small promise to yourself matters.';
    if (widget.journeyDay == 1) return 'Day one! A fresh start, and I’m right here with you. 🌱';
    if (widget.journeyDay % 30 == 0) return 'Another milestone on your journey! Look how far you’ve come. 🏔️';
    return const ['Ready to rise? Let’s make today count! ✨','Small steps become amazing changes. Shall we begin? 🌈','No pressure, no perfection—just one kind step for yourself.'][cheer % 3];
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: Listenable.merge([floatMotion, celebrate]), builder: (context, child) {
    final bob = sin(floatMotion.value * pi) * 5;
    return Container(
      height: 198, margin: const EdgeInsets.only(bottom: 14), clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE8D5), Color(0xFFFFC49B), Color(0xFFF2A07D)]), border: Border.all(color: const Color(0xFFF5D8C8)), boxShadow: [BoxShadow(color: const Color(0xFFB67A63).withOpacity(.13), blurRadius: 19, offset: const Offset(0, 7))]),
      child: Stack(children: [
        Positioned(left: -20,bottom:-35,child:Container(width:190,height:110,decoration:BoxDecoration(color:const Color(0xFFDAA16E).withOpacity(.22),borderRadius:BorderRadius.circular(100)))),
        Positioned(right:-20,bottom:-40,child:Container(width:200,height:120,decoration:BoxDecoration(color:const Color(0xFFB78A69).withOpacity(.2),borderRadius:BorderRadius.circular(100)))),
        Positioned(left: 2,bottom: 4,child: Transform.translate(offset:Offset(0,-bob),child:ScaleTransition(scale:celebrate, child: SizedBox(width:158,height:180,child:CustomPaint(painter:RiseHikerPainter(variant: cheer % 3)))))),
        Positioned(left: 137,top: 17,right: 12,child:GestureDetector(onTap:(){ setState(()=>cheer++); celebrate.forward(from:0); },child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),decoration:BoxDecoration(color:const Color(0xFFFFF9EF),borderRadius:const BorderRadius.only(topLeft:Radius.circular(20),topRight:Radius.circular(20),bottomLeft:Radius.circular(20),bottomRight:Radius.circular(5)),boxShadow:[BoxShadow(color:const Color(0xFF8B5D48).withOpacity(.12),blurRadius:10,offset:const Offset(0,3))]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('RISE BUDDY',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,color:Color(0xFFB94B43),letterSpacing:.8)),
          const SizedBox(height:6),
          AnimatedSwitcher(duration:const Duration(milliseconds:380),transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:SlideTransition(position:Tween<Offset>(begin:const Offset(0,.12),end:Offset.zero).animate(animation),child:child)),child:Text(message,key:ValueKey(message),style:const TextStyle(fontSize:13,height:1.22,fontWeight:FontWeight.w800,color:Color(0xFF352A42)))),
          const SizedBox(height:5),const Text('Tap my bubble for a cheer ✨',style:TextStyle(fontSize:9,color:Color(0xFF8B6D5D)))
        ])))),
        if(widget.progress>=100) ...List.generate(10,(i)=>Positioned(left:15.0+i*13,top:8+(i%3)*10,child:FadeTransition(opacity:celebrate,child:Text(['✦','✨','•'][i%3],style:TextStyle(color:[Color(0xFFE85B5B),Color(0xFFFFD66B),Color(0xFF6B9D80)][i%3],fontSize:12+(i%3)*3))))),
      ]),
    );
  });
}

class RiseHikerPainter extends CustomPainter {
  final int variant;
  const RiseHikerPainter({this.variant = 0});
  @override
  void paint(Canvas canvas, Size size) {
    final p=Paint()..style=PaintingStyle.fill;
    // Warm-skinned cheerful hiking boy with cap, backpack, trail clothes and friendly facial features.
    final backpack = variant == 1 ? const Color(0xFFD97745) : variant == 2 ? const Color(0xFF4F8C91) : const Color(0xFFCB7049);
    final outfit = variant == 1 ? const Color(0xFFDA8A4C) : variant == 2 ? const Color(0xFF3B8290) : const Color(0xFF354A62);
    p.color=backpack;canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width*.22,size.height*.40,size.width*.27,size.height*.37),const Radius.circular(20)),p);
    p.color=outfit;canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width*.35,size.height*.43,size.width*.32,size.height*.33),const Radius.circular(20)),p);
    p.color=const Color(0xFFFFD0A0);
    if (variant == 2) { canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width*.37,size.height*.15,size.width*.30,size.height*.24),const Radius.circular(15)),Paint()..color=const Color(0xFFB7DCE0)); p.color=const Color(0xFF3B8290); canvas.drawLine(Offset(size.width*.52,size.height*.15),Offset(size.width*.52,size.height*.08),p); canvas.drawCircle(Offset(size.width*.52,size.height*.07),size.width*.025,Paint()..color=coral); }
    else { canvas.drawCircle(Offset(size.width*.52,size.height*.27),size.width*.15,p); if (variant == 1) { final ear=Paint()..color=const Color(0xFFD97745); canvas.drawPath(Path()..moveTo(size.width*.39,size.height*.19)..lineTo(size.width*.42,size.height*.06)..lineTo(size.width*.49,size.height*.18)..close(),ear); canvas.drawPath(Path()..moveTo(size.width*.55,size.height*.18)..lineTo(size.width*.63,size.height*.06)..lineTo(size.width*.65,size.height*.20)..close(),ear); } else { p.color=const Color(0xFF293B52);canvas.drawArc(Rect.fromCircle(center:Offset(size.width*.52,size.height*.20),radius:size.width*.15),pi,pi,true,p);canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width*.37,size.height*.18,size.width*.32,size.height*.05),const Radius.circular(8)),p); } }
    p.color=const Color(0xFF352A42);canvas.drawCircle(Offset(size.width*.47,size.height*.27),size.width*.018,p);canvas.drawCircle(Offset(size.width*.57,size.height*.27),size.width*.018,p);
    p.color=const Color(0xFFB94B43);p.strokeWidth=2.5;p.strokeCap=StrokeCap.round;canvas.drawArc(Rect.fromLTWH(size.width*.46,size.height*.29,size.width*.12,size.height*.07),0,pi,false,p);
    p.color=const Color(0xFFFFD0A0);p.strokeWidth=11;canvas.drawLine(Offset(size.width*.36,size.height*.52),Offset(size.width*.21,size.height*.66),p);canvas.drawLine(Offset(size.width*.64,size.height*.52),Offset(size.width*.77,size.height*.62),p);
    p.color=const Color(0xFF3C536B);p.strokeWidth=15;canvas.drawLine(Offset(size.width*.43,size.height*.72),Offset(size.width*.36,size.height*.91),p);canvas.drawLine(Offset(size.width*.59,size.height*.72),Offset(size.width*.68,size.height*.89),p);
    p.color=const Color(0xFF293B52);p.strokeWidth=12;canvas.drawLine(Offset(size.width*.32,size.height*.92),Offset(size.width*.43,size.height*.92),p);canvas.drawLine(Offset(size.width*.65,size.height*.90),Offset(size.width*.77,size.height*.90),p);
    p.color=const Color(0xFF6D9A69);canvas.drawCircle(Offset(size.width*.79,size.height*.15),size.width*.035,p);
  }
  @override
  bool shouldRepaint(covariant RiseHikerPainter oldDelegate) => oldDelegate.variant != variant;
}

class RiseHome extends StatefulWidget {
  const RiseHome({super.key});
  @override
  State<RiseHome> createState() => _RiseHomeState();
}

class _RiseHomeState extends State<RiseHome> {
  int tab = 0;
  int mood = 2;
  bool loaded = false;
  late SharedPreferences prefs;
  DateTime journeyStart = DateTime.now();
  String userName = '';
  final journal = TextEditingController();
  final goals = ['Health & Fitness', 'Career & Growth', 'Finance & Business', 'Family & Happiness', 'Inner Growth & Peace'];
  List<bool> goalChecks = List<bool>.filled(5, false);
  List<String> habits = [
    'Morning routine (meditation / prayer)',
    'Workout / walk (20–30 min)',
    'Healthy meals (on plan)',
    'Learning (read / listen – 15 min)',
    'Journal & gratitude (5 min)',
  ];
  List<bool> done = List<bool>.filled(5, false);
  List<String> habitIds = <String>[];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    prefs = await SharedPreferences.getInstance();
    habits = prefs.getStringList('riseon_habits') ?? habits;
    habitIds = prefs.getStringList('riseon_habit_ids') ?? <String>[];
    if (habitIds.length != habits.length || habitIds.toSet().length != habitIds.length) {
      habitIds = List<String>.generate(habits.length, (i) => legacyHabitId(i, habits[i]));
      await prefs.setStringList('riseon_habit_ids', habitIds);
    }
    userName = prefs.getString('riseon_user_name')?.trim() ?? '';
    final storedStart = prefs.getString('riseon_journey_start');
    if (storedStart != null) {
      final parsedStart = DateTime.tryParse(storedStart);
      // Normalize date-only persisted values to local calendar midnight.
      // DateTime.parse('YYYY-MM-DD') creates UTC, which can shift day counts
      // when compared with local dates and cause Journey milestone drift.
      journeyStart = parsedStart == null
          ? DateTime.now()
          : DateTime(parsedStart.year, parsedStart.month, parsedStart.day);
    }
    else { journeyStart = DateTime.now(); await prefs.setString('riseon_journey_start', dateKey(journeyStart)); }
    final saved = prefs.getStringList('riseon_done_${dateKey()}');
    final savedByIdRaw = prefs.getString('riseon_done_by_id_${dateKey()}');
    Map<String, bool> savedById = <String, bool>{};
    if (savedByIdRaw != null) {
      try {
        final decoded = jsonDecode(savedByIdRaw);
        if (decoded is Map) savedById = decoded.map((k, v) => MapEntry(k.toString(), v == true));
      } catch (_) { savedById = <String, bool>{}; }
    } else if (saved != null) {
      final historicalIds = prefs.getStringList('riseon_habit_ids_${dateKey()}');
      if (historicalIds != null && historicalIds.length == saved.length) {
        for (var i = 0; i < saved.length; i++) { savedById[historicalIds[i]] = saved[i] == '1'; }
        await prefs.setString('riseon_done_by_id_${dateKey()}', jsonEncode(savedById));
      }
    }
    final savedGoals = prefs.getStringList('riseon_goal_checks');
    if (!mounted) return;
    setState(() {
      done = List<bool>.generate(habits.length, (i) => savedById[habitIds[i]] ?? (saved != null && i < saved.length && saved[i] == '1'));
      goalChecks = List<bool>.generate(goals.length, (i) => savedGoals != null && i < savedGoals.length && savedGoals[i] == '1');
      journal.text = prefs.getString('riseon_note_${dateKey()}') ?? '';
      mood = prefs.getInt('riseon_mood_${dateKey()}') ?? 2;
      loaded = true;
    });
  }

  // Read historical completion in the exact habit order captured on that date.
  // Stable IDs are authoritative; legacy positional logs remain a fallback.
  List<String>? completionValuesForDay(DateTime day) {
    final key = dateKey(day);
    final raw = prefs.getString('riseon_done_by_id_$key');
    final ids = prefs.getStringList('riseon_habit_ids_$key');
    if (raw != null && ids != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return ids.map((id) => decoded[id] == true ? '1' : '0').toList();
        }
      } catch (_) {
        // Fall through to the legacy snapshot rather than losing visibility.
      }
    }
    return prefs.getStringList('riseon_done_$key');
  }

  Future<void> editUserName() async {
    final controller = TextEditingController(text: userName);
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Personalize RISEON'),
      content: TextField(controller: controller, autofocus: true, maxLength: 32, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'What should RISEON call you?', hintText: 'Your first name or nickname')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save'))],
    ));
    // The dialog route may still rebuild its TextField during the exit
    // transition after showDialog completes. Do not dispose its controller
    // from this caller while the route animation is active.
    if (value == null) return;
    userName = value;
    await prefs.setString('riseon_user_name', userName);
    if (mounted) setState(() {});
  }

  Future<void> chooseJourneyStart() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: journeyStart.isAfter(today) ? today : journeyStart,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
      helpText: 'Choose your RISEON journey start date',
      confirmText: 'Set start date',
    );
    if (picked == null) return;
    final normalized = DateTime(picked.year, picked.month, picked.day);
    if (normalized == DateTime(journeyStart.year, journeyStart.month, journeyStart.day)) return;
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Update journey start?'),
      content: Text('Your journey day and phase dates will be recalculated from ${journeyDateLabel(normalized)}. Existing habit check-ins, reflections and measurements keep their original dates and are not moved or deleted.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep current date')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Update journey'))],
    ));
    if (confirm != true) return;
    await prefs.setString('riseon_journey_start', dateKey(normalized));
    if (mounted) setState(() => journeyStart = normalized);
  }

  Future<void> saveHabit(int index, bool value) async {
    setState(() => done[index] = value);
    await prefs.setStringList('riseon_done_${dateKey()}', done.map((v) => v ? '1' : '0').toList());
    await prefs.setString('riseon_done_by_id_${dateKey()}', jsonEncode({for (var i = 0; i < habitIds.length; i++) habitIds[i]: done[i]}));
    await prefs.setInt('riseon_habit_count_${dateKey()}', habits.length);
    await prefs.setStringList('riseon_habit_names_${dateKey()}', List<String>.from(habits));
    await prefs.setStringList('riseon_habit_ids_${dateKey()}', List<String>.from(habitIds));
  }

  Future<void> editHabit(int index) async {
    final controller = TextEditingController(text: habits[index]);
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Edit habit'),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Habit name')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save'))],
    ));
    if (value == null || value.isEmpty) { controller.dispose(); return; }
    setState(() => habits[index] = value);
    await prefs.setStringList('riseon_habits', habits);
    await prefs.setStringList('riseon_habit_ids', habitIds);
    controller.dispose();
  }

  Future<void> removeHabit(int index) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Remove this habit?'),
      content: const Text('This removes it from your active routine. Past daily logs are kept.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove'))],
    ));
    if (confirm != true) return;
    setState(() { habits.removeAt(index); habitIds.removeAt(index); done.removeAt(index); });
    await prefs.setStringList('riseon_habits', habits);
    await prefs.setStringList('riseon_habit_ids', habitIds);
    // Date-keyed snapshots are immutable: removing an active habit must not
    // rewrite the historical denominator, names, or completion for today.
  }

  Future<void> reorderHabit(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= habits.length || newIndex < 0 || newIndex >= habits.length) return;
    setState(() {
      final name = habits.removeAt(oldIndex);
      final id = habitIds.removeAt(oldIndex);
      final completed = done.removeAt(oldIndex);
      habits.insert(newIndex, name);
      habitIds.insert(newIndex, id);
      done.insert(newIndex, completed);
    });
    await prefs.setStringList('riseon_habits', habits);
    await prefs.setStringList('riseon_habit_ids', habitIds);
  }

  Future<void> exportBackup() async {
    final payload = <String, dynamic>{
      'app': 'RISEON',
      'exportedAt': DateTime.now().toIso8601String(),
      'habits': habits,
      'habitIds': habitIds,
      'journeyStart': dateKey(journeyStart),
      'userName': userName,
      'reminderEnabled': prefs.getBool('riseon_reminder_enabled') ?? false,
      'reminderMinutes': prefs.getInt('riseon_reminder_minutes') ?? 1200,
      'resetActionToday': prefs.getString('riseon_reset_action_${dateKey()}') ?? '',
      'goals': goals,
      'goalChecks': goalChecks.map((v) => v ? 1 : 0).toList(),
      'todayDone': done.map((v) => v ? 1 : 0).toList(),
      'todayMood': mood,
      'todayJournal': journal.text,
      'weightLog': prefs.getStringList('riseon_weight_log') ?? <String>[],
      'dailyHistory': {for (final key in prefs.getKeys().where((k) => k.startsWith('riseon_done_') || k.startsWith('riseon_done_by_id_') || k.startsWith('riseon_habit_count_') || k.startsWith('riseon_habit_names_') || k.startsWith('riseon_habit_ids_') || k.startsWith('riseon_mood_') || k.startsWith('riseon_note_'))) key: prefs.get(key)},
      'goalDetails': List.generate(goals.length, (i) => {
        'why': prefs.getString('riseon_goal_why_$i') ?? '',
        'target': prefs.getString('riseon_goal_target_$i') ?? '',
        'action': prefs.getString('riseon_goal_action_$i') ?? '',
        'horizon': prefs.getString('riseon_goal_horizon_$i') ?? '',
        'milestoneDone': prefs.getBool('riseon_goal_milestone_done_$i') ?? false,
      }),
    };
    final jsonText = JsonEncoder.withIndent('  ').convert(payload);
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Your RISEON backup'),
      content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: SelectableText(jsonText))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')), FilledButton.icon(onPressed: () async { await Clipboard.setData(ClipboardData(text: jsonText)); if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Backup JSON copied to clipboard.'))); }, icon: const Icon(Icons.copy_rounded), label: const Text('Copy backup'))],
    ));
  }

  Future<void> importBackup() async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Restore RISEON backup'),
      content: SizedBox(width: double.maxFinite, child: TextField(controller: controller, maxLines: 12, decoration: const InputDecoration(hintText: 'Paste the full backup JSON here', border: OutlineInputBorder()))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Restore'))],
    ));
    if (raw == null || raw.isEmpty) { controller.dispose(); return; }
    Map<String, Object>? beforeRestore;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['app'] != 'RISEON' || decoded['habits'] is! List) {
        throw const FormatException('Not a RISEON backup');
      }
      final data = decoded;
      // Validate the complete backup before touching local preferences, so a malformed
      // or partial JSON cannot leave the user's current data half-restored.
      final rawHabits = data['habits'] as List;
      if (rawHabits.isEmpty || rawHabits.any((v) => v is! String || v.trim().isEmpty) || rawHabits.length > 100) {
        throw const FormatException('Invalid habits list');
      }
      final validatedHabitNames = rawHabits.map((e) => (e as String).trim()).toList();
      final validatedHabitIds = restoredHabitIds(data['habitIds'], validatedHabitNames);
      if (data['journeyStart'] != null) {
        final rawDate = data['journeyStart'];
        final parsedDate = rawDate is String ? DateTime.tryParse(rawDate) : null;
        final today = DateTime.now();
        if (parsedDate == null || rawDate != dateKey(parsedDate) || parsedDate.isAfter(DateTime(today.year, today.month, today.day))) {
          throw const FormatException('Invalid or future journey start date');
        }
      }
      if (data['userName'] != null && (data['userName'] is! String || (data['userName'] as String).length > 32)) throw const FormatException('Invalid profile name');
      if (data['reminderEnabled'] != null && data['reminderEnabled'] is! bool) throw const FormatException('Invalid reminder preference');
      if (data['reminderMinutes'] != null && (data['reminderMinutes'] is! int || data['reminderMinutes'] < 0 || data['reminderMinutes'] >= 1440)) throw const FormatException('Invalid reminder time');
      if (data['resetActionToday'] != null && data['resetActionToday'] is! String) throw const FormatException('Invalid reset action');
      if (data['goalChecks'] != null &&
          (data['goalChecks'] is! List || (data['goalChecks'] as List).length != goals.length ||
           (data['goalChecks'] as List).any((v) => v != 0 && v != 1 && v != false && v != true))) {
        throw const FormatException('Invalid life area selections');
      }
      if (data['weightLog'] != null &&
          (data['weightLog'] is! List || (data['weightLog'] as List).any((v) => v is! String || v.split('|').length != 2 || DateTime.tryParse(v.split('|')[0]) == null || double.tryParse(v.split('|')[1]) == null || double.tryParse(v.split('|')[1])! < 20 || double.tryParse(v.split('|')[1])! > 400))) {
        throw const FormatException('Invalid weight history');
      }
      final historyToValidate = data['dailyHistory'];
      if (historyToValidate != null && historyToValidate is! Map) throw const FormatException('Invalid daily history');
      if (historyToValidate is Map) {
        validateHabitHistoryIdentity(historyToValidate);
        for (final entry in historyToValidate.entries) {
          final key = entry.key.toString(), value = entry.value;
          final datePart = key.startsWith('riseon_done_') ? key.substring('riseon_done_'.length)
              : key.startsWith('riseon_habit_count_') ? key.substring('riseon_habit_count_'.length)
              : key.startsWith('riseon_habit_names_') ? key.substring('riseon_habit_names_'.length)
              : key.startsWith('riseon_habit_ids_') ? key.substring('riseon_habit_ids_'.length)
              : key.startsWith('riseon_done_by_id_') ? key.substring('riseon_done_by_id_'.length)
              : key.startsWith('riseon_mood_') ? key.substring('riseon_mood_'.length)
              : key.startsWith('riseon_note_') ? key.substring('riseon_note_'.length) : '';
          if (datePart.isEmpty || DateTime.tryParse(datePart) == null) throw const FormatException('Invalid history date');
          if (key.startsWith('riseon_done_')) {
            if (value is! List || value.any((v) => v != '0' && v != '1')) throw const FormatException('Invalid habit log');
          } else if (key.startsWith('riseon_habit_names_') || key.startsWith('riseon_habit_ids_')) {
            if (value is! List || value.any((v) => v is! String || v.trim().isEmpty) || value.length > 100) throw const FormatException('Invalid habit name history');
          } else if (key.startsWith('riseon_done_by_id_')) {
            if (value is! Map || value.entries.any((e) => e.key is! String || e.key.toString().isEmpty || e.value is! bool)) throw const FormatException('Invalid ID-based habit log');
          } else if (key.startsWith('riseon_habit_count_') || key.startsWith('riseon_mood_')) {
            if (value is! int || value < 0 || (key.startsWith('riseon_mood_') && value > 4)) throw const FormatException('Invalid daily metric');
          } else if (key.startsWith('riseon_note_')) {
            if (value is! String) throw const FormatException('Invalid daily reflection');
          } else {
            throw const FormatException('Unexpected history key');
          }
          final suffix = key.substring(key.lastIndexOf('_') + 1);
          if (!key.startsWith('riseon_habit_count_') && int.tryParse(suffix) == null) {
            throw const FormatException('Invalid history date key');
          }
        }
      }
      final detailsToValidate = data['goalDetails'];
      if (detailsToValidate != null && (detailsToValidate is! List || detailsToValidate.length > goals.length ||
          detailsToValidate.any((v) => v is! Map ||
              ['why', 'target', 'action', 'horizon'].any((k) => v[k] != null && v[k] is! String) ||
              (v['milestoneDone'] != null && v['milestoneDone'] is! bool)))) {
        throw const FormatException('Invalid goal details');
      }
      final restoreConfirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Replace current RISEON data?'),
        content: const Text('Restore replaces your current habits, life-area intentions, weight log and saved daily history with the backup. This cannot be undone unless you have a separate backup. Please copy your current backup first.'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace & restore'))],
      ));
      if (restoreConfirmed != true) { controller.dispose(); return; }
      final restoredHabits = validatedHabitNames;
      beforeRestore = <String, Object>{for (final key in prefs.getKeys()) key: prefs.get(key)!};
      // A validated restore replaces the complete RISEON data set, not just
      // the keys present in the backup; remove stale local records first.
      final oldKeys = prefs.getKeys().where((k) => k.startsWith('riseon_done_') || k.startsWith('riseon_done_by_id_') || k.startsWith('riseon_habit_count_') || k.startsWith('riseon_habit_names_') || k.startsWith('riseon_habit_ids_') || k.startsWith('riseon_mood_') || k.startsWith('riseon_note_') || k.startsWith('riseon_goal_why_') || k.startsWith('riseon_goal_target_') || k.startsWith('riseon_goal_action_') || k.startsWith('riseon_goal_horizon_') || k.startsWith('riseon_goal_milestone_done_') || k == 'riseon_weight_log' || k == 'riseon_goal_checks' || k == 'riseon_habits' || k == 'riseon_habit_ids' || k == 'riseon_journey_start' || k == 'riseon_user_name' || k == 'riseon_reminder_enabled' || k == 'riseon_reminder_minutes' || k == 'riseon_reset_action_${dateKey()}').toList();
      for (final key in oldKeys) { await prefs.remove(key); }
      await prefs.setStringList('riseon_habits', restoredHabits);
      await prefs.setStringList('riseon_habit_ids', validatedHabitIds);
      if (data['journeyStart'] is String) await prefs.setString('riseon_journey_start', data['journeyStart']);
      if (data['userName'] is String && (data['userName'] as String).trim().isNotEmpty) await prefs.setString('riseon_user_name', (data['userName'] as String).trim());
      if (data['reminderEnabled'] is bool) await prefs.setBool('riseon_reminder_enabled', data['reminderEnabled'] as bool);
      if (data['reminderMinutes'] is int) await prefs.setInt('riseon_reminder_minutes', data['reminderMinutes'] as int);
      if (data['resetActionToday'] is String && (data['resetActionToday'] as String).isNotEmpty) await prefs.setString('riseon_reset_action_${dateKey()}', data['resetActionToday'] as String);
      if (data['goalChecks'] is List) await prefs.setStringList('riseon_goal_checks', (data['goalChecks'] as List).map((v) => v == 1 || v == true ? '1' : '0').toList());
      if (data['weightLog'] is List) await prefs.setStringList('riseon_weight_log', (data['weightLog'] as List).map((v) => v.toString()).toList());
      final history = data['dailyHistory'];
      if (history is Map) {
        for (final entry in history.entries) {
          final key = entry.key.toString(), value = entry.value;
          if (value is List && (key.startsWith('riseon_done_') || key.startsWith('riseon_habit_names_') || key.startsWith('riseon_habit_ids_'))) await prefs.setStringList(key, value.map((v) => v.toString()).toList());
          else if (value is Map && key.startsWith('riseon_done_by_id_')) await prefs.setString(key, jsonEncode(value));
          else if (value is int && (key.startsWith('riseon_habit_count_') || key.startsWith('riseon_mood_'))) await prefs.setInt(key, value);
          else if (value is String && key.startsWith('riseon_note_')) await prefs.setString(key, value);
        }
      }
      final details = data['goalDetails'];
      if (details is List) {
        for (var i = 0; i < details.length && i < goals.length; i++) {
          if (details[i] is Map) {
            final item = details[i] as Map;
            await prefs.setString('riseon_goal_why_$i', (item['why'] ?? '').toString());
            await prefs.setString('riseon_goal_target_$i', (item['target'] ?? '').toString());
            await prefs.setString('riseon_goal_action_$i', (item['action'] ?? '').toString());
            if (item['horizon'] is String) await prefs.setString('riseon_goal_horizon_$i', item['horizon'] as String);
            if (item['milestoneDone'] is bool) await prefs.setBool('riseon_goal_milestone_done_$i', item['milestoneDone'] as bool);
          }
        }
      }
      await loadData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup restored. Your saved journey is back.')));
    } catch (_) {
      // Validation failures happen before any mutation and must never clear
      // existing user data. Roll back only after a recovery snapshot exists.
      if (beforeRestore != null) {
        try {
          for (final key in prefs.getKeys().where((k) => k.startsWith('riseon_done_') || k.startsWith('riseon_done_by_id_') || k.startsWith('riseon_habit_count_') || k.startsWith('riseon_habit_names_') || k.startsWith('riseon_habit_ids_') || k.startsWith('riseon_mood_') || k.startsWith('riseon_note_') || k.startsWith('riseon_goal_') || k == 'riseon_weight_log' || k == 'riseon_goal_checks' || k == 'riseon_habits' || k == 'riseon_journey_start' || k == 'riseon_user_name' || k == 'riseon_reminder_enabled' || k == 'riseon_reminder_minutes' || k == 'riseon_reset_action_${dateKey()}').toList()) { await prefs.remove(key); }
          for (final entry in beforeRestore.entries) {
            final value = entry.value;
            if (value is String) await prefs.setString(entry.key, value);
            else if (value is int) await prefs.setInt(entry.key, value);
            else if (value is double) await prefs.setDouble(entry.key, value);
            else if (value is bool) await prefs.setBool(entry.key, value);
            else if (value is List<String>) await prefs.setStringList(entry.key, value);
          }
          await loadData();
        } catch (rollbackError) { debugPrint('RISEON restore rollback failed: $rollbackError'); }
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restore failed. Your existing data was not changed if validation failed; please verify your data and keep a backup.')));
    }
    controller.dispose();
  }

  Future<void> addHabit() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a habit'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. 20-minute walk')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (value == null || value.isEmpty) return;
    setState(() {
      habits.add(value);
      habitIds.add('habit_${DateTime.now().microsecondsSinceEpoch}');
      done.add(false);
    });
    await prefs.setStringList('riseon_habits', habits);
    await prefs.setStringList('riseon_habit_ids', habitIds);
  }

  Widget appHeader(String title, String subtitle, {bool gradient = false}) {
    return Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 18), padding: const EdgeInsets.fromLTRB(2, 5, 2, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE95A58), Color(0xFFFF947A)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: coral.withOpacity(.22), blurRadius: 12, offset: const Offset(0, 5))]), child: const Icon(Icons.wb_twilight_rounded, color: Colors.white, size: 25)),
          const SizedBox(width: 11), const Text('RISEON', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -.5, color: ink)), const Spacer(),
          IconButton(onPressed: () => setState(() => tab = 4), icon: const Icon(Icons.notifications_none_rounded, color: ink)),
          Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFEDE4E4))), child: IconButton(padding: EdgeInsets.zero, onPressed: () => setState(() => tab = 4), icon: const Icon(Icons.person_outline_rounded, color: ink, size: 21))),
        ]),
        const SizedBox(height: 19), Text(title, style: const TextStyle(fontSize: 29, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.7, color: ink)),
        const SizedBox(height: 6), Text(subtitle, style: TextStyle(fontSize: 15, color: ink.withOpacity(.72))),
      ]),
    );
  }

  Widget appCard(Widget child, {Color color = Colors.white}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF0E7E7), width: .8),
          boxShadow: [BoxShadow(color: const Color(0xFF59444A).withOpacity(.045), blurRadius: 16, offset: const Offset(0, 5))],
        ),
        child: Material(color: Colors.transparent, child: child),
      );

  Widget progressCard() {
    final count = done.where((v) => v).length;
    final progress = habits.isEmpty ? 0.0 : count / habits.length;
    return appCard(Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TODAY’S PROGRESS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: ink, letterSpacing: .35)),
        const SizedBox(height: 7),
        Text('$count of ${habits.length} habits complete', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: ink, letterSpacing: -.35)),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: LinearProgressIndicator(value: progress, minHeight: 10, color: const Color(0xFF159C7D), backgroundColor: const Color(0xFFE9DDE0))),
      ])),
      const SizedBox(width: 16),
      SizedBox(width: 76, height: 76, child: Stack(alignment: Alignment.center, children: [
        CircularProgressIndicator(value: progress, strokeWidth: 9, color: const Color(0xFF159C7D), backgroundColor: const Color(0xFFE9DDE0)),
        Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ink)),
      ])),
    ]));
  }

  Widget habitTile(int index) {
    const icons = [Icons.self_improvement, Icons.directions_walk, Icons.restaurant, Icons.menu_book, Icons.edit_note];
    const colors = [Color(0xFF8D65CF), teal, Color(0xFFFFA044), Color(0xFF3299DB), coral];
    return AnimatedContainer(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic, width: double.infinity, margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), decoration: BoxDecoration(color: done[index] ? const Color(0xFFE5F6EF) : Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: done[index] ? teal.withOpacity(.3) : const Color(0xFFF0E7E7)), boxShadow: [BoxShadow(color: const Color(0xFF59444A).withOpacity(.035), blurRadius: 12, offset: const Offset(0, 4))]), child: Row(children: [
      AnimatedContainer(duration: const Duration(milliseconds: 300), width: 42, height: 42, decoration: BoxDecoration(color: colors[index % colors.length].withOpacity(done[index] ? .22 : .12), borderRadius: BorderRadius.circular(15)), child: Icon(icons[index % icons.length], color: colors[index % colors.length])),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(habits[index], style: TextStyle(fontWeight: FontWeight.w800, color: ink, decoration: TextDecoration.none, fontSize: 14, height: 1.15)),
        const SizedBox(height: 3),
        AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Text(done[index] ? '✓ Completed today — well done!' : 'Tap to check in', key: ValueKey(done[index]), style: TextStyle(fontSize: 12, color: done[index] ? teal : ink.withOpacity(.55), fontWeight: done[index] ? FontWeight.w700 : FontWeight.normal))),
      ])),
      Checkbox(value: done[index], activeColor: teal, onChanged: (v) => saveHabit(index, v ?? false)),
      PopupMenuButton<String>(onSelected: (choice) { if (choice == 'edit') editHabit(index); if (choice == 'remove') removeHabit(index); if (choice == 'up' && index > 0) reorderHabit(index, index - 1); if (choice == 'down' && index < habits.length - 1) reorderHabit(index, index + 1); }, itemBuilder: (ctx) => [if (index > 0) const PopupMenuItem(value: 'up', child: Text('Move up')), if (index < habits.length - 1) const PopupMenuItem(value: 'down', child: Text('Move down')), const PopupMenuItem(value: 'edit', child: Text('Edit habit')), const PopupMenuItem(value: 'remove', child: Text('Remove habit'))]),
    ]));
  }

  int get journeyDay => DateTime.now().difference(DateTime(journeyStart.year, journeyStart.month, journeyStart.day)).inDays + 1;
  String journeyDateLabel(DateTime date) => '${_monthShort(date.month)} ${date.day}, ${date.year}';
  String _monthShort(int month) => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];
  String get journeyPhase => journeyDay <= 90 ? 'RESET' : journeyDay <= 365 ? 'GROWTH & MASTERY' : 'LIFE TRANSFORMATION';
  int get phaseDay => journeyDay <= 90 ? journeyDay : journeyDay <= 365 ? journeyDay - 90 : journeyDay - 365;
  int get phaseLength => journeyDay <= 90 ? 90 : journeyDay <= 365 ? 275 : 730;

  Future<void> quickReset() async {
    final nextAction = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(children: [Icon(Icons.spa_rounded, color: Color(0xFF6574CD)), SizedBox(width: 8), Text('A gentle reset')]),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pause for a moment. Relax your shoulders. Breathe in slowly for 4 counts, and breathe out for 6. Repeat three times.'),
          const SizedBox(height: 16),
          const Text('You do not have to solve everything right now.', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(controller: nextAction, decoration: const InputDecoration(labelText: 'One tiny next step', hintText: 'Something I can do in 2 minutes')),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')), FilledButton(onPressed: () async {
          if (nextAction.text.trim().isNotEmpty) {
            await prefs.setString('riseon_reset_action_${dateKey()}', nextAction.text.trim());
          }
          if (mounted) setState(() {});
          Navigator.pop(ctx);
        }, child: const Text('I can do this'))],
      ),
    );
    nextAction.dispose();
  }

  Widget todayPage() {
    final hour = DateTime.now().hour;
    final salutation = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
    final greeting = userName.isEmpty ? '$salutation! ✨' : '$salutation, $userName! ✨';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      appHeader(greeting, 'A new day to move closer to your best self.', gradient: true),
      RiseMascot(progress: habits.isEmpty ? 0 : (done.where((v) => v).length / habits.length * 100).round(), journeyDay: journeyDay),
      progressCard(),
      Row(children: [
        const Text('Today’s Habits', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4, color: ink)),
        const Spacer(),
        TextButton(onPressed: () => setState(() => tab = 1), child: const Text('See all')),
      ]),
      ...List.generate(habits.length, habitTile),
      appCard(Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF6574CD).withOpacity(.12), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.spa_rounded, color: Color(0xFF6574CD))), const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Feeling overwhelmed?', style: TextStyle(fontWeight: FontWeight.w900, color: ink)), SizedBox(height: 3), Text('Take a 60-second reset, then choose one tiny step.', style: TextStyle(fontSize: 12, color: Color(0xFF777D92)))])), FilledButton(onPressed: quickReset, child: const Text('Reset'))])),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('How’s your mood today?', style: TextStyle(fontWeight: FontWeight.w900, color: ink)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: List.generate(5, (i) {
          const faces = ['😄', '🙂', '😐', '😓', '😣'];
          const labels = ['Great', 'Good', 'Okay', 'Tired', 'Stressed'];
          return GestureDetector(
            onTap: () async {
              setState(() => mood = i);
              await prefs.setInt('riseon_mood_${dateKey()}', i);
            },
            child: Column(children: [
              Text(faces[i], style: const TextStyle(fontSize: 25)),
              Text(labels[i], style: TextStyle(fontSize: 11, color: mood == i ? teal : ink)),
            ]),
          );
        })),
      ],), color: const Color(0xFFFFF0EE)),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.edit_note, color: Color(0xFF7865CE)), SizedBox(width: 8), Text('Daily Reflection', style: TextStyle(fontWeight: FontWeight.w900, color: ink))]),
        const SizedBox(height: 8),
        TextField(controller: journal, minLines: 2, maxLines: 4, onChanged: (v) => prefs.setString('riseon_note_${dateKey()}', v), decoration: const InputDecoration(hintText: 'What went well today? What can I do better tomorrow?', border: InputBorder.none)),
      ]), color: const Color(0xFFF0EBFF)),
    ]);
  }

  Widget journeyPage() {
    final titles = ['PHASE 1  ·  RESET  ·  90 DAYS', 'PHASE 2  ·  GROWTH & MASTERY  ·  275 DAYS', 'PHASE 3  ·  LIFE TRANSFORMATION  ·  730 DAYS'];
    final current = journeyDay <= 90 ? 0 : journeyDay <= 365 ? 1 : 2;
    final progressValues = [journeyDay.clamp(0, 90) / 90, ((journeyDay - 90).clamp(0, 275)) / 275, ((journeyDay - 365).clamp(0, 730)) / 730];
    final descriptions = ['Build discipline, establish routines, break unhealthy patterns and create a strong foundation.', 'Turn consistency into measurable growth across health, career, finances, spirituality and lifestyle.', 'Build lasting health, financial growth, career success, emotional stability, relationships and purpose.'];
    const icons = [Icons.flag, Icons.spa, Icons.emoji_events];
    const colors = [teal, Color(0xFFFFA044), coral];
    final cards = <Widget>[];
    for (var i = 0; i < 3; i++) {
      final stageProgress = (progressValues[i] * 100).round();
      cards.add(appCard(Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: colors[i].withOpacity(.13), borderRadius: BorderRadius.circular(16)), child: Icon(icons[i], size: 26, color: colors[i])),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titles[i], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: ink, letterSpacing: -.25)),
          const SizedBox(height: 5),
          Text(descriptions[i], style: TextStyle(fontSize: 12, height: 1.25, color: ink.withOpacity(.72))),
          const SizedBox(height: 11),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progressValues[i].toDouble(), color: colors[i], backgroundColor: const Color(0xFFE8E5E8), minHeight: 8)),
          const SizedBox(height: 8),
          Row(children: [const Icon(Icons.calendar_month_rounded, size: 14, color: Color(0xFF7C8294)), const SizedBox(width: 5), Expanded(child: Text(' ${['Day 1–90', 'Day 91–365', 'Day 366–1,095'][i]}  ·  ${journeyDateLabel(journeyStart.add(Duration(days: [0, 90, 365][i])))} – ${journeyDateLabel(journeyStart.add(Duration(days: [89, 364, 1094][i])))}', style: TextStyle(fontSize: 10, color: ink.withOpacity(.62), fontWeight: FontWeight.w600)))])
        ])),
        const SizedBox(width: 9),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$stageProgress%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 5),
          Icon(i == current ? Icons.arrow_forward_ios_rounded : i < current ? Icons.check_circle_rounded : Icons.lock_outline_rounded, size: 17, color: i == current ? coral : colors[i]),
        ]),
      ])));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        appHeader('Your Journey', '1,095 days. Three phases. A life transformed.'),
        appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.event_available_rounded, color: coral), SizedBox(width: 9), Text('JOURNEY START DATE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: ink, letterSpacing: .6))]),
          const SizedBox(height: 7),
          Text(journeyDateLabel(journeyStart), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 4),
          const Text('Change your start date any time. Habit history stays on its original dates.', style: TextStyle(fontSize: 11, color: Color(0xFF777D92))),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: FilledButton.tonalIcon(onPressed: chooseJourneyStart, icon: const Icon(Icons.edit_calendar_rounded), label: const Text('Choose start date'))),
        ]), color: const Color(0xFFFFF0EE)),
        Container(
          height: 205, margin: const EdgeInsets.only(bottom: 18), clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(27), boxShadow: [BoxShadow(color: const Color(0xFF9A7B78).withOpacity(.16), blurRadius: 18, offset: const Offset(0, 8))], gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE3C8), Color(0xFFFFB77F), Color(0xFF657E9D), Color(0xFF354B68)])),
          child: Stack(children: [
            Positioned(right: 26, top: 22, child: Container(width: 58, height: 58, decoration: BoxDecoration(color: const Color(0xFFFFF0B6).withOpacity(.85), shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFFFFE9A1).withOpacity(.5), blurRadius: 24)]))),
            Positioned(bottom: -12, left: -15, right: -15, height: 100, child: CustomPaint(painter: JourneyMountainPainter())),
            Padding(padding: const EdgeInsets.fromLTRB(22, 22, 115, 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('YOUR NEXT CHAPTER', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
              const SizedBox(height: 9), const Text('Small steps become a life transformed.', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.12, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black26, blurRadius: 8)])),
              const SizedBox(height: 10), const Text('Keep rising. Your future is built today.', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ])),
            Positioned(right: 25, bottom: 20, child: Icon(Icons.hiking_rounded, color: Colors.white, size: 55)),
          ]),
        ),
        appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.auto_awesome_rounded, color: coral), const SizedBox(width: 8), Text('CURRENT CHAPTER  ·  $journeyPhase', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: ink, letterSpacing: .5))]),
          const SizedBox(height: 8), Text('Day $journeyDay of 1,095  ·  Phase day $phaseDay of $phaseLength', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 5), const Text('The 90-day Reset is your launchpad—not the finish line. Keep building through Growth & Mastery and into Life Transformation. Missed days never erase your progress.', style: TextStyle(fontSize: 12, height: 1.35, color: Color(0xFF777D92), fontWeight: FontWeight.w600)),
          const SizedBox(height: 12), ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: (journeyDay.clamp(0, 1095) / 1095).toDouble(), minHeight: 9, backgroundColor: const Color(0xFFE8E2E8), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD79C4C)))),
          const SizedBox(height: 5), Text('${((journeyDay.clamp(0, 1095) / 1095) * 100).toStringAsFixed(1)}% of your 3-year journey', style: const TextStyle(fontSize: 11, color: Color(0xFF777D92), fontWeight: FontWeight.w700)),
        ]), color: const Color(0xFFFFF0EE)),
        ...cards,
        milestoneRoadmapCard(),
        resetCalendarCard(),
      ],
    );
  }

  Widget milestoneRoadmapCard() {
    const milestones = [
      {'day': 30, 'title': 'Consistency takes root', 'detail': 'Notice your triggers, protect your routines and celebrate showing up.'},
      {'day': 60, 'title': 'Build your rhythm', 'detail': 'Strengthen repeatable habits and start seeing early lifestyle shifts.'},
      {'day': 90, 'title': 'Reset complete · Foundation built', 'detail': 'Review your baseline, wins and lessons. Set measurable Growth & Mastery targets.'},
      {'day': 180, 'title': 'Growth becomes measurable', 'detail': 'Track progress in fitness, skills, money habits and personal wellbeing.'},
      {'day': 270, 'title': 'Master your systems', 'detail': 'Make routines resilient to travel, pressure and imperfect weeks.'},
      {'day': 365, 'title': 'One year of growth', 'detail': 'Review outcomes across life areas and design your next-year strategy.'},
      {'day': 540, 'title': 'Transformation compounds', 'detail': 'Build deeper capability, stronger relationships and lasting healthy systems.'},
      {'day': 730, 'title': 'Two-year milestone', 'detail': 'Measure meaningful changes and refine your purpose-led priorities.'},
      {'day': 1095, 'title': 'Life Transformation · 3 years', 'detail': 'Celebrate the long arc: health, career, finances, relationships, peace and purpose.'},
    ];
    return appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.flag_circle_rounded, color: Color(0xFFD79C4C)), SizedBox(width: 9), Expanded(child: Text('THE 3-YEAR MILESTONE MAP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: ink)))]),
      const SizedBox(height: 5),
      Text('A long-term path with meaningful checkpoints—not just a habit streak.', style: TextStyle(fontSize: 11, color: ink.withOpacity(.65))),
      const SizedBox(height: 12),
      ...milestones.map((m) {
        final d = m['day'] as int;
        final reached = journeyDay >= d;
        final previousDay = m == milestones.first ? 0 : milestones[milestones.indexOf(m)-1]['day'] as int;
        final active = !reached && journeyDay > previousDay;
        final nextMilestoneDay = milestones
            .map((item) => item['day'] as int)
            .firstWhere((day) => day > journeyDay, orElse: () => -1);
        final next = !reached && d == nextMilestoneDay;
        final phase = d <= 90 ? 'RESET' : d <= 365 ? 'GROWTH' : 'TRANSFORMATION';
        final status = reached ? 'ACHIEVED' : active ? 'IN PROGRESS' : next ? 'NEXT' : 'UPCOMING';
        final statusColor = reached ? teal : active ? coral : const Color(0xFF9C7338);
        return Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: reached ? const Color(0xFFEAF5EF) : active ? const Color(0xFFFFF0EE) : next ? const Color(0xFFFFF3E3) : const Color(0xFFF6F3F6), borderRadius: BorderRadius.circular(16), border: Border.all(color: reached ? teal.withOpacity(.22) : active ? coral.withOpacity(.28) : next ? const Color(0xFFD79C4C).withOpacity(.3) : const Color(0xFFEDE7EC))),
          child: Row(children: [
            Container(width: 35, height: 35, decoration: BoxDecoration(color: statusColor.withOpacity(.12), borderRadius: BorderRadius.circular(12)), child: Icon(reached ? Icons.check_rounded : active ? Icons.timelapse_rounded : Icons.flag_rounded, color: statusColor, size: 19)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DAY $d  ·  $phase', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: reached ? teal : const Color(0xFF9C7338), letterSpacing: .5)),
              const SizedBox(height: 3),
              Text(m['title'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: ink)),
              const SizedBox(height: 3),
              Text(m['detail'] as String, style: TextStyle(fontSize: 10, height: 1.25, color: ink.withOpacity(.68))),
            ])),
            const SizedBox(width: 5),
            Text(status, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: statusColor)),
          ]),
        );
      }),
    ]));
  }

  Widget resetCalendarCard() {
    final start = DateTime(journeyStart.year, journeyStart.month, journeyStart.day);
    final today = DateTime.now();
    final offset = (start.weekday - DateTime.monday) % 7;
    final dates = List<DateTime>.generate(90, (i) => start.add(Duration(days: i)));
    return appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.calendar_month_rounded, color: coral), SizedBox(width: 9), Expanded(child: Text('90-Day Reset Calendar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ink)))]),
      const SizedBox(height: 5),
      Text('${journeyDateLabel(start)} – ${journeyDateLabel(start.add(const Duration(days: 89)))} · real dates, one day at a time', style: TextStyle(fontSize: 11, color: ink.withOpacity(.65))),
      const SizedBox(height: 14),
      Row(children: const [Expanded(child: Center(child: Text('M', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('T', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('W', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('T', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('F', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('S', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))), Expanded(child: Center(child: Text('S', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C8294))))) ]),
      const SizedBox(height: 8),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: offset + 90, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 5, crossAxisSpacing: 5, childAspectRatio: .88), itemBuilder: (context, index) {
        if (index < offset) return const SizedBox.shrink();
        final day = dates[index - offset];
        final key = dateKey(day);
        final log = prefs.getStringList('riseon_done_$key');
        final completed = log != null && log.any((v) => v == '1');
        final fullyCompleted = log != null && log.isNotEmpty && log.every((v) => v == '1');
        final isToday = dateKey(day) == dateKey(today);
        final future = day.isAfter(DateTime(today.year, today.month, today.day));
        final bg = isToday ? coral : fullyCompleted ? const Color(0xFFD5F0E5) : completed ? const Color(0xFFEAF7F1) : future ? const Color(0xFFF4F1F4) : const Color(0xFFFFF0EE);
        final fg = isToday ? Colors.white : completed ? teal : ink.withOpacity(future ? .35 : .75);
        final mark = fullyCompleted ? '✓' : completed ? '•' : future ? '·' : '○';
        return Container(decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: isToday ? coral : completed ? teal.withOpacity(.22) : const Color(0xFFEDE7EC), width: isToday ? 1.5 : .7)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('${day.day}', style: TextStyle(fontSize: 12, fontWeight: isToday ? FontWeight.w900 : FontWeight.w700, color: fg)), Text(mark, style: TextStyle(fontSize: 9, height: 1.2, fontWeight: FontWeight.w900, color: fg))]));
      }),
      const SizedBox(height: 10),
      const Row(children: [Icon(Icons.circle, size: 9, color: teal), SizedBox(width: 5), Text('At least one habit completed', style: TextStyle(fontSize: 10, color: Color(0xFF777D92))), SizedBox(width: 12), Icon(Icons.circle, size: 9, color: coral), SizedBox(width: 5), Text('Today', style: TextStyle(fontSize: 10, color: Color(0xFF777D92)))]),
    ]));
  }

  Widget _rangeMetric(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: Column(children: [
      Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 9, letterSpacing: .5, fontWeight: FontWeight.w900, color: ink.withOpacity(.55))),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: color)),
    ]),
  );

  Future<void> showHistoryDay(DateTime day) async {
    final key = dateKey(day);
    final values = completionValuesForDay(day);
    if (values == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No check-in was saved for this day.')));
      return;
    }
    final count = prefs.getInt('riseon_habit_count_$key') ?? values.length;
    final savedHabitNames = prefs.getStringList('riseon_habit_names_$key');
    final completed = values.where((v) => v == '1').length;
    final savedMood = prefs.getInt('riseon_mood_$key');
    final savedNote = prefs.getString('riseon_note_$key') ?? '';
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Your day · ${journeyDateLabel(day)}'),
      content: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('$completed of $count habits completed', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        const SizedBox(height: 12),
        ...List.generate(min(count, values.length), (i) => ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(values[i] == '1' ? Icons.check_circle : Icons.radio_button_unchecked, color: values[i] == '1' ? teal : ink.withOpacity(.3)), title: Text(savedHabitNames != null && i < savedHabitNames.length ? savedHabitNames[i] : i < habits.length ? habits[i] : 'Habit ${i + 1}'))),
        if (savedMood != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Mood: ${['Great 😄','Good 🙂','Okay 😐','Tired 😓','Stressed 😣'][savedMood.clamp(0,4)]}', style: const TextStyle(fontWeight: FontWeight.w700))),
        if (savedNote.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Reflection\n$savedNote')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ));
  }



  Future<void> configureReminder() async {
    final currentMinutes = prefs.getInt('riseon_reminder_minutes') ?? (20 * 60);
    final initial = TimeOfDay(hour: currentMinutes ~/ 60, minute: currentMinutes % 60);
    final picked = await showTimePicker(context: context, initialTime: initial, helpText: 'Choose your daily RISEON check-in time');
    if (picked == null) return;
    await riseNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    final minutes = picked.hour * 60 + picked.minute;
    final next = DateTime.now();
    var scheduled = DateTime(next.year, next.month, next.day, picked.hour, picked.minute);
    if (!scheduled.isAfter(next)) scheduled = scheduled.add(const Duration(days: 1));
    await prefs.setInt('riseon_reminder_minutes', minutes);
    await prefs.setBool('riseon_reminder_enabled', true);
    const details = NotificationDetails(android: AndroidNotificationDetails('riseon_daily', 'RISEON Daily Check-in', channelDescription: 'A gentle daily reminder to complete your habits and reflection', importance: Importance.defaultImportance, priority: Priority.defaultPriority));
    await riseNotifications.zonedSchedule(101, 'Your RISEON moment 🌅', 'Take a minute to check in, celebrate progress and choose your next small step.', tz.TZDateTime.from(scheduled, tz.local), details, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime, matchDateTimeComponents: DateTimeComponents.time);
    if (mounted) setState(() {});
  }

  Future<void> toggleReminder() async {
    final enabled = prefs.getBool('riseon_reminder_enabled') ?? false;
    if (enabled) {
      await riseNotifications.cancel(101);
      await prefs.setBool('riseon_reminder_enabled', false);
    } else {
      await riseNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      final minutes = prefs.getInt('riseon_reminder_minutes') ?? (20 * 60);
      final now = DateTime.now();
      var scheduled = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
      if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));
      const details = NotificationDetails(android: AndroidNotificationDetails('riseon_daily', 'RISEON Daily Check-in', channelDescription: 'A gentle daily reminder to complete your habits and reflection', importance: Importance.defaultImportance, priority: Priority.defaultPriority));
      await riseNotifications.zonedSchedule(101, 'Your RISEON moment 🌅', 'Take a minute to check in, celebrate progress and choose your next small step.', tz.TZDateTime.from(scheduled, tz.local), details, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime, matchDateTimeComponents: DateTimeComponents.time);
      await prefs.setBool('riseon_reminder_enabled', true);
    }
    if (mounted) setState(() {});
  }

  Future<void> addWeightEntry() async {
    final controller = TextEditingController();
    final latest = prefs.getStringList('riseon_weight_log') ?? <String>[];
    if (latest.isNotEmpty) controller.text = latest.last.split('|').last;
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Log your weight'),
      content: TextField(controller: controller, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Weight in kg', suffixText: 'kg')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save weight'))],
    ));
    final kg = double.tryParse(value ?? '');
    if (kg == null || kg < 20 || kg > 400) { controller.dispose(); return; }
    final logs = prefs.getStringList('riseon_weight_log') ?? <String>[];
    logs.removeWhere((entry) => entry.startsWith('${dateKey()}|'));
    logs.add('${dateKey()}|${kg.toStringAsFixed(1)}');
    logs.sort((a,b) => a.split('|').first.compareTo(b.split('|').first));
    await prefs.setStringList('riseon_weight_log', logs);
    if (mounted) setState(() {});
    controller.dispose();
  }

  Widget weightTrackerCard() {
    final logs = prefs.getStringList('riseon_weight_log') ?? <String>[];
    final entries = logs.map((e) {
      final parts = e.split('|');
      return parts.length == 2 ? MapEntry(parts[0], double.tryParse(parts[1]) ?? 0) : const MapEntry('', 0.0);
    }).where((e) => e.key.isNotEmpty && e.value > 0).toList();
    final first = entries.isEmpty ? null : entries.first.value;
    final last = entries.isEmpty ? null : entries.last.value;
    final change = first == null || last == null ? null : last - first;
    return appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Icon(Icons.monitor_weight_outlined, color: coral), const SizedBox(width: 8), const Expanded(child: Text('Weight trend', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink))), TextButton.icon(onPressed: addWeightEntry, icon: const Icon(Icons.add, size: 17), label: const Text('Log'))]),
      const Text('Track your body-weight trend over time. Measurements stay on this device.', style: TextStyle(fontSize: 11, color: Color(0xFF777D92))),
      const SizedBox(height: 12),
      if (entries.isEmpty) const Text('Add your first measurement to start a personal trend chart.', style: TextStyle(fontSize: 13, color: ink))
      else Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text('${last!.toStringAsFixed(1)} kg', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: ink)), const SizedBox(width: 10), if (change != null) Text('${change > 0 ? '+' : ''}${change.toStringAsFixed(1)} kg since first log', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: change <= 0 ? teal : coral))]),
        const SizedBox(height: 12),
        SizedBox(height: 115, child: CustomPaint(size: const Size(double.infinity, 115), painter: WeightTrendPainter(entries.map((e) => e.value).toList()))),
        const SizedBox(height: 5),
        Text('${entries.first.key}  →  ${entries.last.key} · ${entries.length} logged measurement${entries.length == 1 ? '' : 's'}', style: const TextStyle(fontSize: 10, color: Color(0xFF777D92))),
      ]),
    ]));
  }

  Widget habitCategoryInsightsCard() {
    final names = <String, int>{};
    for (final habit in habits) {
      final lower = habit.toLowerCase();
      final category = lower.contains('workout') || lower.contains('walk') || lower.contains('exercise') || lower.contains('fitness') ? 'Movement'
          : lower.contains('meal') || lower.contains('food') || lower.contains('water') || lower.contains('nutrition') ? 'Nutrition'
          : lower.contains('meditat') || lower.contains('prayer') || lower.contains('spirit') || lower.contains('breath') ? 'Inner Growth'
          : lower.contains('read') || lower.contains('learn') || lower.contains('study') || lower.contains('skill') ? 'Learning'
          : lower.contains('journal') || lower.contains('gratitude') || lower.contains('reflect') ? 'Reflection'
          : 'Daily Foundations';
      names[category] = (names[category] ?? 0) + 1;
    }
    final colors = <String, Color>{'Movement': coral, 'Nutrition': teal, 'Inner Growth': const Color(0xFF8D65CF), 'Learning': const Color(0xFF3299DB), 'Reflection': const Color(0xFFFFA044), 'Daily Foundations': const Color(0xFF6574CD)};
    return appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.donut_large_rounded, color: Color(0xFF8D65CF)), SizedBox(width: 8), Text('Habit Mix', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink))]),
      const SizedBox(height: 5), const Text('A simple category view of your current routine', style: TextStyle(fontSize: 11, color: Color(0xFF777D92))),
      const SizedBox(height: 14),
      if (names.isEmpty) const Text('Add habits to see your routine mix.')
      else Row(children: [
        SizedBox(width: 105, height: 105, child: CustomPaint(painter: HabitDonutPainter(names.values.toList(), names.keys.map((k) => colors[k]!).toList()))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: names.entries.map((e) { return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Container(width: 9, height: 9, decoration: BoxDecoration(color: colors[e.key], shape: BoxShape.circle)), const SizedBox(width: 7), Expanded(child: Text(e.key, style: const TextStyle(fontSize: 11, color: ink))), Text('${e.value}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: ink))])); }).toList())),
      ]),
    ]));
  }

  Widget moodInsightsCard() {
    final counts = List<int>.filled(5, 0);
    var logged = 0;
    for (var i = 0; i < 30; i++) {
      final moodValue = prefs.getInt('riseon_mood_${dateKey(DateTime.now().subtract(Duration(days: i)))}');
      if (moodValue != null && moodValue >= 0 && moodValue < 5) { counts[moodValue]++; logged++; }
    }
    const faces = ['😄 Great', '🙂 Good', '😐 Okay', '😓 Tired', '😣 Stressed'];
    const moodColors = [teal, Color(0xFF55A6A0), Color(0xFF6574CD), Color(0xFFFFA044), coral];
    final bars = <Widget>[];
    for (var i = 0; i < 5; i++) {
      bars.add(Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
        SizedBox(width: 88, child: Text(faces[i], style: const TextStyle(fontSize: 11, color: ink))),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: logged == 0 ? 0 : counts[i] / logged, minHeight: 10, color: moodColors[i], backgroundColor: const Color(0xFFECE7EC)))),
        SizedBox(width: 30, child: Text('${counts[i]}', textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: ink))),
      ])));
    }
    return appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.mood_rounded, color: coral), SizedBox(width: 8), Text('Mood Check-in · 30 Days', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink))]),
      const SizedBox(height: 5), const Text('Your saved mood entries, grouped by how you felt', style: TextStyle(fontSize: 11, color: Color(0xFF777D92))),
      const SizedBox(height: 12),
      if (logged == 0) const Text('Log a mood on Today to begin seeing your monthly pattern.', style: TextStyle(fontSize: 12, color: ink)) else ...bars,
      if (logged > 0) Text('$logged mood check-ins saved in the last 30 days · this is a personal reflection tool, not a diagnosis.', style: const TextStyle(fontSize: 10, color: Color(0xFF777D92))),
    ]));
  }

  Widget insightsPage() {
    final week = List<int>.generate(7, (i) {
      final day = DateTime.now().subtract(Duration(days: 6 - i));
      final values = completionValuesForDay(day);
      return values == null ? 0 : values.where((v) => v == '1').length;
    });
    final loggedDays = List<bool>.generate(7, (i) {
      final day = DateTime.now().subtract(Duration(days: 6 - i));
      return completionValuesForDay(day) != null;
    });
    final active = loggedDays.where((v) => v).length;
    final total = week.fold<int>(0, (a, b) => a + b);
    int completionForRange(int days) {
      var completed = 0;
      var possible = 0;
      for (var i = 0; i < days; i++) {
        final day = DateTime.now().subtract(Duration(days: i));
        final values = completionValuesForDay(day);
        if (values == null) continue;
        final denominator = prefs.getInt('riseon_habit_count_${dateKey(day)}') ?? values.length;
        if (denominator <= 0) continue;
        completed += values.where((v) => v == '1').length;
        possible += denominator;
      }
      return possible == 0 ? 0 : (completed / possible * 100).round();
    }
    final monthPercent = completionForRange(30);
    final quarterPercent = completionForRange(90);
    final lifetimeDays = prefs.getKeys().where((k) => k.startsWith('riseon_done_')).length;
    final lifetimePercent = completionForRange(max(1, DateTime.now().difference(journeyStart).inDays + 1));
    var currentStreak = 0;
    for (var i = 0; i < 1095; i++) {
      final day = DateTime.now().subtract(Duration(days: i));
      final values = completionValuesForDay(day);
      if (values == null) {
        if (i == 0) continue;
        break;
      }
      final denominator = prefs.getInt('riseon_habit_count_${dateKey(day)}') ?? values.length;
      if (denominator > 0 && values.where((v) => v == '1').length >= denominator) currentStreak++;
      else break;
    }
    final heatDays = List<DateTime>.generate(30, (i) => DateTime.now().subtract(Duration(days: 29 - i)));
    final weekRates = List<double>.generate(7, (i) {
      final day = DateTime.now().subtract(Duration(days: 6 - i));
      final values = completionValuesForDay(day);
      if (values == null || values.isEmpty) return 0.0;
      final denominator = prefs.getInt('riseon_habit_count_${dateKey(day)}') ?? values.length;
      return denominator == 0 ? 0.0 : (values.where((v) => v == '1').length / denominator).clamp(0.0, 1.0);
    });
    final daysWithLogs = loggedDays.where((v) => v).length;
    final percent = daysWithLogs == 0
        ? 0
        : (weekRates.fold<double>(0, (a, b) => a + b) / daysWithLogs * 100).round();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      appHeader('Insights', 'See your progress, stay motivated.'),
      weightTrackerCard(),
      Container(
        margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF30476D), Color(0xFF6079A0), Color(0xFF4E8B83)]), borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: const Color(0xFF30476D).withOpacity(.16), blurRadius: 18, offset: const Offset(0, 7))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.insights_rounded, color: Color(0xFFFFD89B), size: 22), SizedBox(width: 9), Text('YOUR WEEK AT A GLANCE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
          const SizedBox(height: 12), Text('$percent%', style: const TextStyle(fontSize: 38, height: 1, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1)),
          const SizedBox(height: 5), const Text('Weekly habit completion', style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 7), Text(daysWithLogs == 0 ? 'Your first check-in starts your progress story.' : 'Average of $daysWithLogs logged day${daysWithLogs == 1 ? '' : 's'} out of 7 · unlogged days excluded. Not a full-week forecast.', style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
      ),
      habitCategoryInsightsCard(),
      moodInsightsCard(),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.bar_chart_rounded, color: Color(0xFFFFA044)), SizedBox(width: 8), Text('Weekly Habit Completion', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ink))]),
        const SizedBox(height: 5), Text('Your daily rhythm over the last seven days', style: TextStyle(fontSize: 11, color: ink.withOpacity(.6))),
        const SizedBox(height: 18),
        SizedBox(height: 190, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(7, (i) {
          final ratio = weekRates[i]; final day = DateTime.now().subtract(Duration(days: 6 - i));
          return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text(loggedDays[i] ? '${(ratio * 100).round()}%' : '—', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: loggedDays[i] ? teal : ink.withOpacity(.35))),
            const SizedBox(height: 7),
            Container(height: loggedDays[i] ? (145 * ratio).clamp(8.0, 145.0) : 4, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(gradient: loggedDays[i] ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF40B99A), Color(0xFF138B70)]) : null, color: loggedDays[i] ? null : const Color(0xFFE5E1E6), borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 8), Text('${['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1]} ${day.day}', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: day.day == DateTime.now().day ? FontWeight.w900 : FontWeight.w600, color: ink)),
          ]));
        }))),
      ])),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Beyond this week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink)),
        const SizedBox(height: 5),
        Text('Longer-range consistency, calculated from saved check-ins only.', style: TextStyle(fontSize: 11, color: ink.withOpacity(.6))),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _rangeMetric('30 DAYS', '$monthPercent%', coral)),
          Expanded(child: _rangeMetric('90 DAYS', '$quarterPercent%', teal)),
          Expanded(child: _rangeMetric('YOUR JOURNEY', '$lifetimePercent%', const Color(0xFF6574CD))),
        ]),
        const SizedBox(height: 8),
        Text('$lifetimeDays saved check-in days found in your local history.', style: TextStyle(fontSize: 11, color: ink.withOpacity(.55))),
      ])),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.grid_view_rounded, color: Color(0xFF6574CD)), SizedBox(width: 8), Text('30-Day Consistency Map', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ink))]),
        const SizedBox(height: 5),
        Text('Tap a day to revisit your check-in, habits, mood and reflection.', style: TextStyle(fontSize: 11, color: ink.withOpacity(.6))),
        const SizedBox(height: 13),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 7, mainAxisSpacing: 7, crossAxisSpacing: 7, children: heatDays.map((day) {
          final values = completionValuesForDay(day);
          final denominator = prefs.getInt('riseon_habit_count_${dateKey(day)}') ?? (values?.length ?? 0);
          final ratio = values == null || denominator == 0 ? 0.0 : (values.where((v) => v == '1').length / denominator).clamp(0.0, 1.0);
          final shade = values == null ? const Color(0xFFECE8EC) : ratio >= .99 ? teal : ratio >= .6 ? const Color(0xFF8BCDB5) : ratio > 0 ? const Color(0xFFFFC27D) : const Color(0xFFE9A3A3);
          return InkWell(onTap: () => showHistoryDay(day), borderRadius: BorderRadius.circular(9), child: Container(decoration: BoxDecoration(color: shade, borderRadius: BorderRadius.circular(9), border: Border.all(color: day.day == DateTime.now().day ? coral : Colors.transparent, width: 1.5)), child: Center(child: Text('${day.day}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: values == null ? ink.withOpacity(.45) : ink)))));
        }).toList()),
        const SizedBox(height: 9),
        Row(children: [Container(width: 9,height: 9,decoration:BoxDecoration(color:const Color(0xFFECE8EC),borderRadius:BorderRadius.circular(3))),const SizedBox(width:4),const Text('No log',style:TextStyle(fontSize:9)),const SizedBox(width:10),Container(width:9,height:9,decoration:BoxDecoration(color:const Color(0xFFFFC27D),borderRadius:BorderRadius.circular(3))),const SizedBox(width:4),const Text('Partial',style:TextStyle(fontSize:9)),const SizedBox(width:10),Container(width:9,height:9,decoration:BoxDecoration(color:teal,borderRadius:BorderRadius.circular(3))),const SizedBox(width:4),const Text('All done',style:TextStyle(fontSize:9))]),
      ])),
      Row(children: [
        Expanded(child: appCard(Column(children: [const Icon(Icons.local_fire_department_rounded, color: coral), const Text('Current streak'), Text('$currentStreak days', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: coral))]))),
        const SizedBox(width: 10),
        Expanded(child: appCard(Column(children: [const Icon(Icons.calendar_month, color: teal), const Text('Active Days'), Text('$active / 7', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: teal))]))),
        const SizedBox(width: 10),
        Expanded(child: appCard(Column(children: [const Icon(Icons.track_changes, color: coral), const Text('Weekly Completion'), Text('$percent%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: teal))]))),
      ]),
      appCard(Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        Column(children: [const Icon(Icons.check_circle_outline, color: teal, size: 27), const Text('Habits logged'), Text('$total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: teal))]),
        Column(children: [const Icon(Icons.calendar_today, color: Color(0xFF6574CD), size: 27), const Text('Active days'), Text('$active / 7', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink))]),
        Column(children: [const Icon(Icons.flag_outlined, color: Color(0xFFFFA044), size: 27), const Text('Focus areas'), Text('${goalChecks.where((v) => v).length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink))]),
      ])),
    ]);
  }

  final goalDescriptions = ['Build energy, strength and a healthier rhythm.','Grow skills, impact and professional confidence.','Create financial stability and explore ventures.','Make more time for connection and family happiness.','Strengthen inner calm, purpose and spiritual practice.'];
  final goalIcons = [Icons.favorite_rounded, Icons.rocket_launch_rounded, Icons.account_balance_wallet_rounded, Icons.family_restroom_rounded, Icons.self_improvement_rounded];
  final goalColors = [coral, const Color(0xFF6574CD), teal, const Color(0xFFE69A3A), const Color(0xFF8D65CF)];

  Future<void> editGoal(int i) async {
    final why = TextEditingController(text: prefs.getString('riseon_goal_why_$i') ?? '');
    final target = TextEditingController(text: prefs.getString('riseon_goal_target_$i') ?? '');
    final action = TextEditingController(text: prefs.getString('riseon_goal_action_$i') ?? '');
    final horizon = TextEditingController(text: prefs.getString('riseon_goal_horizon_$i') ?? '90 days');
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Make ${goals[i]} personal'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: why, maxLines: 2, decoration: const InputDecoration(labelText: 'Why does this matter to me?')),
        TextField(controller: horizon, decoration: const InputDecoration(labelText: 'Time horizon (90 days / 6–12 months / 1–3 years)')),
        TextField(controller: target, decoration: const InputDecoration(labelText: 'Milestone / target')),
        TextField(controller: action, maxLines: 2, decoration: const InputDecoration(labelText: 'My next small action')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () async {
        await prefs.setString('riseon_goal_why_$i', why.text.trim());
        await prefs.setString('riseon_goal_horizon_$i', horizon.text.trim());
        await prefs.setString('riseon_goal_target_$i', target.text.trim());
        await prefs.setString('riseon_goal_action_$i', action.text.trim());
        if (mounted) setState(() {});
        Navigator.pop(ctx);
      }, child: const Text('Save intention'))],
    ));
    // AlertDialog's route exit animation can rebuild its TextFields after
    // showDialog completes. Disposing these controllers immediately here
    // triggers 'used after being disposed' during that transition. Keep them
    // alive through the route animation; their references become collectible
    // once the dialog subtree is removed.
  }

  Widget goalTile(int i) {
    final selected = goalChecks[i], color = goalColors[i];
    final why = prefs.getString('riseon_goal_why_$i') ?? '';
    final target = prefs.getString('riseon_goal_target_$i') ?? '';
    final action = prefs.getString('riseon_goal_action_$i') ?? '';
    final horizon = prefs.getString('riseon_goal_horizon_$i') ?? '';
    final milestoneDone = prefs.getBool('riseon_goal_milestone_done_$i') ?? false;
    final hasIntent = why.trim().isNotEmpty || target.trim().isNotEmpty || action.trim().isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 13, 12, 11),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? color.withOpacity(.22) : const Color(0xFFECE7E9)),
        boxShadow: [BoxShadow(color: ink.withOpacity(.035), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(13)),
            child: Icon(goalIcons[i], color: color, size: 21)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(goals[i], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(height: 2),
            Text(goalDescriptions[i], maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, height: 1.2, color: ink.withOpacity(.62))),
          ])),
          Switch(value: selected, activeColor: teal, onChanged: (v) async {
            setState(() => goalChecks[i] = v);
            await prefs.setStringList('riseon_goal_checks', goalChecks.map((x) => x ? '1' : '0').toList());
          }),
        ]),
        if (selected && horizon.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 7),
          child: Text(horizon.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .6, color: color))),
        if (selected && target.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4),
          child: Text('Target  ·  $target', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: ink))),
        if (selected && why.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4),
          child: Text('Your why: $why', maxLines: 2, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: ink.withOpacity(.65)))),
        if (selected && action.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4),
          child: Text('Next: $action', maxLines: 2, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ink.withOpacity(.75)))),
        if (selected && hasIntent) Align(alignment: Alignment.centerRight,
          child: TextButton.icon(onPressed: () => editGoal(i), icon: const Icon(Icons.edit_rounded, size: 15),
            label: const Text('Edit'), style: TextButton.styleFrom(foregroundColor: const Color(0xFF95605F), visualDensity: VisualDensity.compact)))
        else if (selected) Align(alignment: Alignment.centerRight,
          child: TextButton.icon(onPressed: () => editGoal(i), icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Set intention'), style: TextButton.styleFrom(foregroundColor: coral, visualDensity: VisualDensity.compact))),
        if (selected && target.trim().isNotEmpty) Row(children: [
          Checkbox(value: milestoneDone, activeColor: teal, visualDensity: VisualDensity.compact,
            onChanged: (value) async { await prefs.setBool('riseon_goal_milestone_done_$i', value ?? false); if (mounted) setState(() {}); }),
          Expanded(child: Text(milestoneDone ? 'Milestone achieved' : 'Mark milestone achieved',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: milestoneDone ? teal : ink.withOpacity(.72)))),
        ]),
      ]),
    );
  }
  Widget otherPage() {
    if (tab == 1) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      appHeader('Your Habits', 'Small actions. Powerful change.'),
      appCard(Row(children: [
        Container(width: 45, height: 45, decoration: BoxDecoration(color: const Color(0xFFEAF6F0), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.checklist_rounded, color: Color(0xFF249C78), size: 25)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${done.where((v) => v).length} of ${habits.length} completed', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 3), Text('Your daily foundation', style: TextStyle(fontSize: 12, color: ink.withOpacity(.65))),
        ])),
        SizedBox(width: 52, height: 52, child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: habits.isEmpty ? 0 : done.where((v) => v).length / habits.length, strokeWidth: 6, color: teal, backgroundColor: const Color(0xFFE9DDE0)),
          Text('${habits.isEmpty ? 0 : (done.where((v) => v).length / habits.length * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: ink)),
        ])),
      ]), color: const Color(0xFFFFF0EE)),
      Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: addHabit, icon: const Icon(Icons.add_rounded), label: const Text('Add Habit'))),
      ...List.generate(habits.length, habitTile),
    ]);
    if (tab == 2) return journeyPage();
    if (tab == 3) return insightsPage();
    final active = goalChecks.where((v) => v).length;
    final intentionCount = List.generate(goals.length, (i) => i).where((i) => goalChecks[i] && ((prefs.getString('riseon_goal_why_$i') ?? '').trim().isNotEmpty || (prefs.getString('riseon_goal_target_$i') ?? '').trim().isNotEmpty || (prefs.getString('riseon_goal_action_$i') ?? '').trim().isNotEmpty)).length;
    final milestoneCount = List.generate(goals.length, (i) => i).where((i) => goalChecks[i] && (prefs.getString('riseon_goal_target_$i') ?? '').trim().isNotEmpty && (prefs.getBool('riseon_goal_milestone_done_$i') ?? false)).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      appHeader('Life Areas', 'Build a bigger, healthier, happier life.'),
      appCard(Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LIFE AREAS IN FOCUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1, color: ink)),
          const SizedBox(height: 6), Text('$active of 5 selected', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 4), Text(active == 0 ? 'Start with one area you want to grow.' : '$intentionCount of $active focus areas have a saved intention or milestone. $milestoneCount milestones achieved.', style: TextStyle(fontSize: 12, color: ink.withOpacity(.65))),
        ])),
        SizedBox(width: 54, height: 54, child: Stack(alignment: Alignment.center, children: [CircularProgressIndicator(value: active / 5, strokeWidth: 6, color: teal, backgroundColor: const Color(0xFFE9DDE0)), Text('$active/5', style: const TextStyle(fontWeight: FontWeight.w900, color: ink))])),
      ]), color: const Color(0xFFFFF0EE)),
      const Padding(padding: EdgeInsets.fromLTRB(4, 8, 4, 10), child: Text('Choose your life areas', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: ink))),
      ...List.generate(goals.length, goalTile),
      appCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your data & preferences', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: ink)),
        const SizedBox(height: 5),
        const Text('RISEON keeps your routine and reflections on this device. Save a backup regularly.', style: TextStyle(fontSize: 12, color: Color(0xFF777D92))),
        const SizedBox(height: 10),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.person_outline_rounded, color: coral), title: Text(userName.isEmpty ? 'Set your name' : 'Your name · $userName'), subtitle: const Text('Personalize greetings and Rise Buddy messages'), onTap: editUserName),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.download_rounded, color: teal), title: const Text('View / copy my backup'), subtitle: const Text('JSON export of habits, goals and saved history'), onTap: exportBackup),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.restore_rounded, color: coral), title: const Text('Restore from backup'), subtitle: const Text('Paste a previously copied RISEON JSON backup'), onTap: importBackup),
        ListTile(contentPadding: EdgeInsets.zero, leading: Icon((prefs.getBool('riseon_reminder_enabled') ?? false) ? Icons.notifications_active_rounded : Icons.notifications_none_rounded, color: const Color(0xFF6574CD)), title: const Text('Daily check-in reminder'), subtitle: Text((prefs.getBool('riseon_reminder_enabled') ?? false) ? 'Scheduled daily · tap to change time' : 'Not scheduled · tap to choose a time'), onTap: configureReminder, trailing: Switch(value: prefs.getBool('riseon_reminder_enabled') ?? false, onChanged: (_) => toggleReminder())),
      ])),
      appCard(const Row(children: [Icon(Icons.lightbulb_outline, color: Color(0xFFFFA044)), SizedBox(width: 10), Expanded(child: Text('You don’t need to change everything at once. Choose one area, define your reason, and take one small step.', style: TextStyle(color: ink, fontWeight: FontWeight.w600)))]), color: const Color(0xFFFFF7E8)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: !loaded ? const Center(child: CircularProgressIndicator(color: coral)) : AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: SingleChildScrollView(key: ValueKey(tab), padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), child: tab == 0 ? todayPage() : otherPage()),
      )),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Color(0xFFF0E7E7), width: .8)), boxShadow: [BoxShadow(color: const Color(0xFF59444A).withOpacity(.05), blurRadius: 14, offset: const Offset(0, -4))]),
        child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(7, 8, 7, 5), child: Row(children: List.generate(5, (i) {
          const icons = [Icons.home_rounded, Icons.check_box_rounded, Icons.landscape_rounded, Icons.bar_chart_rounded, Icons.person_rounded];
          const labels = ['Today', 'Habits', 'Journey', 'Insights', 'You'];
          final selected = tab == i;
          return Expanded(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => setState(() => tab = i), child: AnimatedContainer(duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic, margin: const EdgeInsets.symmetric(horizontal: 2), padding: const EdgeInsets.symmetric(vertical: 7), decoration: BoxDecoration(color: selected ? const Color(0xFFFFE8E3) : Colors.transparent, borderRadius: BorderRadius.circular(17)), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icons[i], size: 22, color: selected ? coral : const Color(0xFF686575)),
            const SizedBox(height: 3), Text(labels[i], style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.w900 : FontWeight.w500, color: selected ? coral : const Color(0xFF686575))),
          ]))));
        })))),
      ),
    );
  }

  @override
  void dispose() {
    journal.dispose();
    super.dispose();
  }
}
