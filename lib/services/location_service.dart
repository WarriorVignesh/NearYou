// lib/services/location_service.dart

import 'package:timezone/timezone.dart' as tz;

class LocationService {
  // Get device timezone
  Future<String> getTimezone() async {
    try {
      return tz.local.name;
    } catch (e) {
      return 'UTC';
    }
  }

  // Get country code from coordinates
  Future<String> getCountry() async {
    // Country cannot be determined accurately without reverse geocoding.
    // Do not request precise location permission just to guess it.
    return 'ZZ';
  }

  // Get timezone offset for a specific timezone
  static Duration getTimezoneOffset(String timezoneName) {
    try {
      final location = tz.getLocation(timezoneName);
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
      'IN': 'en', // Let users choose their preferred language.
      'JP': 'ja', // Japanese
      'KR': 'ko', // Korean
    };
    return languageMap[countryCode] ?? 'en'; // Default to English
  }
}
