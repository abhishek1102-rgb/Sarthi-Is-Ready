import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const RiseOnApp());

const coral = Color(0xFFE85B5B);
const orange = Color(0xFFFFA044);
const teal = Color(0xFF20A879);
const ink = Color(0xFF18233B);
const canvas = Color(0xFFF8F5F6);
String dateKey([DateTime? date]) { final d=date??DateTime.now(); return '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}'; }

class RiseOnApp extends StatelessWidget {
  const RiseOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: coral),
      fontFamily: 'Roboto',
    );
    return MaterialApp(
      title: 'RISEON — Rise Every Day',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const RiseHome(),
    );
  }
}
class RiseHome extends StatefulWidget { const RiseHome({super.key}); @override State<RiseHome> createState()=>_RiseHomeState(); }
class _RiseHomeState extends State<RiseHome> {
 int tab=0,mood=2; bool loaded=false; late SharedPreferences prefs;
 List<String> habits=['Morning routine (meditation / prayer)','Workout / walk (20–30 min)','Healthy meals (on plan)','Learning (read / listen – 15 min)','Journal & gratitude (5 min)'];
 List<bool> done=List<bool>.filled(5,false); final pages=['Today','Habits','Journey','Insights','You'];
 final goals=['Health & fitness','Career & growth','Finance & business','Family & happiness','Spirituality & peace'];
 final goalChecks=List<bool>.filled(5,false); final journal=TextEditingController();
 @override void initState(){super.initState();load();}
 Future<void> load() async {prefs=await SharedPreferences.getInstance(); habits=prefs.getStringList('riseon_habits')??habits; final saved=prefs.getStringList('riseon_done_${dateKey()}'); final sg=prefs.getStringList('riseon_goal_checks'); if(!mounted)return; setState((){done=List<bool>.generate(habits.length,(i)=>saved!=null&&i<saved.length&&saved[i]=='1');goalChecks.setAll(0,List<bool>.generate(goals.length,(i)=>sg!=null&&i<sg.length&&sg[i]=='1'));journal.text=prefs.getString('riseon_note_${dateKey()}')??'';mood=prefs.getInt('riseon_mood_${dateKey()}')??2;loaded=true;});}
 Future<void> saveDone(int i,bool v) async {setState(()=>done[i]=v);await prefs.setStringList('riseon_done_${dateKey()}',done.map((x)=>x?'1':'0').toList());}
 Future<void> addHabit() async {final c=TextEditingController();final n=await showDialog<String>(context:context,builder:(x)=>AlertDialog(title:const Text('Add a habit'),content:TextField(controller:c,autofocus:true,decoration:const InputDecoration(hintText:'e.g. 20-minute walk')),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,c.text.trim()),child:const Text('Add'))]));if(n==null||n.isEmpty)return;setState(() { habits.add(n); done.add(false); });await prefs.setStringList('riseon_habits',habits);}
 Widget card(Widget child,{Color color=Colors.white,EdgeInsets padding=const EdgeInsets.all(16)})=>Container(margin:const EdgeInsets.only(bottom:12),padding:padding,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xFFEDE7E9))),child:child);
 Widget header(String title,String subtitle,{bool sunset=false})=>Container(width:double.infinity,padding:const EdgeInsets.fromLTRB(20,18,20,24),decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:sunset?[const Color(0xFF3D416B),const Color(0xFFED916C),const Color(0xFFFFC07C)]:[canvas,canvas]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Container(width:36,height:36,decoration:BoxDecoration(color:orange,borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.wb_twilight,color:Colors.white)),const SizedBox(width:10),const Text('RISEON',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,letterSpacing:1.3,color:ink)),const Spacer(),IconButton(onPressed:()=>setState(()=>tab=4),icon:const Icon(Icons.notifications_none_rounded))]),const SizedBox(height:18),Text(title,style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:sunset?Colors.white:ink)),const SizedBox(height:5),Text(subtitle,style:TextStyle(fontSize:14,color:sunset?Colors.white70:ink.withOpacity(.7)))]));
 Widget dailyProgress(int count)=>card(Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[Icon(Icons.track_changes,color:coral),SizedBox(width:8),Text('YOUR DAILY RISE',style:TextStyle(fontWeight:FontWeight.w900,color:ink))]),const SizedBox(height:10),Text('$count of ${habits.length} habits complete',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink)),const SizedBox(height:12),ClipRRect(borderRadius:BorderRadius.circular(12),child:LinearProgressIndicator(value:habits.isEmpty?0:count/habits.length,minHeight:9,color:teal,backgroundColor:const Color(0xFFE9DDE0)))])),const SizedBox(width:16),SizedBox(width:72,height:72,child:Stack(alignment:Alignment.center,children:[CircularProgressIndicator(value:habits.isEmpty?0:count/habits.length,strokeWidth:8,color:teal,backgroundColor:const Color(0xFFE9DDE0)),Text('${habits.isEmpty?0:(count/habits.length*100).round()}%',style:const TextStyle(fontWeight:FontWeight.w900,color:ink))]))]));
 Widget habitTile(int i)=>card(Row(children:[Container(width:46,height:46,decoration:BoxDecoration(color:[const Color(0xFFE4F3FF),const Color(0xFFE1F7ED),const Color(0xFFFFF0DE),const Color(0xFFF0E8FF),const Color(0xFFFFE6EA)][i%5],borderRadius:BorderRadius.circular(15)),child:Icon([Icons.water_drop,Icons.directions_walk,Icons.flag,Icons.menu_book,Icons.spa][i%5],color:[const Color(0xFF3299DB),teal,orange,const Color(0xFF8D65CF),coral][i%5])),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(habits[i],style:TextStyle(fontWeight:FontWeight.w800,color:ink,decoration:done[i]?TextDecoration.lineThrough:null)),const SizedBox(height:3),Text(done[i]?'Done for today':'Small steps, steady progress',style:TextStyle(fontSize:12,color:ink.withOpacity(.6)))])),Checkbox(value:done[i],activeColor:teal,onChanged:(v)=>saveDone(i,v??false))]));
 Widget today(){final c=done.where((v)=>v).length;final h=DateTime.now().hour;return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[header(h<12?'Good morning ☀️':h<17?'Good afternoon 🌤️':'Good evening ✨','Small steps. A stronger you.',sunset:true),dailyProgress(c),Row(children:[const Text('Your daily habits',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:ink)),const Spacer(),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('See all'))]),...List.generate(habits.length,(i)=>habitTile(i)),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('How’s your mood today?',style:TextStyle(fontWeight:FontWeight.w900,color:ink)),const SizedBox(height:12),Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:List.generate(5,(i)=>GestureDetector(onTap:()async{setState(()=>mood=i);await prefs.setInt('riseon_mood_${dateKey()}',i);},child:Column(children:[Text(['😄','🙂','😐','😓','😣'][i],style:const TextStyle(fontSize:25)),Text(['Great','Good','Okay','Tired','Stressed'][i],style:TextStyle(fontSize:11,color:mood==i?teal:ink))])))]),color:const Color(0xFFFFF0EE)),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[Icon(Icons.edit_note,color:Color(0xFF7865CE)),SizedBox(width:8),Text('Daily Reflection',style:TextStyle(fontWeight:FontWeight.w900,color:ink))]),const SizedBox(height:8),TextField(controller:journal,minLines:2,maxLines:4,onChanged:(v)=>prefs.setString('riseon_note_${dateKey()}',v),decoration:const InputDecoration(hintText:'What went well today? What can I do better tomorrow?',border:InputBorder.none))]),color:const Color(0xFFF0EBFF))]);}
 Widget journey(){final stages=[['🚩','Reset · Days 1–90','Build consistency, energy and core habits',teal],['🌱','Growth & Mastery · Days 91–365','Improve fitness, productivity, skills and financial discipline',orange],['👑','Life Transformation · Days 366–1,095','A stronger, successful and balanced life',coral]];return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[header('Your Journey','A bigger, healthier, happier you.'),Container(height:145,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF9BC8D6),Color(0xFF7B9EB6),Color(0xFFFFC18C)]),borderRadius:BorderRadius.circular(25)),child:const Center(child:Icon(Icons.landscape_rounded,size:90,color:Colors.white))),const SizedBox(height:16),...stages.map((s)=>card(Row(children:[Text(s[0] as String,style:const TextStyle(fontSize:27)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s[1] as String,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16,color:ink)),const SizedBox(height:6),Text(s[2] as String,style:TextStyle(color:ink.withOpacity(.7))),const SizedBox(height:12),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:s==stages[0]?0.29:0.0,color:s[3] as Color,backgroundColor:const Color(0xFFE8E5E8),minHeight:7))])),Icon(s==stages[0]?Icons.flag:Icons.lock_outline,color:s[3] as Color)]))]);}
 Widget insights(){final week=List.generate(7,(i){final d=DateTime.now().subtract(Duration(days:6-i));final a=prefs.getStringList('riseon_done_${dateKey(d)}');return a==null?0:a.where((x)=>x=='1').length;});final total=week.fold<int>(0,(a,b)=>a+b);final active=week.where((x)=>x>0).length;return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[header('Insights','See your progress, stay motivated.'),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[Icon(Icons.bar_chart,color:orange),SizedBox(width:8),Text('Weekly Habit Completion',style:TextStyle(fontWeight:FontWeight.w900,color:ink))]),const SizedBox(height:18),SizedBox(height:150,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(7,(i)=>Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Text('${habits.isEmpty?0:(week[i]/habits.length*100).round()}%',style:const TextStyle(fontSize:10,color:ink)),const SizedBox(height:5),Container(height:110*(habits.isEmpty?0:week[i]/habits.length),margin:const EdgeInsets.symmetric(horizontal:4),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[teal,const Color(0xFFB3E7D1)]),borderRadius:BorderRadius.circular(10))),const SizedBox(height:7),Text(['M','T','W','T','F','S','S'][DateTime.now().subtract(Duration(days:6-i)).weekday-1],style:const TextStyle(fontSize:11))]))))])),Row(children:[Expanded(child:card(Column(children:[const Icon(Icons.calendar_month,color:teal),const Text('Active Days'),Text('$active / 7',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:teal))]))),const SizedBox(width:10),Expanded(child:card(Column(children:[const Icon(Icons.track_changes,color:coral),const Text('Weekly Completion'),Text('${habits.isEmpty?0:(total/(habits.length*7)*100).round()}%',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:teal))])))]),card(Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[Column(children:[const Text('🔥',style:TextStyle(fontSize:25)),const Text('Day streak'),const Text('Track daily',style:TextStyle(fontWeight:FontWeight.bold))]),Column(children:[const Icon(Icons.insights,color:const Color(0xFF6574CD),size:27),const Text('30-day avg'),const Text('Build consistency',style:TextStyle(fontWeight:FontWeight.bold))]),Column(children:[const Icon(Icons.emoji_events,color:orange,size:27),const Text('Goals on track'),Text('${goalChecks.where((x)=>x).length}',style:const TextStyle(fontWeight:FontWeight.bold))])]))]);}
 Widget other(){if(tab==1)return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[header('Habits','Build your own routine'),Row(children:[const Spacer(),FilledButton.icon(onPressed:addHabit,icon:const Icon(Icons.add),label:const Text('Add Habit'))]),...List.generate(habits.length,(i)=>habitTile(i))]);if(tab==2)return journey();if(tab==3)return insights();return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[header('Your goals','Make growth part of every day.'),...goals.asMap().entries.map((e)=>card(CheckboxListTile(value:goalChecks[e.key],onChanged:(v)async{setState(()=>goalChecks[e.key]=v??false);await prefs.setStringList('riseon_goal_checks',goalChecks.map((x)=>x?'1':'0').toList());},title:Text(e.value,style:const TextStyle(fontWeight:FontWeight.w800,color:ink)),subtitle:const Text('Personal growth focus'),secondary:const Icon(Icons.stars,color:orange))))]);}
 @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:!loaded?const Center(child:CircularProgressIndicator(color:coral)):AnimatedSwitcher(duration:const Duration(milliseconds:250),child:SingleChildScrollView(key:ValueKey(tab),padding:const EdgeInsets.fromLTRB(16,12,16,24),child:tab==0?today():other()))),bottomNavigationBar:NavigationBar(height:72,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home,color:coral),label:'Today'),NavigationDestination(icon:Icon(Icons.check_box_outlined),selectedIcon:Icon(Icons.check_box,color:coral),label:'Habits'),NavigationDestination(icon:Icon(Icons.landscape_outlined),selectedIcon:Icon(Icons.landscape,color:coral),label:'Journey'),NavigationDestination(icon:Icon(Icons.bar_chart_outlined),selectedIcon:Icon(Icons.bar_chart,color:coral),label:'Insights'),NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person,color:coral),label:'You')]);
 @override void dispose(){journal.dispose();super.dispose();}
}  Widget today() {
    final completed = done.where((v) => v).length;
    final hour = DateTime.now().hour;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header(hour < 12 ? 'Good morning ☀️' : hour < 17 ? 'Good afternoon 🌤️' : 'Good evening ✨',
            'Small steps. A stronger you.', sunset: true),
        dailyProgress(completed),
        Row(children: [
          const Text('Your daily habits', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: ink)),
          const Spacer(),
          TextButton(onPressed: () => setState(() => tab = 1), child: const Text('See all')),
        ]),
        ...List.generate(habits.length, (i) => habitTile(i)),
        card(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('How’s your mood today?', style: TextStyle(fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: List.generate(5, (i) =>
              GestureDetector(
                onTap: () async { setState(() => mood = i); await prefs.setInt('riseon_mood_${dateKey()}', i); },
                child: Column(children: [
                  Text(['😄','🙂','😐','😓','😣'][i], style: const TextStyle(fontSize: 25)),
                  Text(['Great','Good','Okay','Tired','Stressed'][i], style: TextStyle(fontSize: 11, color: mood == i ? teal : ink)),
                ]),
              )),
            ),
          ]),
          color: const Color(0xFFFFF0EE),
        ),
        card(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.edit_note, color: Color(0xFF7865CE)), SizedBox(width: 8), Text('Daily Reflection', style: TextStyle(fontWeight: FontWeight.w900, color: ink))]),
            const SizedBox(height: 8),
            TextField(
              controller: journal, minLines: 2, maxLines: 4,
              onChanged: (v) => prefs.setString('riseon_note_${dateKey()}', v),
              decoration: const InputDecoration(hintText: 'What went well today? What can I do better tomorrow?', border: InputBorder.none),
            ),
          ]),
          color: const Color(0xFFF0EBFF),
        ),
      ],
    );
  }

  Widget journey() {
    final stages = [
      ['🚩', 'Reset · Days 1–90', 'Build consistency, energy and core habits', teal],
      ['🌱', 'Growth & Mastery · Days 91–365', 'Improve fitness, productivity, skills and financial discipline', orange],
      ['👑', 'Life Transformation · Days 366–1,095', 'A stronger, successful and balanced life', coral],
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      header('Your Journey', 'A bigger, healthier, happier you.'),
      Container(
        height: 145,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF9BC8D6), Color(0xFF7B9EB6), Color(0xFFFFC18C)]),
          borderRadius: BorderRadius.circular(25),
        ),
        child: const Center(child: Icon(Icons.landscape_rounded, size: 90, color: Colors.white)),
      ),
      const SizedBox(height: 16),
      ...stages.map((stage) => card(Row(children: [
        Text(stage[0] as String, style: const TextStyle(fontSize: 27)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(stage[1] as String, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ink)),
          const SizedBox(height: 6),
          Text(stage[2] as String, style: TextStyle(color: ink.withOpacity(.7))),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: stage == stages[0] ? 0.29 : 0.0, color: stage[3] as Color, backgroundColor: const Color(0xFFE8E5E8), minHeight: 7),
          ),
        ])),
        Icon(stage == stages[0] ? Icons.flag : Icons.lock_outline, color: stage[3] as Color),
      ]))),
    ]);
  }


