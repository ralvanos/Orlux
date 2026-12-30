package com.io.github.com.ralvanos.orlux

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

object FaceWidgetRenderer {
    private const val INK = 0xFF070B12.toInt()
    private const val AURORA = 0xFFE6C07B.toInt()
    private const val ICE = 0xFF8BB8F0.toInt()
    private const val MINT = 0xFF7EC8A3.toInt()
    private const val ON_INK = 0xFFF3F1EA.toInt()
    private const val SURFACE = 0xFF141B28.toInt()
    private const val CARD = 0xFF1A2333.toInt()

    fun render(
        face: String,
        zone: String,
        sizePx: Int,
        use24Hour: Boolean = true,
        context: Context? = null,
    ): Bitmap {
        val size = sizePx.coerceIn(220, 480)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.drawColor(Color.TRANSPARENT)
        val cal = Calendar.getInstance(TimeZone.getTimeZone(zone))
        when (face) {
            "dual" -> drawDual(canvas, size, cal)
            "fibonacci" -> drawFibonacci(canvas, size, cal)
            "tartarian" -> drawTartarian(canvas, size, cal)
            "sundial" -> drawSundial(canvas, size, cal)
            "daynight" -> drawDayNight(canvas, size, cal)
            "fixed" -> drawFixed(canvas, size, cal)
            "venice" -> drawVenice(canvas, size, cal)
            "binarycat" -> drawBinaryCat(canvas, size, cal, use24Hour, context)
            "muertos" -> drawMuertos(canvas, size, cal, use24Hour, context)
            else -> drawAnalog(canvas, size, cal, utc = false)
        }
        return bitmap
    }

