import 'package:url_launcher/url_launcher.dart';

class MapLauncherHelper {
  MapLauncherHelper._();

  /// Validates that [rawUrl] is a non-empty HTTP or HTTPS URL with a valid host.
  static bool isValidLocationUrl(String? rawUrl) {
    if (rawUrl == null) return false;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.host.isEmpty) return false;
    return true;
  }

  /// Form validator returning an Arabic error message if [rawUrl] is invalid.
  static String? validateLocationUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) {
      return 'من فضلك أدخل رابط موقع العمل';
    }
    if (!isValidLocationUrl(rawUrl)) {
      return 'أدخل رابط خريطة صحيح يبدأ بـ http:// أو https://';
    }
    return null;
  }

  /// Builds an external Google Maps URL for exact GPS coordinates.
  static String buildCoordinatesUrl(double latitude, double longitude) {
    return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
  }

  /// Validates and launches a saved work location URL in an external app/browser.
  static Future<bool> openValidatedUrl(String? rawUrl) async {
    if (!isValidLocationUrl(rawUrl)) return false;
    final uri = Uri.parse(rawUrl!.trim());
    return _launchExternal(uri);
  }

  /// Opens exact GPS coordinates in an external maps application/browser.
  static Future<bool> openCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(buildCoordinatesUrl(latitude, longitude));
    return _launchExternal(uri);
  }

  static Future<bool> _launchExternal(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
