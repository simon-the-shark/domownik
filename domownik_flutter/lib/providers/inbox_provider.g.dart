// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Messages from the household e-mail waiting in "Do przejrzenia", newest first. The server delivers them into the
/// household space; nothing becomes an expense or a deadline until someone approves it.

@ProviderFor(pendingInbox)
final pendingInboxProvider = PendingInboxProvider._();

/// Messages from the household e-mail waiting in "Do przejrzenia", newest first. The server delivers them into the
/// household space; nothing becomes an expense or a deadline until someone approves it.

final class PendingInboxProvider
    extends $FunctionalProvider<AsyncValue<IList<InboxDocument>>, IList<InboxDocument>, Stream<IList<InboxDocument>>>
    with $FutureModifier<IList<InboxDocument>>, $StreamProvider<IList<InboxDocument>> {
  /// Messages from the household e-mail waiting in "Do przejrzenia", newest first. The server delivers them into the
  /// household space; nothing becomes an expense or a deadline until someone approves it.
  PendingInboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInboxProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInboxHash();

  @$internal
  @override
  $StreamProviderElement<IList<InboxDocument>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<InboxDocument>> create(Ref ref) {
    return pendingInbox(ref);
  }
}

String _$pendingInboxHash() => r'776d747d0e8e1fb230aef0b83037c1c875a67ec4';

/// One inbox message, for the form it is being saved through.

@ProviderFor(inboxDocument)
final inboxDocumentProvider = InboxDocumentFamily._();

/// One inbox message, for the form it is being saved through.

final class InboxDocumentProvider
    extends $FunctionalProvider<AsyncValue<InboxDocument?>, InboxDocument?, FutureOr<InboxDocument?>>
    with $FutureModifier<InboxDocument?>, $FutureProvider<InboxDocument?> {
  /// One inbox message, for the form it is being saved through.
  InboxDocumentProvider._({required InboxDocumentFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'inboxDocumentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxDocumentHash();

  @override
  String toString() {
    return r'inboxDocumentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<InboxDocument?> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<InboxDocument?> create(Ref ref) {
    final argument = this.argument as String;
    return inboxDocument(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InboxDocumentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$inboxDocumentHash() => r'cdc1deae52719ef54cc9648f569e3e7eeea61084';

/// One inbox message, for the form it is being saved through.

final class InboxDocumentFamily extends $Family with $FunctionalFamilyOverride<FutureOr<InboxDocument?>, String> {
  InboxDocumentFamily._()
    : super(
        retry: null,
        name: r'inboxDocumentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One inbox message, for the form it is being saved through.

  InboxDocumentProvider call(String id) => InboxDocumentProvider._(argument: id, from: this);

  @override
  String toString() => r'inboxDocumentProvider';
}

/// The household address and its trusted senders (online only: the server keeps them).

@ProviderFor(mailbox)
final mailboxProvider = MailboxProvider._();

/// The household address and its trusted senders (online only: the server keeps them).

final class MailboxProvider extends $FunctionalProvider<AsyncValue<MailboxInfo?>, MailboxInfo?, FutureOr<MailboxInfo?>>
    with $FutureModifier<MailboxInfo?>, $FutureProvider<MailboxInfo?> {
  /// The household address and its trusted senders (online only: the server keeps them).
  MailboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mailboxProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mailboxHash();

  @$internal
  @override
  $FutureProviderElement<MailboxInfo?> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<MailboxInfo?> create(Ref ref) {
    return mailbox(ref);
  }
}

String _$mailboxHash() => r'966db64818cd4850a358f3c74dbba2a20e9638d6';

@ProviderFor(InboxActions)
final inboxActionsProvider = InboxActionsProvider._();

final class InboxActionsProvider extends $NotifierProvider<InboxActions, void> {
  InboxActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxActionsHash();

  @$internal
  @override
  InboxActions create() => InboxActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$inboxActionsHash() => r'2d75737ef392424c3df800b07fec72fa8e636915';

abstract class _$InboxActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
