// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine_purchases_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every purchase of a diabetes supply, newest first (the history for the doctor).

@ProviderFor(medicinePurchases)
final medicinePurchasesProvider = MedicinePurchasesProvider._();

/// Every purchase of a diabetes supply, newest first (the history for the doctor).

final class MedicinePurchasesProvider
    extends
        $FunctionalProvider<
          AsyncValue<IList<MedicinePurchase>>,
          IList<MedicinePurchase>,
          Stream<IList<MedicinePurchase>>
        >
    with $FutureModifier<IList<MedicinePurchase>>, $StreamProvider<IList<MedicinePurchase>> {
  /// Every purchase of a diabetes supply, newest first (the history for the doctor).
  MedicinePurchasesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'medicinePurchasesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$medicinePurchasesHash();

  @$internal
  @override
  $StreamProviderElement<IList<MedicinePurchase>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<MedicinePurchase>> create(Ref ref) {
    return medicinePurchases(ref);
  }
}

String _$medicinePurchasesHash() => r'671ee945c18b266dd775f21659d65bb3a33f963c';
