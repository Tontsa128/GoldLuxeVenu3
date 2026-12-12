using Toybox.ActivityMonitor;
using Toybox.Complications;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;
using Toybox.Weather;

class GoldLuxeFace extends WatchUi.WatchFace {

    const GOLD = 0xD6A84B;
    const PALE_GOLD = 0xF2D58A;
    const BLACK = 0x050505;
    const WHITE = 0xF4F1E8;
    const MUTED = 0x8C8069;
    const GREEN = 0x79C879;

    function initialize() {
        WatchFace.initialize();
    }

    function onShow() {
        Complications.registerComplicationChangeCallback(
            self.method(:onComplicationChanged));
        subscribeNative(Complications.COMPLICATION_TYPE_HEART_RATE);
        subscribeNative(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
        subscribeNative(Complications.COMPLICATION_TYPE_CURRENT_WEATHER);
        subscribeNative(Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT);
    }

    function onHide() {
        Complications.unsubscribeFromAllUpdates();
    }

    function subscribeNative(complicationType) {
        try {
            Complications.subscribeToUpdates(new Complications.Id(complicationType));
        } catch (e) {
            // Unsupported or unavailable native complication remains -- on screen.
        }
    }

    function onComplicationChanged(complicationId) {
        WatchUi.requestUpdate();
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

        // Gold hour indices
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

    // Native Garmin complications are the supported source for live HR and weather.
    // Null/unavailable values are displayed as --; no values are fabricated.
    function getNativeValue(complicationType) {
        try {
            var id = new Complications.Id(complicationType);
            var complication = Complications.getComplication(id);
            if (complication != null) {
                return complication.value;
            }
        } catch (e) {
            // The system may not currently have a value for this complication.
        }
        return null;
    }

    function readHeartRate() {
        var value = getNativeValue(Complications.COMPLICATION_TYPE_HEART_RATE);
        if (value == null) {
            return "--";
        }
        return value.format("%d");
    }

    function weatherConditionLabel() {
        var condition = getNativeValue(Complications.COMPLICATION_TYPE_CURRENT_WEATHER);
        if (condition == null) {
            return "--";
        }
        if (condition == Weather.CONDITION_CLEAR || condition == Weather.CONDITION_FAIR ||
            condition == Weather.CONDITION_MOSTLY_CLEAR) {
            return "CLEAR";
        }
        if (condition == Weather.CONDITION_PARTLY_CLOUDY ||
            condition == Weather.CONDITION_PARTLY_CLEAR ||
            condition == Weather.CONDITION_THIN_CLOUDS) {
            return "PARTLY";
        }
        if (condition == Weather.CONDITION_MOSTLY_CLOUDY ||
            condition == Weather.CONDITION_CLOUDY) {
            return "CLOUDY";
        }
        if (condition == Weather.CONDITION_RAIN ||
            condition == Weather.CONDITION_LIGHT_RAIN ||
            condition == Weather.CONDITION_HEAVY_RAIN ||
            condition == Weather.CONDITION_DRIZZLE ||
            condition == Weather.CONDITION_SHOWERS ||
            condition == Weather.CONDITION_LIGHT_SHOWERS ||
            condition == Weather.CONDITION_HEAVY_SHOWERS) {
            return "RAIN";
        }
        if (condition == Weather.CONDITION_SNOW ||
            condition == Weather.CONDITION_LIGHT_SNOW ||
            condition == Weather.CONDITION_HEAVY_SNOW ||
            condition == Weather.CONDITION_FLURRIES) {
            return "SNOW";
        }
        if (condition == Weather.CONDITION_WINDY ||
            condition == Weather.CONDITION_SQUALL) {
            return "WIND";
        }
        if (condition == Weather.CONDITION_THUNDERSTORMS ||
            condition == Weather.CONDITION_SCATTERED_THUNDERSTORMS ||
            condition == Weather.CONDITION_CHANCE_OF_THUNDERSTORMS) {
            return "STORM";
        }
        if (condition == Weather.CONDITION_FOG ||
            condition == Weather.CONDITION_MIST) {
            return "FOG";
        }
        return "WX";
    }

    function readTemperature() {
        var value = getNativeValue(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
        if (value == null) {
            return weatherConditionLabel();
        }
        return weatherConditionLabel() + " " + value.format("%d") + "C";
    }

    function readNotificationCount() {
        // Prefer the live native complication so the display refreshes with its updates.
        var value = getNativeValue(Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT);
        if (value != null) {
            return value.format("%d");
        }

        // Fallback to the documented device setting if the complication has no value.
        try {
            var settings = System.getDeviceSettings();
            if (settings != null && settings.notificationCount != null) {
                return settings.notificationCount.format("%d");
            }
        } catch (e) {
            // Keep the display honest if neither API exposes a value.
        }
        return "--";
    }

    function readSteps() {
        try {
            var info = ActivityMonitor.getInfo();
            if (info != null && info.steps != null) {
                return info.steps.format("%d");
            }
        } catch (e) {
            // Activity tracking may be disabled or temporarily unavailable.
        }
        return "--";
    }

    function readBattery() {
        try {
            var stats = System.getSystemStats();
            if (stats != null && stats.battery != null) {
                return stats.battery.format("%d") + "%";
            }
        } catch (e) {
            // Battery data may be unavailable in the simulator.
        }
        return "--";
    }

    function drawMetrics(dc, cx, cy, radius) {
        drawMetric(dc, cx - radius * 0.48, cy + radius * 0.31,
            "HEART", readHeartRate(), GOLD);
        drawMetric(dc, cx + radius * 0.48, cy + radius * 0.31,
            "WEATHER", readTemperature(), GOLD);
        drawMetric(dc, cx - radius * 0.48, cy + radius * 0.61,
            "STEPS", readSteps(), WHITE);
        drawMetric(dc, cx + radius * 0.48, cy + radius * 0.61,
            "MESSAGES", readNotificationCount(), GREEN);
        drawMetric(dc, cx, cy + radius * 0.78,
            "BATTERY", readBattery(), GREEN);
    }

    function drawMetric(dc, x, y, label, value, valueColor) {
        dc.setColor(MUTED, BLACK);
        dc.drawText(x, y, Graphics.FONT_XTINY, label,
            Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(valueColor, BLACK);
        dc.drawText(x, y + 15, Graphics.FONT_SMALL, value,
            Graphics.TEXT_JUSTIFY_CENTER);
    }
}
