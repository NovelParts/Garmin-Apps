using Toybox.WatchUi;
using Toybox.Graphics as G;
using Toybox.Math as Math;

class DurationGridView extends WatchUi.View {

    const MIN_DURATION = 1;   // seconds
    const MAX_DURATION = 20;  // seconds

    var numPhases;        // 2, 3, or 4
    var durations;        // Array of Numbers
    var selectedIndex;    // which column is active
    var screenW;
    var screenH;

    // totalPhases = 2/3/4, existingDurations = null or Array of Numbers
    function initialize(totalPhases, existingDurations) {
        View.initialize();

        numPhases     = totalPhases;
        selectedIndex = 0;
        durations     = [];

        // Seed from existingDurations if provided, otherwise default to 4 sec
        for (var i = 0; i < numPhases; i += 1) {
            var value = 4;
            if (existingDurations != null && i < existingDurations.size()) {
                value = existingDurations[i];
            }
            durations.add(value);
        }
    }

    function onLayout(dc) {
        screenW = dc.getWidth();
        screenH = dc.getHeight();
    }

    function onUpdate(dc) {
    dc.clear();
    dc.setColor(G.COLOR_WHITE, G.COLOR_BLACK);

    // Title moved DOWN by 10px (was 30 → now 40)
    dc.drawText(
        screenW / 2,
        40,
        G.FONT_XTINY,
        "Phase durations (sec)",
        G.TEXT_JUSTIFY_CENTER
    );

    var colWidth = screenW / numPhases;

    // Keep center section where it was
    var centerY  = screenH / 2 - 5;

    for (var i = 0; i < numPhases; i += 1) {
        var colCenterX = (i + 0.5) * colWidth;

        // Highlight box around selected column
        if (i == selectedIndex) {
            var boxWidth  = colWidth - 10;
            var boxHeight = 70;
            dc.drawRectangle(
                colCenterX - boxWidth / 2,
                centerY - boxHeight / 2,
                boxWidth,
                boxHeight
            );
        }

        // "+" stays where it is
        dc.drawText(
            colCenterX,
            centerY - 35,
            G.FONT_TINY,
            "+",
            G.TEXT_JUSTIFY_CENTER
        );

        // Number stays centered
        var value = durations[i];
        var txt   = value.toString();
        dc.drawText(
            colCenterX,
            centerY-5,
            G.FONT_LARGE,
            txt,
            G.TEXT_JUSTIFY_CENTER
        );

        // "-" moved DOWN 10px (was centerY + 28 → now + 38)
        dc.drawText(
            colCenterX,
            centerY + 35,
            G.FONT_TINY,
            "-",
            G.TEXT_JUSTIFY_CENTER
        );
    }

    // Bottom text moved UP 20px (from -40 → -60)
    dc.drawText(
        screenW / 2,
        screenH - 70,
        G.FONT_XTINY,
        "L/R: select • U/D: change",
        G.TEXT_JUSTIFY_CENTER
    );

    dc.drawText(
        screenW / 2,
        screenH - 48,   // also moved up
        G.FONT_XTINY,
        "Start = OK • Back = Cancel",
        G.TEXT_JUSTIFY_CENTER
    );
}


    // Move highlighted column left/right
    function moveSelection(delta) {
        selectedIndex += delta;

        if (selectedIndex < 0) {
            selectedIndex = 0;
        } else if (selectedIndex >= numPhases) {
            selectedIndex = numPhases - 1;
        }

        WatchUi.requestUpdate();
    }

    // Change value of current phase up/down
    function adjustCurrent(delta) {
        var v = durations[selectedIndex] + delta;

        if (v < MIN_DURATION) {
            v = MIN_DURATION;
        } else if (v > MAX_DURATION) {
            v = MAX_DURATION;
        }

        durations[selectedIndex] = v;
        WatchUi.requestUpdate();
    }

    // Handle touch tap
    function handleTap(clickEvent) {
        var coords = clickEvent.getCoordinates();
        var x = coords[0];
        var y = coords[1];

        // Which column was tapped?
        var idxFloat = (x * numPhases) / screenW;
        var idx      = Math.floor(idxFloat);

        if (idx < 0) {
            idx = 0;
        } else if (idx >= numPhases) {
            idx = numPhases - 1;
        }

        selectedIndex = idx;

        var centerY = screenH / 2;

        // Tap above value -> increment; below -> decrement
        if (y < centerY - 8) {
            adjustCurrent(+1);
        } else if (y > centerY + 8) {
            adjustCurrent(-1);
        } else {
            WatchUi.requestUpdate();
        }
    }

    // Expose durations so delegate can save them
    function getDurations() {
        return durations;
    }
}
