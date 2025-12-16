using Toybox.WatchUi;

class TimerSettingsDelegate extends WatchUi.InputDelegate {

    var view;       // TimerSettingsView
    var worldView;  // WorldView

    function initialize(v, wv) {
        InputDelegate.initialize();
        view      = v;
        worldView = wv;
    }

    function onKey(evt) {
        var key = evt.getKey();

        if (key == WatchUi.KEY_UP) {
            view.adjustMinutes(+1);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            view.adjustMinutes(-1);
            return true;
        } else if (key == WatchUi.KEY_ENTER) {
            // Save into worldView
            worldView.totalMinutes    = view.getMinutes();
            worldView.numCycles       = view.getNumCycles();
            worldView.totalSessionSec = view.getEffectiveSeconds();

            // Push the run/countdown screen
            var nextView     = new BreathingRunView(worldView);
            var nextDelegate = new BreathingRunDelegate(nextView, worldView);
            WatchUi.pushView(nextView, nextDelegate, WatchUi.SLIDE_LEFT);
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            return true;
        }

        return false;
    }
}
