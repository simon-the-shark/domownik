// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'month_report_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.

@ProviderFor(monthReport)
final monthReportProvider = MonthReportFamily._();

/// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.

final class MonthReportProvider extends $FunctionalProvider<AsyncValue<MonthReport>, MonthReport, FutureOr<MonthReport>>
    with $FutureModifier<MonthReport>, $FutureProvider<MonthReport> {
  /// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.
  MonthReportProvider._({required MonthReportFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'monthReportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthReportHash();

  @override
  String toString() {
    return r'monthReportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MonthReport> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<MonthReport> create(Ref ref) {
    final argument = this.argument as String;
    return monthReport(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthReportHash() => r'30d9b38d5c57f04e27406928c45530de6519cd1b';

/// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.

final class MonthReportFamily extends $Family with $FunctionalFamilyOverride<FutureOr<MonthReport>, String> {
  MonthReportFamily._()
    : super(
        retry: null,
        name: r'monthReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The report of [month] ("2026-11"); updates with its expenses, the medicine cabinet and the household.

  MonthReportProvider call(String month) => MonthReportProvider._(argument: month, from: this);

  @override
  String toString() => r'monthReportProvider';
}
