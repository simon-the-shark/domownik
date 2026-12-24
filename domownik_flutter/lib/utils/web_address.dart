/// [text] as an address a browser can open, `https` when it says none ("www.example.com/ciasto"). Null for anything
/// else: links come from pages, e-mails and what people type, and must not start other apps (`tel:`, `intent:`, a file).
Uri? webAddress(String text) {
  final trimmed = text.trim();
  final uri = Uri.tryParse(trimmed.contains("://") ? trimmed : "https://$trimmed");
  if (uri == null || !(uri.isScheme("https") || uri.isScheme("http"))) return null;
  return uri.host.contains(".") ? uri : null;
}
