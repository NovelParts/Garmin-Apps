using Toybox.WatchUi;
using Toybox.Graphics;

class WorldView extends WatchUi.View {

    var phaseCount;
    var phaseDurations;
    var numCycles;
    var totalMinutes;
    var totalSessionSec;

    function initialize() {
        View.initialize();

        phaseCount       = 3;
        phaseDurations   = [4, 4, 4, 4];
        numCycles        = 10;
        totalMinutes     = 5;
        totalSessionSec  = numCycles * (phaseDurations[0] + phaseDurations[1] + phaseDurations[2]); // default-ish
    }

    function onShow() {
    }

    function onHide() {
    }

    function onUpdate(dc as Graphics.Dc) {

    dc.clear();
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);

    var cx = dc.getWidth() / 2;
    var cy = dc.getHeight() / 2;

    // Title
    dc.drawText(
        cx,
        cy - 40,
        Graphics.FONT_SMALL,
        "Phases",
        Graphics.TEXT_JUSTIFY_CENTER
    );

    // Big number
    dc.drawText(
        cx,
        cy,
        Graphics.FONT_LARGE,   // make it BIG
        phaseCount.toString(),
        Graphics.TEXT_JUSTIFY_CENTER
    );
    }

}
