using Toybox.WatchUi;
using Toybox.Graphics as G;
using Toybox.Timer;
using Toybox.Attention;
using Toybox.ActivityMonitor;


class BreathingRunView extends WatchUi.View {

    var worldView;

    var screenW;
    var screenH;

    var timer;

    var remainingSeconds; // total remaining session time
    var totalSeconds;     // total session time
    var cycleSeconds;     // total time per breathing cycle
    var numCycles;        // from how many cycles in the session

    var phaseCount;        // number of phases
    var durations;         // total durations

    var currentCycle;
    var currentPhaseIndex;      // 0..phaseCount-1
    var phaseRemainingSec;      // seconds left in current phase

    var sessionDone;
    
    var baselineStress = null;     // initial stress at session start
    var currentStress  = null;     // last-known stress
    var deltaStress    = null;     // currentStress - baselineStress
    var tickCount = 0;

    var paused = false;

    const TICK_MS = 250;   // update 4x per second

    var sessionElapsedMs;  // total elapsed in session
    var totalSessionMs;    // total planned session duration in ms

    var phaseElapsedMs;    // elapsed in current phase
    var phaseDurationMs;   // duration of current phase in ms
    var lastUpdateTime;    // timestamp of last update



    function initialize(wv) {
        View.initialize();
        worldView = wv;

        // Pull settings from worldView
        numCycles = worldView.numCycles;
        phaseCount = worldView.phaseCount;
        durations  = worldView.phaseDurations;

        if (durations == null) {
            durations = [4,4,4,4];
        }

        // Compute cycleSeconds from current phase settings
        var sum = 0;
        for (var i = 0; i < phaseCount && i < durations.size(); i += 1) {
            sum += durations[i];
        }

        if (sum <= 0) {
            sum = 4;
        }

        cycleSeconds = sum;

        // Total duration = cycles * cycleSeconds
        totalSeconds     = numCycles * cycleSeconds;
        remainingSeconds = totalSeconds;

        // ms-based timing
        totalSessionMs   = totalSeconds * 1000;
        sessionElapsedMs = 0;

        currentCycle      = 1;
        currentPhaseIndex = 0;

        // phase 0 duration
        var firstPhaseSec = durations[0];
        phaseDurationMs   = firstPhaseSec * 1000;
        phaseElapsedMs    = 0;

        sessionDone       = false;
    }

    function onLayout(dc) {
        screenW = dc.getWidth();
        screenH = dc.getHeight();
    }

    // Start timer + long vibrate when view is shown
    function onShow() {
        timer = new Timer.Timer();
        timer.start(method(:onTick), TICK_MS, true); // every 250 ms

        paused = false;

        // Long vibrate at session start
        buzzLong();
        updateStress();      // capture initial baseline
    }

    // Stop timer when hidden or popped
    function onHide() {
        if (timer != null) {
            timer.stop();
            timer = null;
        }
        paused = false;
    }

    // Called every second
    function onTick() as Void {
        if (sessionDone || paused) {
            return;
        }

        // Advance ms counters
        sessionElapsedMs += TICK_MS;
        phaseElapsedMs   += TICK_MS;

        // Clamp sessionElapsedMs to totalSessionMs
        if (sessionElapsedMs >= totalSessionMs) {
            sessionElapsedMs = totalSessionMs;
        }

        // Recompute remainingSeconds from ms (ceil so display doesn't lag)
        var remainingMs = totalSessionMs - sessionElapsedMs;
        if (remainingMs < 0) {
            remainingMs = 0;
        }
        remainingSeconds = (remainingMs + 999) / 1000; // ceil

        // Optional: keep a phaseRemainingSec for other logic / display
        var phaseRemainMs = phaseDurationMs - phaseElapsedMs;
        if (phaseRemainMs < 0) {
            phaseRemainMs = 0;
        }
        phaseRemainingSec = (phaseRemainMs + 999) / 1000;

        // Session finished?
        if (remainingMs == 0) {
            sessionDone = true;
            buzzLong();   // end buzz
            WatchUi.requestUpdate();
            return;
        }

        // Phase transition?
        if (phaseElapsedMs >= phaseDurationMs) {

            // Are we at the end of the last phase in the cycle?
            var atEndOfCycle = (currentPhaseIndex == phaseCount - 1);

            // Short vs medium buzz
            if (atEndOfCycle) {
                buzzMedium();
            } else {
                buzzShort();
            }

            // Move to next phase
            currentPhaseIndex += 1;

            if (currentPhaseIndex >= phaseCount) {
                // New cycle
                currentPhaseIndex = 0;
                currentCycle += 1;

                if (currentCycle > numCycles) {
                    currentCycle = numCycles;
                }
            }

            // Reset phase timing for new phase
            var thisPhaseSec = durations[currentPhaseIndex];
            phaseDurationMs  = thisPhaseSec * 1000;
            phaseElapsedMs   = 0;
        }

        // Periodic stress update if you want (e.g. every second)
         if (sessionElapsedMs % 1000 == 0) {
             updateStress();
          }

        WatchUi.requestUpdate();
    }



