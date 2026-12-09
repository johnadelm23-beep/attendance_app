import 'package:url_launcher/url_launcher.dart';

class MapLauncherHelper {
  MapLauncherHelper._();

  /// Opens external maps application with turn-by-turn directions to target.
  static Future<bool> openDirections({
    required double latitude,
    required double longitude,
  }) async {
    final googleDirsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
    );
    if (await canLaunchUrl(googleDirsUri)) {
      return launchUrl(googleDirsUri, mode: LaunchMode.externalApplication);
    }

    final geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');
    if (await canLaunchUrl(geoUri)) {
      return launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }

    return false;
  }

  /// Opens external maps application centered on the given coordinates.
  static Future<bool> openLocation({
    required double latitude,
    required double longitude,
  }) async {
    final mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    if (await canLaunchUrl(mapsUri)) {
      return launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    }

    final geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');
    if (await canLaunchUrl(geoUri)) {
      return launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }

    return false;
  }
}
