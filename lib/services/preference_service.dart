
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class PreferenceService {
  static const Map<String, dynamic> defaultPreferences = {
    'gender': 'Semua',
    'minAge': 18,
    'maxAge': 30,
    'location': 'Semua lokasi',
    'notificationsEnabled': true,
  };

  // Mengambil email pengguna yang sedang login.
  static Future<String?> _getCurrentEmail() async {
    final user = await AuthService.getCurrentUser();

    if (user == null || user['email'] == null) {
      return null;
    }

    return user['email'].toString().trim().toLowerCase();
  }

  // Membuat key penyimpanan khusus untuk setiap pengguna.
  static Future<String?> _getStorageKey() async {
    final email = await _getCurrentEmail();

    if (email == null || email.isEmpty) {
      return null;
    }

    return 'bumble_preferences_$email';
  }

  // Mengambil preferensi pengguna.
  static Future<Map<String, dynamic>> getPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getStorageKey();

    if (key == null) {
      return Map<String, dynamic>.from(defaultPreferences);
    }

    final savedData = prefs.getString(key);

    if (savedData == null) {
      return Map<String, dynamic>.from(defaultPreferences);
    }

    try {
      final decoded = jsonDecode(savedData);

      if (decoded is! Map) {
        return Map<String, dynamic>.from(defaultPreferences);
      }

      return {
        ...defaultPreferences,
        ...Map<String, dynamic>.from(decoded),
      };
    } catch (e) {
      return Map<String, dynamic>.from(defaultPreferences);
    }
  }

  // Menyimpan preferensi pengguna.
  static Future<void> savePreferences(
    Map<String, dynamic> preferences,
  ) async {
    final key = await _getStorageKey();

    if (key == null) {
      throw Exception('Tidak ada pengguna yang sedang login.');
    }

    final minAge = preferences['minAge'];
    final maxAge = preferences['maxAge'];

    if (minAge is! int ||
        maxAge is! int ||
        minAge < 18 ||
        maxAge > 100 ||
        minAge > maxAge) {
      throw ArgumentError('Rentang usia tidak valid.');
    }

    final data = {
      ...defaultPreferences,
      ...preferences,
    };

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(key, jsonEncode(data));
  }

  // Mengembalikan pengaturan ke nilai awal.
  static Future<void> resetPreferences() async {
    final key = await _getStorageKey();

    if (key == null) {
      throw Exception('Tidak ada pengguna yang sedang login.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
