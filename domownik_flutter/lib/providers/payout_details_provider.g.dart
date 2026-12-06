// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_details_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PayoutDetailsNotifier)
final payoutDetailsProvider = PayoutDetailsNotifierProvider._();

final class PayoutDetailsNotifierProvider extends $AsyncNotifierProvider<PayoutDetailsNotifier, PayoutDetails> {
  PayoutDetailsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'payoutDetailsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$payoutDetailsNotifierHash();

  @$internal
  @override
  PayoutDetailsNotifier create() => PayoutDetailsNotifier();
}

String _$payoutDetailsNotifierHash() => r'f355ba3cc0323149fb100eb7d2d9e56cbc53e468';

abstract class _$PayoutDetailsNotifier extends $AsyncNotifier<PayoutDetails> {
  FutureOr<PayoutDetails> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PayoutDetails>, PayoutDetails>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PayoutDetails>, PayoutDetails>,
              AsyncValue<PayoutDetails>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
