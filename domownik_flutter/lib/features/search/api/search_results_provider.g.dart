// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_results_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks and expenses
/// (title, store, notes) matching [query], read from the local database. Title matches come first in each kind.

@ProviderFor(searchResults)
final searchResultsProvider = SearchResultsFamily._();

/// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks and expenses
/// (title, store, notes) matching [query], read from the local database. Title matches come first in each kind.

final class SearchResultsProvider
    extends $FunctionalProvider<AsyncValue<IList<SearchHit>>, IList<SearchHit>, FutureOr<IList<SearchHit>>>
    with $FutureModifier<IList<SearchHit>>, $FutureProvider<IList<SearchHit>> {
  /// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks and expenses
  /// (title, store, notes) matching [query], read from the local database. Title matches come first in each kind.
  SearchResultsProvider._({required SearchResultsFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'searchResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchResultsHash();

  @override
  String toString() {
    return r'searchResultsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<IList<SearchHit>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<IList<SearchHit>> create(Ref ref) {
    final argument = this.argument as String;
    return searchResults(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchResultsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchResultsHash() => r'db9cea860372c00e0d239d734456ebf8abb49619';

/// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks and expenses
/// (title, store, notes) matching [query], read from the local database. Title matches come first in each kind.

final class SearchResultsFamily extends $Family with $FunctionalFamilyOverride<FutureOr<IList<SearchHit>>, String> {
  SearchResultsFamily._()
    : super(
        retry: null,
        name: r'searchResultsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Recipes (title, tags, notes, ingredients), medicines (name, substance, notes), deadlines, tasks and expenses
  /// (title, store, notes) matching [query], read from the local database. Title matches come first in each kind.

  SearchResultsProvider call(String query) => SearchResultsProvider._(argument: query, from: this);

  @override
  String toString() => r'searchResultsProvider';
}
