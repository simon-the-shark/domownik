// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_charges_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Rent, utilities and subscriptions, by day of the month.

@ProviderFor(recurringCharges)
final recurringChargesProvider = RecurringChargesProvider._();

/// Rent, utilities and subscriptions, by day of the month.

final class RecurringChargesProvider
    extends
        $FunctionalProvider<AsyncValue<IList<RecurringCharge>>, IList<RecurringCharge>, Stream<IList<RecurringCharge>>>
    with $FutureModifier<IList<RecurringCharge>>, $StreamProvider<IList<RecurringCharge>> {
  /// Rent, utilities and subscriptions, by day of the month.
  RecurringChargesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurringChargesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurringChargesHash();

  @$internal
  @override
  $StreamProviderElement<IList<RecurringCharge>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<RecurringCharge>> create(Ref ref) {
    return recurringCharges(ref);
  }
}

String _$recurringChargesHash() => r'1c273e76db585759575c1f938b75d1d969bf1f0f';
