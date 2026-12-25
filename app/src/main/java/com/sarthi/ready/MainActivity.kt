package com.sarthi.ready

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.*
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit

class MainActivity : Activity() {
    private val gold = Color.rgb(245, 197, 104)
    private val teal = Color.rgb(93, 211, 190)
    private val line = Color.rgb(47, 62, 84)
    private val bg = Color.rgb(11, 17, 30)
    private val panel = Color.rgb(24, 34, 52)
    private val panel2 = Color.rgb(31, 43, 63)
    private val white = Color.rgb(244, 246, 250)
    private val muted = Color.rgb(164, 176, 194)
    private val habits = listOf("Morning routine", "Exercise / movement", "Healthy meals", "Focused work", "Learning / growth", "Spiritual practice", "Evening review")
    private val pages = listOf("Home", "Routine", "Journey", "Goals", "Insights")
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout
    private lateinit var nav: LinearLayout
    private var selectedPage = "Home"
    private val prefs by lazy { getSharedPreferences("sarthi_data", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        selectedPage = savedInstanceState?.getString("page") ?: "Home"
        buildShell()
        renderPage()
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putString("page", selectedPage)
        super.onSaveInstanceState(outState)
    }

    private fun startDate(): LocalDate {
        val saved = prefs.getString("start_date", null)
        if (saved != null) return LocalDate.parse(saved)
        val today = LocalDate.now()
        prefs.edit().putString("start_date", today.toString()).apply()
        return today
    }

    private fun dayNumber(): Int = (ChronoUnit.DAYS.between(startDate(), LocalDate.now()) + 1).toInt().coerceIn(1, 90)
    private fun dateKey(date: LocalDate = LocalDate.now()) = "day_$date"
    private fun checksFor(date: LocalDate = LocalDate.now()): BooleanArray {
        val arr = prefs.getString(dateKey(date), null)?.let { JSONArray(it) } ?: JSONArray()
        return BooleanArray(habits.size) { i -> arr.optBoolean(i, false) }
    }
    private fun saveChecks(done: BooleanArray, date: LocalDate = LocalDate.now()) {
        val arr = JSONArray()
        done.forEach { arr.put(it) }
        prefs.edit().putString(dateKey(date), arr.toString()).apply()
    }
    private fun score(done: BooleanArray) = done.count { it } * 100 / habits.size

    private fun buildShell() {
        val shell = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setBackgroundColor(bg) }
        root = shell
        val scroll = ScrollView(this).apply { setFillViewport(false); setBackgroundColor(bg) }
        content = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(18), dp(20), dp(18), dp(28)) }
        scroll.addView(content)
        shell.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        nav = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setBackgroundColor(panel); setPadding(dp(4), dp(7), dp(4), dp(7)) }
        shell.addView(nav, LinearLayout.LayoutParams(-1, dp(64)))
        setContentView(shell)
        renderNav()
    }

    private fun renderNav() {
        nav.removeAllViews()
        val icons = listOf("⌂", "✓", "◷", "☆", "↗")
        pages.forEachIndexed { i, page ->
            val active = page == selectedPage
            val item = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER
                setPadding(0, dp(3), 0, dp(2))
                setOnClickListener { selectedPage = page; renderPage(); renderNav() }
            }
            val icon = TextView(this).apply {
                text = icons[i]; textSize = 20f; gravity = Gravity.CENTER
                setTextColor(if (active) gold else muted)
            }
            val name = TextView(this).apply {
                text = page; textSize = 10f; gravity = Gravity.CENTER
                setTextColor(if (active) gold else muted)
                if (active) typeface = Typeface.DEFAULT_BOLD
            }
            item.addView(icon); item.addView(name)
            nav.addView(item, LinearLayout.LayoutParams(0, -1, 1f))
        }
    }

    private fun renderPage() {
        content.removeAllViews()
        when (selectedPage) {
            "Home" -> homePage()
            "Routine" -> routinePage()
            "Journey" -> journeyPage()
            "Goals" -> goalsPage()
            "Insights" -> insightsPage()
        }
    }

    private fun homePage() {
        val hour = java.time.LocalTime.now().hour
        val greeting = when {
            hour < 12 -> "Good morning."
            hour < 17 -> "Good afternoon."
            else -> "Good evening."
        }
        label("SARTHI  /  IS READY", 13, gold, true)
        label(greeting, 15, teal, true)
        label("Your next chapter\nstarts today.", 30, white, true)
        label("Small promises. Kept daily. Stronger you.", 14, muted, false)
        space(18)
        card {
            label("YOUR 90-DAY JOURNEY", 12, muted, true)
            val currentDay = dayNumber()
            label(if (currentDay >= 90) "90-DAY JOURNEY COMPLETE" else "DAY $currentDay OF 90", 24, gold, true)
            label(if (currentDay >= 90) "You reached the end of this chapter. Choose what comes next." else "${currentDay-1} days completed  •  ${90-currentDay} to go", 14, white, false)
            progress((currentDay-1).coerceAtLeast(0), 90)
            label("Every consistent day is a vote for the person you're becoming.", 13, muted, false)
        }
        space(16)
        card {
            label("TODAY'S FOCUS", 12, teal, true)
            label("Keep one promise to yourself.", 19, white, true)
            label("Start small. Complete your routine. Take a moment to reflect before the day ends.", 13, muted, false)
            button("OPEN DAILY ROUTINE") { selectedPage = "Routine"; renderPage(); renderNav() }
        }
        space(16)
        val done = checksFor()
        card {
            label("TODAY AT A GLANCE", 12, muted, true)
            label("${score(done)}% consistency", 26, gold, true)
            progress(done.count { it }, habits.size)
            label("${done.count { it }} of ${habits.size} promises checked off", 14, white, false)
            button("CONTINUE TODAY'S ROUTINE") { selectedPage = "Routine"; renderPage(); renderNav() }
        }
        space(16)
        card {
            label("A THOUGHT FOR TODAY", 12, muted, true)
            label("You don't need a perfect day. You need one honest step, repeated.", 19, white, true)
            label("Show up for yourself. Begin again whenever you need.", 13, muted, false)
        }
        space(14)
        label("Your progress is saved on this device.", 12, muted, false)
    }

    private fun routinePage() {
        label("DAILY PRACTICE", 12, gold, true)
        label("Today's routine", 29, white, true)
        label(LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("EEEE, d MMMM yyyy")), 14, muted, false)
        space(12)
        val done = checksFor()
        card {
            label("${score(done)}% COMPLETE", 20, gold, true)
            progress(done.count { it }, habits.size)
            label("Keep your promises small and achievable.", 13, muted, false)
        }
        space(14)
        habits.forEachIndexed { i, habit ->
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                setPadding(dp(12), dp(7), dp(12), dp(7)); background = rounded(panel, 14)
            }
            val cb = CheckBox(this).apply {
                text = habit; textSize = 16f; setTextColor(white)
                buttonTintList = android.content.res.ColorStateList.valueOf(gold)
                isChecked = done[i]; setPadding(dp(5), dp(5), dp(5), dp(5))
                setOnCheckedChangeListener { _, checked ->
                    done[i] = checked; saveChecks(done); renderPage()
                }
            }
            row.addView(cb, LinearLayout.LayoutParams(-1, -2))
            content.addView(row, full()); space(8)
        }
        label("DAILY REFLECTION", 12, gold, true)
        label("What went well? What will I improve tomorrow?", 18, white, true)
        val reflection = EditText(this).apply {
            hint = "Write honestly. Progress begins with awareness."
            setHintTextColor(muted); setTextColor(white); textSize = 15f; minLines = 4
            setPadding(dp(14), dp(14), dp(14), dp(14)); background = rounded(panel, 14)
            setText(prefs.getString("reflection_${LocalDate.now()}", ""))
        }
        content.addView(reflection, full())
        space(10)
        button("SAVE TODAY'S REFLECTION") {
            prefs.edit().putString("reflection_${LocalDate.now()}", reflection.text.toString()).apply()
            Toast.makeText(this, "Reflection saved on this phone", Toast.LENGTH_SHORT).show()
        }
    }

    private fun journeyPage() {
        label("YOUR TRANSFORMATION", 12, gold, true)
        label("90-day journey", 29, white, true)
        label("One day at a time. Look back with pride.", 14, muted, false)
        space(14)
        card {
            label("DAY ${dayNumber()} / 90", 23, gold, true)
            progress(dayNumber(), 90)
            label("Journey started ${startDate()}", 13, muted, false)
        }
        space(14)
        label("YOUR CHECK-IN CALENDAR", 12, gold, true)
        val grid = GridLayout(this).apply { columnCount = 7 }
        val start = startDate()
        for (i in 0 until 90) {
            val date = start.plusDays(i.toLong())
            val d = checksFor(date)
            val pct = score(d)
            val cell = TextView(this).apply {
                text = "${i+1}\n" + if (pct == 100) "★" else if (pct > 0) "•" else "·"
                textSize = 12f; gravity = Gravity.CENTER; setTextColor(if (pct == 100) gold else muted)
                background = rounded(if (date == LocalDate.now()) panel2 else panel, 9)
                setPadding(0, dp(8), 0, dp(8))
            }
            val lp = GridLayout.LayoutParams().apply { width = 0; height = dp(48); columnSpec = GridLayout.spec(i % 7, 1f); setMargins(dp(2), dp(2), dp(2), dp(2)) }
            grid.addView(cell, lp)
        }
        content.addView(grid, full())
        space(12)
        label("★ Fully completed day   •  Partial check-in   ·  Not yet logged", 12, muted, false)
        space(14)
        card {
            label("MILESTONES", 12, gold, true)
            label("Day 7  •  First week of consistency", 15, white, true)
            label("Day 30 • A month of showing up", 15, white, true)
            label("Day 60 • Stronger habits, stronger you", 15, white, true)
            label("Day 90 • Reflect, celebrate, plan what's next", 15, white, true)
        }
    }

    private fun goalsPage() {
        label("DIRECTION & PURPOSE", 12, gold, true)
        label("Goals that matter", 29, white, true)
        label("Make your daily effort connect to your bigger life.", 14, muted, false)
        space(14)
        val categories = listOf("Health & energy", "Career & contribution", "Financial freedom", "Family & relationships", "Discipline & personal growth", "Spiritual practice")
        categories.forEach { category ->
            card {
                label(category, 17, white, true)
                val key = "goal_${category}"
                val edit = EditText(this@MainActivity).apply {
                    hint = "Write a meaningful goal…"; setHintTextColor(muted); setTextColor(white); textSize = 14f
                    background = rounded(panel2, 10); setPadding(dp(10), dp(9), dp(10), dp(9))
                    setText(prefs.getString(key, ""))
                }
                addView(edit, full())
                space(7)
                button("SAVE GOAL") { prefs.edit().putString(key, edit.text.toString()).apply(); Toast.makeText(this@MainActivity, "Goal saved", Toast.LENGTH_SHORT).show() }
            }
            space(10)
        }
    }

    private fun insightsPage() {
        label("YOUR PERSONAL SCORECARD", 12, gold, true)
        label("Progress & insights", 29, white, true)
        label("Measure the effort—not perfection.", 14, muted, false)
        space(14)
        var total = 0
        var fullDays = 0
        var logged = 0
        for (i in 0 until 90) {
            val date = startDate().plusDays(i.toLong())
            if (date.isAfter(LocalDate.now())) continue
            val d = checksFor(date)
            val n = d.count { it }
            if (n > 0) logged++
            if (n == habits.size) fullDays++
            total += n
        }
        val possible = (ChronoUnit.DAYS.between(startDate(), LocalDate.now()).toInt().coerceAtLeast(0) + 1) * habits.size
        val overall = if (possible == 0) 0 else (total * 100 / possible.coerceAtMost(90 * habits.size))
        val streak = run {
            var count = 0
            var date = LocalDate.now()
            if (checksFor(date).none { it }) date = date.minusDays(1)
            while (count < 90 && date >= startDate() && checksFor(date).all { it }) {
                count++; date = date.minusDays(1)
            }
            count
        }
        card {
            label("YOUR CONSISTENCY SCORE", 12, muted, true)
            label("$overall%", 38, gold, true)
            progress(total, possible.coerceAtLeast(1))
            label("$total of ${possible.coerceAtLeast(1)} possible habits completed", 14, white, false)
            label("Across $logged days with activity", 12, muted, false)
        }
        space(12)
        rowOfMetricCards("CURRENT STREAK", "$streak days", "COMPLETED DAYS", "$fullDays")
        space(12)
        card {
            label("YOUR LAST 7 DAYS", 12, teal, true)
            val weekStart = LocalDate.now().minusDays(6)
            for (i in 0..6) {
                val date = weekStart.plusDays(i.toLong())
                val count = checksFor(date).count { it }
                val dayName = date.format(java.time.format.DateTimeFormatter.ofPattern("EEE"))
                label("$dayName   $count/${habits.size} habits", 13, white, false)
                progress(count, habits.size)
            }
            label("A small improvement is still progress. Look for patterns, not perfection.", 13, muted, false)
        }
        space(12)
        card {
            label("A NOTE FROM SARTHI", 12, gold, true)
            label(if (overall >= 70) "Your consistency is becoming a strength. Protect the routines that are working." else if (total > 0) "You're building momentum. Keep the next promise small enough to complete today." else "Every journey starts with one honest check-in. Begin today; your past doesn't define your next step.", 17, white, true)
            label("Your data tells a story of effort. Use it to learn, not to judge yourself. Restarting is also a form of strength.", 13, muted, false)
        }
    }

    private fun rowOfMetricCards(title1: String, value1: String, title2: String, value2: String) {
        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        listOf(title1 to value1, title2 to value2).forEach { pair ->
            val tile = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(dp(13), dp(15), dp(13), dp(15))
                background = rounded(panel2, 16)
                addView(TextView(this@MainActivity).apply {
                    text = pair.first; textSize = 10f; setTextColor(muted); typeface = Typeface.DEFAULT_BOLD
                }, full())
                addView(TextView(this@MainActivity).apply {
                    text = pair.second; textSize = 23f; setTextColor(gold); typeface = Typeface.DEFAULT_BOLD
                    setPadding(0, dp(6), 0, 0)
                }, full())
            }
            row.addView(tile, LinearLayout.LayoutParams(0, -2, 1f).apply { setMargins(dp(3), 0, dp(3), 0) })
        }
        content.addView(row, full())
    }

    private fun card(block: LinearLayout.() -> Unit) {
        val c = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; setPadding(dp(17), dp(17), dp(17), dp(17)); background = rounded(panel, 18) }
        c.block()
        content.addView(c, full())
    }
    private fun label(s: String, size: Int, color: Int, bold: Boolean) {
        val v = TextView(this).apply {
            text = s; textSize = size.toFloat(); setTextColor(color); setPadding(0, dp(5), 0, dp(5))
            if (bold) typeface = Typeface.DEFAULT_BOLD
        }
        content.addView(v, full())
    }
    private fun progress(value: Int, max: Int) {
        val p = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            progressTintList = android.content.res.ColorStateList.valueOf(gold)
            progressBackgroundTintList = android.content.res.ColorStateList.valueOf(panel2)
            this.max = max.coerceAtLeast(1); progress = value.coerceIn(0, this.max)
        }
        content.addView(p, LinearLayout.LayoutParams(-1, dp(9))); space(7)
    }
    private fun button(textValue: String, action: () -> Unit) {
        val b = Button(this).apply {
            text = textValue; textSize = 12f; typeface = Typeface.DEFAULT_BOLD
            setTextColor(bg); background = rounded(gold, 12); setOnClickListener { action() }
        }
        content.addView(b, full())
    }
    private fun space(h: Int) { content.addView(View(this), LinearLayout.LayoutParams(1, dp(h))) }
    private fun full() = LinearLayout.LayoutParams(-1, -2)
    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
    private fun rounded(color: Int, radius: Int): GradientDrawable = GradientDrawable().apply {
        setColor(color); cornerRadius = dp(radius).toFloat(); setStroke(dp(1), line)
    }
}
