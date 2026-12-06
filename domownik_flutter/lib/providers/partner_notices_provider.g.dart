// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_notices_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tells this phone when the other person adds a task to its owner's list or asks to change one (spec: "dostaje
/// powiadomienie"). Notices come for what syncs in while the app runs; there is no server push yet. Returns how
/// many notices were shown.

@ProviderFor(partnerNotices)
final partnerNoticesProvider = PartnerNoticesProvider._();

/// Tells this phone when the other person adds a task to its owner's list or asks to change one (spec: "dostaje
/// powiadomienie"). Notices come for what syncs in while the app runs; there is no server push yet. Returns how
/// many notices were shown.

final class PartnerNoticesProvider extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Tells this phone when the other person adds a task to its owner's list or asks to change one (spec: "dostaje
  /// powiadomienie"). Notices come for what syncs in while the app runs; there is no server push yet. Returns how
  /// many notices were shown.
  PartnerNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'partnerNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$partnerNoticesHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return partnerNotices(ref);
  }
}

String _$partnerNoticesHash() => r'e7278b385b9fb65710aca63659954a6294c599ae';
