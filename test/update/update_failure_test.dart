import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flint/common/common.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/update/update_client.dart';
import 'package:flint/update/update_plugin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('en')));

  group('what a failed update says', () {
    test('each reason reads as its own sentence, never the raw text', () {
      final l10n = appLocalizations;
      final expected = {
        UpdateFailure.untrusted: l10n.updateErrUntrusted,
        UpdateFailure.tooLarge: l10n.updateErrTooLarge,
        UpdateFailure.damaged: l10n.updateErrDamaged,
        UpdateFailure.storage: l10n.updateErrStorage,
        UpdateFailure.invalid: 'fallback',
      };
      for (final MapEntry(key: failure, value: text) in expected.entries) {
        final shown = appUpdateErrorText(
          UpdateException(failure, 'Downloaded APK checksum mismatch'),
          fallback: 'fallback',
        );
        expect(shown, text, reason: '$failure');
        expect(shown, isNot(contains('checksum')));
      }
    });

    test('a network error reads as one, anything else as the fallback', () {
      expect(
        appUpdateErrorText(const SocketException('x'), fallback: 'fallback'),
        appLocalizations.networkException,
      );
      expect(
        appUpdateErrorText(StateError('x'), fallback: 'fallback'),
        'fallback',
      );
    });
  });

  group('a native download error', () {
    Object mapped(String code) => UpdatePlugin.mapPlatformError(
      PlatformException(code: code, message: 'native text'),
      'https://github.com/x',
    );

    test('becomes the reason it stands for', () {
      UpdateFailure? failure(String code) => switch (mapped(code)) {
        UpdateException(:final failure) => failure,
        _ => null,
      };
      expect(failure('storage_error'), UpdateFailure.storage);
      expect(failure('invalid_path'), UpdateFailure.storage);
      expect(failure('size_limit'), UpdateFailure.tooLarge);
      expect(failure('untrusted_url'), UpdateFailure.untrusted);
      expect(failure('redirect_error'), UpdateFailure.untrusted);
      expect(failure('invalid_args'), UpdateFailure.invalid);
    });

    test('an install refusal becomes the reason it stands for', () {
      UpdateFailure? failure(String code, [Object? details]) =>
          UpdatePlugin.mapInstallError(
            PlatformException(code: code, message: 'native', details: details),
          )?.failure;
      expect(
        failure('verification_blocked', {'reason': 'network'}),
        UpdateFailure.verificationOffline,
      );
      expect(
        failure('verification_blocked', {'reason': 'blocked'}),
        UpdateFailure.verificationBlocked,
      );
      expect(
        failure('verification_blocked'),
        UpdateFailure.verificationBlocked,
      );
      expect(failure('verification_failed'), UpdateFailure.notThisApp);
      expect(failure('permission_denied'), UpdateFailure.permission);
      expect(failure('already_installing'), UpdateFailure.busy);
      // The installer's own refusals (UpdateInstallReceiver.installFailure).
      expect(failure('install_blocked'), UpdateFailure.installBlocked);
      expect(failure('install_storage'), UpdateFailure.storage);
      expect(failure('install_incompatible'), UpdateFailure.incompatible);
      expect(failure('install_conflict'), UpdateFailure.conflict);
      // Nothing more to say than that the install failed.
      expect(failure('install_failed'), isNull);
      expect(failure('invalid_args'), isNull);
      // Said apart, with the Android versions.
      expect(failure('needs_newer_android'), isNull);
    });

    test('each install reason has its own sentence', () {
      final l10n = appLocalizations;
      final expected = {
        UpdateFailure.verificationOffline: l10n.updateErrVerificationOffline,
        UpdateFailure.verificationBlocked: l10n.updateErrVerificationBlocked,
        UpdateFailure.notThisApp: l10n.updateErrNotThisApp,
        UpdateFailure.permission: l10n.updateErrPermission,
        UpdateFailure.busy: l10n.updateErrBusy,
        UpdateFailure.installBlocked: l10n.updateErrInstallBlocked,
        UpdateFailure.incompatible: l10n.updateErrIncompatible,
        UpdateFailure.conflict: l10n.updateErrConflict,
      };
      for (final MapEntry(key: failure, value: text) in expected.entries) {
        expect(
          appUpdateErrorText(
            UpdateException(failure, 'native'),
            fallback: 'fallback',
          ),
          text,
          reason: '$failure',
        );
      }
      expect(expected.values.toSet(), hasLength(expected.length));
    });

    test('a cancel, a TLS failure and the rest are told apart', () {
      expect(
        mapped('cancelled'),
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.cancel,
        ),
      );
      expect(mapped('tls_error'), isA<HandshakeException>());
      expect(mapped('io_error'), isA<SocketException>());
    });
  });

  group('the retry through the tunnel', () {
    DioException dio(DioExceptionType type, [Object? error]) => DioException(
      requestOptions: RequestOptions(path: 'https://github.com/x'),
      type: type,
      error: error,
    );

    test('is tried after a transport error', () {
      for (final e in <Object>[
        const SocketException('x'),
        const HttpException('x'),
        TimeoutException('x'),
        dio(DioExceptionType.connectionTimeout),
        dio(DioExceptionType.sendTimeout),
        dio(DioExceptionType.receiveTimeout),
        dio(DioExceptionType.connectionError),
        dio(DioExceptionType.unknown, const SocketException('x')),
      ]) {
        expect(UpdateClient.shouldTryProxy(e), isTrue, reason: '$e');
      }
    });

    test('is not tried after a refusal, a cancel or a bad answer', () {
      for (final e in <Object>[
        const UpdateException(UpdateFailure.damaged, 'x'),
        const HandshakeException('x'),
        dio(DioExceptionType.cancel),
        dio(DioExceptionType.badResponse),
        dio(DioExceptionType.unknown, StateError('x')),
        StateError('x'),
      ]) {
        expect(UpdateClient.shouldTryProxy(e), isFalse, reason: '$e');
      }
    });
  });
}
