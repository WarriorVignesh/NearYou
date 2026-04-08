// lib/services/location_service.dart

import 'package:geolocator/geolocator.dart';
import 'package:timezone/timezone.dart' as tz;

class LocationService {
  // Get device timezone
  Future<String> getTimezone() async {
    try {
      final timezone = DateTime.now().timeZoneOffset;
      final hours = timezone.inHours;
      final minutes = timezone.inMinutes.remainder(60).abs();
      
      // Try to get named timezone
      final location = tz.local;
      return location?.name ?? 'UTC';
    } catch (e) {
      return 'UTC';
    }
  }

  // Get country code from coordinates
  Future<String> getCountry() async {
    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        // Get current position
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        );

        // For now, return a default. In production, use reverse geocoding
        // You'd typically use google_maps_flutter or similar
        return _getCountryFromCoordinates(
          position.latitude,
          position.longitude,
        );
      }
      return 'US'; // Default country
    } catch (e) {
      return 'US';
    }
  }

  // Simple mapping - in production use a proper geocoding service
  String _getCountryFromCoordinates(double latitude, double longitude) {
    // This is a simplified example
    // In production, use reverse geocoding API
    if (latitude > 8.5 && latitude < 35 && longitude > 68 && longitude < 97) {
      return 'IN'; // India
    } else if (latitude > 3 && latitude < 13 && longitude > 99 && longitude < 104) {
      return 'TH'; // Thailand
    }
    return 'US'; // Default
  }

  // Get timezone offset for a specific timezone
  static Duration getTimezoneOffset(String timezoneName) {
    try {
      final location = tz.getLocation(timezoneName);
      final now = DateTime.now();
      final time = tz.TZDateTime.now(location);
      return time.utcOffset;
    } catch (e) {
      return Duration.zero;
    }
  }

  // Convert time to specific timezone
  static DateTime convertToTimezone(DateTime dateTime, String timezoneName) {
    try {
      final location = tz.getLocation(timezoneName);
      return tz.TZDateTime.from(dateTime, location);
    } catch (e) {
      return dateTime;
    }
  }

  // List of common timezones
  static List<String> getCommonTimezones() {
    return [
      'America/New_York',
      'America/Los_Angeles',
      'Europe/London',
      'Europe/Berlin',
      'Asia/Tokyo',
      'Asia/Shanghai',
      'Asia/Kolkata',
      'Australia/Sydney',
      'Asia/Bangkok',
      'Asia/Seoul',
    ];
  }

  // Get country display name
  static String getCountryName(String countryCode) {
    const countryNames = {
      'US': 'United States',
      'IN': 'India',
      'GB': 'United Kingdom',
      'DE': 'Germany',
      'JP': 'Japan',
      'CN': 'China',
      'TH': 'Thailand',
      'AU': 'Australia',
      'KR': 'South Korea',
      'SG': 'Singapore',
    };
    return countryNames[countryCode] ?? 'Unknown';
  }

  // Get language code for country
  static String getLanguageForCountry(String countryCode) {
    const languageMap = {
      'IN': 'ta', // Tamil for India
      'JP': 'ja', // Japanese
      'KR': 'ko', // Korean
      'IN': 'hi', // Hindi also for India
    };
    return languageMap[countryCode] ?? 'en'; // Default to English
  }
}
