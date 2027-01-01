package com.anugerahahmadfachrurochim.mobilefitsense

import android.content.Context
import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.ColorBuilders.argb
import androidx.wear.protolayout.DimensionBuilders.dp
import androidx.wear.protolayout.DimensionBuilders.expand
import androidx.wear.protolayout.DimensionBuilders.sp
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.google.common.util.concurrent.Futures
import com.google.common.util.concurrent.ListenableFuture

/**
 * Wear OS Tile (swipeable watch widget) showing FitSense daily summary:
 * active minutes, calories burned, and latest heart rate. Tapping the tile
 * opens FitSense directly on the watch.
 */
class FitSenseTileService : TileService() {

    override fun onTileRequest(
        requestParams: RequestBuilders.TileRequest,
    ): ListenableFuture<TileBuilders.Tile> {
        val prefs = getSharedPreferences(TILE_PREFS, Context.MODE_PRIVATE)
        val activeMinutes = prefs.getInt(KEY_ACTIVE_MINUTES, 0)
        val calories = prefs.getInt(KEY_CALORIES, 0)
        val bpm = prefs.getInt(KEY_BPM, 0)
        val activeText = if (activeMinutes > 0) "$activeMinutes min" else "--"
        val caloriesText = if (calories > 0) "$calories" else "--"
        val bpmText = if (bpm > 0) "$bpm" else "--"

        val launchAction = ActionBuilders.LaunchAction.Builder()
            .setAndroidActivity(
                ActionBuilders.AndroidActivity.Builder()
                    .setPackageName(packageName)
                    .setClassName(MainActivity::class.java.name)
                    .build()
            )
            .build()

        val root = LayoutElementBuilders.Box.Builder()
            .setWidth(expand())
            .setHeight(expand())
            .setHorizontalAlignment(LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER)
            .setVerticalAlignment(LayoutElementBuilders.VERTICAL_ALIGN_CENTER)
            .setModifiers(
                ModifiersBuilders.Modifiers.Builder()
                    .setBackground(
                        ModifiersBuilders.Background.Builder()
                            .setColor(argb(0xFF000000.toInt()))
                            .build()
                    )
                    .setClickable(
                        ModifiersBuilders.Clickable.Builder()
                            .setId("open_fitsense")
                            .setOnClick(launchAction)
                            .build()
                    )
                    .build()
            )
            .addContent(
                LayoutElementBuilders.Column.Builder()
                    .setHorizontalAlignment(LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER)
                    .addContent(
                        text("FitSense", 14f, 0xFFE7F9BE.toInt(), bold = true)
                    )
                    .addContent(spacer(6f))
                    .addContent(
                        text(activeText, 22f, 0xFFFFFFFF.toInt(), bold = true)
                    )
                    .addContent(spacer(8f))
                    .addContent(
                        LayoutElementBuilders.Row.Builder()
                            .setVerticalAlignment(LayoutElementBuilders.VERTICAL_ALIGN_CENTER)
                            .addContent(metricChip(caloriesText, "kcal", 0xFFFF7A30.toInt()))
                            .addContent(horizontalSpacer(10f))
                            .addContent(metricChip(bpmText, "bpm", 0xFFFF453A.toInt()))
                            .build()
                    )
                    .build()
            )
            .build()

        val timeline = TimelineBuilders.Timeline.Builder()
            .addTimelineEntry(
                TimelineBuilders.TimelineEntry.Builder()
                    .setLayout(
                        LayoutElementBuilders.Layout.Builder()
                            .setRoot(root)
                            .build()
                    )
                    .build()
            )
            .build()

        val tile = TileBuilders.Tile.Builder()
            .setResourcesVersion(RESOURCES_VERSION)
            .setFreshnessIntervalMillis(15 * 60 * 1000L)
            .setTileTimeline(timeline)
            .build()

        return Futures.immediateFuture(tile)
    }

    override fun onTileResourcesRequest(
        requestParams: RequestBuilders.ResourcesRequest,
    ): ListenableFuture<ResourceBuilders.Resources> {
        val resources = ResourceBuilders.Resources.Builder()
            .setVersion(RESOURCES_VERSION)
            .build()
        return Futures.immediateFuture(resources)
    }

    private fun metricChip(value: String, unit: String, color: Int): LayoutElementBuilders.Column {
        return LayoutElementBuilders.Column.Builder()
            .setHorizontalAlignment(LayoutElementBuilders.HORIZONTAL_ALIGN_CENTER)
            .addContent(text(value, 16f, color, bold = true))
            .addContent(text(unit, 10f, 0xFF9EA3AE.toInt(), bold = false))
            .build()
    }

    private fun text(value: String, sizeSp: Float, color: Int, bold: Boolean): LayoutElementBuilders.Text {
        val font = LayoutElementBuilders.FontStyle.Builder()
            .setSize(sp(sizeSp))
            .setColor(argb(color))
            .setWeight(
                if (bold) LayoutElementBuilders.FONT_WEIGHT_BOLD
                else LayoutElementBuilders.FONT_WEIGHT_NORMAL
            )
            .build()
        return LayoutElementBuilders.Text.Builder()
            .setText(value)
            .setFontStyle(font)
            .setMaxLines(1)
            .build()
    }

    private fun spacer(heightDp: Float): LayoutElementBuilders.Spacer {
        return LayoutElementBuilders.Spacer.Builder().setHeight(dp(heightDp)).build()
    }

    private fun horizontalSpacer(widthDp: Float): LayoutElementBuilders.Spacer {
        return LayoutElementBuilders.Spacer.Builder().setWidth(dp(widthDp)).build()
    }

    companion object {
        const val TILE_PREFS = "fitsense_wear_tile"
        const val KEY_ACTIVE_MINUTES = "active_minutes"
        const val KEY_ACTIVE_TARGET = "active_target"
        const val KEY_CALORIES = "calories"
        const val KEY_BPM = "bpm"
        private const val RESOURCES_VERSION = "1"
    }
}
