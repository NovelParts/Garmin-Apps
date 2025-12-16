using Toybox.WatchUi;

class BreathingRunDelegate extends WatchUi.InputDelegate {

    var view;       // BreathingRunView
    var worldView;  // WorldView

    function initialize(v, wv) {
        InputDelegate.initialize();
        view      = v;
        worldView = wv;
    }

    function onKey(evt as WatchUi.KeyEvent) {
        var key = evt.getKey();

        // BACK behavior depends on paused state
        if (key == WatchUi.KEY_ESC) {

            if (view.isPaused()) {
                // ✅ If paused: exit the app completely
                // (We know our stack: WorldView -> DurationGrid -> TimerSettings -> BreathingRun)
                WatchUi.popView(WatchUi.SLIDE_DOWN); // BreathingRunView
                WatchUi.popView(WatchUi.SLIDE_DOWN); // TimerSettingsView
                WatchUi.popView(WatchUi.SLIDE_DOWN); // DurationGridView
                WatchUi.popView(WatchUi.SLIDE_DOWN); // WorldView (root) → app exits
            } else {
                // If running: just go back one screen (stop session, return to timer settings)
                WatchUi.popView(WatchUi.SLIDE_DOWN);
            }

            return true;
        }

        // START/STOP (ENTER) = pause / resume
        if (key == WatchUi.KEY_ENTER) {
            if (view.isPaused()) {
                view.resume();
            } else {
                view.pause();
            }
            return true;
        }

        return false;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) {
        return false;
    }
}
