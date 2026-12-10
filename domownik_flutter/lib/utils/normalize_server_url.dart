/// The server address the person typed, as the Serverpod client wants it (`https://api.example.com/`), or null
/// when it can't be one. Without a scheme https is assumed; a path is kept (a server behind a prefix).
String? normalizeServerUrl(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r"\s"))) return null;
  final uri = Uri.tryParse(text.contains("://") ? text : "https://$text");
  if (uri == null || !const {"http", "https"}.contains(uri.scheme) || uri.host.isEmpty) return null;
  if (uri.hasQuery || uri.hasFragment || uri.userInfo.isNotEmpty) return null;
  final path = uri.path.endsWith("/") ? uri.path : "${uri.path}/";
  return uri.replace(path: path).toString();
}