    // Helper: name for current phase based on count/index
    function getPhaseName() {
        var idx = currentPhaseIndex;
        var pc  = phaseCount;

        if (pc == 2) {
            // Simple in/out
            if (idx == 0) {
                return "Inhale";
            } else {
                return "Exhale";
            }
        } else if (pc == 3) {
            // Inhale / Hold / Exhale
            if (idx == 0) {
                return "Inhale";
            } else if (idx == 1) {
                return "Hold";
            } else {
                return "Exhale";
            }
        } else if (pc == 4) {
            // Inhale / Hold / Exhale / Hold
            if (idx == 0) {
                return "Inhale";
            } else if (idx == 1) {
                return "Hold";
            } else if (idx == 2) {
                return "Exhale";
            } else {
                return "Hold 2";
            }
        }

        // Fallback
        return "Phase " + (idx + 1).toString();
    }

    function onUpdate(dc) {
        dc.clear();
        dc.setColor(G.COLOR_LT_GRAY, G.COLOR_BLACK);

            // ---- Phase progress arc around the edge ----
            var phaseTotalMs = phaseDurationMs;

            if (phaseTotalMs > 0) {

                var phaseElapsed = phaseElapsedMs;
                if (phaseElapsed < 0) {
                    phaseElapsed = 0;
                } else if (phaseElapsed > phaseTotalMs) {
                    phaseElapsed = phaseTotalMs;
                }

                var linearProgress = phaseElapsed * 1.0 / phaseTotalMs;

                // Transform into grow/hold/shrink behavior based on phase
                var barProgress = getBarProgress(currentPhaseIndex, phaseCount, linearProgress);

                var centerX = screenW / 2;
                var centerY = screenH / 2;

                var radius = ((screenW < screenH) ? screenW : screenH) / 2 - 6;

                var startAngle = 270;  // top
                var endAngle   = startAngle - 360 * barProgress; // clockwise

                dc.setColor(G.COLOR_BLUE, G.COLOR_BLACK);
                dc.setPenWidth(10);

                dc.drawArc(centerX, centerY, radius, G.ARC_CLOCKWISE, startAngle, endAngle);

                dc.setPenWidth(1);
                dc.setColor(G.COLOR_WHITE, G.COLOR_BLACK);
            }

    

        // Title
        dc.drawText(
            screenW / 2,
            30,
            G.FONT_XTINY,
            "Breathing session",
            G.TEXT_JUSTIFY_CENTER
        );

        // Big countdown MM:SS
        var mins = remainingSeconds / 60;
        var secs = remainingSeconds % 60;

        var timeText;
        if (secs < 10) {
            timeText = mins.toString() + ":0" + secs.toString();
        } else {
            timeText = mins.toString() + ":" + secs.toString();
        }

        var centerY = screenH / 2;

        dc.drawText(
            screenW / 2,
            centerY - 75,
            G.FONT_NUMBER_HOT,
            timeText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Cycle indicator
        var cycleText = "Cycle " + currentCycle.toString() + " / " + numCycles.toString();
        dc.drawText(
            screenW / 2,
            centerY + 55,
            G.FONT_XTINY,
            cycleText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Phase name (Inhale / Hold / Exhale / etc.)
        var phaseText = getPhaseName();
        dc.drawText(
            screenW / 2,
            centerY + 10,
            G.FONT_SYSTEM_MEDIUM,
            phaseText,
            G.TEXT_JUSTIFY_CENTER
        );

        // Hint
        dc.drawText(
            screenW / 2,
            screenH - 48,
            G.FONT_XTINY,
            "Back = Stop",
            G.TEXT_JUSTIFY_CENTER
        );

        // Stress change display
        if (deltaStress != null) {
            var sign  = (deltaStress > 0) ? "+" : "";
            var text  = "ΔStress: " + sign + deltaStress.toString();

            // Set to red text on black background
            if (deltaStress > 0) {
                dc.setColor(G.COLOR_RED, G.COLOR_BLACK);
            } else {
                dc.setColor(G.COLOR_GREEN, G.COLOR_BLACK);
            }

            dc.drawText(
                screenW / 2,
                centerY - 75,
                G.FONT_XTINY,
                text,
                G.TEXT_JUSTIFY_CENTER
            );

            // Restore default color (white text)
            dc.setColor(G.COLOR_DK_GRAY, G.COLOR_BLACK);
        }

        if (paused) {
            dc.drawText(
                screenW / 2,
                centerY - 30,
                G.FONT_SYSTEM_LARGE,
                "II",
                G.TEXT_JUSTIFY_CENTER
            );
        }

    }

    // Custom short buzz (~150ms)
    function buzzShort() {
        Attention.vibrate([
            new Attention.VibeProfile(100, 100)
        ]);
    }

    // Custom long buzz (~350ms)
    function buzzLong() {
        Attention.vibrate([
            new Attention.VibeProfile(100, 500)
        ]);
    }
   
    // Custom medium buzz (~250ms)
    function buzzMedium() {
        Attention.vibrate([
        new Attention.VibeProfile(100, 250)
        ]);
    }
    
    function updateStress() {
        try {
        var info = ActivityMonitor.getInfo();
        
        // stress or stressScore depending on firmware
        var s = null;

        if (info != null) {
            if (info has :stress) {
                s = info.stress;            // most common
            } else if (info has :stressScore) {
                s = info.stressScore;       // some devices use this
            }
        }

        if (s != null) {
            currentStress = s;

            if (baselineStress == null) {
                baselineStress = currentStress;
            }

            deltaStress = currentStress - baselineStress;
        }
        } catch (e) {
            // ignore if unsupported
        }
    }
    function pause() {
        if (!paused && timer != null) {
            timer.stop();
            paused = true;
            WatchUi.requestUpdate();   // <-- force screen refresh
        }
    }

    function resume() {
        if (paused && timer != null) {
            timer.start(method(:onTick), TICK_MS, true);
            paused = false;
            WatchUi.requestUpdate();   // <-- refresh to remove PAUSED label
        }
    }

    function isPaused() {
    return paused;
    }

    function getBarProgress(phaseIndex, pc, linearProgress) {

        if (linearProgress < 0.0) {
            linearProgress = 0.0;
        } else if (linearProgress > 1.0) {
            linearProgress = 1.0;
        }

        if (pc == 2) {
            // 2-phase: Inhale / Exhale
            if (phaseIndex == 0) {
                // Inhale: 0 → 1
                return linearProgress;
            } else {
                // Exhale: 1 → 0
                return 1.0 - linearProgress;
            }

        } else if (pc == 3) {
            // 3-phase: Inhale / Hold / Exhale
            if (phaseIndex == 0) {
                // Inhale: 0 → 1
                return linearProgress;
            } else if (phaseIndex == 1) {
                // Hold: stay full
                return 1.0;
            } else {
                // Exhale: 1 → 0
                return 1.0 - linearProgress;
            }

        } else if (pc == 4) {
            // 4-phase: Inhale / Hold / Exhale / Hold2
            if (phaseIndex == 0) {
                // Inhale: 0 → 1
                return linearProgress;
            } else if (phaseIndex == 1) {
                // Hold: stay full
                return 1.0;
            } else if (phaseIndex == 2) {
                // Exhale: 1 → 0
                return 1.0 - linearProgress;
            } else {
                // Hold2 at bottom
                return 0.0;
            }
        }

        // Fallback: just use linear
        return linearProgress;
    }

}