    private fun drawAnalog(canvas: Canvas, size: Int, cal: Calendar, utc: Boolean) {
        val clock = if (utc) Calendar.getInstance(TimeZone.getTimeZone("UTC")) else cal
        val cx = size / 2f
        val cy = size / 2f
        val radius = size * 0.46f
        val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF0B1018.toInt() }
        val rim = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = AURORA
            style = Paint.Style.STROKE
            strokeWidth = size * 0.018f
        }
        canvas.drawCircle(cx, cy, radius, fill)
        canvas.drawCircle(cx, cy, radius, rim)
        val tick = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ON_INK
            strokeWidth = size * 0.012f
            strokeCap = Paint.Cap.ROUND
        }
        for (i in 0 until 12) {
            val a = i * PI / 6.0 - PI / 2
            val inner = if (i % 3 == 0) radius * 0.78f else radius * 0.84f
            canvas.drawLine(
                cx + cos(a).toFloat() * inner,
                cy + sin(a).toFloat() * inner,
                cx + cos(a).toFloat() * radius * 0.92f,
                cy + sin(a).toFloat() * radius * 0.92f,
                tick,
            )
        }
        val hour = clock.get(Calendar.HOUR)
        val minute = clock.get(Calendar.MINUTE)
        val second = clock.get(Calendar.SECOND)
        hand(canvas, cx, cy, ((hour + minute / 60f) * 30f - 90f), radius * 0.52f, size * 0.028f, AURORA)
        hand(canvas, cx, cy, (minute + second / 60f) * 6f - 90f, radius * 0.72f, size * 0.018f, ICE)
        hand(canvas, cx, cy, second * 6f - 90f, radius * 0.78f, size * 0.008f, MINT)
        canvas.drawCircle(cx, cy, size * 0.025f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = AURORA })
    }

    private fun drawDual(canvas: Canvas, size: Int, cal: Calendar) {
        val half = size / 2
        val left = Bitmap.createBitmap(half, half, Bitmap.Config.ARGB_8888)
        val right = Bitmap.createBitmap(half, half, Bitmap.Config.ARGB_8888)
        drawAnalog(Canvas(left), half, cal, utc = false)
        drawAnalog(Canvas(right), half, cal, utc = true)
        val top = (size - half) / 2f
        canvas.drawBitmap(left, 0f, top, null)
        canvas.drawBitmap(right, half.toFloat(), top, null)
        left.recycle()
        right.recycle()
    }

    private fun drawFibonacci(canvas: Canvas, size: Int, cal: Calendar) {
        val unit = size / 5f
        val hour = cal.get(Calendar.HOUR).let { if (it == 0) 12 else it }
        val minutes = cal.get(Calendar.MINUTE) / 5
        val roles = fibRoles(hour, minutes)
        val squares = listOf(
            RectF(3 * unit, 0f, 4 * unit, unit) to 0,
            RectF(4 * unit, 0f, 5 * unit, unit) to 1,
            RectF(3 * unit, unit, 5 * unit, 3 * unit) to 2,
            RectF(0f, 0f, 3 * unit, 3 * unit) to 3,
            RectF(0f, 3 * unit, 5 * unit, 8 * unit) to 4,
        )
        val scale = size / (8 * unit)
        canvas.save()
        canvas.scale(scale, scale)
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)
        val border = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 3f
            color = CARD
        }
        val text = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ON_INK
            textAlign = Paint.Align.CENTER
            isFakeBoldText = true
        }
        val values = intArrayOf(1, 1, 2, 3, 5)
        for ((rect, index) in squares) {
            fill.color = when (roles[index]) {
                1 -> 0xFFE23B3B.toInt()
                2 -> 0xFF3CB371.toInt()
                3 -> 0xFF3A7BD5.toInt()
                else -> 0xFFF7F5F0.toInt()
            }
            val inset = RectF(rect.left + 3, rect.top + 3, rect.right - 3, rect.bottom - 3)
            canvas.drawRoundRect(inset, 10f, 10f, fill)
            canvas.drawRoundRect(inset, 10f, 10f, border)
            text.color = if (roles[index] == 0) INK else ON_INK
            text.textSize = unit * 0.42f
            canvas.drawText(
                values[index].toString(),
                inset.centerX(),
                inset.centerY() + text.textSize / 3f,
                text,
            )
        }
        canvas.restore()
    }

    private fun drawTartarian(canvas: Canvas, size: Int, cal: Calendar) {
        val cx = size / 2f
        val cy = size / 2f
        val radius = size * 0.46f
        canvas.drawCircle(cx, cy, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF163A6B.toInt() })
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = AURORA
                style = Paint.Style.STROKE
                strokeWidth = size * 0.018f
            },
        )
        val hour = cal.get(Calendar.HOUR_OF_DAY)
        val minute = cal.get(Calendar.MINUTE)
        val day = hour in 6..22
        val startHour = if (day) 6 else if (hour >= 23) 23 else -1
        val elapsed = if (startHour >= 0) {
            (hour - startHour) + minute / 60.0
        } else {
            (hour + 1) + minute / 60.0
        }
        val rotation = (-elapsed * (360.0 / 17.0)).toFloat()
        canvas.save()
        canvas.rotate(rotation, cx, cy)
        val labels = arrayOf("А", "В", "Г", "Д", "Е", "Ѕ", "З", "И", "Ѳ", "І", "АІ", "ВІ", "ГІ", "ДІ", "ЕІ", "ЅІ", "ЗІ")
        val mark = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ON_INK
            textAlign = Paint.Align.CENTER
            textSize = radius * 0.12f
            isFakeBoldText = true
        }
        for (i in 0 until 17) {
            val a = -PI / 2 + i * (2 * PI / 17)
            canvas.drawLine(
                cx + cos(a).toFloat() * radius * 0.78f,
                cy + sin(a).toFloat() * radius * 0.78f,
                cx + cos(a).toFloat() * radius * 0.90f,
                cy + sin(a).toFloat() * radius * 0.90f,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = ON_INK
                    strokeWidth = 3f
                },
            )
            val lx = cx + cos(a).toFloat() * radius * 0.64f
            val ly = cy + sin(a).toFloat() * radius * 0.64f
            canvas.save()
            canvas.rotate(-rotation, lx, ly)
            canvas.drawText(labels[i], lx, ly + mark.textSize / 3f, mark)
            canvas.restore()
        }
        canvas.restore()
        canvas.drawLine(cx, cy - radius * 0.10f, cx, cy - radius * 0.92f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = AURORA
            strokeWidth = 5f
            strokeCap = Paint.Cap.ROUND
        })
        canvas.drawCircle(cx, cy, radius * 0.13f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = AURORA })
    }

    private fun drawSundial(canvas: Canvas, size: Int, cal: Calendar) {
        val cx = size / 2f
        val cy = size / 2f
        val radius = size * 0.46f
        canvas.drawCircle(cx, cy, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF0B1018.toInt() })
        val hour = hourOf(cal)
        val day = solarDay(cal)
        val ring = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = radius * 0.16f
        }
        for (i in 0 until 120) {
            val h = i * 24.0 / 120.0
            ring.color = periodColor(h, day)
            val start = (90.0 + h / 24.0 * 360.0).toFloat()
            canvas.drawArc(
                RectF(cx - radius * 0.70f, cy - radius * 0.70f, cx + radius * 0.70f, cy + radius * 0.70f),
                start,
                3.2f,
                false,
                ring,
            )
        }
        val moon = moonWindow(cal)
        val moonPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = radius * 0.06f
            color = 0xFFE8EEF6.toInt()
        }
        for (i in 0 until 120) {
            val h = i * 24.0 / 120.0
            if (!inWindow(h, moon.first, moon.second)) continue
            val start = (90.0 + h / 24.0 * 360.0).toFloat()
            canvas.drawArc(
                RectF(cx - radius * 0.52f, cy - radius * 0.52f, cx + radius * 0.52f, cy + radius * 0.52f),
                start,
                3.2f,
                false,
                moonPaint,
            )
        }
        val angle = Math.toRadians(90.0 + hour / 24.0 * 360.0)
        val sx = cx + cos(angle).toFloat() * radius * 0.70f
        val sy = cy + sin(angle).toFloat() * radius * 0.70f
        canvas.drawCircle(sx, sy, radius * 0.07f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = if (sunIsUp(hour, day)) 0xFFFFD56A.toInt() else 0x66FFD56A
        })
        canvas.drawCircle(cx, cy, radius * 0.30f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = INK })
        val label = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ICE
            textAlign = Paint.Align.CENTER
            textSize = radius * 0.10f
        }
        canvas.drawText("Noon", cx, cy - radius * 0.78f, label)
        canvas.drawText("Midnight", cx, cy + radius * 0.86f, label)
    }

    private fun drawDayNight(canvas: Canvas, size: Int, cal: Calendar) {
        val cx = size / 2f
        val cy = size / 2f
        val radius = size * 0.46f
        val hour = hourOf(cal)
        val day = solarDay(cal)
        val up = sunIsUp(hour, day)
        canvas.save()
        canvas.clipPath(android.graphics.Path().apply { addCircle(cx, cy, radius, android.graphics.Path.Direction.CW) })
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (up) 0xFF4F93C8.toInt() else 0xFF10182C.toInt() },
        )
        if (up) {
            val t = ((hour - day.sunrise) / max(0.1, day.sunset - day.sunrise)).coerceIn(0.0, 1.0)
            val angle = PI - t * PI
            val sx = cx + cos(angle).toFloat() * radius * 0.55f
            val sy = cy - sin(angle).toFloat() * radius * 0.42f
            canvas.drawCircle(sx, sy, radius * 0.12f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFFFFD56A.toInt() })
        } else {
            canvas.drawCircle(cx - radius * 0.22f, cy - radius * 0.18f, radius * 0.12f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0xFFE8EEF6.toInt()
            })
            canvas.drawCircle(cx - radius * 0.16f, cy - radius * 0.20f, radius * 0.10f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0xFF10182C.toInt()
            })
        }
        canvas.drawRect(0f, cy + radius * 0.28f, size.toFloat(), size.toFloat(), Paint().apply {
            color = if (up) 0xFF1E3A2C.toInt() else 0xFF0C1410.toInt()
        })
        canvas.restore()
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = 0xFF2A3548.toInt()
                style = Paint.Style.STROKE
                strokeWidth = size * 0.016f
            },
        )
    }

    private fun drawFixed(canvas: Canvas, size: Int, cal: Calendar) {
        val year = cal.get(Calendar.YEAR)
        val doy = cal.get(Calendar.DAY_OF_YEAR)
        val leap = isLeap(year)
        val yearLen = if (leap) 366 else 365
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ON_INK
            textAlign = Paint.Align.CENTER
            textSize = size * 0.045f
        }
        if (doy == yearLen || (leap && doy == 169)) {
            paint.color = AURORA
            paint.textSize = size * 0.09f
            paint.isFakeBoldText = true
            canvas.drawText(if (doy == yearLen) "YEAR DAY" else "LEAP DAY", size / 2f, size / 2f, paint)
            return
        }
        val adjusted = if (leap && doy > 169) doy - 1 else doy
        val day = (adjusted - 1) % 28 + 1
        val months = arrayOf("JAN", "FEB", "MAR", "APR", "MAY", "JUN", "SOL", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")
        val month = (adjusted - 1) / 28
        paint.color = AURORA
        paint.textSize = size * 0.07f
        paint.isFakeBoldText = true
        canvas.drawText(months[month], size / 2f, size * 0.12f, paint)
        val cell = size * 0.11f
        val left = size * 0.115f
        val top = size * 0.22f
        paint.textSize = size * 0.045f
        paint.isFakeBoldText = false
        for (d in 1..28) {
            val col = (d - 1) % 7
            val row = (d - 1) / 7
            val x = left + col * cell + cell / 2f
            val y = top + row * cell + cell / 2f
            if (d == day) {
                canvas.drawCircle(x, y - cell * 0.12f, cell * 0.38f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = AURORA })
                paint.color = INK
            } else {
                paint.color = ON_INK
            }
            canvas.drawText(d.toString(), x, y, paint)
        }
    }

    private fun drawVenice(canvas: Canvas, size: Int, cal: Calendar) {
        val cx = size / 2f
        val cy = size / 2f
        val radius = size * 0.46f
        canvas.drawCircle(cx, cy, radius, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFFD8CBB0.toInt() })
        canvas.drawCircle(cx, cy, radius * 0.90f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF163A6B.toInt() })
        val roman = arrayOf(
            "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII",
            "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI", "XXII", "XXIII", "XXIV",
        )
        val hourPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = 0xFF2A2118.toInt()
            textAlign = Paint.Align.CENTER
            isFakeBoldText = true
            textSize = radius * 0.055f
        }
        for (hour in 1..24) {
            val angle = (hour - 1) * (2 * PI / 24)
            canvas.drawText(
                roman[hour - 1],
                cx + cos(angle).toFloat() * radius * 0.945f,
                cy + sin(angle).toFloat() * radius * 0.945f + hourPaint.textSize / 3f,
                hourPaint,
            )
        }
        val elapsed = veniceHoursSinceSunset(cal)
        val sunAngle = ((elapsed - 1) % 24 + 24) % 24 * (2 * PI / 24)
        val sign = veniceZodiacIndex(cal)
        val signs = arrayOf("ARI", "TAU", "GEM", "CAN", "LEO", "VIR", "LIB", "SCO", "SAG", "CAP", "AQU", "PIS")
        val signPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            textSize = radius * 0.055f
            isFakeBoldText = true
        }
        for (i in 0 until 12) {
            val angle = sunAngle - (i - sign) * (2 * PI / 12)
            signPaint.color = if (i == sign) AURORA else ON_INK
            canvas.drawText(
                signs[i],
                cx + cos(angle).toFloat() * radius * 0.72f,
                cy + sin(angle).toFloat() * radius * 0.72f + signPaint.textSize / 3f,
                signPaint,
            )
        }
        val months = arrayOf("JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")
        val month = cal.get(Calendar.MONTH)
        val monthPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textAlign = Paint.Align.CENTER
            textSize = radius * 0.042f
            isFakeBoldText = true
        }
        for (i in 0 until 12) {
            val angle = -PI / 2 + i * (2 * PI / 12)
            monthPaint.color = if (i == month) AURORA else ICE
            canvas.drawText(
                months[i],
                cx + cos(angle).toFloat() * radius * 0.54f,
                cy + sin(angle).toFloat() * radius * 0.54f + monthPaint.textSize / 3f,
                monthPaint,
            )
        }
        val phase = moonPhase(cal)
        val moonR = radius * 0.13f
        canvas.drawCircle(cx, cy, moonR, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF0B1A33.toInt() })
        canvas.save()
        canvas.clipPath(android.graphics.Path().apply { addCircle(cx, cy, moonR, android.graphics.Path.Direction.CW) })
        val lit = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = AURORA }
        when {
            phase > 0.47 && phase < 0.53 -> canvas.drawCircle(cx, cy, moonR, lit)
            phase < 0.03 || phase > 0.97 -> {}
            else -> {
                val waxing = phase < 0.5
                canvas.drawRect(
                    if (waxing) cx else cx - moonR,
                    cy - moonR,
                    if (waxing) cx + moonR else cx,
                    cy + moonR,
                    lit,
                )
            }
        }
        canvas.restore()
        canvas.drawCircle(
            cx,
            cy,
            moonR,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = AURORA
                style = Paint.Style.STROKE
                strokeWidth = 2f
            },
        )
        canvas.drawLine(
            cx,
            cy,
            cx + cos(sunAngle).toFloat() * radius * 0.86f,
            cy + sin(sunAngle).toFloat() * radius * 0.86f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = AURORA
                strokeWidth = 4f
                strokeCap = Paint.Cap.ROUND
            },
        )
        canvas.drawCircle(
            cx + cos(sunAngle).toFloat() * radius * 0.38f,
            cy + sin(sunAngle).toFloat() * radius * 0.38f,
            radius * 0.055f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = AURORA },
        )
    }

    private fun veniceHoursSinceSunset(cal: Calendar): Double {
        val todaySunset = veniceSunsetHour(cal)
        val now = hourOf(cal)
        if (now >= todaySunset) return now - todaySunset
        val yesterday = cal.clone() as Calendar
        yesterday.add(Calendar.DAY_OF_YEAR, -1)
        return (24 - veniceSunsetHour(yesterday)) + now
    }

    private fun veniceSunsetHour(cal: Calendar): Double {
        val lat = 45.44 * PI / 180
        val n = cal.get(Calendar.DAY_OF_YEAR)
        val decl = 23.44 * PI / 180 * sin(2 * PI * (284 + n) / 365)
        val denom = cos(lat) * cos(decl)
        if (abs(denom) < 1e-9) return 18.0
        val cosH = (0 - sin(lat) * sin(decl)) / denom
        if (cosH > 1) return 18.0
        if (cosH < -1) return 24.0
        val hours = acos(cosH.coerceIn(-1.0, 1.0)) * 12 / PI
        return 12 + hours
    }

    private fun veniceZodiacIndex(cal: Calendar): Int {
        val n = cal.get(Calendar.DAY_OF_YEAR)
        var lon = (n - 80) * 360 / 365.25
        lon %= 360
        if (lon < 0) lon += 360
        return (lon / 30).toInt() % 12
    }

    private fun drawBinaryCat(
        canvas: Canvas,
        size: Int,
        cal: Calendar,
        use24Hour: Boolean,
        context: Context?,
    ) {
        val side = size.toFloat()
        canvas.save()
        canvas.clipPath(android.graphics.Path().apply {
            addOval(RectF(0f, 0f, side, side), android.graphics.Path.Direction.CW)
        })
        val art = context?.let {
            BitmapFactory.decodeResource(it.resources, R.drawable.orlux_binary_cat_face)
        }
        if (art != null) {
            canvas.drawBitmap(
                art,
                Rect(0, 0, art.width, art.height),
                RectF(0f, 0f, side, side),
                Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG),
            )
            art.recycle()
        }
        val scale = side / 1254f
        val black = Paint().apply { color = Color.BLACK }
        canvas.drawRect(300f * scale, 130f * scale, 990f * scale, 376f * scale, black)
        canvas.drawRect(220f * scale, 392f * scale, 1034f * scale, 464f * scale, black)

        val hour24 = cal.get(Calendar.HOUR_OF_DAY)
        val hour = if (use24Hour) hour24 else hour24.let { if (it % 12 == 0) 12 else it % 12 }
        val minute = cal.get(Calendar.MINUTE)
        val values = intArrayOf(hour / 10, hour % 10, minute / 10, minute % 10)
        val digitIds = intArrayOf(
            R.drawable.orlux_binary_cat_d0,
            R.drawable.orlux_binary_cat_d1,
            R.drawable.orlux_binary_cat_d2,
            R.drawable.orlux_binary_cat_d3,
            R.drawable.orlux_binary_cat_d4,
            R.drawable.orlux_binary_cat_d5,
            R.drawable.orlux_binary_cat_d6,
            R.drawable.orlux_binary_cat_d7,
            R.drawable.orlux_binary_cat_d8,
            R.drawable.orlux_binary_cat_d9,
        )
        val digitTop = floatArrayOf(134f, 143f, 134f, 134f, 143f, 134f, 134f, 134f, 134f, 134f)
        val glyphs = Array(4) { index ->
            context?.let { BitmapFactory.decodeResource(it.resources, digitIds[values[index]]) }
        }
        val colon = context?.let {
            BitmapFactory.decodeResource(it.resources, R.drawable.orlux_binary_cat_colon)
        }
        if (glyphs.all { it != null } && colon != null) {
            val widths = FloatArray(4) { glyphs[it]!!.width.toFloat() }
            var gapDigit = 40f
            var gapColon = 36f
            var total = widths.sum() + colon.width + gapDigit * 2f + gapColon * 2f
            val maxW = 730f
            if (total > maxW) {
                gapDigit = 16f
                gapColon = 14f
                total = widths.sum() + colon.width + gapDigit * 2f + gapColon * 2f
            }
            val fit = if (total > maxW) maxW / total else 1f
            val drawScale = scale * fit
            var x = (side - total * drawScale) / 2f
            val spritePaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            fun drawGlyph(glyph: Bitmap, top: Float) {
                val w = glyph.width * drawScale
                val h = glyph.height * drawScale
                canvas.drawBitmap(
                    glyph,
                    Rect(0, 0, glyph.width, glyph.height),
                    RectF(
                        x,
                        (252f + (top - 252f) * fit) * scale,
                        x + w,
                        (252f + (top - 252f) * fit) * scale + h,
                    ),
                    spritePaint,
                )
                x += w
            }
            drawGlyph(glyphs[0]!!, digitTop[values[0]])
            x += gapDigit * drawScale
            drawGlyph(glyphs[1]!!, digitTop[values[1]])
            x += gapColon * drawScale
            drawGlyph(colon, 180f)
            x += gapColon * drawScale
            drawGlyph(glyphs[2]!!, digitTop[values[2]])
            x += gapDigit * drawScale
            drawGlyph(glyphs[3]!!, digitTop[values[3]])
        }
        glyphs.forEach { it?.recycle() }
        colon?.recycle()

        val weekdays = arrayOf("SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT")
        val months = arrayOf("JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")
        val date = "${weekdays[cal.get(Calendar.DAY_OF_WEEK) - 1]}, ${months[cal.get(Calendar.MONTH)]} ${cal.get(Calendar.DAY_OF_MONTH)}"
        val datePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            textAlign = Paint.Align.CENTER
            textSize = 64f * scale
            typeface = android.graphics.Typeface.create("sans-serif", android.graphics.Typeface.BOLD)
        }
        val dateY = 398f * scale - datePaint.ascent()
        canvas.drawText(date, side / 2f, dateY, datePaint)
        val textW = datePaint.measureText(date)
        val dash = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            strokeWidth = 6f * scale
            strokeCap = Paint.Cap.ROUND
        }
        val midY = 420.5f * scale
        val gap = 28f * scale
        val leftInner = (side - textW) / 2f - gap
        val rightInner = (side + textW) / 2f + gap
        if (leftInner - 235f * scale > 24f * scale) {
            canvas.drawLine(235f * scale, midY, leftInner, midY, dash)
        }
        if (1018f * scale - rightInner > 24f * scale) {
            canvas.drawLine(rightInner, midY, 1018f * scale, midY, dash)
        }
        canvas.restore()
    }

    private fun drawMuertos(
        canvas: Canvas,
        size: Int,
        cal: Calendar,
        use24Hour: Boolean,
        context: Context?,
    ) {
        val side = size.toFloat()
        val art = context?.let {
            BitmapFactory.decodeResource(it.resources, R.drawable.orlux_muertos_face)
        }
        if (art != null) {
            canvas.drawBitmap(
                art,
                Rect(0, 0, art.width, art.height),
                RectF(0f, 0f, side, side),
                Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG),
            )
            art.recycle()
        }
        val scale = side / 1024f
        val inset = 32f * scale
        canvas.save()
        canvas.clipPath(android.graphics.Path().apply {
            addOval(
                RectF(inset, inset, side - inset, side - inset),
                android.graphics.Path.Direction.CW,
            )
        })
        val black = Paint().apply { color = Color.BLACK }
        canvas.drawRect(220f * scale, 52f * scale, 820f * scale, 274f * scale, black)
        canvas.drawRect(145f * scale, 276f * scale, 885f * scale, 331f * scale, black)
        canvas.restore()

        val hour24 = cal.get(Calendar.HOUR_OF_DAY)
        val hour = if (use24Hour) hour24 else hour24.let { if (it % 12 == 0) 12 else it % 12 }
        val minute = cal.get(Calendar.MINUTE)
        val values = intArrayOf(hour / 10, hour % 10, minute / 10, minute % 10)
        val digitIds = intArrayOf(
            R.drawable.orlux_binary_cat_d0,
            R.drawable.orlux_binary_cat_d1,
            R.drawable.orlux_binary_cat_d2,
            R.drawable.orlux_binary_cat_d3,
            R.drawable.orlux_binary_cat_d4,
            R.drawable.orlux_binary_cat_d5,
            R.drawable.orlux_binary_cat_d6,
            R.drawable.orlux_binary_cat_d7,
            R.drawable.orlux_binary_cat_d8,
            R.drawable.orlux_binary_cat_d9,
        )
        val digitTop = floatArrayOf(60f, 68f, 60f, 60f, 75f, 60f, 60f, 60f, 60f, 60f)
        val glyphs = Array(4) { index ->
            context?.let { BitmapFactory.decodeResource(it.resources, digitIds[values[index]]) }
        }
        val colon = context?.let {
            BitmapFactory.decodeResource(it.resources, R.drawable.orlux_binary_cat_colon)
        }
        if (glyphs.all { it != null } && colon != null) {
            val glyphScale = 206f / 237f
            val widths = FloatArray(4) { glyphs[it]!!.width * glyphScale }
            var gapDigit = 36f
            var gapColon = 22f
            var total = widths.sum() + colon.width * glyphScale + gapDigit * 2f + gapColon * 2f
            val maxW = 516f
            if (total > maxW) {
                gapDigit = 14f
                gapColon = 12f
                total = widths.sum() + colon.width * glyphScale + gapDigit * 2f + gapColon * 2f
            }
            val fit = if (total > maxW) maxW / total else 1f
            val drawScale = scale * glyphScale * fit
            var x = (244f + (maxW - total * fit) / 2f) * scale
            val spritePaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            fun drawGlyph(glyph: Bitmap, top: Float) {
                val w = glyph.width * drawScale
                val h = glyph.height * drawScale
                canvas.drawBitmap(
                    glyph,
                    Rect(0, 0, glyph.width, glyph.height),
                    RectF(
                        x,
                        (163f + (top - 163f) * fit) * scale,
                        x + w,
                        (163f + (top - 163f) * fit) * scale + h,
                    ),
                    spritePaint,
                )
                x += w
            }
            drawGlyph(glyphs[0]!!, digitTop[values[0]])
            x += gapDigit * scale * fit
            drawGlyph(glyphs[1]!!, digitTop[values[1]])
            x += gapColon * scale * fit
            drawGlyph(colon, 101f)
            x += gapColon * scale * fit
            drawGlyph(glyphs[2]!!, digitTop[values[2]])
            x += gapDigit * scale * fit
            drawGlyph(glyphs[3]!!, digitTop[values[3]])
        }
        glyphs.forEach { it?.recycle() }
        colon?.recycle()

        val weekdays = arrayOf("SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT")
        val months = arrayOf("JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")
        val date = "${weekdays[cal.get(Calendar.DAY_OF_WEEK) - 1]}, ${months[cal.get(Calendar.MONTH)]} ${cal.get(Calendar.DAY_OF_MONTH)}"
        val datePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            textAlign = Paint.Align.CENTER
            textSize = 60f * scale
            typeface = android.graphics.Typeface.create("sans-serif", android.graphics.Typeface.BOLD)
        }
        val dateY = 278f * scale - datePaint.ascent()
        canvas.drawText(date, side / 2f, dateY, datePaint)
        val textW = datePaint.measureText(date)
        val dash = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            strokeWidth = 7f * scale
            strokeCap = Paint.Cap.SQUARE
        }
        val midY = 292f * scale
        val gap = 22f * scale
        val leftInner = (side - textW) / 2f - gap
        val rightInner = (side + textW) / 2f + gap
        if (leftInner - 151f * scale > 20f * scale) {
            canvas.drawLine(151f * scale, midY, leftInner, midY, dash)
        }
        if (880f * scale - rightInner > 20f * scale) {
            canvas.drawLine(rightInner, midY, 880f * scale, midY, dash)
        }
    }

    private fun hand(
        canvas: Canvas,
        cx: Float,
        cy: Float,
        degrees: Float,
        length: Float,
        width: Float,
        color: Int,
    ) {
        val a = Math.toRadians(degrees.toDouble())
        canvas.drawLine(
            cx,
            cy,
            cx + cos(a).toFloat() * length,
            cy + sin(a).toFloat() * length,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.color = color
                strokeWidth = width
                strokeCap = Paint.Cap.ROUND
            },
        )
    }

    private fun fibRoles(hours: Int, minuteUnits: Int): IntArray {
        val values = intArrayOf(1, 1, 2, 3, 5)
        var found: IntArray? = null
        fun search(index: Int, hourSum: Int, minuteSum: Int, acc: IntArray) {
            if (found != null) return
            if (hourSum > hours || minuteSum > minuteUnits) return
            if (index == values.size) {
                if (hourSum == hours && minuteSum == minuteUnits) found = acc.copyOf()
                return
            }
            for (role in 0..3) {
                acc[index] = role
                search(
                    index + 1,
                    hourSum + if (role == 1 || role == 3) values[index] else 0,
                    minuteSum + if (role == 2 || role == 3) values[index] else 0,
                    acc,
                )
            }
        }
        search(0, 0, 0, IntArray(5))
        return found ?: IntArray(5)
    }

    private data class Solar(val sunrise: Double, val sunset: Double)

    private fun solarDay(cal: Calendar): Solar {
        val sunrise = eventHour(cal, 0.0, rising = true) ?: 6.0
        val sunset = eventHour(cal, 0.0, rising = false) ?: 18.0
        return Solar(sunrise, sunset)
    }

    private fun sunIsUp(hour: Double, day: Solar) = hour >= day.sunrise && hour < day.sunset

    private fun hourOf(cal: Calendar): Double =
        cal.get(Calendar.HOUR_OF_DAY) + cal.get(Calendar.MINUTE) / 60.0

    private fun eventHour(cal: Calendar, altitude: Double, rising: Boolean): Double? {
        val lat = 40.0 * PI / 180
        val n = cal.get(Calendar.DAY_OF_YEAR)
        val decl = 23.44 * PI / 180 * sin(2 * PI * (284 + n) / 365)
        val alt = altitude * PI / 180
        val denom = cos(lat) * cos(decl)
        if (abs(denom) < 1e-9) return if (rising) 0.0 else 24.0
        val cosH = (sin(alt) - sin(lat) * sin(decl)) / denom
        if (cosH > 1) return null
        if (cosH < -1) return if (rising) 0.0 else 24.0
        val hours = acos(cosH.coerceIn(-1.0, 1.0)) * 12 / PI
        return if (rising) 12 - hours else 12 + hours
    }

    private fun periodColor(hour: Double, day: Solar): Int {
        if (hour >= day.sunrise && hour < day.sunset) {
            val morningEnd = eventHourNow(day, morning = true)
            val eveningStart = eventHourNow(day, morning = false)
            return if (hour < morningEnd || hour >= eveningStart) 0xFFF0A03A.toInt() else 0xFFF5C542.toInt()
        }
        if (hour >= day.sunrise - 0.6 && hour < day.sunrise) return 0xFF4F86C6.toInt()
        if (hour >= day.sunset && hour < day.sunset + 0.6) return 0xFF4F86C6.toInt()
        if (hour >= day.sunrise - 1.2 && hour < day.sunrise - 0.6) return 0xFF2F5F9A.toInt()
        if (hour >= day.sunset + 0.6 && hour < day.sunset + 1.2) return 0xFF2F5F9A.toInt()
        return 0xFF101828.toInt()
    }

    private fun eventHourNow(day: Solar, morning: Boolean): Double {
        return if (morning) min(day.sunrise + 0.7, 12.0) else max(day.sunset - 0.7, 12.0)
    }

    private fun moonWindow(cal: Calendar): Pair<Double, Double> {
        val phase = moonPhase(cal)
        val transit = (12 + phase * 24) % 24
        return Pair((transit - 6 + 24) % 24, (transit + 6) % 24)
    }

    private fun moonPhase(cal: Calendar): Double {
        val utc = Calendar.getInstance(TimeZone.getTimeZone("UTC"))
        utc.timeInMillis = cal.timeInMillis
        val known = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            set(2000, Calendar.JANUARY, 6, 18, 14, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val days = (utc.timeInMillis - known.timeInMillis) / 86400000.0
        var phase = (days % 29.530588) / 29.530588
        if (phase < 0) phase += 1
        return phase
    }

    private fun inWindow(hour: Double, start: Double, end: Double): Boolean {
        if (abs(start - end) < 0.001) return false
        return if (start < end) hour >= start && hour < end else hour >= start || hour < end
    }

    private fun isLeap(year: Int) = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}
