import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:math";

import "package:crypto/crypto.dart";

import "../generated/protocol.dart";

// Cookidoo has no public API. This client speaks the one the Cookidoo mobile app uses, as documented by the
// open-source cookidoo-api library (Home Assistant's Cookidoo integration): an OAuth2 authorization-code login with
// PKCE as the app's public client, then the shopping-list endpoints. It can stop working whenever Vorwerk changes
// them; callers treat every failure as "Cookidoo unavailable" and the shopping list keeps working without it.

const _ciamBase = "https://ciam.prod.cookidoo.vorwerk-digital.com";
const _discoveryUrl = "$_ciamBase/.well-known/openid-configuration";
const _loginUrl = "$_ciamBase/login-srv/login";
const _clientId = "mobile-android";
const _redirectUri = "com.vorwerk.cookidoo://code-grant";
const _scope = "openid profile email offline offline_access";

/// The login pages sit behind Cloudflare, which turns away clients without a browser user agent.
const _browserAgent =
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36";

/// One HTTP response, as much of it as the client reads.
typedef CookidooResponse = ({int status, String body, String? location, List<String> setCookies});

/// Sends one request without following redirects. Replaced by a fake in tests.
typedef CookidooTransport = Future<CookidooResponse> Function(
  String method,
  Uri url, {
  Map<String, String> headers,
  String? body,
});

/// Tokens issued by Vorwerk's login.
typedef CookidooTokens = ({String accessToken, String refreshToken, DateTime expiresAt});

class CookidooApiException implements Exception {
  const CookidooApiException(this.reason, [this.detail]);

  final CookidooError reason;
  final String? detail;

  @override
  String toString() => "CookidooApiException(${reason.name}${detail == null ? "" : ": $detail"})";
}

class CookidooApi {
  CookidooApi({required this.locale, CookidooTransport? transport, DateTime Function()? now})
    : _send = transport ?? ioTransport,
      _now = now ?? (() => DateTime.now().toUtc());

  /// Cookidoo localization, e.g. "pl-PL".
  final String locale;
  final CookidooTransport _send;
  final DateTime Function() _now;

  String get _country => locale.split("-").last.toLowerCase();

  /// The Cookidoo site of the localization; its paths serve the API too.
  Uri get apiBase => Uri.parse("https://${cookidooDomain(_country)}/");

  /// Signs in with [email] and [password]; the password is used once and never kept.
  Future<CookidooTokens> login(String email, String password) async {
    final oidc = await _discovery();
    final verifier = _randomUrlSafe(48);
    final challenge = base64Url.encode(sha256.convert(utf8.encode(verifier)).bytes).replaceAll("=", "");
    final state = _randomUrlSafe(12);
    final cookies = <String, String>{};

    var url = Uri.parse(oidc.authorize).replace(
      queryParameters: {
        "response_type": "code",
        "client_id": _clientId,
        "redirect_uri": _redirectUri,
        "market": _country,
        "scope": _scope,
        "state": state,
        "code_challenge": challenge,
        "code_challenge_method": "S256",
        "ui_locales": locale,
      },
    );
    CookidooResponse page;
    var hops = 0;
    while (true) {
      page = await _send("GET", url, headers: _loginHeaders(cookies));
      _keepCookies(cookies, page.setCookies);
      final location = page.location;
      if (!_isRedirect(page.status) || location == null) break;
      if (++hops > 10) throw const CookidooApiException(CookidooError.unreachable, "too many redirects");
      url = url.resolve(location);
      _checkLoginHost(url);
    }
    if (page.status != HttpStatus.ok) {
      throw CookidooApiException(CookidooError.unreachable, "login page ${page.status}");
    }
    final requestId = extractRequestId(page.body);
    if (requestId == null) throw const CookidooApiException(CookidooError.unreachable, "no requestId");

    url = Uri.parse(_loginUrl);
    String? method = "POST";
    String? body = Uri(queryParameters: {"requestId": requestId, "username": email, "password": password}).query;
    String? code;
    for (var i = 0; i < 10 && method != null; i++) {
      final response = await _send(
        method,
        url,
        headers: {
          ..._loginHeaders(cookies),
          if (body != null) HttpHeaders.contentTypeHeader: "application/x-www-form-urlencoded",
        },
        body: body,
      );
      _keepCookies(cookies, response.setCookies);
      final location = response.location;
      if (!_isRedirect(response.status) || location == null) break;
      if (location.startsWith(_redirectUri)) {
        final query = Uri.parse(location).queryParameters;
        if (query["state"] != state) throw const CookidooApiException(CookidooError.signInFailed, "state mismatch");
        code = query["code"];
        break;
      }
      url = url.resolve(location);
      _checkLoginHost(url);
      method = "GET";
      body = null;
    }
    if (code == null) throw const CookidooApiException(CookidooError.signInFailed);

    return _tokens(oidc.token, {
      "grant_type": "authorization_code",
      "code": code,
      "redirect_uri": _redirectUri,
      "code_verifier": verifier,
      "client_id": _clientId,
    }, previousRefresh: null);
  }

