package com.sarthi.ready

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.graphics.Typeface
import android.view.Gravity
import android.view.View
import android.widget.*
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit

class MainActivity : Activity() {
    private val gold = Color.rgb(224, 183, 95)
    private val bg = Color.rgb(13, 20, 35)
    private val panel = Color.rgb(25, 35, 54)
    private val text = Color.rgb(245, 245, 247)
    private val habits = listOf("Morning routine", "Exercise / movement", "Healthy meals", "Focused work", "Learning / growth", "Spiritual practice", "Evening review")
    private lateinit var root: LinearLayout
    private val prefs by lazy { getSharedPreferences("sarthi_data", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        render()
    }

    private fun journeyStart(): LocalDate {
        val saved = prefs.getString("start_date", null)
        if (saved != null) return LocalDate.parse(saved)
        val today = LocalDate.now()
        prefs.edit().putString("start_date", today.toString()).apply()
        return today
    }

    private fun dayNumber(): Int = (ChronoUnit.DAYS.between(journeyStart(), LocalDate.now()) + 1).toInt().coerceIn(1, 90)
    private fun key(): String = "day_${LocalDate.now()}"

    private fun savedChecks(): JSONArray {
        val raw = prefs.getString(key(), null)
        return if (raw == null) JSONArray() else JSONArray(raw)
    }

    private fun render() {
        val scroll = ScrollView(this).apply { setBackgroundColor(bg) }
        root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(22, 28, 22, 28)
            setBackgroundColor(bg)
        }
        scroll.addView(root)
        setContentView(scroll)

        label("SARTHI IS READY", 14, gold, true)
        label("Your 90-day transformation", 27, text, true)
        label("Small promises. Kept daily. Stronger you.", 14, Color.LTGRAY, false)
        space(20)

        val day = dayNumber()
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(20, 20, 20, 20)
            setBackgroundColor(panel)
        }
        root.addView(card, full())
        addLabel(card, "DAY $day OF 90", 17, gold, true)
        addLabel(card, "${day - 1} days completed • ${90 - day} days remaining", 14, text, false)
        space(18)

        addLabel(root, "TODAY'S ROUTINE", 18, text, true)
        addLabel(root, LocalDate.now().toString(), 13, Color.LTGRAY, false)
        val checks = savedChecks()
        val done = BooleanArray(habits.size) { i -> i < checks.length() && checks.optBoolean(i, false) }

        habits.forEachIndexed { i, habit ->
            val cb = CheckBox(this).apply {
                this.text = habit
                textSize = 16f
              setTextColor(Color.rgb(245, 245, 247))
                buttonTintList = android.content.res.ColorStateList.valueOf(gold)
                isChecked = done[i]
                setPadding(8, 8, 8, 8)
                setOnCheckedChangeListener { _, checked ->
                    done[i] = checked
                    val arr = JSONArray()
                    done.forEach { arr.put(it) }
                    prefs.edit().putString(key(), arr.toString()).apply()
                    updateScore()
                }
            }
            root.addView(cb, full())
        }

        val score = done.count { it } * 100 / habits.size
        val scoreView = TextView(this).apply {
            tag = "score"
            text = "Today's consistency: $score%"
            textSize = 20f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(gold)
            setPadding(0, 18, 0, 18)
        }
        root.addView(scoreView)
        label("DAILY REFLECTION", 18, text, true)
        val reflection = EditText(this).apply {
            hint = "What went well? What will I improve tomorrow?"
            setHintTextColor(Color.GRAY)
           setTextColor(this@MainActivity.text)
            textSize = 15f
            minLines = 3
            setPadding(14, 14, 14, 14)
            setBackgroundColor(panel)
            setText(prefs.getString("reflection_${LocalDate.now()}", ""))
        }
        root.addView(reflection, full())
        val save = Button(this).apply {
            this.text = "SAVE TODAY'S REFLECTION"
            setTextColor(bg)
            setBackgroundColor(gold)
            setOnClickListener {
                prefs.edit().putString("reflection_${LocalDate.now()}", reflection.text.toString()).apply()
                Toast.makeText(this@MainActivity, "Reflection saved on this phone", Toast.LENGTH_SHORT).show()
            }
        }
        root.addView(save, full())
        space(14)
        label("Your data is stored locally on this device.", 12, Color.LTGRAY, false)
    }

    private fun updateScore() {
        val arr = savedChecks()
        val score = habits.indices.count { arr.optBoolean(it, false) } * 100 / habits.size
        root.findViewWithTag<TextView>("score")?.text = "Today's consistency: $score%"
    }
    private fun label(s: String, size: Int, color: Int, bold: Boolean) = addLabel(root, s, size, color, bold)
    private fun addLabel(parent: LinearLayout, s: String, size: Int, color: Int, bold: Boolean) {
        val v = TextView(this).apply {
            text = s; textSize = size.toFloat(); setTextColor(color)
            if (bold) typeface = Typeface.DEFAULT_BOLD
            setPadding(0, 5, 0, 5)
        }
        parent.addView(v, full())
    }
    private fun space(h: Int) { root.addView(View(this), LinearLayout.LayoutParams(1, h)) }
    private fun full() = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
}
