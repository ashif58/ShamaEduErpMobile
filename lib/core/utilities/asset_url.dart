/// Resolves backend-returned media/asset paths (school logo, favicon, user
/// avatar, signatures, etc.) into fully qualified URLs usable by Flutter's
/// `Image.network` / `NetworkImage`.
///
/// Mirrors `src/app/core/utils/asset-url.util.ts` from the Angular web app:
/// - Root-relative paths like `/uploads/...` or `/api/files/public/...` are
///   prefixed with the API origin (stripping trailing `/api`).
/// - In Android emulator dev mode (`10.0.2.2`), accidental `localhost` /
///   `127.0.0.1` absolute URLs are rewritten to match the API origin host so
///   locally uploaded images still load.
String? resolveAssetUrl(String? rawUrl, String apiBaseUrl) {
  final trimmed = rawUrl?.trim() ?? '';
  if (trimmed.isEmpty) return null;

  final apiUri = Uri.tryParse(apiBaseUrl.trim());
  if (apiUri == null || !apiUri.hasScheme || apiUri.host.isEmpty) {
    return trimmed;
  }

  final origin = apiUri.hasPort
      ? '${apiUri.scheme}://${apiUri.host}:${apiUri.port}'
      : '${apiUri.scheme}://${apiUri.host}';

  if (trimmed.startsWith('/')) {
    return '$origin$trimmed';
  }

  final parsed = Uri.tryParse(trimmed);
  if (parsed != null &&
      (parsed.host == 'localhost' || parsed.host == '127.0.0.1') &&
      apiUri.host != parsed.host) {
    return parsed
        .replace(
          scheme: apiUri.scheme,
          host: apiUri.host,
          port: apiUri.hasPort ? apiUri.port : parsed.port,
        )
        .toString();
  }

  return trimmed;
}