  /// New tokens from [refreshToken]; throws [CookidooError.signInFailed] when Vorwerk no longer accepts it.
  Future<CookidooTokens> refresh(String refreshToken) async {
    final oidc = await _discovery();
    return _tokens(oidc.token, {
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
      "client_id": _clientId,
    }, previousRefresh: refreshToken);
  }

  /// The whole shopping list: recipe ingredients and additional items.
  Future<List<CookidooItem>> shoppingList(String accessToken) async {
    final json = await _api("GET", "shopping/$locale", accessToken);
    return parseShoppingList(json);
  }

  /// Checks or unchecks ingredients and additional items.
  Future<void> setOwned(String accessToken, List<CookidooChange> changes) async {
    final stamp = _now().millisecondsSinceEpoch ~/ 1000;
    List<Map<String, Object>> entries(bool additional) => [
      for (final change in changes)
        if (change.additional == additional) {"id": change.id, "isOwned": change.isOwned, "ownedTimestamp": stamp},
    ];
    final ingredients = entries(false);
    final additional = entries(true);
    if (ingredients.isNotEmpty) {
      await _api("POST", "shopping/$locale/owned-ingredients/ownership/edit", accessToken, {
        "ingredients": ingredients,
      });
    }
    if (additional.isNotEmpty) {
      await _api("POST", "shopping/$locale/additional-items/ownership/edit", accessToken, {
        "additionalItems": additional,
      });
    }
  }

  /// Adds additional items ("dodatkowe zakupy") by name.
  Future<void> addAdditional(String accessToken, List<String> names) async {
    if (names.isEmpty) return;
    await _api("POST", "shopping/$locale/additional-items/add", accessToken, {"itemsValue": names});
  }

  Future<({String authorize, String token})> _discovery() async {
    final response = await _send("GET", Uri.parse(_discoveryUrl), headers: {"User-Agent": _browserAgent});
    if (response.status != HttpStatus.ok) {
      throw CookidooApiException(CookidooError.unreachable, "discovery ${response.status}");
    }
    final json = _decode(response.body);
    final authorize = json["authorization_endpoint"];
    final token = json["token_endpoint"];
    if (authorize is! String || token is! String) {
      throw const CookidooApiException(CookidooError.unreachable, "discovery");
    }
    _checkLoginHost(Uri.parse(authorize));
    _checkLoginHost(Uri.parse(token));
    return (authorize: authorize, token: token);
  }

  Future<CookidooTokens> _tokens(String endpoint, Map<String, String> form, {required String? previousRefresh}) async {
    final response = await _send(
      "POST",
      Uri.parse(endpoint),
      headers: {"User-Agent": _browserAgent, HttpHeaders.contentTypeHeader: "application/x-www-form-urlencoded"},
      body: Uri(queryParameters: form).query,
    );
    if (response.status == HttpStatus.badRequest || response.status == HttpStatus.unauthorized) {
      throw const CookidooApiException(CookidooError.signInFailed, "token rejected");
    }
    if (response.status != HttpStatus.ok) {
      throw CookidooApiException(CookidooError.unreachable, "token ${response.status}");
    }
    final json = _decode(response.body);
    final access = json["access_token"];
    final refresh = json["refresh_token"] ?? previousRefresh;
    final expiresIn = json["expires_in"];
    if (access is! String || refresh is! String) throw const CookidooApiException(CookidooError.unreachable, "tokens");
    return (
      accessToken: access,
      refreshToken: refresh,
      expiresAt: _now().add(Duration(seconds: expiresIn is int ? expiresIn : 43200)),
    );
  }

  Future<Map<String, Object?>> _api(String method, String path, String accessToken, [Object? json]) async {
    final response = await _send(
      method,
      apiBase.resolve(path),
      headers: {
        HttpHeaders.acceptHeader: "application/json",
        HttpHeaders.authorizationHeader: "Bearer $accessToken",
        if (json != null) HttpHeaders.contentTypeHeader: "application/json",
      },
      body: json == null ? null : jsonEncode(json),
    );
    if (response.status == HttpStatus.unauthorized || response.status == HttpStatus.forbidden) {
      throw const CookidooApiException(CookidooError.signInFailed, "access token rejected");
    }
    if (response.status >= HttpStatus.badRequest) {
      throw CookidooApiException(CookidooError.unreachable, "$path ${response.status}");
    }
    return response.body.isEmpty ? const {} : _decode(response.body);
  }

  void _checkLoginHost(Uri url) {
    // The redirect chain carries the login cookies: never follow it off Vorwerk's login host.
    if (url.origin != _ciamBase) {
      throw CookidooApiException(CookidooError.unreachable, "left the login host: ${url.host}");
    }
  }
}

Map<String, String> _loginHeaders(Map<String, String> cookies) => {
  "User-Agent": _browserAgent,
  if (cookies.isNotEmpty) HttpHeaders.cookieHeader: [for (final e in cookies.entries) "${e.key}=${e.value}"].join("; "),
};

