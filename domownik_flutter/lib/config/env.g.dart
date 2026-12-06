// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'env.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// generated_from: .env
final class _Env {
  static const String serverUrl = 'http://localhost:8080/';

  static const List<int> _enviedkeysentryDsn = <int>[];

  static const List<int> _envieddatasentryDsn = <int>[];

  static final String sentryDsn = String.fromCharCodes(
    List<int>.generate(
      _envieddatasentryDsn.length,
      (int i) => i,
      growable: false,
    ).map((int i) => _envieddatasentryDsn[i] ^ _enviedkeysentryDsn[i]),
  );

  static const String sentryEnvironment = 'development';

  static const String googleClientId = '';

  static const String googleServerClientId = '';

  static const String googleRedirectUri = '';
}
