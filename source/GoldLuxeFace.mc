using Toybox.ActivityMonitor;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;

class GoldLuxeFace extends WatchUi.WatchFace {

    const GOLD = 0xD6A84B;
    const PALE_GOLD = 0xF2D58A;
    const BLACK = 0x050505;
    const WHITE = 0xF4F1E8;
    const MUTED = 0x8C8069;

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var radius = (w < h ? w : h) / 2;

        dc.setColor(BLACK, BLACK);
        dc.clear();
        dc.setColor(GOLD, BLACK);
        dc.drawCircle(cx, cy, radius - 7);
        dc.setColor(MUTED, BLACK);
        dc.drawCircle(cx, cy, radius - 14);

        for (var i = 0; i < 12; i += 1) {
            var angle = (i * 30 - 90) * 0.0174533;
            var outer = radius - 25;
            var inner = radius - (i % 3 == 0 ? 53 : 39);
            dc.setPenWidth(i % 3 == 0 ? 4 : 2);
            dc.setColor(i % 3 == 0 ? PALE_GOLD : GOLD, BLACK);
            dc.drawLine(
                cx + Math.cos(angle) * inner,
                cy + Math.sin(angle) * inner,
                cx + Math.cos(angle) * outer,
                cy + Math.sin(angle) * outer
            );
        }

        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var hourAngle = (((now.hour % 12) + now.min / 60.0) * 30 - 90) * 0.0174533;
        var minuteAngle = (now.min * 6 - 90) * 0.0174533;

        dc.setPenWidth(7);
        dc.setColor(PALE_GOLD, BLACK);
        dc.drawLine(cx, cy,
            cx + Math.cos(hourAngle) * radius * 0.34,
            cy + Math.sin(hourAngle) * radius * 0.34);

        dc.setPenWidth(4);
        dc.setColor(WHITE, BLACK);
        dc.drawLine(cx, cy,
            cx + Math.cos(minuteAngle) * radius * 0.53,
            cy + Math.sin(minuteAngle) * radius * 0.53);

        dc.setColor(GOLD, BLACK);
        dc.fillCircle(cx, cy, 7);
        dc.setColor(BLACK, GOLD);
        dc.fillCircle(cx, cy, 3);

        drawDate(dc, cx, cy - radius * 0.43, now);
        drawMetrics(dc, cx, cy, radius);
    }

    function drawDate(dc, cx, y, now) {
        var dateText = Lang.format("$1$ $2$", [
            now.day.format("%02d"),
            monthName(now.month)
        ]);
        dc.setColor(GOLD, BLACK);
        dc.fillRoundRect(cx - 65, y - 15, 130, 30, 12);
        dc.setColor(BLACK, GOLD);
        dc.drawText(cx, y - 9, Graphics.FONT_XTINY, dateText,
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    function monthName(month) {
        var names = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                     "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        return names[month - 1];
    }

    function drawMetrics(dc, cx, cy, radius) {
        var steps = "--";
        var calories = "--";
        var battery = "--";

        try {
            var info = ActivityMonitor.getInfo();
            if (info != null) {
                if (info.steps != null) {
                    steps = info.steps.format("%d");
                }
                if (info.calories != null) {
                    calories = info.calories.format("%d");
                }
            }
        } catch (e) {
            // Unavailable device values remain visibly unavailable.
        }

        try {
            var stats = System.getSystemStats();
            if (stats != null && stats.battery != null) {
                battery = stats.battery.format("%d") + "%";
            }
        } catch (e2) {
            // Simulator may not provide battery data.
        }

        drawMetric(dc, cx - radius * 0.49, cy + radius * 0.31, "STEPS", steps);
        drawMetric(dc, cx + radius * 0.49, cy + radius * 0.31, "KCAL", calories);
        drawMetric(dc, cx, cy + radius * 0.63, "BATTERY", battery);
    }

    function drawMetric(dc, x, y, label, value) {
        dc.setColor(MUTED, BLACK);
        dc.drawText(x, y, Graphics.FONT_XTINY, label,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(WHITE, BLACK);
        dc.drawText(x, y + 15, Graphics.FONT_SMALL, value,
            Graphics.TEXT_JUSTIFY_CENTER);
    }
}
