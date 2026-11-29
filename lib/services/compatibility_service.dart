
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class CompatibilityService {
  // Mengambil minat pengguna yang sedang login.
  static Future<List<String>> getCurrentUserInterests() async {
    final user = await AuthService.getCurrentUser();

    if (user == null || user['email'] == null) {
      return [];
    }

    final email = user['email'].toString();
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString('bumble_profile_$email');

    if (savedData == null) return [];

    try {
      final profile = jsonDecode(savedData);

      if (profile is! Map || profile['interests'] is! List) {
        return [];
      }

      return List<String>.from(profile['interests']);
    } catch (e) {
      return [];
    }
  }

  // Menghitung persentase kecocokan minat.
  static Future<int> calculateScore(
    List<String> otherInterests,
  ) async {
    final myInterests = await getCurrentUserInterests();

    if (myInterests.isEmpty || otherInterests.isEmpty) {
      return 0;
    }

    final mySet = myInterests.map((e) => e.toLowerCase()).toSet();
    final otherSet =
        otherInterests.map((e) => e.toLowerCase()).toSet();

    final commonInterests = mySet.intersection(otherSet).length;
    final allInterests = mySet.union(otherSet).length;

    if (allInterests == 0) return 0;

    return ((commonInterests / allInterests) * 100).round();
  }

  // Mengambil daftar minat yang sama.
  static Future<List<String>> getCommonInterests(
    List<String> otherInterests,
  ) async {
    final myInterests = await getCurrentUserInterests();

    final mySet = myInterests.map((e) => e.toLowerCase()).toSet();

    return otherInterests
        .where((interest) => mySet.contains(interest.toLowerCase()))
        .toList();
  }
}
