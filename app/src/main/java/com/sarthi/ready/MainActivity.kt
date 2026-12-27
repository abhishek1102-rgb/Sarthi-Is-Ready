package com.sarthi.ready

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.*
import org.json.JSONArray
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.time.format.DateTimeFormatter
import java.util.Locale

/**
 * RISEON original rebuild — a gentle, colorful routine planner inspired by the
 * approachable planner patterns of Me+ (date rail, routine cards, categories,
 * friendly check-offs), with original RISEON identity and 3-year transformation.
 * Data stays in the legacy sarthi_data SharedPreferences namespace for continuity.
 */
class MainActivity : Activity() {
    private val bg = Color.rgb(248, 247, 251)
    private val paper = Color.WHITE
    private val ink = Color.rgb(44, 43, 57)
    private val muted = Color.rgb(130, 128, 145)
    private val purple = Color.rgb(127, 105, 220)
    private val lilac = Color.rgb(239, 235, 255)
    private val mint = Color.rgb(226, 247, 239)
    private val peach = Color.rgb(255, 239, 226)
    private val blue = Color.rgb(230, 241, 255)
    private val pink = Color.rgb(255, 232, 242)
    private val habits = listOf("Morning routine", "Exercise / movement", "Healthy meals", "Focused work", "Learning / growth", "Spiritual practice", "Evening review")
    private val habitIcons = listOf("☀", "🏃", "🥗", "🎯", "📚", "🧘", "🌙")
    private val habitColors = listOf(peach, mint, mint, blue, lilac, pink, lilac)
    private val pages = listOf("Today", "Routine", "Journey", "Insights", "Goals", "Coach")
    private val pageIcons = listOf("⌂", "☷", "⌁", "▥", "◎", "✦")
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout
    private lateinit var nav: LinearLayout
    private var targetLayout: LinearLayout? = null
    private var selectedPage = "Today"
    private var selectedDate = LocalDate.now()
    private val prefs by lazy { getSharedPreferences("sarthi_data", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        selectedPage = savedInstanceState?.getString("page") ?: "Today"
        selectedDate = LocalDate.parse(savedInstanceState?.getString("date") ?: LocalDate.now().toString())
        window.statusBarColor = bg; window.navigationBarColor = bg
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
        buildShell(); renderPage()
    }
    override fun onSaveInstanceState(out: Bundle) { out.putString("page", selectedPage); out.putString("date", selectedDate.toString()); super.onSaveInstanceState(out) }

    private fun startDate(): LocalDate { val s=prefs.getString("start_date",null); if(s!=null) return LocalDate.parse(s); val d=LocalDate.now(); prefs.edit().putString("start_date",d.toString()).apply(); return d }
    private fun dayNumber(): Int = (ChronoUnit.DAYS.between(startDate(),LocalDate.now())+1).toInt().coerceIn(1,1095)
    private fun phase(): String = when { dayNumber()<=90 -> "RESET & BUILD"; dayNumber()<=365 -> "GROWTH & MASTERY"; else -> "LIFE TRANSFORMATION" }
    private fun dateKey(d:LocalDate=selectedDate)="day_$d"
    private fun checks(d:LocalDate=selectedDate):BooleanArray { val a=prefs.getString(dateKey(d),null)?.let{JSONArray(it)}?:JSONArray(); return BooleanArray(habits.size){a.optBoolean(it,false)} }
    private fun saveChecks(a:BooleanArray,d:LocalDate=selectedDate){val j=JSONArray();a.forEach{j.put(it)};prefs.edit().putString(dateKey(d),j.toString()).apply()}
    private fun percent(a:BooleanArray)=a.count{it}*100/habits.size

    private fun buildShell() {
        root=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;setBackgroundColor(bg)}
        val header=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL;gravity=Gravity.CENTER_VERTICAL;setPadding(dp(20),dp(13),dp(20),dp(10))}
        val brand=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL}
        brand.addView(txt("riseon",24,purple,true).apply{letterSpacing=-.02f})
        brand.addView(txt("RISE EVERY DAY",9,muted,true).apply{letterSpacing=.16f})
        header.addView(brand,LinearLayout.LayoutParams(0,-2,1f))
        header.addView(txt("✦  DAY ${dayNumber()}",11,purple,true).apply{background=shape(lilac,20);setPadding(dp(13),dp(9),dp(13),dp(9))})
        root.addView(header)
        val scroll=ScrollView(this).apply{clipToPadding=false;setFillViewport(false)}
        content=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;setPadding(dp(18),dp(10),dp(18),dp(22))}
        scroll.addView(content);root.addView(scroll,LinearLayout.LayoutParams(-1,0,1f))
        nav=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL;gravity=Gravity.CENTER;setPadding(dp(6),dp(7),dp(6),dp(8));setBackgroundColor(paper)}
        root.addView(nav,LinearLayout.LayoutParams(-1,dp(66)));setContentView(root);renderNav()
    }
    private fun renderNav(){nav.removeAllViews();pages.forEachIndexed{i,p->
        val active=p==selectedPage
        val item=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;gravity=Gravity.CENTER;setPadding(dp(4),dp(4),dp(4),dp(3));background=if(active)shape(lilac,16) else null;setOnClickListener{selectedPage=p;renderPage();renderNav()}}
        item.addView(txt(pageIcons[i],20,if(active)purple else muted,true).apply{gravity=Gravity.CENTER})
        item.addView(txt(p,10,if(active)purple else muted,active).apply{gravity=Gravity.CENTER})
        nav.addView(item,LinearLayout.LayoutParams(0,-1,1f))
    }}
    private fun renderPage(){content.removeAllViews();when(selectedPage){
        "Today"->todayPage();"Routine"->routinePage();"Journey"->journeyPage();"Insights"->insightsPage();"Goals"->goalsPage();else->coachPage()
    };content.alpha=0f;content.animate().alpha(1f).setDuration(220).start()}

    private fun todayPage(){
        val now=java.time.LocalTime.now().hour
        val greeting=when{now<12->"Good morning";now<17->"Good afternoon";else->"Good evening"}
        val a=checks();val done=a.count{it}
        text(greeting,13,muted,false);space(3);text("A little better,\nevery single day.",30,ink,true);space(8)
        text(LocalDate.now().format(DateTimeFormatter.ofPattern("EEEE, d MMMM")),14,muted,false);space(15)
        // Me+-inspired weekly date rail: original RISEON card style and colors.
        card {
            text("YOUR WEEK",10,muted,true);space(10)
            val rail=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.HORIZONTAL}
            val monday=LocalDate.now().with(java.time.DayOfWeek.MONDAY)
            (0..6).forEach{n->val d=monday.plusDays(n.toLong());val chosen=d==selectedDate
                val tile=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.VERTICAL;gravity=Gravity.CENTER;setPadding(dp(3),dp(9),dp(3),dp(9));background=shape(if(chosen)purple else bg,14);setOnClickListener{selectedDate=d;renderPage()}}
                tile.addView(txt(d.dayOfWeek.getDisplayName(java.time.format.TextStyle.SHORT,Locale.ENGLISH).take(2),10,if(chosen)Color.WHITE else muted,true).apply{gravity=Gravity.CENTER})
                tile.addView(txt(d.dayOfMonth.toString(),17,if(chosen)Color.WHITE else ink,true).apply{gravity=Gravity.CENTER;setPadding(0,dp(5),0,0)})
                tile.addView(txt(if(checks(d).any{it})"●" else "·",12,if(chosen)Color.WHITE else purple,true).apply{gravity=Gravity.CENTER;setPadding(0,dp(3),0,0)})
                rail.addView(tile,LinearLayout.LayoutParams(0,-2,1f).apply{setMargins(dp(2),0,dp(2),0)})
            };addView(rail)
        };space(12)
        // A friendly completion card, unlike the old dark/gold hero.
        card(purple){
            text("TODAY'S LITTLE WINS",10,Color.rgb(232,226,255),true);space(7)
            row{ text("$done / ${habits.size}",28,Color.WHITE,true);text("${percent(a)}% complete",13,Color.WHITE,true) }
            progress(done,habits.size,Color.WHITE,Color.rgb(90,76,171));space(8)
            text(if(done==habits.size)"You did it! Give yourself credit ✨" else "No perfect day needed. Just your next small step.",13,Color.WHITE,false)
        };space(14)
        row{ text("My routine",21,ink,true);spacer();text("See all  →",12,purple,true).apply{setOnClickListener{selectedPage="Routine";renderPage();renderNav()}} };space(8)
        habits.forEachIndexed{i,h->habitCard(i,h,a[i],selectedDate)}
        space(12)
        card(mint){text("A MOMENT FOR YOU",10,Color.rgb(55,130,104),true);space(5);text("How are you feeling today?",18,ink,true);space(8);moodRow()}
        space(12);card{ text("YOUR BIG PICTURE",10,muted,true);text("Day ${dayNumber()} of 1,095",20,ink,true);text(phase(),12,purple,true);progress(dayNumber(),1095,purple,lilac);text("A 3-year journey, built one ordinary day at a time.",12,muted,false)}
    }
    private fun routinePage(){
        val a=checks();text("My routine",28,ink,true);text("Your daily promises, at your own pace.",14,muted,false);space(12)
        card{row{text("${a.count{it}} of ${habits.size} complete",18,ink,true);spacer();text("${percent(a)}%",18,purple,true)};space(8);progress(a.count{it},habits.size,purple,lilac)}
        space(12);text("DAILY HABITS",10,muted,true);space(8)
        habits.forEachIndexed{i,h->habitCard(i,h,a[i],selectedDate)}
        space(12);card{ text("EVENING REFLECTION",10,muted,true);space(6);text("What went well today?",18,ink,true)
            val e=edit("One thing I’m proud of…",prefs.getString("reflection_${selectedDate}","")?: "");addView(e,full());space(8)
            actionButton("Save reflection"){prefs.edit().putString("reflection_${selectedDate}",e.text.toString()).apply();toast("Reflection saved")}
        }
        space(10);actionButton("＋  Add a personal habit"){AlertDialog.Builder(this).setTitle("Personal habit").setMessage("The seven core RISEON habits are ready to track. Custom habits are coming in a later version.").setPositiveButton("Got it",null).show()}
    }
    private fun habitCard(i:Int,name:String,isDone:Boolean,d:LocalDate){
        val card=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL;gravity=Gravity.CENTER_VERTICAL;setPadding(dp(13),dp(12),dp(13),dp(12));background=shape(paper,18);elevation=dp(1).toFloat()}
        val icon=txt(habitIcons[i],22,ink,false).apply{gravity=Gravity.CENTER;background=shape(habitColors[i],15);setPadding(dp(10),dp(10),dp(10),dp(10))}
        card.addView(icon,LinearLayout.LayoutParams(dp(48),dp(48)))
        val info=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;setPadding(dp(12),0,dp(7),0)}
        info.addView(txt(name,14,ink,true))
        info.addView(txt(if(isDone)"Done for today · well done" else "A small promise to yourself",11,muted,false).apply{setPadding(0,dp(4),0,0)})
        card.addView(info,LinearLayout.LayoutParams(0,-2,1f))
        val check=txt(if(isDone)"✓" else "＋",21,if(isDone)Color.WHITE else purple,true).apply{gravity=Gravity.CENTER;background=shape(if(isDone)Color.rgb(91,190,151) else lilac,22)}
        card.addView(check,LinearLayout.LayoutParams(dp(38),dp(38)))
        card.setOnClickListener{val all=checks(d);all[i]=!all[i];saveChecks(all,d);check.scaleX=.85f;check.scaleY=.85f;check.animate().scaleX(1f).scaleY(1f).setDuration(170).start();if(all.all{it})toast("Routine complete! You showed up for yourself ✨");renderPage()}
        content.addView(card,full());space(7)
    }
    private fun journeyPage(){
        text("Your journey",28,ink,true);text("Three chapters. A whole new relationship with yourself.",14,muted,false);space(14)
        card(purple){text("YOU ARE ON DAY ${dayNumber()}",11,Color.WHITE,true);space(7);text(phase(),22,Color.WHITE,true);progress(dayNumber(),1095,Color.WHITE,Color.rgb(90,76,171));text("${dayNumber()} / 1,095 days • Keep growing",13,Color.WHITE,false)}
        space(14)
        val chapters=listOf(Triple("01","RESET & BUILD","Days 1–90","Build reliable routines, discipline, health foundations and self-trust.",peach),Triple("02","GROWTH & MASTERY","Days 91–365","Strengthen habits. Grow health, career, finances, relationships and inner life.",mint),Triple("03","LIFE TRANSFORMATION","Days 366–1,095","Make progress your lifestyle. Design your future and sustain meaningful change.",lilac))
        chapters.forEachIndexed{i,c->card(c.fifth){row{text(c.first,25,purple,true);spacer();text(c.third,11,muted,true)};space(8);text(c.second,19,ink,true);space(5);text(c.fourth,13,muted,false);space(10);text(if(dayNumber()>=listOf(1,91,366)[i])"✦  Your chapter is unlocked" else "○  A future chapter",12,purple,true);progress(dayNumber().coerceAtMost(listOf(90,365,1095)[i]),listOf(90,365,1095)[i],purple,lilac)};space(10)}
        card{ text("MILESTONES",10,muted,true);space(8);listOf(7 to "First week",30 to "One month",60 to "Two months",90 to "Foundation complete",365 to "One year of growth",1095 to "Life transformation").forEach{(d,n)->text((if(dayNumber()>=d)"✓  " else "○  ")+"Day $d · $n",14,if(dayNumber()>=d)purple else muted,true);space(5)}}
    }
    private fun insightsPage(){
        val today=LocalDate.now();val days=(0..29).map{today.minusDays(it.toLong())}.filter{it>=startDate()};val scores=days.map{percent(checks(it))}
        val total=days.sumOf{checks(it).count{v->v}};val possible=days.size*habits.size
        text("Your progress",28,ink,true);text("A kinder look at your consistency.",14,muted,false);space(14)
        card{ text("30-DAY CONSISTENCY",10,muted,true);space(4);text(if(possible==0) "0%" else "${total*100/possible}%",38,purple,true);text("$total of $possible habit check-ins",13,muted,false);progress(total,possible.coerceAtLeast(1),purple,lilac)}
        space(10);row{metric("ACTIVE DAYS"," ${days.count{percent(checks(it))>0}}");metric("BEST DAY"," ${scores.maxOrNull()?:0}%")}
        space(10);card{ text("YOUR LAST 30 DAYS",10,muted,true);space(8);val grid=GridLayout(this@MainActivity).apply{columnCount=7};days.reversed().forEach{d->val p=percent(checks(d));val v=View(this@MainActivity).apply{background=shape(if(p==100)Color.rgb(83,190,150)else if(p>0)Color.rgb(190,174,246)else Color.rgb(238,236,244),8);contentDescription="$d $p percent"};grid.addView(v,GridLayout.LayoutParams().apply{width=0;height=dp(26);columnSpec=GridLayout.spec(GridLayout.UNDEFINED,1f);setMargins(dp(2),dp(2),dp(2),dp(2))})};addView(grid);space(8);text("Green = full routine · Lilac = some progress · Pale = rest or missed",11,muted,false)}
        space(10);card{ text("HABIT SCORECARD",10,muted,true);space(8);habits.forEachIndexed{i,h->val rate=if(days.isEmpty())0 else days.count{checks(it)[i]}*100/days.size;text(h,13,ink,true);space(4);progress(rate,100,purple,lilac);space(6)}}
        space(10);card{ text("A NOTE FROM RISEON",10,muted,true);space(6);text("Your data is a guide, not a grade. Find one habit to make easier next week.",15,ink,true)}
    }
    private fun goalsPage(){
        text("Your goals",28,ink,true);text("Turn a wish into a next step.",14,muted,false);space(12)
        val categories=listOf("Health & fitness","Career & growth","Money & freedom","Family & relationships","Inner peace","Personal mastery")
        categories.forEachIndexed{i,c->val key="goal_${i}_";card(if(i%3==0)mint else if(i%3==1)lilac else peach){
            text(c.uppercase(Locale.ENGLISH),10,muted,true);space(6)
            val title=edit("What do you want to achieve?",prefs.getString(key+"title",prefs.getString("goal_$c",""))?:"")
            val current=edit("Current progress (number)",prefs.getString(key+"current","")?:"")
            val target=edit("Target (same unit)",prefs.getString(key+"target","")?:"")
            val deadline=edit("Deadline e.g. 31/12/2027",prefs.getString(key+"deadline","")?:"")
            addView(title,full());space(6);row{addView(current,LinearLayout.LayoutParams(0,dp(48),1f));addView(target,LinearLayout.LayoutParams(0,dp(48),1f).apply{leftMargin=dp(6)})};space(6);addView(deadline,full());space(8)
            val cur=current.text.toString().toDoubleOrNull()?:0.0;val tar=target.text.toString().toDoubleOrNull()?:0.0;val pct=if(tar>0)(cur/tar*100).toInt().coerceIn(0,100)else 0
            text(if(tar>0)"$pct% progress" else "Set a target to track your progress",12,purple,true);progress(pct,100,purple,lilac)
            actionButton("Save goal"){prefs.edit().putString(key+"title",title.text.toString()).putString(key+"current",current.text.toString()).putString(key+"target",target.text.toString()).putString(key+"deadline",deadline.text.toString()).putString("goal_$c",title.text.toString()).apply();toast("Goal saved")}
        };space(9)}
    }
    private fun coachPage(){
        text("Your daily coach",28,ink,true);text("Pause. Check in. Find your next small step.",14,muted,false);space(12)
        card(mint){text("HOW ARE YOU FEELING?",10,Color.rgb(55,130,104),true);space(7);moodRow()}
        space(12);card(lilac){text("A 2-MINUTE RESET",10,purple,true);space(7);text("Drop your shoulders. Take five slow breaths. Name one thing you can control today, and one tiny action you can start now.",16,ink,true)}
        space(12);card{ text("YOUR DAILY FOCUS",10,muted,true);space(7);val key="one_thing_${LocalDate.now()}";val e=edit("What would make today meaningful?",prefs.getString(key,"")?:"");addView(e,full());space(8);actionButton("Save my focus"){prefs.edit().putString(key,e.text.toString()).apply();toast("Focus saved")}}
        space(12);card(peach){text("WHEN THE DAY GOES OFF TRACK",10,Color.rgb(160,100,55),true);space(7);text("You haven't failed. Shrink the plan, not your self-respect. Pick one five-minute action, do it, and let that be your restart.",16,ink,true)}
        space(12);card{ text("CELEBRATE YOUR MILESTONES",10,muted,true);space(8);listOf(7 to "First week",30 to "One month",90 to "Foundation built",365 to "One year of growth",1095 to "Transformation").forEach{(d,n)->text((if(dayNumber()>=d)"✦  " else "○  ")+"Day $d · $n",14,if(dayNumber()>=d)purple else muted,true);space(5)}}
    }
    private fun moodRow(){val moods=listOf("😊","🙂","😐","😓","😔");val names=listOf("Great","Calm","Okay","Stressed","Low");val saved=prefs.getString("mood_${LocalDate.now()}","");val row=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.HORIZONTAL};moods.forEachIndexed{i,m->val v=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.VERTICAL;gravity=Gravity.CENTER;background=shape(if(saved==names[i])purple else paper,15);setPadding(dp(3),dp(9),dp(3),dp(8));setOnClickListener{prefs.edit().putString("mood_${LocalDate.now()}",names[i]).apply();toast("Mood check-in saved");renderPage()}};v.addView(txt(m,23,ink,false).apply{gravity=Gravity.CENTER});v.addView(txt(names[i],9,if(saved==names[i])Color.WHITE else muted,false).apply{gravity=Gravity.CENTER});row.addView(v,LinearLayout.LayoutParams(0,dp(58),1f).apply{setMargins(dp(2),0,dp(2),0)})};addView(row)}
    private fun metric(name:String,value:String){val c=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.VERTICAL;background=shape(paper,18);setPadding(dp(12),dp(14),dp(12),dp(14))};c.addView(txt(name,10,muted,true));c.addView(txt(value,22,purple,true).apply{setPadding(0,dp(5),0,0)});(targetLayout?:content).addView(c,LinearLayout.LayoutParams(0,-2,1f).apply{setMargins(dp(3),0,dp(3),0)})}
    private fun card(color:Int=paper,block:LinearLayout.()->Unit){val c=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;setPadding(dp(16),dp(16),dp(16),dp(16));background=shape(color,22);elevation=dp(1).toFloat()};val previous=targetLayout;targetLayout=c;c.block();targetLayout=previous;content.addView(c,full())}
    private fun text(s:String,size:Int,color:Int,bold:Boolean){(targetLayout?:content).addView(txt(s,size,color,bold),full())}
    private fun txt(s:String,size:Int,color:Int,bold:Boolean)=TextView(this).apply{text=s;textSize=size.toFloat();setTextColor(color);typeface=if(bold)Typeface.create("sans-serif",Typeface.BOLD)else Typeface.create("sans-serif",Typeface.NORMAL);includeFontPadding=true}
    private fun edit(hintText:String,value:String)=EditText(this).apply{hint=hintText;setHintTextColor(muted);setTextColor(ink);textSize=13f;singleLine=true;background=shape(bg,12);setPadding(dp(12),dp(10),dp(12),dp(10));setText(value)}
    private fun progress(v:Int,max:Int,fg:Int,bgColor:Int){val p=ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal).apply{this.max=max.coerceAtLeast(1);progress=v.coerceIn(0,this.max);progressTintList=android.content.res.ColorStateList.valueOf(fg);progressBackgroundTintList=android.content.res.ColorStateList.valueOf(bgColor)};(targetLayout?:content).addView(p,LinearLayout.LayoutParams(-1,dp(8)));space(5)}
    private fun actionButton(s:String,act:()->Unit){val b=Button(this).apply{text=s;textSize=12f;typeface=Typeface.DEFAULT_BOLD;setTextColor(purple);background=shape(lilac,14);minHeight=dp(46);setOnClickListener{act()}};addView(b,full())}
    private fun row(block:LinearLayout.()->Unit){val r=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL;gravity=Gravity.CENTER_VERTICAL};r.block();addView(r,full())}
    private fun spacer(){(targetLayout?:content).addView(View(this),LinearLayout.LayoutParams(0,1))}
    private fun space(n:Int){(targetLayout?:content).addView(View(this),LinearLayout.LayoutParams(1,dp(n.coerceAtLeast(2))))}
    private fun full()=LinearLayout.LayoutParams(-1,-2)
    private fun dp(v:Int)=(v*resources.displayMetrics.density).toInt()
    private fun shape(color:Int,radius:Int)=GradientDrawable().apply{setColor(color);cornerRadius=dp(radius).toFloat()}
    private fun toast(s:String)=Toast.makeText(this,s,Toast.LENGTH_SHORT).show()
}
