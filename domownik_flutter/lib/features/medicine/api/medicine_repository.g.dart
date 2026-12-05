// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.

@ProviderFor(MedicineRepository)
final medicineRepositoryProvider = MedicineRepositoryProvider._();

/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.
final class MedicineRepositoryProvider extends $NotifierProvider<MedicineRepository, void> {
  /// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.
  MedicineRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'medicineRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$medicineRepositoryHash();

  @$internal
  @override
  MedicineRepository create() => MedicineRepository();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$medicineRepositoryHash() => r'7eef1ca0774598e501ab0a9b700ef95c1acf8b72';

/// Writes to the medicine cabinet. Reading goes through the shared `medicinesProvider`.

abstract class _$MedicineRepository extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
