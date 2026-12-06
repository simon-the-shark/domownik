// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_inbox_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Files and text shared into the app from another one (a PDF invoice, a photo of a receipt, an e-receipt) wait in
/// "Do przejrzenia", like messages of the household e-mail, until someone saves them as an expense or a deadline.

@ProviderFor(SharedInbox)
final sharedInboxProvider = SharedInboxProvider._();

/// Files and text shared into the app from another one (a PDF invoice, a photo of a receipt, an e-receipt) wait in
/// "Do przejrzenia", like messages of the household e-mail, until someone saves them as an expense or a deadline.
final class SharedInboxProvider extends $NotifierProvider<SharedInbox, void> {
  /// Files and text shared into the app from another one (a PDF invoice, a photo of a receipt, an e-receipt) wait in
  /// "Do przejrzenia", like messages of the household e-mail, until someone saves them as an expense or a deadline.
  SharedInboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedInboxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedInboxHash();

  @$internal
  @override
  SharedInbox create() => SharedInbox();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$sharedInboxHash() => r'86d7eba90bb3ee06a54975cbc98d307bc88fa479';

/// Files and text shared into the app from another one (a PDF invoice, a photo of a receipt, an e-receipt) wait in
/// "Do przejrzenia", like messages of the household e-mail, until someone saves them as an expense or a deadline.

abstract class _$SharedInbox extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
