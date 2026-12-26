package com.sarthi.ready

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.*
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.time.format.TextStyle
import java.util.Locale

class MainActivity : Activity() {
    private val gold = Color.rgb(255, 198, 52)
    private val teal = Color.rgb(255, 225, 145)
    private val line = Color.rgb(45, 45, 49)
    private val bg = Color.rgb(8, 8, 10)
    private val panel = Color.rgb(20, 20, 23)
    private val panel2 = Color.rgb(30, 30, 34)
    private val white = Color.rgb(250, 248, 242)
    private val muted = Color.rgb(158, 157, 151)
    private val habits = listOf("Morning routine", "Exercise / movement", "Healthy meals", "Focused work", "Learning / growth", "Spiritual practice", "Evening review")
    private val pages = listOf("Today", "Routine", "Journey", "Goals", "Insights", "Coach")
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout
    private lateinit var nav: LinearLayout
    private var selectedPage = "Today"
    private val prefs by lazy { getSharedPreferences("sarthi_data", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) { super.onCreate(savedInstanceState); selectedPage = savedInstanceState?.getString("page") ?: "Today"; buildShell(); renderPage() }
    override fun onSaveInstanceState(outState: Bundle) { outState.putString("page", selectedPage); super.onSaveInstanceState(outState) }
    private fun startDate(): LocalDate { val saved = prefs.getString("start_date", null); if (saved != null) return LocalDate.parse(saved); val today = LocalDate.now(); prefs.edit().putString("start_date", today.toString()).apply(); return today }
    private fun dayNumber(): Int = (ChronoUnit.DAYS.between(startDate(), LocalDate.now()) + 1).toInt().coerceIn(1, 1095)
    private fun phaseName(day: Int = dayNumber()): String = when { day <= 90 -> "PHASE 1 • RESET"; day <= 365 -> "PHASE 2 • GROWTH & MASTERY"; else -> "PHASE 3 • LIFE TRANSFORMATION" }
    private fun phaseRange(day: Int = dayNumber()): String = when { day <= 90 -> "Days 1–90 • Build your foundation"; day <= 365 -> "Days 91–365 • Expand, strengthen, master"; else -> "Days 366–1,095 • Design the life you want" }
    private fun phaseProgress(day: Int = dayNumber()): Int = when { day <= 90 -> day * 100 / 90; day <= 365 -> (day - 90) * 100 / 275; else -> (day - 365) * 100 / 730 }
    private fun dateKey(date: LocalDate = LocalDate.now()) = "day_$date"
    private fun checksFor(date: LocalDate = LocalDate.now()): BooleanArray { val arr = prefs.getString(dateKey(date), null)?.let { JSONArray(it) } ?: JSONArray(); return BooleanArray(habits.size) { i -> arr.optBoolean(i, false) } }
    private fun saveChecks(done: BooleanArray, date: LocalDate = LocalDate.now()) { val arr = JSONArray(); done.forEach { arr.put(it) }; prefs.edit().putString(dateKey(date), arr.toString()).apply() }
    private fun score(done: BooleanArray) = done.count { it } * 100 / habits.size

    private fun buildShell() {
        window.statusBarColor = bg; window.navigationBarColor = bg
        val shell = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setBackgroundColor(bg) }; root = shell
        // Persistent premium brand rail: keeps every screen connected to the RISEON experience.
        val brandRail = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(20), dp(12), dp(20), dp(10)); setBackgroundColor(bg)
        }
        val brand = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        brand.addView(TextView(this).apply { text = "RISEON  ✦"; textSize = 18f; letterSpacing = .08f; typeface = Typeface.create("sans-serif", Typeface.BOLD); setTextColor(gold) })
        brand.addView(TextView(this).apply { text = "RISE EVERY DAY"; textSize = 9f; letterSpacing = .18f; typeface = Typeface.DEFAULT_BOLD; setTextColor(muted); setPadding(0, dp(2), 0, 0) })
        brandRail.addView(brand, LinearLayout.LayoutParams(0, -2, 1f))
        brandRail.addView(TextView(this).apply {
            text = "DAY " + dayNumber().toString().padStart(2, '0'); textSize = 11f; typeface = Typeface.DEFAULT_BOLD
            setTextColor(gold); gravity = Gravity.CENTER; setPadding(dp(12), dp(8), dp(12), dp(8)); background = rounded(Color.rgb(35,29,18), 18)
        })
        shell.addView(brandRail, LinearLayout.LayoutParams(-1, -2))
        val scroll = ScrollView(this).apply { setFillViewport(false); setBackgroundColor(bg); clipToPadding = false }
        content = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(18), dp(14), dp(18), dp(18)) }; scroll.addView(content)
        shell.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        nav = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setBackgroundColor(Color.rgb(13,13,15)); setPadding(dp(8), dp(8), dp(8), dp(9)) }; shell.addView(nav, LinearLayout.LayoutParams(-1, dp(68)))
        setContentView(shell); renderNav()
    }
    private fun renderNav() { nav.removeAllViews(); val icons = listOf("◈", "✓", "▦", "◎", "↗", "✦"); pages.forEachIndexed { i, page ->
        val active = page == selectedPage; val item = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER; setPadding(0, dp(3), 0, dp(2)); background = if (active) rounded(Color.rgb(43, 35, 19), 13) else null; contentDescription = "$page tab"; setOnClickListener { selectedPage = page; renderPage(); renderNav() } }
        item.addView(TextView(this).apply { text = icons[i]; textSize = 20f; gravity = Gravity.CENTER; setTextColor(if (active) gold else muted) })
        item.addView(TextView(this).apply { text = page; textSize = 10f; gravity = Gravity.CENTER; setTextColor(if (active) gold else muted); if (active) typeface = Typeface.DEFAULT_BOLD })
        nav.addView(item, LinearLayout.LayoutParams(0, -1, 1f)) } }
    private fun renderPage() {
        content.removeAllViews()
        when (selectedPage) { "Today" -> homePage(); "Routine" -> routinePage(); "Journey" -> journeyPage(); "Goals" -> goalsPage(); "Insights" -> insightsPage(); "Coach" -> coachPage() }
        animatePageEntrance()
    }
    // Subtle staggered entrance: makes each screen feel lively without blocking touch or adding heavy libraries.
    private fun animatePageEntrance() {
        content.post {
            val children = content.childrenViews()
            children.forEachIndexed { index, view ->
                view.alpha = 0f
                view.translationY = dp(16).toFloat()
                view.animate().alpha(1f).translationY(0f)
                    .setStartDelay((index.coerceAtMost(8) * 38L))
                    .setDuration(300L)
                    .setInterpolator(android.view.animation.DecelerateInterpolator())
                    .start()
            }
        }
    }
    private fun LinearLayout.childrenViews(): List<View> = (0 until childCount).map { getChildAt(it) }
    private fun animateTap(view: View) {
        view.animate().scaleX(.97f).scaleY(.97f).setDuration(80).withEndAction {
            view.animate().scaleX(1f).scaleY(1f).setDuration(150).start()
        }.start()
    }

    private fun homePage() {
        val hour = java.time.LocalTime.now().hour
        val greeting = when { hour < 12 -> "GOOD MORNING"; hour < 17 -> "GOOD AFTERNOON"; else -> "GOOD EVENING" }
        val day = dayNumber(); val done = checksFor(); val pct = score(done)
        label("RISEON  ✦  RISE EVERY DAY", 11, gold, true); space(7)
        val hero = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; setPadding(dp(21),dp(25),dp(21),dp(23))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,intArrayOf(Color.rgb(18,18,20),Color.rgb(45,37,20),Color.rgb(28,28,30))).apply { cornerRadius=dp(26).toFloat() }
        }
        hero.addView(TextView(this).apply { text=greeting; textSize=11f; typeface=Typeface.DEFAULT_BOLD; setTextColor(Color.rgb(255,220,126)); letterSpacing=.12f },full())
        hero.addView(TextView(this).apply { text="RISE.\nTODAY."; textSize=34f; typeface=Typeface.DEFAULT_BOLD; setTextColor(Color.WHITE); setPadding(0,dp(8),0,dp(7)) },full())
        hero.addView(TextView(this).apply { text="Build the life you want—one promise at a time."; textSize=14f; setTextColor(Color.rgb(222,218,208)) },full()); space(18)
        val stats=LinearLayout(this).apply { orientation=LinearLayout.HORIZONTAL; gravity=Gravity.CENTER_VERTICAL }
        stats.addView(TextView(this).apply { text="DAY $day"; textSize=22f; typeface=Typeface.DEFAULT_BOLD; setTextColor(Color.WHITE) },LinearLayout.LayoutParams(0,-2,1f))
        stats.addView(TextView(this).apply { text="$pct% COMPLETE"; textSize=12f; typeface=Typeface.DEFAULT_BOLD; setTextColor(Color.rgb(255,220,126)) })
        hero.addView(stats,full())
        val p=ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal).apply { max=habits.size; progress=done.count{it}; progressTintList=android.content.res.ColorStateList.valueOf(Color.rgb(255,210,92)); progressBackgroundTintList=android.content.res.ColorStateList.valueOf(Color.argb(70,255,255,255)) }
        hero.addView(p,LinearLayout.LayoutParams(-1,dp(8)).apply { topMargin=dp(12); bottomMargin=dp(9) })
        hero.addView(TextView(this).apply { text=phaseName(day); textSize=11f; typeface=Typeface.DEFAULT_BOLD; setTextColor(Color.WHITE) },full())
        content.addView(hero,full()); space(17)
        val focusKey="one_thing_${LocalDate.now()}"
        card {
            label("✦  YOUR ONE BIG THING",11,gold,true)
            label("What would make today meaningful?",18,white,true); space(7)
            val focus=EditText(this@MainActivity).apply { hint="Choose your most important action…"; setHintTextColor(muted); setTextColor(white); textSize=14f; background=rounded(panel2,13); setPadding(dp(13),dp(12),dp(13),dp(12)); setText(prefs.getString(focusKey,"")) }
            addView(focus,full()); space(8)
            button("SAVE TODAY'S FOCUS  →") { prefs.edit().putString(focusKey,focus.text.toString()).apply(); Toast.makeText(this@MainActivity,"Your focus is set",Toast.LENGTH_SHORT).show() }
        }; space(14)
        label("YOUR DAILY MOMENTUM",11,gold,true); label("Small wins. Big change.",23,white,true); space(9)
        val mini=LinearLayout(this).apply { orientation=LinearLayout.HORIZONTAL }
        listOf("DONE" to "${done.count{it}} / ${habits.size}","STREAK" to "${currentStreak()} days","PHASE" to if(day<=90) "RESET" else if(day<=365) "GROW" else "TRANSFORM").forEach { pair ->
            val tile=LinearLayout(this).apply { orientation=LinearLayout.VERTICAL; setPadding(dp(12),dp(13),dp(12),dp(13)); background=rounded(panel2,16); addView(TextView(this@MainActivity).apply{text=pair.first;textSize=10f;typeface=Typeface.DEFAULT_BOLD;setTextColor(muted)},full()); addView(TextView(this@MainActivity).apply{text=pair.second;textSize=19f;typeface=Typeface.DEFAULT_BOLD;setTextColor(gold);setPadding(0,dp(5),0,0)},full()) }
            mini.addView(tile,LinearLayout.LayoutParams(0,-2,1f).apply{setMargins(dp(3),0,dp(3),0)})
        }; content.addView(mini,full()); space(16)
        card {
            label("TODAY'S ROUTINE",11,gold,true); label(if(pct==100) "You showed up for yourself. Brilliant." else "Keep your promises to yourself.",19,white,true)
            label("${done.count{it}} of ${habits.size} habits complete",13,muted,false); progress(done.count{it},habits.size)
            button(if(pct==100) "CELEBRATE TODAY  ✦" else "CONTINUE MY ROUTINE  →") { selectedPage="Routine";renderPage();renderNav() }
        }; space(14)
        label("YOUR RISEON SPACE",11,gold,true)
        val quick=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL}
        listOf(("✓" to "Routine") to "Routine",("↗" to "Journey") to "Journey",("◎" to "Goals") to "Goals",("▦" to "Insights") to "Insights").forEach { entry ->
            val tile=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL;gravity=Gravity.CENTER;setPadding(dp(5),dp(14),dp(5),dp(14));background=rounded(panel2,15);setOnClickListener{selectedPage=entry.second;renderPage();renderNav()}}
            tile.addView(TextView(this).apply{text=entry.first.first;textSize=23f;gravity=Gravity.CENTER;setTextColor(gold)},full())
            tile.addView(TextView(this).apply{text=entry.first.second;textSize=10f;gravity=Gravity.CENTER;typeface=Typeface.DEFAULT_BOLD;setTextColor(white);setPadding(0,dp(5),0,0)},full())
            quick.addView(tile,LinearLayout.LayoutParams(0,-2,1f).apply{setMargins(dp(3),0,dp(3),0)})
        }; content.addView(quick,full()); space(14)
        card { label("A NOTE TO YOURSELF",11,gold,true); label("You don’t need a perfect day. You need one honest step, repeated.",18,white,true); label("Rise again. Every day.",13,muted,false) }
        space(12); label("Your progress is saved on this device.",11,muted,false)
    }
    private fun currentStreak(): Int {
        var streak=0; var date=LocalDate.now()
        if(checksFor(date).none{it}) date=date.minusDays(1)
        while(streak<1095 && date>=startDate() && checksFor(date).all{it}) { streak++; date=date.minusDays(1) }
        return streak
    }
    private fun routinePage() {
        val done=checksFor(); val pct=score(done); val day=dayNumber()
        label("YOUR DAILY RESET  ✦",11,gold,true); label("Show up for yourself.",29,white,true)
        label(LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("EEEE, d MMMM")),14,muted,false); space(12)
        card {
            label("DAILY MOMENTUM",11,gold,true); label("$pct%",38,gold,true); label("${done.count{it}} of ${habits.size} promises completed",14,white,true); progress(done.count{it},habits.size)
            label(if(pct==100) "✨ All done. You kept every promise today." else "One action at a time. You're building trust with yourself.",13,muted,false)
        }; space(14)
        label("YOUR PROMISES",11,gold,true); label("Tap a tile to check it off",13,muted,false); space(8)
        val colors=listOf(Color.rgb(38,34,25),Color.rgb(29,39,38),Color.rgb(42,36,27),Color.rgb(37,34,29),Color.rgb(30,39,31),Color.rgb(40,31,34),Color.rgb(34,36,39))
        // Compact two-column habit dashboard: more visual hierarchy, less scrolling.
        val habitGrid = GridLayout(this).apply { columnCount = 2; useDefaultMargins = false }
        habits.forEachIndexed { i, habit ->
            val tile = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_VERTICAL
                setPadding(dp(13), dp(14), dp(13), dp(13))
                background = rounded(if(done[i]) Color.rgb(24,63,43) else colors[i%colors.size], 18)
                setOnClickListener { animateTap(this); postDelayed({
                    val was = done[i]; done[i] = !was; saveChecks(done)
                    if(!was && done.all { it }) Toast.makeText(this@MainActivity,"✨ Routine complete! You rose to the occasion.",Toast.LENGTH_LONG).show()
                    renderPage()
                }, 100) }
            }
            val topRow = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
            topRow.addView(TextView(this@MainActivity).apply {
                text = listOf("☀","↗","♡","◉","✧","ॐ","☾")[i]; textSize = 23f; gravity = Gravity.CENTER
                setTextColor(if(done[i]) Color.rgb(120,230,165) else gold)
            }, LinearLayout.LayoutParams(0, dp(32), 1f))
            topRow.addView(TextView(this@MainActivity).apply {
                text = if(done[i]) "✓" else "＋"; textSize = 21f; typeface = Typeface.DEFAULT_BOLD
                setTextColor(if(done[i]) Color.rgb(120,230,165) else gold)
            })
            tile.addView(topRow, full())
            tile.addView(TextView(this@MainActivity).apply {
                text = habit; textSize = 13f; typeface = Typeface.DEFAULT_BOLD; setTextColor(white)
                setPadding(0, dp(8), 0, dp(3))
            }, full())
            tile.addView(TextView(this@MainActivity).apply {
                text = if(done[i]) "DONE • WELL DONE" else "DAILY COMMITMENT"
                textSize = 9f; typeface = Typeface.DEFAULT_BOLD
                setTextColor(if(done[i]) Color.rgb(120,230,165) else muted)
            }, full())
            habitGrid.addView(tile, GridLayout.LayoutParams().apply {
                width = 0; height = dp(106); columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f)
                setMargins(dp(3), dp(3), dp(3), dp(3))
            })
        }
        content.addView(habitGrid, full())
        space(8); card {
            label("DAILY REFLECTION",11,gold,true); label("What went well? What will I improve tomorrow?",17,white,true); space(7)
            val reflection=EditText(this@MainActivity).apply{hint="Write honestly. Progress begins with awareness.";setHintTextColor(muted);setTextColor(white);textSize=14f;minLines=4;setPadding(dp(14),dp(14),dp(14),dp(14));background=rounded(panel2,14);setText(prefs.getString("reflection_${LocalDate.now()}",""))}
            addView(reflection,full()); space(9)
            button("SAVE TODAY'S REFLECTION  ✓") { prefs.edit().putString("reflection_${LocalDate.now()}",reflection.text.toString()).apply();Toast.makeText(this@MainActivity,"Reflection saved",Toast.LENGTH_SHORT).show() }
        }
        space(12); label("Consistency beats perfection. Day $day is another chance to rise.",12,muted,false)
    }
    private fun journeyPage() {
        val day = dayNumber()
        val phase = when { day <= 90 -> "PHASE 1 • RESET"; day <= 365 -> "PHASE 2 • GROWTH & MASTERY"; else -> "PHASE 3 • LIFE TRANSFORMATION" }
        val phaseInfo = when { day <= 90 -> "Days 1–90 • Build your foundation"; day <= 365 -> "Days 91–365 • Expand and master"; else -> "Days 366–1,095 • Transform your life" }
        label("THE BIG PICTURE", 11, gold, true); label("Your evolution", 27, white, true)
        label("One day at a time. Your journey continues beyond the first 90 days.", 14, muted, false); space(14)
        card { label("YOUR CURRENT JOURNEY", 11, gold, true); label("DAY $day • $phase", 21, white, true); label(phaseInfo, 14, muted, false); progress(day, 1095); label("Journey started ${startDate()} • Day $day of 1,095", 13, muted, false) }
        space(14)
        label("THREE CHAPTERS. ONE TRANSFORMATION.", 11, gold, true); space(8)
        listOf(
            Triple("01  RESET", "DAYS 1–90", "Build discipline, daily structure, health foundations and self-trust."),
            Triple("02  GROWTH & MASTERY", "DAYS 91–365", "Strengthen habits. Grow your health, career, finances, relationships and inner life"),
            Triple("03  LIFE TRANSFORMATION", "DAYS 366–1,095", "Turn your goals into a lifestyle, design your future and sustain meaningful progress.")
        ).forEachIndexed { index, chapter ->
            val active = (index == 0 && day <= 90) || (index == 1 && day in 91..365) || (index == 2 && day > 365)
            card {
                val row = LinearLayout(this@MainActivity).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
                row.addView(TextView(this@MainActivity).apply { text = chapter.first; textSize = 15f; typeface = Typeface.DEFAULT_BOLD; setTextColor(if(active) gold else white) }, LinearLayout.LayoutParams(0,-2,1f))
                label(chapter.second, 10, if(active) gold else muted, true)
                addView(row, full()); space(7)
                label(chapter.third, 13, muted, false)
                if(active) { space(9); label("YOU ARE HERE  •  DAY $day", 10, gold, true) }
            }
            space(8)
        }
        button("VIEW FULL 3-YEAR ROADMAP  ▾") {
            AlertDialog.Builder(this@MainActivity).setTitle("RISEON • 3-Year Transformation").setMessage(
                "PHASE 1 • RESET (Days 1–90)\\nBuild discipline, reliable routines, health foundations and self-trust.\\n\\nPHASE 2 • GROWTH & MASTERY (Days 91–365)\\nStrengthen habits and improve health, career, finances, relationships, learning and spirituality with measurable goals and reviews.\\n\\nPHASE 3 • LIFE TRANSFORMATION (Days 366–1,095)\\nBuild your long-term life vision, annual goals, durable systems, meaningful milestones and identity-level habits.\\n\\nYour progress carries forward across all phases. The 90-day reset is the beginning—not the destination."
            ).setPositiveButton("CLOSE",null).show()
        }
        space(8); label("90-DAY CONSISTENCY MAP", 12, gold, true)
        label("Your first 90 days • Tap any square for its record", 13, muted, false); space(6)
        val grid = GridLayout(this).apply { columnCount = 10; setPadding(dp(5),dp(5),dp(5),dp(5)); background=rounded(panel,16) }
        for(i in 0 until 90) {
            val date=startDate().plusDays(i.toLong()); val pct=score(checksFor(date))
            val cell=TextView(this@MainActivity).apply {
                text=if(pct==100) "✓" else if(pct>0) "•" else "\${i+1}"
                textSize=if(pct>0) 12f else 9f; gravity=Gravity.CENTER
                setTextColor(if(pct==100) Color.rgb(130,235,170) else if(pct>0) gold else muted)
                background=rounded(if(pct==100) Color.rgb(24,55,39) else if(pct>0) Color.rgb(52,43,20) else if(date==LocalDate.now()) Color.rgb(43,43,49) else panel2,7)
                contentDescription="Day \${i+1}, \${date.format(java.time.format.DateTimeFormatter.ofPattern(\"d MMM\"))}: $pct percent"
                setOnClickListener { val d=checksFor(date); val details=habits.mapIndexedNotNull { ix,h -> if(d[ix]) "✓ $h" else null }; AlertDialog.Builder(this@MainActivity).setTitle("Day \${i+1} • "+date.format(java.time.format.DateTimeFormatter.ofPattern("d MMM yyyy"))+" • $pct%").setMessage(if(details.isEmpty()) "No habits completed. Open Routine to record this day." else details.joinToString("\n")).setPositiveButton("CLOSE",null).show() }
            }
            grid.addView(cell,GridLayout.LayoutParams().apply { width=0;height=dp(27);columnSpec=GridLayout.spec(GridLayout.UNDEFINED,1f);setMargins(dp(2),dp(2),dp(2),dp(2)) })
        }
        content.addView(grid,full()); space(6); label("✓ Full day   • Partial day   Dark = no check-in",11,muted,false)
    }
    private fun goalsPage() {
        label("DESIGN YOUR FUTURE", 11, gold, true); label("Life goals", 29, white, true)
        label("Set a target, track progress, and get a clear next step.", 14, muted, false); space(7)
        val categories = listOf("Health & energy", "Career & contribution", "Financial freedom", "Family & relationships", "Discipline & personal growth", "Spiritual practice")
        categories.forEachIndexed { index, category ->
            val prefix = "goal_${index}_"
            card {
                label(category.uppercase(Locale.getDefault()), 11, gold, true)
                val title = EditText(this@MainActivity).apply { hint="What do you want to achieve?"; setHintTextColor(muted); setTextColor(white); textSize=16f; background=rounded(panel2,12); setPadding(dp(12),dp(11),dp(12),dp(11)); setText(prefs.getString(prefix+"title",prefs.getString("goal_"+category,""))) }
                addView(title,full()); space(8)
                val fields=LinearLayout(this@MainActivity).apply { orientation=LinearLayout.HORIZONTAL }
                fun metricEdit(key:String,hint:String):EditText = EditText(this@MainActivity).apply { this.hint=hint; inputType=android.text.InputType.TYPE_CLASS_NUMBER or android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL; setHintTextColor(muted); setTextColor(white); textSize=14f; background=rounded(panel2,10); setPadding(dp(9),dp(8),dp(9),dp(8)); setText(prefs.getString(prefix+key,"")) }
                val current=metricEdit("current","Current")
                val target=metricEdit("target","Target")
                fields.addView(current,LinearLayout.LayoutParams(0,-2,1f).apply { setMargins(0,0,dp(6),0) })
                fields.addView(target,LinearLayout.LayoutParams(0,-2,1f).apply { setMargins(dp(6),0,0,0) })
                addView(fields,full()); space(7)
                val deadline=EditText(this@MainActivity).apply { hint="Deadline (e.g. 31/03/2027)"; setHintTextColor(muted); setTextColor(white); textSize=13f; background=rounded(panel2,10); setPadding(dp(10),dp(9),dp(10),dp(9)); setText(prefs.getString(prefix+"deadline","")) }
                addView(deadline,full()); space(7)
                val c=prefs.getString(prefix+"current","")?.toDoubleOrNull() ?: 0.0
                val t=prefs.getString(prefix+"target","")?.toDoubleOrNull() ?: 0.0
                val p=if(t>0) (c/t*100).toInt().coerceIn(0,100) else 0
                val remaining=if(t>c) t-c else 0.0
                val deadlineDate=prefs.getString(prefix+"deadline","")?.let { runCatching { LocalDate.parse(it,java.time.format.DateTimeFormatter.ofPattern("d/M/yyyy")) }.getOrNull() }
                val daysLeft=deadlineDate?.let { ChronoUnit.DAYS.between(LocalDate.now(),it).toInt() }
                label(if(t>0) "$p% complete • $c / $t" else "Add current and target values to activate tracking",13,if(t>0)gold else muted,true)
                progress(p,100)
                if(t>0) { label(if(remaining==0.0) "🎯 Target reached. Set your next milestone." else "Remaining: $remaining units",13,white,true); label(when { daysLeft==null -> "Add a deadline to see whether your target is time-bound."; daysLeft<0 -> "Deadline passed. Review the target and choose a fresh date."; daysLeft==0 -> "Deadline is today. Focus on your next measurable step."; else -> "$daysLeft days left • Aim for about ${"%.2f".format(Locale.US,remaining/daysLeft.coerceAtLeast(1))} units per day to close the gap." },12,muted,false) }
                button("SAVE GOAL & PROGRESS") { prefs.edit().putString(prefix+"title",title.text.toString()).putString(prefix+"current",current.text.toString()).putString(prefix+"target",target.text.toString()).putString(prefix+"deadline",deadline.text.toString()).putString("goal_"+category,title.text.toString()).apply(); Toast.makeText(this@MainActivity,"Goal and progress saved",Toast.LENGTH_SHORT).show(); renderPage() }
            }; space(10)
        }
        card { label("YOUR GOAL → YOUR NEXT ACTION",12,gold,true); label("Keep the same unit for current and target (kg, ₹, books, hours, etc.). Update your current value weekly. RISEON shows completion, remaining gap and deadline pace. Use the insight to adjust the plan—not as a judgment.",13,muted,false) }
    }
    private fun insightsPage() {
        val today=LocalDate.now(); val start=startDate()
        val elapsed=ChronoUnit.DAYS.between(start,today).toInt().coerceIn(0,89)+1
        val dates=(0 until elapsed).map { start.plusDays(it.toLong()) }
        val total=dates.sumOf { checksFor(it).count { yes -> yes } }; val possible=elapsed*habits.size
        val overall=if(possible==0) 0 else total*100/possible
        val scores=dates.map { score(checksFor(it)) }; val full=scores.count { it==100 }; val active=scores.count { it>0 }
        val last7=(0..6).map { today.minusDays(it.toLong()) }.filter { it>=start }.map { score(checksFor(it)) }
        val prior7=(7..13).map { today.minusDays(it.toLong()) }.filter { it>=start }.map { score(checksFor(it)) }
        val week=if(last7.isEmpty()) 0 else last7.average().toInt(); val prior=if(prior7.isEmpty()) 0 else prior7.average().toInt(); val change=week-prior
        val rates=habits.mapIndexed { i,name -> name to (dates.count { checksFor(it)[i] }*100/elapsed) }
        val best=rates.maxByOrNull { it.second } ?: (habits.first() to 0); val focus=rates.minByOrNull { it.second } ?: (habits.last() to 0)
        var streak=0; var cursor=today; if(checksFor(cursor).none { it }) cursor=cursor.minusDays(1)
        while(streak<90 && cursor>=start && checksFor(cursor).all { it }) { streak++; cursor=cursor.minusDays(1) }
        label("RISEON  /  PERSONAL ANALYTICS",11,gold,true); label("The proof of progress.",30,white,true)
        label("See what’s working, where you’re slipping, and your next best move.",14,muted,false); space(16)
        card { label("90-DAY JOURNEY • DAY $elapsed",11,gold,true); label("$overall%",44,gold,true); label("Overall consistency",15,white,true); progress(total,possible.coerceAtLeast(1)); label("$total / $possible habit check-ins",13,muted,false); label("$active active days  •  $full perfect routine days",13,white,false) }; space(12)
        rowOfMetricCards("CURRENT STREAK","$streak days","THIS WEEK","$week%"); space(12)
        card { label("WEEK-ON-WEEK MOMENTUM",12,gold,true); label(if(prior7.isEmpty()) "Your baseline is taking shape" else if(change>0) "You’re up $change points" else if(change<0) "A chance to recover ${-change} points" else "You’re holding steady",20,white,true); label("Last 7 days: $week%  •  Previous 7 days: $prior%",13,muted,false); label("Use trends as feedback, not a verdict. Build the next repeatable action.",12,muted,false) }; space(12)
        card { label("YOUR HABIT SCORECARD",12,gold,true); label("Which promises are becoming automatic?",16,white,true); space(6)
            rates.sortedByDescending { it.second }.forEachIndexed { i,item -> label("${i+1}.  ${item.first}",13,white,true); label("${item.second}% of days",12,if(i==0) Color.rgb(112,198,160) else if(i==rates.lastIndex) Color.rgb(244,135,122) else gold,true); progress(item.second,100) }
            label("Strongest habit: ${best.first} • ${best.second}%",13,white,true); label("Easiest improvement: ${focus.first} • ${focus.second}%",13,muted,false)
        }; space(12)
        card { label("30-DAY ACTIVITY MAP",12,gold,true); label("Consistency is built in small squares.",16,white,true)
            val grid=GridLayout(this@MainActivity).apply { columnCount=7 }
            listOf("M","T","W","T","F","S","S").forEach { d -> grid.addView(TextView(this@MainActivity).apply { text=d;textSize=10f;gravity=Gravity.CENTER;setTextColor(muted) },GridLayout.LayoutParams().apply { width=0;height=dp(22);columnSpec=GridLayout.spec(GridLayout.UNDEFINED,1f) }) }
            val first=today.minusDays(29); repeat(first.dayOfWeek.value-1) { grid.addView(View(this@MainActivity),GridLayout.LayoutParams().apply { width=0;height=dp(35);columnSpec=GridLayout.spec(GridLayout.UNDEFINED,1f) }) }
            (0..29).forEach { n -> val d=first.plusDays(n.toLong()); val p=score(checksFor(d)); val tile=TextView(this@MainActivity).apply { text="${d.dayOfMonth}";textSize=11f;gravity=Gravity.CENTER;setTextColor(white);background=rounded(if(p==100) Color.rgb(28,75,48) else if(p>0) Color.rgb(77,59,20) else panel2,8);contentDescription="$d: $p percent" }; grid.addView(tile,GridLayout.LayoutParams().apply { width=0;height=dp(35);columnSpec=GridLayout.spec(GridLayout.UNDEFINED,1f);setMargins(dp(2),dp(2),dp(2),dp(2)) }) }
            addView(grid,full()); space(8); label("Gold = progress • Green = full routine • Dark = no check-in",12,muted,false)
        }; space(12)
        card { label("YOUR NEXT BEST MOVE",12,gold,true); label(when { focus.second<40 -> "Make \"${focus.first}\" easier: shrink it to a 5-minute version and attach it to an existing daily cue."; change<0 -> "Your recent rhythm dipped. Pick three essential habits tomorrow and rebuild from a manageable win."; week>=75 -> "Your week is strong. Keep the plan sustainable before adding more."; else -> "Choose a reliable time tomorrow and complete \"${focus.first}\" first. Small wins create momentum." },18,white,true); label("Suggested from your logged routine data. You control the plan.",12,muted,false) }; space(12)
        card { label("MOOD & SELF-AWARENESS",12,gold,true); val moods=listOf("Energised","Calm","Okay","Stressed","Low"); val counts=moods.map { m -> (0 until 30).count { prefs.getString("mood_${today.minusDays(it.toLong())}","")==m } }; val logged=counts.sum(); val top=moods.indices.maxByOrNull { counts[it] } ?: 0; val difficult=counts[3]+counts[4]; label(if(logged==0) "Start a daily mood check-in to build your baseline" else "$logged check-ins • Most common: ${moods[top]} (${counts[top]})",16,white,true); moods.forEachIndexed { i,m -> label("$m • ${counts[i]} days",13,muted,false) }; label(when { logged<5 -> "Log a few more days to spot patterns. Mood reflects a moment—not your identity."; difficult>=5 -> "Stressed/low moods appeared $difficult times. Look for recurring triggers, protect recovery time, and reach out for support if this persists."; counts[0]>=counts[1] && counts[0]>=counts[2] -> "Energised days are your strongest pattern. Notice what supports your energy and repeat it."; else -> "Track sleep, workload and routines alongside mood to learn what helps." },12,white,false); label("Reflection aid—not a mental-health diagnosis.",11,muted,false); button("OPEN DAILY COACH  →") { selectedPage="Coach";renderPage();renderNav() } }
    }
    private fun coachPage() {
        label("PERSONAL GROWTH STUDIO", 11, gold, true); label("Your daily coach", 27, white, true)
        label("A little clarity. One next step. Keep moving.", 14, muted, false); space(14)
        card {
            label("HOW ARE YOU SHOWING UP TODAY?", 11, gold, true)
            label("Check in with yourself before you check the world.", 16, white, true); space(8)
            val moods = listOf("Energised", "Calm", "Okay", "Stressed", "Low")
            val saved = prefs.getString("mood_${LocalDate.now()}", "")
            moods.forEach { mood ->
                val b = Button(this@MainActivity).apply { text = (if(saved == mood) "✓  " else "○  ") + mood; textSize=14f; setTextColor(white); background=rounded(if(saved==mood) Color.rgb(52,43,20) else panel2,12); setOnClickListener { animateTap(this); postDelayed({ prefs.edit().putString("mood_${LocalDate.now()}",mood).apply(); renderPage() },90) } }
                addView(b, full()); space(5)
            }
            label(if(saved.isNullOrBlank()) "Choose how you feel. No judgment." else "Today’s check-in: $saved. Your state is information, not your identity.",13,muted,false)
            if(!saved.isNullOrBlank()) {
                val guidance = when(saved) {
                    "Energised" -> "Protect this energy: choose your most meaningful task and give it 25 focused minutes before distractions."
                    "Calm" -> "Use this steady state well: finish one important task, then keep a little space for recovery."
                    "Okay" -> "You don’t need to feel amazing to make progress. Pick one small promise and complete it in the next 10 minutes."
                    "Stressed" -> "Pause for five slow breaths. Write down what is in your control, choose the smallest next action, and postpone the rest."
                    else -> "Make today gentler, not empty. Get some water, step outside or move for five minutes, and contact someone you trust if you need support."
                }
                space(5); label("YOUR NEXT BEST STEP",11,gold,true); label(guidance,14,white,true)
                label("This is a supportive prompt—not a diagnosis. If low mood is persistent or overwhelming, consider talking to a qualified professional.",11,muted,false)
            }
        }; space(12)
        card {
            label("TODAY’S ONE BIG THING", 11, gold, true)
            label("Choose the one action that would make today feel meaningful.",15,white,true); space(7)
            val key="one_thing_${LocalDate.now()}"
            val edit=EditText(this@MainActivity).apply { hint="My most important action today…"; setHintTextColor(muted); setTextColor(white); textSize=15f; background=rounded(panel2,12); setPadding(dp(12),dp(12),dp(12),dp(12)); setText(prefs.getString(key,"")) }
            addView(edit,full()); space(8)
            button("SAVE MY PRIORITY") { prefs.edit().putString(key,edit.text.toString()).apply(); Toast.makeText(this@MainActivity,"Daily priority saved",Toast.LENGTH_SHORT).show() }
        }; space(12)
        card {
            label("2-MINUTE RESET",11,gold,true); label("Pause. Breathe. Choose your next move.",18,white,true)
            label("Relax your shoulders. Take five slow breaths. Name the next tiny step—and begin it before you overthink.",14,muted,false)
        }; space(12)
        card {
            label("MILESTONE REWARDS",11,gold,true); label("Progress deserves recognition.",17,white,true)
            val d=dayNumber(); listOf(7 to "First week",30 to "One month",60 to "Two months",90 to "Transformation completed").forEach { (n,name) -> label((if(d>=n) "✓  " else "○  ") + "Day $n — $name",14,if(d>=n)gold else muted,true) }
        }
    }
    private fun rowOfMetricCards(title1: String, value1: String, title2: String, value2: String) { val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }; listOf(title1 to value1, title2 to value2).forEach { pair -> val tile = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(13), dp(15), dp(13), dp(15)); background = rounded(panel2, 16); addView(TextView(this@MainActivity).apply { text = pair.first; textSize = 10f; setTextColor(muted); typeface = Typeface.DEFAULT_BOLD }, full()); addView(TextView(this@MainActivity).apply { text = pair.second; textSize = 23f; setTextColor(gold); typeface = Typeface.DEFAULT_BOLD; setPadding(0, dp(6), 0, 0) }, full()) }; row.addView(tile, LinearLayout.LayoutParams(0, -2, 1f).apply { setMargins(dp(3), 0, dp(3), 0) } ) }; content.addView(row, full()) }
    private fun card(block: LinearLayout.() -> Unit) { val c = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(18), dp(18), dp(18), dp(18)); background = rounded(panel, 22); elevation = dp(2).toFloat() }; c.block(); content.addView(c, full()) }
    private fun label(s: String, size: Int, color: Int, bold: Boolean) { val v = TextView(this).apply { text = s; textSize = size.toFloat(); setTextColor(color); setPadding(0, dp(1), 0, dp(1)); if (bold) typeface = Typeface.DEFAULT_BOLD }; content.addView(v, full()) }
    private fun progress(value: Int, max: Int) { val p = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply { isIndeterminate = false; minHeight = 0; minimumHeight = 0; progressTintList = android.content.res.ColorStateList.valueOf(gold); progressBackgroundTintList = android.content.res.ColorStateList.valueOf(panel2); this.max = max.coerceAtLeast(1); progress = value.coerceIn(0, this.max) }; content.addView(p, LinearLayout.LayoutParams(-1, dp(8))); space(7) }
    private fun button(textValue: String, action: () -> Unit) { val b = Button(this).apply { text = textValue; textSize = 12f; letterSpacing = .04f; typeface = Typeface.DEFAULT_BOLD; setTextColor(bg); background = rounded(gold, 16); elevation = dp(3).toFloat(); minHeight = dp(50); contentDescription = textValue; setOnClickListener { animateTap(this); postDelayed({ action() },90) } }; content.addView(b, full()) }
    private fun space(h: Int) { content.addView(View(this), LinearLayout.LayoutParams(1, dp((h * 0.45).toInt().coerceAtLeast(2)))) }; private fun full() = LinearLayout.LayoutParams(-1, -2); private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
    private fun rounded(color: Int, radius: Int): GradientDrawable = GradientDrawable().apply { setColor(color); cornerRadius = dp(radius).toFloat(); setStroke(dp(1), line) }
}

