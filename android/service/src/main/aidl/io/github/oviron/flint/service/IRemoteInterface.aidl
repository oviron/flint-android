// IRemoteInterface.aidl
package io.github.oviron.flint.service;

import io.github.oviron.flint.service.ICallbackInterface;
import io.github.oviron.flint.service.IEventInterface;
import io.github.oviron.flint.service.IResultInterface;
import io.github.oviron.flint.service.IVoidInterface;
import io.github.oviron.flint.service.models.VpnOptions;
import io.github.oviron.flint.service.models.NotificationParams;

interface IRemoteInterface {
    // [session]: the app's session the call was asked in; one that ended is not run (SessionGate).
    void invokeAction(in String data, long session, in ICallbackInterface callback);
    void quickSetup(in String initParamsString, in String setupParamsString, long session, in ICallbackInterface callback, in IVoidInterface onStarted);
    // The app unbinds: calls of [session] and before that arrive later are not run.
    oneway void endSession(long session);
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