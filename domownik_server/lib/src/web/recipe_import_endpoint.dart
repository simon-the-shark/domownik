import "dart:typed_data";

import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";
import "recipe_page.dart";
import "web_fetch.dart";

/// Reads a recipe from a link shared to the app. The page is fetched by the server, so the app gets one small
/// answer instead of a whole web page, and sites that block mobile apps still work.
class RecipeImportEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<WebRecipe> fromUrl(Session session, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) throw WebFetchException(reason: WebFetchError.invalidUrl);
    final html = await WebFetch.text(session, uri);
    final draft = parseRecipePage(html, uri);
    if (draft == null) throw WebFetchException(reason: WebFetchError.notFound);
    return draft;
  }

  /// The picture of a recipe read with [fromUrl] (its `imageUrl`), for the app to keep with the recipe.
  Future<ByteData> picture(Session session, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) throw WebFetchException(reason: WebFetchError.invalidUrl);
    return ByteData.sublistView(await WebFetch.picture(session, uri));
  }
}
