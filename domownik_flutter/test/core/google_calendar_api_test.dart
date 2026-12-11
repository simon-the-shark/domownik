import "package:domownik/core/google_calendar_api.dart";
import "package:flutter_test/flutter_test.dart";

Map<String, Object?> _error(int code, String reason, {String? detail}) => {
  "error": {
    "code": code,
    "message": "message",
    "errors": [
      {"domain": "global", "reason": reason},
    ],
    "details": [
      if (detail != null) {"@type": "type.googleapis.com/google.rpc.ErrorInfo", "reason": detail},
    ],
  },
};

void main() {
  group("GoogleCalendarException.fromResponse", () {
    test("401 asks to sign in again", () {
      final e = GoogleCalendarException.fromResponse(401, _error(401, "authError"));
      expect(e.unauthorized, isTrue);
      expect(e.reason, "authError");
    });

    test("403 for a missing scope asks to sign in again", () {
      final e = GoogleCalendarException.fromResponse(403, _error(403, "insufficientPermissions"));
      expect(e.unauthorized, isTrue);
      expect(e.apiDisabled, isFalse);
    });

    test("403 for a disabled Calendar API is not an authorization problem", () {
      final e = GoogleCalendarException.fromResponse(
        403,
        _error(403, "accessNotConfigured", detail: "SERVICE_DISABLED"),
      );
      expect(e.apiDisabled, isTrue);
      expect(e.unauthorized, isFalse);
      expect(e.forbidden, isFalse);
    });

    test("403 rate limit and 403 on a foreign calendar", () {
      expect(GoogleCalendarException.fromResponse(403, _error(403, "rateLimitExceeded")).rateLimited, isTrue);
      final forbidden = GoogleCalendarException.fromResponse(403, _error(403, "forbidden"));
      expect(forbidden.forbidden, isTrue);
      expect(forbidden.unauthorized, isFalse);
    });

    test("a body that is not Google's error keeps the status only", () {
      final e = GoogleCalendarException.fromResponse(500, "oops", "fallback");
      expect(e.reason, isNull);
      expect(e.message, "fallback");
    });
  });
}
