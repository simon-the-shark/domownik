import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:math";
import "dart:typed_data";

import "package:enough_mail/codecs.dart";
import "package:serverpod/serverpod.dart";

import "../generated/protocol.dart";

/// Fetches public web pages for the app: only http(s), only public addresses (no loopback, private or link-local
/// networks, so a pasted link cannot reach the server's own network), a size cap and a timeout.
///
/// The address is checked in the connection itself: the socket opens to the very address that was checked, so a
/// name that resolves to a public address for the check and to a private one a moment later (DNS rebinding) gets
/// nowhere.
abstract final class WebFetch {
  static const _timeout = Duration(seconds: 15);
  static const _maxBytes = 3 * 1024 * 1024;
  static const _maxPictureBytes = 5 * 1024 * 1024;
  static const _maxRedirects = 5;
  static const _userAgent = "Mozilla/5.0 (compatible; DomownikBot/1.0)";

  /// The body of [url] as text, in the charset the server names (UTF-8 without one). What went wrong, which the thrown
  /// [WebFetchException] doesn't say, goes to the log of [session].
  static Future<String> text(Session session, Uri url, {String accept = "text/html,application/xhtml+xml"}) async {
    final (:bytes, :charset) = await _bytes(session, url, accept: accept, maxBytes: _maxBytes);
    return decodeBody(bytes, charset);
  }

  /// The picture at [url]; [WebFetchError.notFound] when what is there is no JPEG, PNG or WebP.
  static Future<Uint8List> picture(Session session, Uri url) async {
    final (:bytes, charset: _) = await _bytes(
      session,
      url,
      accept: "image/jpeg,image/png,image/webp",
      maxBytes: _maxPictureBytes,
    );
    if (!isPicture(bytes)) throw WebFetchException(reason: WebFetchError.notFound);
    return bytes;
  }

  static Future<({Uint8List bytes, String? charset})> _bytes(
    Session session,
    Uri url, {
    required String accept,
    required int maxBytes,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = _timeout
      ..userAgent = _userAgent
      ..findProxy = ((_) => "DIRECT")
      ..connectionFactory = _connectPublic;
    try {
      var current = url;
      for (var hop = 0; hop <= _maxRedirects; hop++) {
        _checkScheme(current);
        final request = await client.getUrl(current).timeout(_timeout);
        request
          ..followRedirects = false
          ..headers.set(HttpHeaders.acceptHeader, accept);
        final response = await request.close().timeout(_timeout);
        if (response.isRedirect) {
          final location = response.headers.value(HttpHeaders.locationHeader);
          await response.drain<void>().timeout(_timeout);
          if (location == null) throw WebFetchException(reason: WebFetchError.unreachable);
          current = current.resolve(location);
          continue;
        }
        if (response.statusCode == HttpStatus.notFound) throw WebFetchException(reason: WebFetchError.notFound);
        if (response.statusCode >= HttpStatus.badRequest) throw WebFetchException(reason: WebFetchError.unreachable);
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response.timeout(_timeout)) {
          bytes.add(chunk);
          if (bytes.length > maxBytes) throw WebFetchException(reason: WebFetchError.unreachable);
        }
        return (bytes: bytes.takeBytes(), charset: response.headers.contentType?.charset);
      }
      throw WebFetchException(reason: WebFetchError.unreachable);
    } on WebFetchException {
      rethrow;
    } on Object catch (error, stackTrace) {
      session.log("Fetching from ${url.host} failed", level: LogLevel.info, exception: error, stackTrace: stackTrace);
      throw WebFetchException(reason: WebFetchError.unreachable);
    } finally {
      client.close(force: true);
    }
  }

  static void _checkScheme(Uri url) {
    if (!(url.isScheme("http") || url.isScheme("https")) || url.host.isEmpty) {
      throw WebFetchException(reason: WebFetchError.invalidUrl);
    }
  }

  /// Resolves the host of [url], refuses it unless every address is public and connects to the first of them. TLS
  /// still checks the certificate against the host name ([InternetAddress.host] of a looked-up address).
  static Future<ConnectionTask<Socket>> _connectPublic(Uri url, String? _, int? _) async {
    final List<InternetAddress> addresses;
    try {
      addresses = await InternetAddress.lookup(url.host).timeout(_timeout);
    } on Object {
      throw WebFetchException(reason: WebFetchError.unreachable);
    }
    if (addresses.isEmpty || addresses.any((address) => !isPublicAddress(address))) {
      throw WebFetchException(reason: WebFetchError.invalidUrl);
    }
    final address = addresses.first;
    return url.isScheme("https")
        ? SecureSocket.startConnect(address, url.port)
        : Socket.startConnect(address, url.port);
  }
}

/// [bytes] of a page as text: [charset] from its `Content-Type`, else the one in its first `<meta>`, else UTF-8. Older
/// Polish pages come in ISO-8859-2 or windows-1250.
String decodeBody(Uint8List bytes, String? charset) {
  final head = latin1.decode(bytes.sublist(0, min(bytes.length, _metaWithin)));
  final name = charset ?? _metaCharset.firstMatch(head)?.group(1);
  if (name == null || name.toLowerCase() == "utf-8") return utf8.decode(bytes, allowMalformed: true);
  return MailCodec.decodeAsText(bytes, null, name);
}

/// Browsers look for the charset in this many first bytes, too.
const _metaWithin = 1024;
final _metaCharset = RegExp(r"""<meta[^>]+charset\s*=\s*["']?([\w-]+)""", caseSensitive: false);

/// Whether [bytes] start like a JPEG, PNG or WebP file, whatever the server calls them.
bool isPicture(List<int> bytes) =>
    _startsWith(bytes, const [0xff, 0xd8, 0xff]) ||
    _startsWith(bytes, const [0x89, 0x50, 0x4e, 0x47]) ||
    (_startsWith(bytes, _riff) && _startsWith(bytes.skip(_webpAt).take(_webp.length).toList(), _webp));

const _webpAt = 8;
final _riff = ascii.encode("RIFF");
final _webp = ascii.encode("WEBP");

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
  // fc00::/7 unique local; 64:ff9b:1::/48 translation inside a network.
  if ((bytes[0] & 0xfe) == 0xfc || _startsWith(bytes, const [0, 0x64, 0xff, 0x9b, 0, 1])) return false;
  // Addresses that carry an IPv4 one are as public as that one: 2002::/16 (6to4), 64:ff9b::/96 (NAT64),
  // ::ffff:0:0/96 (mapped) and ::/96 (compatible, also the unspecified address).
  final ipv4 = switch (bytes) {
    _ when _startsWith(bytes, const [0x20, 0x02]) => bytes.sublist(2, 6),
    _ when _startsWith(bytes, const [0, 0x64, 0xff, 0x9b, 0, 0, 0, 0, 0, 0, 0, 0]) => bytes.sublist(12),
    _ when _startsWith(bytes, const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff]) => bytes.sublist(12),
    _ when _startsWith(bytes, const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]) => bytes.sublist(12),
    _ => null,
  };
  return ipv4 == null || isPublicAddress(InternetAddress.fromRawAddress(ipv4));
}

bool _startsWith(List<int> bytes, List<int> prefix) =>
    bytes.length >= prefix.length && prefix.indexed.every((entry) => bytes[entry.$1] == entry.$2);
