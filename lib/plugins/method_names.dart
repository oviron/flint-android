// Shared MethodChannel method-name constants for the Dart→Kotlin bridges.
// Kotlin side: the plugin of the same name under android/app/.../plugins.

abstract final class ServiceMethod {
  static const init = 'init';
  static const shutdown = 'shutdown';
  static const invokeAction = 'invokeAction';
  static const getRunTime = 'getRunTime';
  static const syncState = 'syncState';
  static const start = 'start';
  static const stop = 'stop';
  static const requestStop = 'requestStop';
  // Inbound (Kotlin → Dart)
  static const event = 'event';
  static const crash = 'crash';
  static const runState = 'runState';
  static const tunnelPhase = 'tunnelPhase';
  static const startFailed = 'startFailed';
}

abstract final class LibraryMethod {
  static const expectedBridgeAbi = 'expectedBridgeAbi';
  static const bundledVersions = 'bundledVersions';
  static const deviceAbi = 'deviceAbi';
  static const listInstalled = 'listInstalled';
  static const activeDirs = 'activeDirs';
  static const installFromAar = 'installFromAar';
  static const setActive = 'setActive';
  static const clearActive = 'clearActive';
  static const clearLoadFailure = 'clearLoadFailure';
  static const deleteInstalled = 'deleteInstalled';
  static const runningCore = 'runningCore';
  static const selectedEngine = 'selectedEngine';
  static const setSelectedEngine = 'setSelectedEngine';
}

abstract final class NetworkRulesMethod {
  static const setEnabled = 'setEnabled';
  static const getStatus = 'getStatus';
  static const reevaluate = 'reevaluate';
  static const resumeAutomation = 'resumeAutomation';
  static const switchSettled = 'switchSettled';
  static const switchDropped = 'switchDropped';
  static const preview = 'preview';
  // Inbound (Kotlin → Dart)
  static const statusChanged = 'statusChanged';
  static const switchProfile = 'switchProfile';
}

abstract final class TransferMethod {
  static const sibling = 'sibling';
  static const pull = 'pull';
}

abstract final class UpdateMethod {
  static const supportedAbis = 'supportedAbis';
  static const canRequestPackageInstalls = 'canRequestPackageInstalls';
  static const requestInstallPermission = 'requestInstallPermission';
  static const installApk = 'installApk';
  static const directGet = 'directGet';
  static const directDownload = 'directDownload';
  static const cancelDirectDownload = 'cancelDirectDownload';
  // Inbound (Kotlin → Dart)
  static const downloadProgress = 'downloadProgress';
}

abstract final class AppMethod {
  static const exit = 'exit';
  static const underlyingNetwork = 'underlyingNetwork';
  static const getUnderlyingNetwork = 'getUnderlyingNetwork';
  static const getSdkInt = 'getSdkInt';
  static const getCorePorts = 'getCorePorts';
  static const setCorePorts = 'setCorePorts';
  // PortCalls.kt
  static const portUsable = 'portUsable';
  static const portAnswers = 'portAnswers';
  static const requestBatteryExemption = 'requestBatteryExemption';
  static const moveTaskToBack = 'moveTaskToBack';
  static const getPackages = 'getPackages';
  static const requestLocalNetworkPermission = 'requestLocalNetworkPermission';
  static const getPackageIcon = 'getPackageIcon';
  static const tip = 'tip';
  static const initShortcuts = 'initShortcuts';
  static const updateExcludeFromRecents = 'updateExcludeFromRecents';
  static const isAutoStartEnabled = 'isAutoStartEnabled';
  static const setAutoStartEnabled = 'setAutoStartEnabled';
  static const getLogDirectory = 'getLogDirectory';
  static const getHealthStats = 'getHealthStats';
  static const isInstalledAppsPermissionMissing =
      'isInstalledAppsPermissionMissing';
  static const requestAddTile = 'requestAddTile';
  static const isPirateIconEnabled = 'isPirateIconEnabled';
  static const setPirateIconEnabled = 'setPirateIconEnabled';
  static const seedGeoDatabases = 'seedGeoDatabases';
  static const applyConfig = 'applyConfig';
  static const updateConfig = 'updateConfig';
  static const readAccepted = 'readAccepted';
  static const writeAccepted = 'writeAccepted';
  static const pruneNetworkRulesBundles = 'pruneNetworkRulesBundles';
  static const syncFiles = 'syncFiles';
  static const getLiveUpdateState = 'getLiveUpdateState';
  static const openLiveUpdateSettings = 'openLiveUpdateSettings';
}

abstract final class FileMethod {
  static const open = 'open';
  static const pickImage = 'pickImage';
  static const save = 'save';
}

abstract final class QrMethod {
  static const start = 'start';
  static const stop = 'stop';
  static const setTorch = 'setTorch';
  static const setWindow = 'setWindow';
  static const decodeImage = 'decodeImage';
}
