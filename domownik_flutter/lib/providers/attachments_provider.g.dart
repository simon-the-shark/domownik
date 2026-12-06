// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachments_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Files kept with one record, oldest first. Empty until that record has an id.

@ProviderFor(recordAttachments)
final recordAttachmentsProvider = RecordAttachmentsFamily._();

/// Files kept with one record, oldest first. Empty until that record has an id.

final class RecordAttachmentsProvider
    extends $FunctionalProvider<AsyncValue<IList<Attachment>>, IList<Attachment>, Stream<IList<Attachment>>>
    with $FutureModifier<IList<Attachment>>, $StreamProvider<IList<Attachment>> {
  /// Files kept with one record, oldest first. Empty until that record has an id.
  RecordAttachmentsProvider._({required RecordAttachmentsFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'recordAttachmentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordAttachmentsHash();

  @override
  String toString() {
    return r'recordAttachmentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<IList<Attachment>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<IList<Attachment>> create(Ref ref) {
    final argument = this.argument as String;
    return recordAttachments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecordAttachmentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recordAttachmentsHash() => r'7d4725f4cd4f6d5be88ac5c02f503431259f6749';

/// Files kept with one record, oldest first. Empty until that record has an id.

final class RecordAttachmentsFamily extends $Family with $FunctionalFamilyOverride<Stream<IList<Attachment>>, String> {
  RecordAttachmentsFamily._()
    : super(
        retry: null,
        name: r'recordAttachmentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Files kept with one record, oldest first. Empty until that record has an id.

  RecordAttachmentsProvider call(String ownerId) => RecordAttachmentsProvider._(argument: ownerId, from: this);

  @override
  String toString() => r'recordAttachmentsProvider';
}

/// Saves attachment rows locally and uploads the bytes when the server answers.

@ProviderFor(AttachmentWriter)
final attachmentWriterProvider = AttachmentWriterProvider._();

/// Saves attachment rows locally and uploads the bytes when the server answers.
final class AttachmentWriterProvider extends $NotifierProvider<AttachmentWriter, void> {
  /// Saves attachment rows locally and uploads the bytes when the server answers.
  AttachmentWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attachmentWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attachmentWriterHash();

  @$internal
  @override
  AttachmentWriter create() => AttachmentWriter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$attachmentWriterHash() => r'44260b30752d2198e3310d3a8bf1c16211b1d210';

/// Saves attachment rows locally and uploads the bytes when the server answers.

abstract class _$AttachmentWriter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
