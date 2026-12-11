// ignore_for_file: constant_identifier_names

import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

const appName = 'Flint';
const coreName = 'clash.meta';
const browserUa =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
const packageName = 'io.github.oviron.flint';
// The CI canary build, installed beside the stable app (see README).
const canaryPackageName = '$packageName.canary';
// Every Flint build that can run on one device: stable, canary, local dev.
const flintPackageNames = {packageName, canaryPackageName, '$packageName.dev'};

/// The package of this running build, set once at startup from
/// PackageInfo ([initRunningPackageName]); [packageName] before that.
String get runningPackageName => _runningPackageName ?? packageName;
String? _runningPackageName;

/// Sets [runningPackageName] at startup. A package can only be what it is:
/// another one later is a mistake.
void initRunningPackageName(String name) {
  final set = _runningPackageName;
  if (set != null && set != name) {
    throw StateError('The running package is $set already, not $name');
  }
  _runningPackageName = name;
}

/// Runs a test as [name]'s build; null goes back to before startup.
@visibleForTesting
void overrideRunningPackageName(String? name) => _runningPackageName = name;
const maxTextScale = 1.4;
const minTextScale = 0.8;

const watchExecution = true;

const profileRequestTimeoutDuration = Duration(seconds: 30);
const profileValidationTimeoutDuration = Duration(seconds: 15);
const commonDuration = Duration(milliseconds: 300);
const defaultUpdateDuration = Duration(days: 1);
const profilesDirectoryName = 'profiles';
const localhost = '127.0.0.1';
const configKey = 'config';
const repository = 'oviron/flint-android';
const upstreamRepository = 'chen08209/FlClash';
const defaultTestUrl = 'https://www.gstatic.com/generate_204';

// Separate endpoint for DIRECT outbound delay test. Microsoft NCSI is a
// neutral, no-tracking, always-on probe that works in geographies where
// the upstream proxy URL might be reachable only through the tunnel.
const defaultDirectTestUrl = 'http://www.msftncsi.com/ncsi.txt';

String getDelayTestUrl({required String proxyName, required String testUrl}) {
  return proxyName == UsedProxy.DIRECT.value ? defaultDirectTestUrl : testUrl;
}

final commonFilter = ImageFilter.blur(
  sigmaX: 5,
  sigmaY: 5,
  tileMode: TileMode.mirror,
);

const listEquality = ListEquality();
const trackerInfoListEquality = ListEquality<TrackerInfo>();
const logListEquality = ListEquality<Log>();
const ruleListEquality = ListEquality<Rule>();
const scriptListEquality = ListEquality<Script>();
const profileListEquality = ListEquality<Profile>();

// The Iskra coral. The accent shipped before it, up to v0.2.8, is moved here
// on upgrade (`migrateLegacyAccent`).
const defaultPrimaryColor = 0xFFFF9A69;
const legacyDefaultPrimaryColor = 0XFFD8C0C3;

const maxLength = 1000;

const defaultPrimaryColors = [
  0xFF795548,
  0xFF03A9F4,
  0xFFFFFF00,
  0XFFBBC9CC,
  0XFFABD397,
  defaultPrimaryColor,
  0XFF665390,
];

const scriptTemplate = '''
const main = (config) => {
  return config;
}''';

const backupDatabaseName = 'database.sqlite';
const configJsonName = 'config.json';
