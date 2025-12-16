using Toybox.WatchUi;

class SessionDurationDelegate extends WatchUi.BehaviorDelegate {

    var view;

    function initialize(v as SessionDurationView) {
        BehaviorDelegate.initialize();
        view = v;
    }

    function onKey(evt as WatchUi.KeyEvent) {

        var key = evt.getKey();

        // Increase minutes (max 60)
        if (key == WatchUi.KEY_UP) {
            view.minutes += 1;
            if (view.minutes > 60) {
                view.minutes = 60;
            }
            WatchUi.requestUpdate();
        }

        // Decrease minutes (min 1)
        if (key == WatchUi.KEY_DOWN) {
            view.minutes -= 1;
            if (view.minutes < 1) {
                view.minutes = 1;
            }
            WatchUi.requestUpdate();
        }

        // Confirm: for now, just go back down one screen
        if (key == WatchUi.KEY_ENTER) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }

        return true;
    }
}
