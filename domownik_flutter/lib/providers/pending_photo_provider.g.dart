// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_photo_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The text of the photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory:
/// the form that opens takes it once.

@ProviderFor(PendingPhoto)
final pendingPhotoProvider = PendingPhotoProvider._();

/// The text of the photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory:
/// the form that opens takes it once.
final class PendingPhotoProvider extends $NotifierProvider<PendingPhoto, String?> {
  /// The text of the photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory:
  /// the form that opens takes it once.
  PendingPhotoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingPhotoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingPhotoHash();

  @$internal
  @override
  PendingPhoto create() => PendingPhoto();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<String?>(value));
  }
}

String _$pendingPhotoHash() => r'75c92560c5c6ed250d043b042259ace4d3e157a5';

/// The text of the photo taken with the camera button, waiting for the form it was sorted to. Kept only in memory:
/// the form that opens takes it once.

abstract class _$PendingPhoto extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<String?, String?>, String?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
