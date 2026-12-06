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

String _$medicinePurchasesHash() => r'60fb3ff83eb17b2a2fec538e6038b2a741e6ba96';
