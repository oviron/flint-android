// IEventInterface.aidl
package io.github.oviron.flint.service;

import io.github.oviron.flint.service.IAckInterface;

interface IEventInterface {
    oneway void onEvent(in String id, in byte[] data,in boolean isSuccess, in IAckInterface ack);
}