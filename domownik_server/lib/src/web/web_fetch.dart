import "dart:async";
import "dart:convert";
import "dart:io";

import "../generated/protocol.dart";

/// Fetches public web pages for the app: only http(s), only public addresses (no loopback, private or link-local
/// networks, so a pasted link cannot reach the server's own network), a size cap and a timeout.
abstract final class WebFetch {
  static const _timeout = Duration(seconds: 15);
  static const _maxBytes = 3 * 1024 * 1024;
  static const _maxRedirects = 5;
  static const _userAgent = "Mozilla/5.0 (compatible; DomownikBot/1.0)";

  /// The body of [url] as text.
  static Future<String> text(Uri url, {String accept = "text/html,application/xhtml+xml"}) async {
    final client = HttpClient()
      ..connectionTimeout = _timeout
      ..userAgent = _userAgent;
    try {
      var current = url;
      for (var hop = 0; hop <= _maxRedirects; hop++) {
        await _checkPublic(current);
        final request = await client.getUrl(current).timeout(_timeout);
        request
          ..followRedirects = false
          ..headers.set(HttpHeaders.acceptHeader, accept);
        final response = await request.close().timeout(_timeout);
        if (response.isRedirect) {
          final location = response.headers.value(HttpHeaders.locationHeader);
          await response.drain<void>();
          if (location == null) throw WebFetchException(reason: WebFetchError.unreachable);
          current = current.resolve(location);
          continue;
        }
        if (response.statusCode == HttpStatus.notFound) throw WebFetchException(reason: WebFetchError.notFound);
        if (response.statusCode >= HttpStatus.badRequest) throw WebFetchException(reason: WebFetchError.unreachable);
        final bytes = <int>[];
        await for (final chunk in response.timeout(_timeout)) {
          bytes.addAll(chunk);
          if (bytes.length > _maxBytes) throw WebFetchException(reason: WebFetchError.unreachable);
        }
        return utf8.decode(bytes, allowMalformed: true);
      }
      throw WebFetchException(reason: WebFetchError.unreachable);
    } on WebFetchException {
      rethrow;
    } on Object {
      throw WebFetchException(reason: WebFetchError.unreachable);
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> _checkPublic(Uri url) async {
    if (!(url.isScheme("http") || url.isScheme("https")) || url.host.isEmpty) {
      throw WebFetchException(reason: WebFetchError.invalidUrl);
    }
    final List<InternetAddress> addresses;
    try {
      addresses = await InternetAddress.lookup(url.host).timeout(_timeout);
    } on Object {
      throw WebFetchException(reason: WebFetchError.unreachable);
    }
    if (addresses.isEmpty || addresses.any((address) => !isPublicAddress(address))) {
      throw WebFetchException(reason: WebFetchError.invalidUrl);
    }
  }
}

/// False for loopback, private, link-local, carrier-grade NAT, benchmarking, reserved and unique-local addresses.
bool isPublicAddress(InternetAddress address) {
  if (address.isLoopback || address.isLinkLocal || address.isMulticast) return false;
  final bytes = address.rawAddress;
  if (address.type == InternetAddressType.IPv4) {
    final [a, b, ...] = bytes;
    final c = bytes[2];
    return !(a == 0 ||
        a == 10 ||
        a >= 224 ||
        (a == 100 && b >= 64 && b <= 127) ||
        (a == 172 && b >= 16 && b <= 31) ||
        (a == 192 && b == 168) ||
        (a == 192 && b == 0 && c == 0) ||
        (a == 198 && (b == 18 || b == 19)) ||
        (a == 169 && b == 254));
  }
  if (bytes.every((byte) => byte == 0)) return false;
  // fc00::/7 unique local; ::ffff:0:0/96 mapped IPv4 is checked as IPv4.
  if ((bytes[0] & 0xfe) == 0xfc) return false;
  final mapped = bytes.sublist(0, 10).every((byte) => byte == 0) && bytes[10] == 0xff && bytes[11] == 0xff;
  if (mapped) return isPublicAddress(InternetAddress.fromRawAddress(bytes.sublist(12)));
  return true;
}