void _keepCookies(Map<String, String> jar, List<String> setCookies) {
  for (final header in setCookies) {
    final pair = header.split(";").first;
    final at = pair.indexOf("=");
    if (at > 0) jar[pair.substring(0, at).trim()] = pair.substring(at + 1).trim();
  }
}

bool _isRedirect(int status) => const {301, 302, 303, 307, 308}.contains(status);

Map<String, Object?> _decode(String body) {
  try {
    final json = jsonDecode(body);
    if (json is Map<String, Object?>) return json;
  } on FormatException {
    // Falls through to the error below.
  }
  throw const CookidooApiException(CookidooError.unreachable, "not JSON");
}

String _randomUrlSafe(int bytes) {
  final random = Random.secure();
  return base64Url.encode(List.generate(bytes, (_) => random.nextInt(256))).replaceAll("=", "");
}

/// The Cookidoo site of a country code.
String cookidooDomain(String country) => switch (country) {
  "gb" || "uk" => "cookidoo.co.uk",
  "us" || "ca" => "cookidoo.thermomix.com",
  "au" || "nz" => "cookidoo.com.au",
  final code => "cookidoo.$code",
};

/// The `requestId` hidden input of the login form.
String? extractRequestId(String html) {
  final match =
      RegExp("<input[^>]*name=[\"']requestId[\"'][^>]*value=[\"']([^\"']+)[\"']").firstMatch(html) ??
      RegExp("<input[^>]*value=[\"']([0-9a-f-]{36})[\"'][^>]*name=[\"']requestId[\"']").firstMatch(html);
  return match?.group(1);
}

/// Items of the `shopping/<locale>` document: ingredients of every recipe, then the additional items.
List<CookidooItem> parseShoppingList(Map<String, Object?> json) {
  final items = <CookidooItem>[];
  for (final key in ["recipes", "customerRecipes"]) {
    for (final recipe in _list(json[key])) {
      final title = recipe["title"] ?? recipe["name"];
      for (final ingredient in _list(recipe["recipeIngredientGroups"])) {
        final id = ingredient["id"];
        final name = ingredient["ingredientNotation"];
        if (id is! String || name is! String) continue;
        items.add(
          CookidooItem(
            id: id,
            name: name,
            description: _quantityText(ingredient),
            recipe: title is String ? title : null,
            isOwned: ingredient["isOwned"] == true,
            additional: false,
          ),
        );
      }
    }
  }
  for (final item in _list(json["additionalItems"])) {
    final id = item["id"];
    final name = item["name"];
    if (id is! String || name is! String) continue;
    items.add(CookidooItem(id: id, name: name, isOwned: item["isOwned"] == true, additional: true));
  }
  return items;
}

Iterable<Map<String, Object?>> _list(Object? value) =>
    value is List ? value.whereType<Map<String, Object?>>() : const <Map<String, Object?>>[];

String? _quantityText(Map<String, Object?> ingredient) {
  final quantity = ingredient["quantity"];
  String? amount;
  if (quantity is Map<String, Object?>) {
    final value = quantity["value"];
    final from = quantity["from"];
    final to = quantity["to"];
    if (value != null && value != 0) {
      amount = _number(value);
    } else if (from != null && to != null) {
      amount = "${_number(from)}–${_number(to)}";
    }
  }
  final unit = ingredient["unitNotation"];
  final text = [?amount, if (unit is String && unit.isNotEmpty) unit].join(" ");
  return text.isEmpty ? null : text;
}

String _number(Object value) => value is double && value == value.roundToDouble() ? "${value.round()}" : "$value";

/// The real transport: dart:io, no redirect following, 20 s timeout.
Future<CookidooResponse> ioTransport(
  String method,
  Uri url, {
  Map<String, String> headers = const {},
  String? body,
}) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final request = await client.openUrl(method, url).timeout(const Duration(seconds: 20));
    request.followRedirects = false;
    headers.forEach(request.headers.set);
    if (body != null) request.add(utf8.encode(body));
    final response = await request.close().timeout(const Duration(seconds: 30));
    final text = await response
        .transform(const Utf8Decoder(allowMalformed: true))
        .join()
        .timeout(const Duration(seconds: 30));
    return (
      status: response.statusCode,
      body: text,
      location: response.headers.value(HttpHeaders.locationHeader),
      setCookies: response.headers[HttpHeaders.setCookieHeader] ?? const <String>[],
    );
  } on SocketException catch (error) {
    throw CookidooApiException(CookidooError.unreachable, error.message);
  } on TimeoutException {
    throw const CookidooApiException(CookidooError.unreachable, "timeout");
  } on HttpException catch (error) {
    throw CookidooApiException(CookidooError.unreachable, error.message);
  } on TlsException catch (error) {
    throw CookidooApiException(CookidooError.unreachable, error.message);
  } finally {
    client.close(force: true);
  }
}
