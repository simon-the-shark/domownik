import "dart:convert";

import "package:domownik_server/src/cookidoo/cookidoo_api.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:test/test.dart";

const _ciam = "https://ciam.prod.cookidoo.vorwerk-digital.com";

typedef _Call = ({String method, Uri url, Map<String, String> headers, String? body});

/// A scripted Cookidoo: the OIDC discovery, a login page behind one redirect, the login form and the token endpoint.
class _FakeCookidoo {
  static const acceptPassword = "secret";
  final calls = <_Call>[];
  String? state;
  Object? lastJson;

  Future<CookidooResponse> send(String method, Uri url, {Map<String, String> headers = const {}, String? body}) async {
    calls.add((method: method, url: url, headers: headers, body: body));
    CookidooResponse ok(String body, [List<String> cookies = const []]) =>
        (status: 200, body: body, location: null, setCookies: cookies);
    CookidooResponse redirect(String to, [List<String> cookies = const []]) =>
        (status: 302, body: "", location: to, setCookies: cookies);

    final path = url.path;
    if (path.endsWith("openid-configuration")) {
      return ok(jsonEncode({"authorization_endpoint": "$_ciam/oauth2/auth", "token_endpoint": "$_ciam/oauth2/token"}));
    }
    if (path == "/oauth2/auth") {
      state = url.queryParameters["state"];
      return redirect("/login?x=1", ["ciam_session=abc; Path=/; HttpOnly"]);
    }
    if (path == "/login") {
      return ok('<form><input type="hidden" name="requestId" value="req-42"></form>');
    }
    if (path == "/login-srv/login") {
      final form = Uri.splitQueryString(body!);
      if (form["password"] != acceptPassword || form["requestId"] != "req-42") return ok("bad password");
      return redirect("/consent");
    }
    if (path == "/consent") return redirect("com.vorwerk.cookidoo://code-grant?code=the-code&state=$state");
    if (path == "/oauth2/token") {
      final form = Uri.splitQueryString(body!);
      if (form["grant_type"] == "refresh_token" && form["refresh_token"] == "expired") {
        return (status: 400, body: "", location: null, setCookies: const <String>[]);
      }
      return ok(jsonEncode({"access_token": "access-1", "refresh_token": "refresh-1", "expires_in": 3600}));
    }
    if (url.host == "cookidoo.pl") {
      if (body != null) lastJson = jsonDecode(body);
      if (headers["authorization"] != "Bearer access-1") {
        return (status: 401, body: "", location: null, setCookies: const <String>[]);
      }
      if (method == "GET" && path == "/shopping/pl-PL") return ok(jsonEncode(_shoppingDocument));
      return ok(jsonEncode({"data": <Object>[]}));
    }
    return (status: 404, body: "", location: null, setCookies: const <String>[]);
  }
}

const _shoppingDocument = {
  "recipes": [
    {
      "title": "Risotto",
      "recipeIngredientGroups": [
        {
          "id": "i1",
          "ingredientNotation": "ryż",
          "isOwned": false,
          "quantity": {"value": 200},
          "unitNotation": "g",
        },
        {
          "id": "i2",
          "ingredientNotation": "cebula",
          "isOwned": true,
          "quantity": {"from": 1, "to": 2},
        },
      ],
    },
  ],
  "customerRecipes": <Object>[],
  "additionalItems": [
    {"id": "a1", "name": "mleko", "isOwned": false},
  ],
};

void main() {
  final now = DateTime.utc(2026, 12, 6, 12);

  test("login walks the PKCE flow with cookies and returns tokens", () async {
    final fake = _FakeCookidoo();
    final api = CookidooApi(locale: "pl-PL", transport: fake.send, now: () => now);
    final tokens = await api.login("ja@example.com", "secret");
    expect(tokens.accessToken, "access-1");
    expect(tokens.refreshToken, "refresh-1");
    expect(tokens.expiresAt, now.add(const Duration(hours: 1)));

    final loginPage = fake.calls.firstWhere((c) => c.url.path == "/login");
    expect(loginPage.headers["cookie"], "ciam_session=abc");
    final authorize = fake.calls.firstWhere((c) => c.url.path == "/oauth2/auth");
    expect(authorize.url.queryParameters["code_challenge_method"], "S256");
    expect(authorize.url.queryParameters["market"], "pl");
    final token = Uri.splitQueryString(fake.calls.last.body!);
    expect(token["code"], "the-code");
    expect(token["code_verifier"], isNotEmpty);
  });

  test("a wrong password is signInFailed", () {
    final api = CookidooApi(locale: "pl-PL", transport: _FakeCookidoo().send);
    expect(
      () => api.login("ja@example.com", "nope"),
      throwsA(isA<CookidooApiException>().having((e) => e.reason, "reason", CookidooError.signInFailed)),
    );
  });

  test("a rejected refresh token is signInFailed", () {
    final api = CookidooApi(locale: "pl-PL", transport: _FakeCookidoo().send);
    expect(
      () => api.refresh("expired"),
      throwsA(isA<CookidooApiException>().having((e) => e.reason, "reason", CookidooError.signInFailed)),
    );
  });

  test("shoppingList reads ingredients with recipe and quantity, then additional items", () async {
    final api = CookidooApi(locale: "pl-PL", transport: _FakeCookidoo().send);
    final items = await api.shoppingList("access-1");
    expect(items.map((i) => (i.id, i.name, i.description, i.recipe, i.isOwned, i.additional)), [
      ("i1", "ryż", "200 g", "Risotto", false, false),
      ("i2", "cebula", "1–2", "Risotto", true, false),
      ("a1", "mleko", null, null, false, true),
    ]);
  });

  test("setOwned splits ingredients and additional items", () async {
    final fake = _FakeCookidoo();
    final api = CookidooApi(locale: "pl-PL", transport: fake.send, now: () => now);
    await api.setOwned("access-1", [
      CookidooChange(id: "i1", isOwned: true, additional: false),
      CookidooChange(id: "a1", isOwned: true, additional: true),
    ]);
    final posts = fake.calls.where((c) => c.method == "POST").map((c) => c.url.path).toList();
    expect(posts, [
      "/shopping/pl-PL/owned-ingredients/ownership/edit",
      "/shopping/pl-PL/additional-items/ownership/edit",
    ]);
    expect((fake.lastJson! as Map)["additionalItems"], [
      {"id": "a1", "isOwned": true, "ownedTimestamp": now.millisecondsSinceEpoch ~/ 1000},
    ]);
  });

  test("an expired access token on the API is signInFailed", () {
    final api = CookidooApi(locale: "pl-PL", transport: _FakeCookidoo().send);
    expect(
      () => api.shoppingList("old"),
      throwsA(isA<CookidooApiException>().having((e) => e.reason, "reason", CookidooError.signInFailed)),
    );
  });

  test("helpers", () {
    expect(
      extractRequestId("<input value=\"0f8fad5b-d9cb-469f-a165-70867728950e\" name='requestId'>"),
      "0f8fad5b-d9cb-469f-a165-70867728950e",
    );
    expect(extractRequestId("<p>nothing</p>"), isNull);
    expect(cookidooDomain("gb"), "cookidoo.co.uk");
    expect(cookidooDomain("pl"), "cookidoo.pl");
  });
}
