using Toybox.Application;
using Toybox.WatchUi;

class GoldLuxeApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new GoldLuxeFace() ];
    }
}
