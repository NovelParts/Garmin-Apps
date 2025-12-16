using Toybox.WatchUi;

class Delegate extends WatchUi.BehaviorDelegate {

    var view;   // WorldView

    function initialize(v as WorldView) {
        BehaviorDelegate.initialize();
        view = v;
    }

    function onKey(evt as WatchUi.KeyEvent) {
        var key = evt.getKey();

        // BACK on the root screen → exit app
        if (key == WatchUi.KEY_ESC) {
            // This pops the initial view; app exits cleanly
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            return true;
        }

        // UP increases phase count, max 4
        if (key == WatchUi.KEY_UP) {
            if (view.phaseCount < 4) {
                view.phaseCount += 1;
                WatchUi.requestUpdate();
            }
            return true;
        }

        // DOWN decreases phase count, min 2
        if (key == WatchUi.KEY_DOWN) {
            if (view.phaseCount > 2) {
                view.phaseCount -= 1;
                WatchUi.requestUpdate();
            }
            return true;
        }

        // ENTER → go to phase duration screen (2/3/4 columns)
        if (key == WatchUi.KEY_ENTER) {
            var totalPhases       = view.phaseCount;      // 2, 3, or 4
            var existingDurations = view.phaseDurations;  // from WorldView

            var nextView     = new DurationGridView(totalPhases, existingDurations);
            var nextDelegate = new DurationGridDelegate(nextView, view);

            WatchUi.pushView(nextView, nextDelegate, WatchUi.SLIDE_UP);
            return true;
        }

        // Anything else: let system handle if needed
        return false;
    }
}
