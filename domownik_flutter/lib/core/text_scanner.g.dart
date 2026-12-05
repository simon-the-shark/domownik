// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textScanner)
final textScannerProvider = TextScannerProvider._();

final class TextScannerProvider extends $FunctionalProvider<TextScanner, TextScanner, TextScanner>
    with $Provider<TextScanner> {
  TextScannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textScannerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textScannerHash();

  @$internal
  @override
  $ProviderElement<TextScanner> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  TextScanner create(Ref ref) {
    return textScanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextScanner value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<TextScanner>(value));
  }
}

String _$textScannerHash() => r'57ee4d9c882eda94f2c476ee710149a49d824b73';
