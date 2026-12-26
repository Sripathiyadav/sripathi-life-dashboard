/// The address behind a typed link, or null when it is not a web page.
Uri? webAddress(String link) {
  final text = link.trim();
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  final isWeb = uri != null && ['http', 'https'].contains(uri.scheme);
  return isWeb && uri.host.contains('.') ? uri : null;
}