private class BarChartView(context: android.content.Context, private val values: List<Int>, private val dayLabels: List<String>, private val barColor: Int, private val gridColor: Int, private val textColor: Int) : View(context) {
    private val paint = Paint(3)
    override fun onDraw(canvas: Canvas) { super.onDraw(canvas); val w = width.toFloat(); val h = height.toFloat(); val top = 12f; val bottom = h - 30f; paint.color = gridColor; paint.strokeWidth = 1f; for (i in 0..4) { val y = top + (bottom-top)*i/4; canvas.drawLine(0f,y,w,y,paint) }; val gap = w / (values.size * 1.6f); val bw = gap * .6f; values.forEachIndexed { i, v -> val x = i * gap + gap*.2f; val bh = (bottom-top) * v.coerceIn(0,100) / 100f; paint.color = barColor; canvas.drawRoundRect(x,bottom-bh,x+bw,bottom,8f,8f,paint); paint.color = textColor; paint.textSize = 22f; canvas.drawText(dayLabels.getOrElse(i) { "" },x,bottom+22f,paint) } }
}

private class DonutChartView(context: android.content.Context, private val values: IntArray, private val names: List<String>, private val colors: List<Int>, private val textColor: Int, private val muted: Int) : View(context) {
    private val paint = Paint(3)
    override fun onDraw(canvas: Canvas) { super.onDraw(canvas); val cx = width*.34f; val cy = height*.43f; val radius = minOf(width*.27f,height*.34f); val rect = android.graphics.RectF(cx-radius,cy-radius,cx+radius,cy+radius); val sum = values.sum().coerceAtLeast(1); var angle = -90f; values.forEachIndexed { i,v -> paint.color = colors[i%colors.size]; canvas.drawArc(rect,angle,360f*v/sum,false,paint.apply { style=Paint.Style.STROKE; strokeWidth=radius*.28f; strokeCap=Paint.Cap.BUTT }); angle += 360f*v/sum }; paint.style=Paint.Style.FILL; paint.color=textColor; paint.textSize=30f; canvas.drawText("${values.sum()}",cx-25f,cy+8f,paint); paint.color=muted; paint.textSize=13f; canvas.drawText("done",cx-15f,cy+28f,paint); val lx=width*.62f; var ly=32f; names.forEachIndexed { i,n -> paint.color=colors[i%colors.size]; canvas.drawCircle(lx,ly,5f,paint); paint.color=textColor; paint.textSize=12f; canvas.drawText(n.take(18),lx+12f,ly+4f,paint); paint.color=muted; paint.textSize=10f; canvas.drawText("${values[i]} (${if(sum==0)0 else values[i]*100/sum}%)",lx+12f,ly+18f,paint); ly+=29f } }
}

