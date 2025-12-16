using Toybox.WatchUi;

class DurationGridDelegate extends WatchUi.InputDelegate {

    var view;       // DurationGridView
    var worldView;  // WorldView (the first screen)

    function initialize(v, wv) {
        InputDelegate.initialize();
        view      = v;
        worldView = wv;
    }

    function onKey(evt) {
        var key = evt.getKey();

        if (key == WatchUi.KEY_LEFT) {
            view.moveSelection(-1);
            return true;
        } else if (key == WatchUi.KEY_RIGHT) {
            view.moveSelection(1);
            return true;
        } else if (key == WatchUi.KEY_UP) {
            view.adjustCurrent(+1);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            view.adjustCurrent(-1);
            return true;
        } else if (key == WatchUi.KEY_ENTER) {
            // Save durations back to the main WorldView
            worldView.phaseDurations = view.getDurations();

            // ➜ Go to timer settings screen (total minutes → cycles)
            var nextView     = new TimerSettingsView(worldView);
            var nextDelegate = new TimerSettingsDelegate(nextView, worldView);

            WatchUi.pushView(nextView, nextDelegate, WatchUi.SLIDE_LEFT);
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            return true;
        }

        return false;
    }

    function onTap(clickEvent) {
        view.handleTap(clickEvent);
        return true;
    }
}
