import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class zzClockPlusApp extends Application.AppBase {
    private var _view as zzClockPlusView?;

    // 업데이트한 기기의 설정 화면에도 새 버전이 보이게 덮어쓴다.
    // onStart() 는 백그라운드 프로세스에서도 불려 설정값을 쓸 수 없으므로
    // 전경에서만 불리는 getInitialView() 에서 한다.
    const APP_VERSION = "1.0.4";

    function initialize() { AppBase.initialize(); }

    (:typecheck(disableBackgroundCheck))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        if (Application.Properties.getValue("appVersion") != APP_VERSION) {
            Application.Properties.setValue("appVersion", APP_VERSION);
        }
        _view = new zzClockPlusView();
        if (System has :ServiceDelegate) {
            Background.registerForTemporalEvent(new Time.Duration(5 * 60));   // 5분마다 온도 읽기
        }
        return [_view as zzClockPlusView];
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new TempServiceDelegate()];
    }

    // 백그라운드 서비스가 보낸 온도(섭씨) 저장
    function onBackgroundData(data as Application.PersistableType) as Void {
        if (data instanceof Number || data instanceof Float) {
            Application.Storage.setValue("sensorTemp", data);
            WatchUi.requestUpdate();
        }
    }

    // 기기가 주간 <-> 야간으로 바뀔 때 (API 4.1.2 이상).
    // 배경이 투명인 칸의 글자색이 여기에 걸린다
    (:typecheck(disableBackgroundCheck))
    function onNightModeChanged() as Void {
        if (_view != null) { (_view as zzClockPlusView).readNightMode(); }
        WatchUi.requestUpdate();
    }

    (:typecheck(disableBackgroundCheck))
    function onSettingsChanged() as Void {
        if (_view != null) { (_view as zzClockPlusView).readSettings(); }
        WatchUi.requestUpdate();
    }
}
