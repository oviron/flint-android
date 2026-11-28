// IResultInterface.aidl
package io.github.oviron.flint.service;

interface IResultInterface {
    oneway void onResult(in long runTime);
}