// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expenses_writer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.

@ProviderFor(ExpensesWriter)
final expensesWriterProvider = ExpensesWriterProvider._();

/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.
final class ExpensesWriterProvider extends $NotifierProvider<ExpensesWriter, void> {
  /// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.
  ExpensesWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expensesWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expensesWriterHash();

  @$internal
  @override
  ExpensesWriter create() => ExpensesWriter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$expensesWriterHash() => r'e3d1045e1c260931920ed04b8bce693f541ee6cc';

/// Writes expenses and recurring charges. Kept alive: the editor closes before an undo can run.

abstract class _$ExpensesWriter extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
