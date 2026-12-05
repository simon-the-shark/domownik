// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recent expenses that name a store, newest first: the editor learns the usual category and split from them.

@ProviderFor(storeHistory)
final storeHistoryProvider = StoreHistoryProvider._();

/// Recent expenses that name a store, newest first: the editor learns the usual category and split from them.

final class StoreHistoryProvider
    extends $FunctionalProvider<AsyncValue<IList<Expense>>, IList<Expense>, FutureOr<IList<Expense>>>
    with $FutureModifier<IList<Expense>>, $FutureProvider<IList<Expense>> {
  /// Recent expenses that name a store, newest first: the editor learns the usual category and split from them.
  StoreHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storeHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storeHistoryHash();

  @$internal
  @override
  $FutureProviderElement<IList<Expense>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<IList<Expense>> create(Ref ref) {
    return storeHistory(ref);
  }
}

String _$storeHistoryHash() => r'639d4646435c071adfa496a3bbde659e280fb68f';
