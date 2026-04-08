// lib/providers/locale_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import '../routes/app_routes.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, String>((ref) {
  return LocaleNotifier();
});

final routerProvider = Provider<GoRouter>((ref) {
  final locale = ref.watch(localeProvider);
  return createRouter();
});

class LocaleNotifier extends StateNotifier<String> {
  LocaleNotifier() : super('en') {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('language') ?? 'en';
    state = savedLocale;
  }

  Future<void> setLocale(String locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', locale);
  }
}

// Country provider
final countryProvider = StateNotifierProvider<CountryNotifier, String>((ref) {
  return CountryNotifier();
});

class CountryNotifier extends StateNotifier<String> {
  CountryNotifier() : super('US') {
    _loadCountry();
  }

  Future<void> _loadCountry() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCountry = prefs.getString('country') ?? 'US';
    state = savedCountry;
  }

  Future<void> setCountry(String country) async {
    state = country;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('country', country);
  }
}

// Timezone provider
final timezoneProvider = StateNotifierProvider<TimezoneNotifier, String>((ref) {
  return TimezoneNotifier();
});

class TimezoneNotifier extends StateNotifier<String> {
  TimezoneNotifier() : super('UTC') {
    _loadTimezone();
  }

  Future<void> _loadTimezone() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTimezone = prefs.getString('timezone') ?? 'UTC';
    state = savedTimezone;
  }

  Future<void> setTimezone(String timezone) async {
    state = timezone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('timezone', timezone);
  }
}
