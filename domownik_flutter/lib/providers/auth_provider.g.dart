// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Current sign-in state; `null` when signed out. An anonymous account counts as signed in.

@ProviderFor(Auth)
final authProvider = AuthProvider._();

/// Current sign-in state; `null` when signed out. An anonymous account counts as signed in.
final class AuthProvider extends $NotifierProvider<Auth, AuthSuccess?> {
  /// Current sign-in state; `null` when signed out. An anonymous account counts as signed in.
  AuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authHash();

  @$internal
  @override
  Auth create() => Auth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthSuccess? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AuthSuccess?>(value));
  }
}

String _$authHash() => r'96a4386ef0c15ec998ac32466c18078f224158c1';

/// Current sign-in state; `null` when signed out. An anonymous account counts as signed in.

abstract class _$Auth extends $Notifier<AuthSuccess?> {
  AuthSuccess? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthSuccess?, AuthSuccess?>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<AuthSuccess?, AuthSuccess?>, AuthSuccess?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
