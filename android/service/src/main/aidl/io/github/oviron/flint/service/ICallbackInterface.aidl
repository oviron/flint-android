// ICallbackInterface.aidl
package io.github.oviron.flint.service;

import io.github.oviron.flint.service.IAckInterface;

interface ICallbackInterface {
    oneway void onResult(in byte[] data,in boolean last, in IAckInterface ack);
    // The reply will not come whole (:remote stopping, the send failed).
    oneway void onFailed(in String reason);
}