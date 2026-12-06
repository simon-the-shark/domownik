// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicines_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Everything in the medicine cabinet, by name. Shared so Dziś can show the next purchase and expiring medicines.

@ProviderFor(medicines)
final medicinesProvider = MedicinesProvider._();

/// Everything in the medicine cabinet, by name. Shared so Dziś can show the next purchase and expiring medicines.

final class MedicinesProvider
    extends $FunctionalProvider<AsyncValue<IList<Medicine>>, IList<Medicine>, Stream<IList<Medicine>>>
    with $FutureModifier<IList<Medicine>>, $StreamProvider<IList<Medicine>> {
  /// Everything in the medicine cabinet, by name. Shared so Dziś can show the next purchase and expiring medicines.
  MedicinesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'medicinesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$medicinesHash();

  @$internal
  @override
  $StreamProviderElement<IList<Medicine>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<IList<Medicine>> create(Ref ref) {
    return medicines(ref);
  }
}

String _$medicinesHash() => r'a170c8df04cae930f507ca8fad689c7fc9ee3e25';
