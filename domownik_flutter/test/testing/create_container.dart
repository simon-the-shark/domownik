import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:hooks_riverpod/misc.dart" show Override, ProviderListenable;

/// A [ProviderContainer] disposed automatically at the end of the test.
ProviderContainer createContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

/// Reads the value of an async provider, keeping it listened (Riverpod 3 pauses providers without listeners).
Future<T> readAsync<T>(ProviderContainer container, ProviderListenable<AsyncValue<T>> provider, Future<T> future) {
  final subscription = container.listen(provider, (_, _) {});
  addTearDown(subscription.close);
  return future;
}
