import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const RiseOnApp());

const coral = Color(0xFFFF6B6B);
const orange = Color(0xFFFF9F43);
const teal = Color(0xFF20BFA9);
const indigo = Color(0xFF6574CD);
const ink = Color(0xFF20243A);
const canvas = Color(0xFFF7F7FB);

String dateKey([DateTime? date]) {
  final d = date ?? DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class RiseOnApp extends StatelessWidget {
  const RiseOnApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'RISEON — Rise Every Day',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: coral, brightness: Brightness.light),
      fontFamily: 'Roboto'),
    home: const RiseHome(),
  );
}

class RiseHome extends StatefulWidget {
  const RiseHome({super.key});
  @override
  State<RiseHome> createState() => _RiseHomeState();
}

class _RiseHomeState extends State<RiseHome> {
  int tab = 0;
  bool loaded = false;
  late SharedPreferences prefs;
  final habits = ['Drink a glass of water', '10 minutes of movement', 'Plan today’s top priority', 'Read or learn for 15 min', 'Evening reflection'];
  List<bool> done = [false, false, false, false, false];
  final pages = const ['Today', 'Habits', 'Journey', 'Insights', 'You'];

  @override
  void initState() {
    super.initState();
    loadToday();
  }

  Future<void> loadToday() async {
    prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString('riseon_log_date');
    final today = dateKey();
    final saved = prefs.getStringList('riseon_done_$today');
    if (savedDate != today) await prefs.setString('riseon_log_date', today);
    if (!mounted) return;
    setState(() {
      done = saved == null ? List<bool>.filled(habits.length, false) :
        List<bool>.generate(habits.length, (i) => i < saved.length && saved[i] == '1');
      loaded = true;
    });
  }

  Future<void> toggleHabit(int index, bool value) async {
    setState(() => done[index] = value);
    await prefs.setStringList('riseon_done_${dateKey()}', done.map((v) => v ? '1' : '0').toList());
    await prefs.setString('riseon_log_date', dateKey());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: !loaded
      ? const Center(child: CircularProgressIndicator(color: coral))
      : AnimatedSwitcher(duration: const Duration(milliseconds: 220),
        child: SingleChildScrollView(key: ValueKey(tab), padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: tab == 0 ? today() : otherPage()))),
    bottomNavigationBar: NavigationBar(height: 72, selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: 'Today'),
        NavigationDestination(icon: Icon(Icons.check_circle_outline), selectedIcon: Icon(Icons.check_circle), label: 'Habits'),
        NavigationDestination(icon: Icon(Icons.route_outlined), selectedIcon: Icon(Icons.route), label: 'Journey'),
        NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insights'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'You'),
      ]),
  Widget today() {
    final count = done.where((x) => x).length;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning ☀️' : hour < 17 ? 'Good afternoon 🌤️' : 'Good evening ✨';
    final day = DateTime.now().difference(DateTime(2026, 12, 26)).inDays + 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(gradient: const LinearGradient(colors: [coral, orange]), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.north_east_rounded, color: Colors.white)),
        const SizedBox(width: 10), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('RISEON', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.6, color: ink)), Text('Rise Every Day', style: TextStyle(fontSize: 11, color: Colors.black54))]),
        const Spacer(), IconButton(onPressed: () => setState(() => tab = 4), icon: const Icon(Icons.tune_rounded))]),
      const SizedBox(height: 28),
      Text(greeting, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 5), const Text('Small steps. A stronger you.', style: TextStyle(color: Colors.black54, fontSize: 15)),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF7778), Color(0xFFFF9E66)]), borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: coral.withOpacity(.2), blurRadius: 22, offset: const Offset(0, 10))]),
        child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('YOUR DAILY RISE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)), const SizedBox(height: 10), Text('$count of ${habits.length} complete', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)), const SizedBox(height: 8), const Text('You showed up for yourself today.', style: TextStyle(color: Colors.white, fontSize: 12)), const SizedBox(height: 15), SizedBox(width: 150, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: count/habits.length, minHeight: 8, backgroundColor: Colors.white30, color: Colors.white)))]), const SizedBox(width: 14), SizedBox(width: 78, height: 78, child: Stack(alignment: Alignment.center, children: [SizedBox.expand(child: CircularProgressIndicator(value: count/habits.length, strokeWidth: 7, backgroundColor: Colors.white30, color: Colors.white)), Text('${(count/habits.length*100).round()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))]))])),
      const SizedBox(height: 24),
      Row(children: [const Text('Your habits', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink)), const Spacer(), TextButton(onPressed: () => setState(() => tab = 1), child: const Text('See all'))]),
      const SizedBox(height: 8),
      ...List.generate(habits.length, (i) => Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEDEEF4))), child: CheckboxListTile(value: done[i], onChanged: (v) => toggleHabit(i, v ?? false), controlAffinity: ListTileControlAffinity.leading, activeColor: teal, title: Text(habits[i], style: TextStyle(fontWeight: FontWeight.w600, color: ink, decoration: done[i] ? TextDecoration.lineThrough : null)), secondary: Icon([Icons.water_drop_outlined, Icons.directions_walk, Icons.flag_outlined, Icons.menu_book_outlined, Icons.nights_stay_outlined][i], color: [indigo, teal, orange, coral, indigo][i])))),
      const SizedBox(height: 10),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFE9F8F4), borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.favorite_rounded, color: teal), SizedBox(width: 12), Expanded(child: Text('Progress, not perfection. Every small win counts.', style: TextStyle(color: ink, fontWeight: FontWeight.w600)))])),
    ]);
  }

  Widget otherPage() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(pages[tab], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 8), const Text('Your personal growth, one day at a time.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 22),
    if (tab == 1) ...habits.asMap().entries.map((e) => Card(color: Colors.white, child: CheckboxListTile(value: done[e.key], onChanged: (v) => toggleHabit(e.key, v ?? false), title: Text(e.value)))),
    if (tab == 2) ...['Reset · Days 1–90', 'Growth & Mastery · Days 91–365', 'Life Transformation · Days 366–1,095'].asMap().entries.map((e) => Card(color: Colors.white, child: ListTile(leading: CircleAvatar(backgroundColor: [coral, orange, teal][e.key], child: Text('${e.key+1}', style: const TextStyle(color: Colors.white))), title: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(e.key == 0 ? 'Build your foundation' : e.key == 1 ? 'Strengthen your habits' : 'Make growth your way of life')))),
    if (tab == 3) Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Your consistency', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 10), Text('${done.where((v) => v).length} of ${habits.length} habits completed today'), const SizedBox(height: 8), LinearProgressIndicator(value: done.where((v) => v).length/habits.length, color: teal)]))),
    if (tab == 4) ...['My goals', 'Health & fitness', 'Career & growth', 'Finance & business', 'Family & happiness', 'Spirituality & peace'].map((s) => Card(color: Colors.white, child: ListTile(leading: const Icon(Icons.stars_rounded, color: indigo), title: Text(s)))),
  ]);
}
