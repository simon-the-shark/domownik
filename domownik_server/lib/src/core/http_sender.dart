import "dart:async";
import "dart:convert";
import "dart:io";

/// One HTTP answer, as much of it as the clients of outside services read.
typedef HttpAnswer = ({int status, String body, HttpHeaders headers});

/// The service did not answer: no connection, a broken one, or too slow. [message] says which, without the address or
/// anything that was sent.
class HttpUnreachable implements Exception {
  const HttpUnreachable(this.message);

  final String message;

  @override
  String toString() => "HttpUnreachable($message)";
}

/// How long a connection to an outside service may take to open.
const _connectTimeout = Duration(seconds: 20);

/// Sends one request to an outside service the server knows by name and reads the whole answer as UTF-8. Redirects are
/// not followed: requests carry passwords and tokens, which go to no other host. [timeout] is for all of it.
///
/// Addresses people type in go through `WebFetch`, which also keeps them out of the server's own network.
Future<HttpAnswer> sendHttp(
  String method,
  Uri url, {
  Map<String, String> headers = const {},
  String? body,
  Duration timeout = const Duration(minutes: 1),
}) async {
  final client = HttpClient()..connectionTimeout = timeout < _connectTimeout ? timeout : _connectTimeout;
  Future<HttpAnswer> send() async {
    final request = await client.openUrl(method, url);
    request.followRedirects = false;
    headers.forEach(request.headers.set);
    if (body != null) request.add(utf8.encode(body));
    final response = await request.close();
    final text = await response.transform(const Utf8Decoder(allowMalformed: true)).join();
    return (status: response.statusCode, body: text, headers: response.headers);
  }

  try {
    return await send().timeout(timeout);
  } on TimeoutException {
    throw const HttpUnreachable("timeout");
  } on SocketException catch (error) {
    throw HttpUnreachable(error.message);
  } on HttpException catch (error) {
    throw HttpUnreachable(error.message);
  } on TlsException catch (error) {
    throw HttpUnreachable(error.message);
  } finally {
    client.close(force: true);
  }
}
