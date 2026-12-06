// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine_usages_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every opened sensor, pen or box of a diabetes supply, newest first (part of the history for the doctor).

@ProviderFor(medicineUsages)
final medicineUsagesProvider = MedicineUsagesProvider._();

/// Every opened sensor, pen or box of a diabetes supply, newest first (part of the history for the doctor).

final class MedicineUsagesProvider
    extends $FunctionalProvider<AsyncValue<IList<MedicineUsage>>, IList<MedicineUsage>, Stream<IList<MedicineUsage>>>
    with $FutureModifier<IList<MedicineUsage>>, $StreamProvider<IList<MedicineUsage>> {
  /// Every opened sensor, pen or box of a diabetes supply, newest first (part of the history for the doctor).
  MedicineUsagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'medicineUsagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$medicineUsagesHash();

  @$internal
  @override
  $StreamProviderElement<IList<MedicineUsage>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<MedicineUsage>> create(Ref ref) {
    return medicineUsages(ref);
  }
}

String _$medicineUsagesHash() => r'a1a1c0bd57300cf29172b9e32e15003421e1b97f';
