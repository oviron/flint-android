// ICallbackInterface.aidl
package io.github.oviron.flint.service;

import io.github.oviron.flint.service.IAckInterface;

interface ICallbackInterface {
    oneway void onResult(in byte[] data,in boolean isSuccess, in IAckInterface ack);
}