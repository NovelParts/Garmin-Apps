using Toybox.WatchUi;
using Toybox.Graphics as G;

class TimerSettingsView extends WatchUi.View {

    var worldView;          // To read phaseCount + phaseDurations
    var screenW;
    var screenH;

    var minutes;            // user-selected target minutes
    var cycleSeconds;       // duration of one full breathing cycle (sec)
    var numCycles;          // computed number of cycles
    var effectiveSeconds;   // numCycles * cycleSeconds

    function initialize(wv) {
        View.initialize();
        worldView = wv;

        // Default to previous or 5 minutes
        if (worldView.totalMinutes == null) {
            minutes = 5;
        } else {
            minutes = worldView.totalMinutes;
        }

        computeCycles();
    }

    function onLayout(dc) {
        screenW = dc.getWidth();
        screenH = dc.getHeight();
    }

    // Compute cycle duration + number of cycles that fit into "minutes"
    function computeCycles() {
        var pc   = worldView.phaseCount;
        var durs = worldView.phaseDurations;

        // Sum durations for active phases
        var sum = 0;
        if (durs != null) {
            for (var i = 0; i < pc && i < durs.size(); i += 1) {
                sum += durs[i];
            }
        }

        if (sum <= 0) {
            sum = 4; // fallback
        }

        cycleSeconds = sum;

        var totalSeconds = minutes * 60;

        // Round to nearest integer: (total + half cycle) / cycle
        var n = (totalSeconds + cycleSeconds / 2) / cycleSeconds;
        if (n < 1) {
            n = 1;
        }

        numCycles        = n;
        effectiveSeconds = numCycles * cycleSeconds;
    }

    function onUpdate(dc) {
        dc.clear();
        dc.setColor(G.COLOR_WHITE, G.COLOR_BLACK);

        // Title
        dc.drawText(
            screenW / 2,
            30,
            G.FONT_XTINY,
            "Session length",
            G.TEXT_JUSTIFY_CENTER
        );

        var centerY = screenH / 2;

        // Big minutes number
        var minutesText = minutes.toString() + " min";
        dc.drawText(
            screenW / 2,
            centerY - 45,//was -25
            G.FONT_LARGE,
            minutesText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Show computed cycles
        var cyclesText = "Cycles: " + numCycles.toString();
        dc.drawText(
            screenW / 2,
            centerY + 10,  //was20
            G.FONT_XTINY,
            cyclesText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Show effective (rounded) time in mm:ss
        var effMin = effectiveSeconds / 60;
        var effSec = effectiveSeconds % 60;

        var effText;
        if (effSec < 10) {
            effText = "Effective: " + effMin.toString() + ":0" + effSec.toString();
        } else {
            effText = "Effective: " + effMin.toString() + ":" + effSec.toString();
        }

        dc.drawText(
            screenW / 2,
            centerY + 26, //was 36
            G.FONT_XTINY,
            effText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Hints
        dc.drawText(
            screenW / 2,
            screenH - 80,
            G.FONT_XTINY,
            "Up/Down: minutes",
            G.TEXT_JUSTIFY_CENTER
        );

        dc.drawText(
            screenW / 2,
            screenH - 58,
            G.FONT_XTINY,
            "Start = Begin • Back = Cancel",
            G.TEXT_JUSTIFY_CENTER
        );
    }

    // Adjust target minutes, then recompute cycles
    function adjustMinutes(delta) {
        minutes += delta;

        if (minutes < 1) {
            minutes = 1;
        } else if (minutes > 120) {
            minutes = 120;
        }

        computeCycles();
        WatchUi.requestUpdate();
    }

    function getMinutes() {
        return minutes;
    }

    function getNumCycles() {
        return numCycles;
    }

    function getEffectiveSeconds() {
        return effectiveSeconds;
    }
}