private class LineChartView(context: android.content.Context, private val values: List<Int>, private val lineColor: Int, private val pointColor: Int, private val gridColor: Int, private val textColor: Int) : View(context) {
    private val paint = Paint(3)
    override fun onDraw(canvas: Canvas) { super.onDraw(canvas); val left=18f; val right=width-18f; val top=16f; val bottom=height-22f; paint.color=gridColor; paint.strokeWidth=1f; for(i in 0..4) canvas.drawLine(left,top+(bottom-top)*i/4,right,top+(bottom-top)*i/4,paint); val points=values.mapIndexed { i,v -> android.graphics.PointF(left+(right-left)*i/(values.size-1).coerceAtLeast(1),bottom-(bottom-top)*v.coerceIn(0,100)/100f) }; paint.color=lineColor; paint.strokeWidth=4f; paint.strokeCap=Paint.Cap.ROUND; for(i in 0 until points.size-1) canvas.drawLine(points[i].x,points[i].y,points[i+1].x,points[i+1].y,paint); points.forEachIndexed { i,p -> paint.color=pointColor; canvas.drawCircle(p.x,p.y,5f,paint); if(i%2==0 || i==points.lastIndex) { paint.color=textColor; paint.textSize=10f; canvas.drawText("W${i+1}",p.x-9f,bottom+15f,paint) } } }
}