// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'split_schemes_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saved ways of splitting ("Rossmann: kosmetyki osobno"), by name.

@ProviderFor(splitSchemes)
final splitSchemesProvider = SplitSchemesProvider._();

/// Saved ways of splitting ("Rossmann: kosmetyki osobno"), by name.

final class SplitSchemesProvider
    extends $FunctionalProvider<AsyncValue<IList<SplitScheme>>, IList<SplitScheme>, Stream<IList<SplitScheme>>>
    with $FutureModifier<IList<SplitScheme>>, $StreamProvider<IList<SplitScheme>> {
  /// Saved ways of splitting ("Rossmann: kosmetyki osobno"), by name.
  SplitSchemesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splitSchemesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splitSchemesHash();

  @$internal
  @override
  $StreamProviderElement<IList<SplitScheme>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<SplitScheme>> create(Ref ref) {
    return splitSchemes(ref);
  }
}

String _$splitSchemesHash() => r'a58512c30e9561a8c3361ee0f3319f971e5345c3';
