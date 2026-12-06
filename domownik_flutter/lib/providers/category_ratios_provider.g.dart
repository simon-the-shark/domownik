// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_ratios_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Categories split differently from the household ratio (rent 50/50): person A's share in basis points.
/// When both persons set one offline, the newest row wins.

@ProviderFor(categoryRatios)
final categoryRatiosProvider = CategoryRatiosProvider._();

/// Categories split differently from the household ratio (rent 50/50): person A's share in basis points.
/// When both persons set one offline, the newest row wins.

final class CategoryRatiosProvider
    extends
        $FunctionalProvider<
          AsyncValue<IMap<ExpenseCategory, int>>,
          IMap<ExpenseCategory, int>,
          Stream<IMap<ExpenseCategory, int>>
        >
    with $FutureModifier<IMap<ExpenseCategory, int>>, $StreamProvider<IMap<ExpenseCategory, int>> {
  /// Categories split differently from the household ratio (rent 50/50): person A's share in basis points.
  /// When both persons set one offline, the newest row wins.
  CategoryRatiosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryRatiosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryRatiosHash();

  @$internal
  @override
  $StreamProviderElement<IMap<ExpenseCategory, int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IMap<ExpenseCategory, int>> create(Ref ref) {
    return categoryRatios(ref);
  }
}

String _$categoryRatiosHash() => r'ed3df45dc366e42cb502e6750c22b861711b5106';
