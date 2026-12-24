import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../models/pending_attachment.dart";

part "recipe_importer.g.dart";

/// Reads a recipe from a web page. The server fetches and parses the page, so this needs to be online.
@Riverpod(keepAlive: true)
class RecipeImporter extends _$RecipeImporter {
  @override
  void build() {}

  Future<WebRecipe> fromUrl(String url) => ref.read(serverpodClientProvider).recipeImport.fromUrl(url.trim());

  /// The picture of a recipe read by [fromUrl], to keep with it. Null when it can't be had (no internet, a server from
  /// before this, no picture there): the recipe is fine without it.
  Future<PendingAttachment?> picture(String url) async {
    try {
      final data = await ref.read(serverpodClientProvider).recipeImport.picture(url);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final (mimeType, extension) = switch (bytes) {
        [0x89, ...] => ("image/png", "png"),
        [0x52, ...] => ("image/webp", "webp"),
        _ => ("image/jpeg", "jpg"),
      };
      return PendingAttachment(fileName: "photo.$extension", mimeType: mimeType, bytes: bytes);
    } on Object catch (error, stackTrace) {
      appLogger.info("The picture of an imported recipe is not available", error, stackTrace);
      return null;
    }
  }
}
