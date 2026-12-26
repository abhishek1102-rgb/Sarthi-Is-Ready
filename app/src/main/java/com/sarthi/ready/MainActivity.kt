package com.sarthi.ready

import android.app.Activity
import android.os.Bundle
import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.view.Gravity
import android.view.View
import android.widget.*
import android.graphics.drawable.GradientDrawable

class MainActivity : Activity() {
    private val ink = Color.rgb(37, 48, 61)
    private val muted = Color.rgb(113, 125, 137)
    private val bg = Color.rgb(247, 248, 250)
    private val prefs by lazy { getSharedPreferences("riseon_data", Context.MODE_PRIVATE) }
    private var page = "Today"
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout
    private lateinit var nav: LinearLayout

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = bg
        window.navigationBarColor = bg
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
        showApp()
    }

    private fun showApp() {
        root = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.VERTICAL; setBackgroundColor(bg) }
        val scroll = ScrollView(this)
        content = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(20), dp(20), dp(20), dp(24)) }
        scroll.addView(content)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        nav = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.HORIZONTAL; setPadding(dp(6), dp(8), dp(6), dp(8)); setBackgroundColor(Color.WHITE) }
        root.addView(nav, LinearLayout.LayoutParams(-1, dp(66)))
        setContentView(root)
        render()
    }

    private fun render() {
        content.removeAllViews(); nav.removeAllViews()
        when(page) {
            "Today" -> today()
            "Routines" -> routines()
            "Journey" -> journey()
            "Insights" -> insights()
            "Goals" -> goals()
            "Coach" -> coach()
        }
        listOf("Today","Routines","Journey","Insights","Goals","Coach").forEach { label ->
            val b = TextView(this@MainActivity).apply { text = label; textSize = 11f; gravity = Gravity.CENTER; setTextColor(if(page==label) Color.rgb(89,91,190) else muted); setPadding(dp(2),dp(8),dp(2),dp(8)) }
            nav.addView(b, LinearLayout.LayoutParams(0,-1,1f)); b.setOnClickListener { page=label; render() }
        }
    }

    private fun today() {
        text(content,"RISEON",12,Color.rgb(99,101,195),true)
        text(content,"Rise every day.",29,ink,true)
        text(content,"A little progress is still progress.",14,muted,false)
        space(content,18)
        card(content,Color.rgb(232,231,250)) {
            text(this,"YOUR RESET JOURNEY",11,Color.rgb(99,88,171),true)
            text(this,"Day ${prefs.getInt("day",1)} of 90",25,ink,true)
            text(this,"Build a life that feels better, one routine at a time.",14,muted,false)
            space(this,12)
            val progress = ProgressBar(this@MainActivity,null,android.R.attr.progressBarStyleHorizontal).apply { max=90; progress=prefs.getInt("day",1); progressTintList=android.content.res.ColorStateList.valueOf(Color.rgb(115,108,205)) }
            addView(progress,LinearLayout.LayoutParams(-1,dp(8)))
            space(this,8); text(this,"RESET  •  GROW  •  TRANSFORM",10,Color.rgb(99,88,171),true)
        }
        heading(content,"Today's rhythm","Small wins, stacked together")
        val habits=listOf("Move your body","Mindful minutes","Read & learn","Eat with intention","Plan tomorrow")
        habits.forEachIndexed { i,h ->
            val key="habit_${java.time.LocalDate.now()}_$i"
            card(content,Color.WHITE) {
                val row=LinearLayout(this@MainActivity).apply { orientation=LinearLayout.HORIZONTAL; gravity=Gravity.CENTER_VERTICAL }
                val cb=CheckBox(this@MainActivity).apply { text=h; textSize=15f; setTextColor(ink); isChecked=prefs.getBoolean(key,false); buttonTintList=android.content.res.ColorStateList.valueOf(Color.rgb(116,109,201)); setOnCheckedChangeListener { _,v -> prefs.edit().putBoolean(key,v).apply(); updateScore() } }
                row.addView(cb,LinearLayout.LayoutParams(-1,-2)); addView(row)
            }
        }
        heading(content,"Daily note","How do you want today to feel?")
        val note=EditText(this@MainActivity).apply { hint="Write a thought, intention or gratitude…"; textSize=14f; minLines=3; setPadding(dp(14),dp(12),dp(14),dp(12)); setBackground(round(Color.WHITE,18)); setText(prefs.getString("note_${java.time.LocalDate.now()}","")) }
        content.addView(note,LinearLayout.LayoutParams(-1,-2)); note.setOnFocusChangeListener { _,focus -> if(!focus)prefs.edit().putString("note_${java.time.LocalDate.now()}",note.text.toString()).apply() }
        val btn=button("Save today's reflection"); content.addView(btn); btn.setOnClickListener { prefs.edit().putString("note_${java.time.LocalDate.now()}",note.text.toString()).apply(); Toast.makeText(this@MainActivity,"Reflection saved 🌱",Toast.LENGTH_SHORT).show() }
    }
    private fun updateScore() { }
    private fun routines() {
        heading(content,"Your routines","Make the ordinary feel intentional.")
        listOf("Morning reset","Movement & strength","Focus time","Evening wind-down").forEach { name ->
            card(content,Color.WHITE) { text(this,name,17,ink,true); text(this,"A repeatable routine for a steadier day.",13,muted,false); space(this,8)
                val edit=EditText(this@MainActivity).apply { hint="Add your routine steps"; textSize=13f; setText(prefs.getString("routine_$name","")); minLines=2; setBackground(round(bg,14)); setPadding(dp(12),dp(8),dp(12),dp(8)) }; addView(edit)
                val save=button("Save routine"); addView(save); save.setOnClickListener { prefs.edit().putString("routine_$name",edit.text.toString()).apply(); Toast.makeText(this@MainActivity,"Routine saved",0).show() }
            }
        }
    }
    private fun journey() {
        heading(content,"The bigger picture","Three chapters. One evolving you.")
        val phases=listOf("01  RESET","Days 1–90","Create foundations: consistency, energy, self-trust.",Color.rgb(235,231,250),"02  GROWTH & MASTERY","Days 91–365","Strengthen habits, skills and personal systems.",Color.rgb(225,242,235),"03  LIFE TRANSFORMATION","Days 366–1,095","Make your growth a way of life.",Color.rgb(252,237,222))
        for(i in 0..2) card(content,phases[i*4+3] as Int) { text(this,phases[i*4] as String,11,Color.rgb(100,94,175),true); text(this,phases[i*4+1] as String,23,ink,true); text(this,phases[i*4+2] as String,14,muted,false) }
        card(content,Color.WHITE) { text(this,"Move your day forward",16,ink,true); val row=LinearLayout(this@MainActivity); val b=button("−"); val v=TextView(this@MainActivity).apply{text="${prefs.getInt("day",1)}";gravity=Gravity.CENTER;textSize=18f}; val plus=button("+  Day"); row.addView(b);row.addView(v,LinearLayout.LayoutParams(0,dp(48),1f));row.addView(plus);addView(row); b.setOnClickListener{prefs.edit().putInt("day",(prefs.getInt("day",1)-1).coerceAtLeast(1)).apply();render()};plus.setOnClickListener{prefs.edit().putInt("day",(prefs.getInt("day",1)+1).coerceAtMost(1095)).apply();render()} }
    }
    private fun insights() {
        heading(content,"Your insights","Notice the progress you might overlook.")
        val checks=(0..4).count { prefs.getBoolean("habit_${java.time.LocalDate.now()}_$it",false) }
        card(content,Color.rgb(232,231,250)){text(this,"TODAY'S HABIT SCORE",11,Color.rgb(99,88,171),true);text(this,"$checks / 5",30,ink,true);text(this,"Every check-in is a vote for the person you're becoming.",14,muted,false)}
        card(content,Color.WHITE){text(this,"Consistency over perfection",18,ink,true);text(this,"Your progress is saved on this device. Keep showing up, even when a day is imperfect.",14,muted,false)}
        heading(content,"Your focus","A simple weekly intention")
        val e=EditText(this@MainActivity).apply{hint="What matters most this week?";minLines=3;setText(prefs.getString("focus",""));setBackground(round(Color.WHITE,16));setPadding(dp(14),dp(12),dp(14),dp(12))}
        content.addView(e);val b=button("Save focus");content.addView(b);b.setOnClickListener{prefs.edit().putString("focus",e.text.toString()).apply();Toast.makeText(this@MainActivity,"Focus saved",0).show()}
    }
    private fun goals() {
        heading(content,"Goals that matter","Turn your future into small next steps.")
        card(content,Color.rgb(225,242,235)){text(this,"YOUR NORTH STAR",11,Color.rgb(61,132,103),true);text(this,"A healthier, happier, more intentional life.",22,ink,true);text(this,"Choose progress you can practice today.",14,muted,false)}
        val e=EditText(this@MainActivity).apply{hint="Write a goal you care about";minLines=2;setText(prefs.getString("goal",""));setBackground(round(Color.WHITE,16));setPadding(dp(14),dp(12),dp(14),dp(12))}
        content.addView(e);val b=button("Save my goal");content.addView(b);b.setOnClickListener{prefs.edit().putString("goal",e.text.toString()).apply();Toast.makeText(this@MainActivity,"Goal saved",0).show()}
        card(content,Color.WHITE){text(this,"Remember",17,ink,true);text(this,"A meaningful goal becomes manageable when you decide what the next tiny action is.",14,muted,false)}
    }
    private fun coach() {
        heading(content,"Your reset space","Pause. Breathe. Begin again.")
        card(content,Color.rgb(252,237,222)){text(this,"CHECK IN WITH YOURSELF",11,Color.rgb(163,109,58),true);text(this,"How are you arriving today?",21,ink,true);text(this,"No judgement. Just notice.",14,muted,false)}
        val moods=listOf("😊 Good","😌 Calm","😐 Okay","😓 Stretched","🌧 Low")
        moods.forEach { m -> val b=button(m);content.addView(b);b.setOnClickListener{prefs.edit().putString("mood_${java.time.LocalDate.now()}",m).apply();Toast.makeText(this@MainActivity,"Check-in saved",0).show()} }
        heading(content,"One-minute reset","Try this before your next task")
        card(content,Color.WHITE){text(this,"1. Unclench your jaw and shoulders.\n2. Take five slow breaths.\n3. Ask: what is the next kind, useful step?\n4. Do only that.",15,ink,false)}
    }
    private fun heading(parent:LinearLayout,title:String,sub:String){space(parent,20);text(parent,title,22,ink,true);text(parent,sub,13,muted,false);space(parent,10)}
    private fun text(parent:LinearLayout,s:String,size:Int,color:Int,bold:Boolean){val t=TextView(this@MainActivity).apply{text=s;textSize=size.toFloat();setTextColor(color);if(bold)setTypeface(null,Typeface.BOLD);setPadding(0,dp(4),0,dp(4))};parent.addView(t)}
    private fun card(parent:LinearLayout,color:Int,block:LinearLayout.()->Unit){val c=LinearLayout(this@MainActivity).apply{orientation=LinearLayout.VERTICAL;setPadding(dp(18),dp(16),dp(18),dp(16));background=round(color,22)};c.block();val lp=LinearLayout.LayoutParams(-1,-2);lp.bottomMargin=dp(12);parent.addView(c,lp)}
    private fun button(s:String)=TextView(this@MainActivity).apply{text=s;textSize=14f;gravity=Gravity.CENTER;setTextColor(Color.WHITE);setTypeface(null,Typeface.BOLD);setPadding(dp(14),dp(12),dp(14),dp(12));background=round(Color.rgb(111,105,194),14)}
    private fun round(color:Int,r:Int)=GradientDrawable().apply{setColor(color);cornerRadius=dp(r).toFloat()}
    private fun space(parent:LinearLayout,h:Int){parent.addView(View(this),LinearLayout.LayoutParams(1,dp(h)))}
    private fun dp(n:Int)= (n*resources.displayMetrics.density).toInt()
}