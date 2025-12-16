using Toybox.Application;
using Toybox.WatchUi;

class CyclesApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        var v = new WorldView();      // create the view
        var d = new Delegate(v);      // create the delegate with that view
        return [ v, d ];              // return [View, InputDelegate]
    }
}
