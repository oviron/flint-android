// IRemoteInterface.aidl
package io.github.oviron.flint.service;

import io.github.oviron.flint.service.ICallbackInterface;
import io.github.oviron.flint.service.IEventInterface;
import io.github.oviron.flint.service.IResultInterface;
import io.github.oviron.flint.service.IVoidInterface;
import io.github.oviron.flint.service.models.VpnOptions;
import io.github.oviron.flint.service.models.NotificationParams;

interface IRemoteInterface {
    void invokeAction(in String data, in ICallbackInterface callback);
    void quickSetup(in String initParamsString, in String setupParamsString, in ICallbackInterface callback, in IVoidInterface onStarted);
    void updateNotificationParams(in NotificationParams params);
    void startService(in VpnOptions options, in long runTime, in IResultInterface result);
    void stopService(in IResultInterface result);
    void setEventListener(in IEventInterface event);
    long getRunTime();
    boolean isTunnelUp();
    void killForLibrarySwap();
    String getLoadedCore();
    // Why the last start failed, or null.
    String getStartError();
}