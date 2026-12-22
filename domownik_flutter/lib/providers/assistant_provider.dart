import "package:domownik_client/domownik_client.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../config/assistant_config.dart";
import "../core/assistant.dart";
import "../core/serverpod_client.dart";
import "household_provider.dart";
import "settings_provider.dart";

part "assistant_provider.g.dart";

/// The same server and account as [serverpodClientProvider], but patient: a photo on a slow network plus Gemini's
/// answer can take longer than an ordinary call may.
@Riverpod(keepAlive: true)
Client assistantClient(Ref ref) {
  final client = Client(ref.watch(serverUrlProvider), connectionTimeout: AssistantConfig.timeout)
    ..authKeyProvider = ref.watch(serverpodClientProvider).authKeyProvider;
  ref.onDispose(client.close);
  return client;
}

/// The assistant for the signed-in person's household, or null: turned off in Settings, or no household yet.
@riverpod
Future<Assistant?> assistant(Ref ref) async {
  if (!ref.watch(settingsProvider.select((settings) => settings.assistant))) return null;
  final client = ref.watch(assistantClientProvider);
  final space = (await ref.watch(householdStateProvider.future)).household?.spaceUuid;
  return space == null ? null : ServerAssistant(client, space);
}
