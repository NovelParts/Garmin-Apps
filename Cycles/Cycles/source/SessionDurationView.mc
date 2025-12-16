using Toybox.WatchUi;
using Toybox.Graphics;

class SessionDurationView extends WatchUi.View {

    var minutes;

    function initialize(startMinutes) {
        View.initialize();
        minutes = startMinutes;   // default e.g. 10 minutes
    }

    function onUpdate(dc as Graphics.Dc) {
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);

        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;

        // Header
        dc.drawText(
            cx,
            cy - 40,
            Graphics.FONT_SMALL,
            "Set Session Length",
            Graphics.TEXT_JUSTIFY_CENTER
        );

        // Hint
        dc.drawText(
            cx,
            cy - 10,
            Graphics.FONT_XTINY,
            "Minutes (UP/DOWN, START to confirm)",
            Graphics.TEXT_JUSTIFY_CENTER
        );

        // Big minutes number
        dc.drawText(
            cx,
            cy + 15,
            Graphics.FONT_LARGE,
            minutes.toString(),
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }
}
