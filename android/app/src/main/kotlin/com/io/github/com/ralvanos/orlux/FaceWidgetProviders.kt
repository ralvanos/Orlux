package com.io.github.com.ralvanos.orlux

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle

abstract class FaceWidgetProvider : AppWidgetProvider() {
    abstract val face: String
    open val compact: Boolean = false

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(
                id,
                WidgetStore.buildFaceViews(
                    context,
                    face,
                    appWidgetManager.getAppWidgetOptions(id),
                    compact,
                ),
            )
        }
        WidgetStore.scheduleFaceTicks(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        appWidgetManager.updateAppWidget(
            appWidgetId,
            WidgetStore.buildFaceViews(context, face, newOptions, compact),
        )
    }

    override fun onEnabled(context: Context) {
        WidgetStore.scheduleFaceTicks(context)
    }

    override fun onDisabled(context: Context) {
        WidgetStore.scheduleFaceTicks(context)
    }
}

class HybridFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "hybrid"
}

class AnalogFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "analog"
}

class DualFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "dual"
}

class FibonacciFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "fibonacci"
}

class TartarianFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "tartarian"
}

class SundialFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "sundial"
}

class DayNightFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "daynight"
}

class FixedFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "fixed"
}

class VeniceFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "venice"
}

class BinaryCatFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "binarycat"
}

class MuertosFaceWidgetProvider : FaceWidgetProvider() {
    override val face = "muertos"
}

class HybridFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "hybrid"
    override val compact = true
}

class AnalogFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "analog"
    override val compact = true
}

class DualFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "dual"
    override val compact = true
}

class FibonacciFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "fibonacci"
    override val compact = true
}

class TartarianFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "tartarian"
    override val compact = true
}

class SundialFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "sundial"
    override val compact = true
}

class DayNightFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "daynight"
    override val compact = true
}

class FixedFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "fixed"
    override val compact = true
}

class VeniceFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "venice"
    override val compact = true
}

class BinaryCatFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "binarycat"
    override val compact = true
}

class MuertosFace2x2WidgetProvider : FaceWidgetProvider() {
    override val face = "muertos"
    override val compact = true
}

class WidgetTickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        WidgetStore.refreshAll(context)
        WidgetStore.scheduleFaceTicks(context)
    }
}

object FaceWidgets {
    val providers = listOf(
        HybridFaceWidgetProvider::class.java,
        AnalogFaceWidgetProvider::class.java,
        DualFaceWidgetProvider::class.java,
        FibonacciFaceWidgetProvider::class.java,
        TartarianFaceWidgetProvider::class.java,
        SundialFaceWidgetProvider::class.java,
        DayNightFaceWidgetProvider::class.java,
        FixedFaceWidgetProvider::class.java,
        VeniceFaceWidgetProvider::class.java,
        BinaryCatFaceWidgetProvider::class.java,
        MuertosFaceWidgetProvider::class.java,
        HybridFace2x2WidgetProvider::class.java,
        AnalogFace2x2WidgetProvider::class.java,
        DualFace2x2WidgetProvider::class.java,
        FibonacciFace2x2WidgetProvider::class.java,
        TartarianFace2x2WidgetProvider::class.java,
        SundialFace2x2WidgetProvider::class.java,
        DayNightFace2x2WidgetProvider::class.java,
        FixedFace2x2WidgetProvider::class.java,
        VeniceFace2x2WidgetProvider::class.java,
        BinaryCatFace2x2WidgetProvider::class.java,
        MuertosFace2x2WidgetProvider::class.java,
    )

    fun faceFor(cls: Class<*>): String = when (cls) {
        HybridFaceWidgetProvider::class.java, HybridFace2x2WidgetProvider::class.java -> "hybrid"
        AnalogFaceWidgetProvider::class.java, AnalogFace2x2WidgetProvider::class.java -> "analog"
        DualFaceWidgetProvider::class.java, DualFace2x2WidgetProvider::class.java -> "dual"
        FibonacciFaceWidgetProvider::class.java, FibonacciFace2x2WidgetProvider::class.java -> "fibonacci"
        TartarianFaceWidgetProvider::class.java, TartarianFace2x2WidgetProvider::class.java -> "tartarian"
        SundialFaceWidgetProvider::class.java, SundialFace2x2WidgetProvider::class.java -> "sundial"
        DayNightFaceWidgetProvider::class.java, DayNightFace2x2WidgetProvider::class.java -> "daynight"
        FixedFaceWidgetProvider::class.java, FixedFace2x2WidgetProvider::class.java -> "fixed"
        VeniceFaceWidgetProvider::class.java, VeniceFace2x2WidgetProvider::class.java -> "venice"
        BinaryCatFaceWidgetProvider::class.java, BinaryCatFace2x2WidgetProvider::class.java -> "binarycat"
        MuertosFaceWidgetProvider::class.java, MuertosFace2x2WidgetProvider::class.java -> "muertos"
        else -> "analog"
    }

    fun compactFor(cls: Class<*>): Boolean = when (cls) {
        HybridFace2x2WidgetProvider::class.java,
        AnalogFace2x2WidgetProvider::class.java,
        DualFace2x2WidgetProvider::class.java,
        FibonacciFace2x2WidgetProvider::class.java,
        TartarianFace2x2WidgetProvider::class.java,
        SundialFace2x2WidgetProvider::class.java,
        DayNightFace2x2WidgetProvider::class.java,
        FixedFace2x2WidgetProvider::class.java,
        VeniceFace2x2WidgetProvider::class.java,
        BinaryCatFace2x2WidgetProvider::class.java,
        MuertosFace2x2WidgetProvider::class.java,
        -> true
        else -> false
    }

    fun tickIntent(context: Context): PendingIntent {
        val intent = Intent(context, WidgetTickReceiver::class.java).setAction(ACTION_TICK)
        return PendingIntent.getBroadcast(
            context,
            71,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    const val ACTION_TICK = "com.io.github.com.ralvanos.orlux.WIDGET_TICK"
}
