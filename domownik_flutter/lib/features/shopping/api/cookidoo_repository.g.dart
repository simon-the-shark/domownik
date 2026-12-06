// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cookidoo_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
/// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
/// State: null while unknown (offline, no shared space yet).

@ProviderFor(Cookidoo)
final cookidooProvider = CookidooProvider._();

/// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
/// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
/// State: null while unknown (offline, no shared space yet).
final class CookidooProvider extends $AsyncNotifierProvider<Cookidoo, CookidooStatus?> {
  /// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
  /// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
  /// State: null while unknown (offline, no shared space yet).
  CookidooProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cookidooProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cookidooHash();

  @$internal
  @override
  Cookidoo create() => Cookidoo();
}

String _$cookidooHash() => r'9edd3a8adfe28501f393dbab9208520287c26c20';

/// The household's Cookidoo connection and its list exchange. Cookidoo is reached only through our server (it keeps
/// the tokens); everything here needs the internet, while the shopping list itself stays local and works offline.
/// State: null while unknown (offline, no shared space yet).

abstract class _$Cookidoo extends $AsyncNotifier<CookidooStatus?> {
  FutureOr<CookidooStatus?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<CookidooStatus?>, CookidooStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<CookidooStatus?>, CookidooStatus?>,
              AsyncValue<CookidooStatus?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
