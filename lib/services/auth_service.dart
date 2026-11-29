
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Membuat hash password dengan salt unik
  static String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  // Mengambil daftar akun
  static Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('users');

    if (data == null) return [];

    final List decoded = jsonDecode(data);

    return decoded
        .map((user) => Map<String, dynamic>.from(user))
        .toList();
  }

  // Menyimpan daftar akun
  static Future<void> _saveUsers(
    List<Map<String, dynamic>> users,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('users', jsonEncode(users));
  }

  // REGISTER
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();
    final normalizedEmail = email.trim().toLowerCase();

    final exists = users.any(
      (user) => user['email'] == normalizedEmail,
    );

    if (exists) {
      return 'Email sudah terdaftar!';
    }

    final random = Random.secure();
    final salt = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    final newUser = {
      'name': name.trim(),
      'email': normalizedEmail,
      'salt': salt,
      'password': _hashPassword(password, salt),
    };

    users.add(newUser);
    await _saveUsers(users);

    return null;
  }

  // LOGIN
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();
    final normalizedEmail = email.trim().toLowerCase();

    final index = users.indexWhere(
      (user) => user['email'] == normalizedEmail,
    );

    if (index == -1) {
      return 'Email tidak ditemukan!';
    }

    final user = users[index];

    final inputHash = _hashPassword(
      password,
      user['salt'],
    );

    if (inputHash != user['password']) {
      return 'Password salah!';
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('is_logged_in', true);
    await prefs.setString('current_email', normalizedEmail);

    return null;
  }

  // MENGAMBIL STATUS LOGIN
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  // MENGAMBIL PROFIL PENGGUNA AKTIF
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('current_email');

    if (email == null) return null;

    final users = await _getUsers();

    for (final user in users) {
      if (user['email'] == email) {
        return user;
      }
    }

    return null;
  }

  // MEMPERBARUI NAMA PENGGUNA AKTIF
  static Future<String?> updateCurrentUserName(String name) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      return 'Nama tidak boleh kosong!';
    }

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('current_email');

    if (email == null) {
      return 'Pengguna belum login!';
    }

    final users = await _getUsers();

    final index = users.indexWhere(
      (user) => user['email'] == email,
    );

    if (index == -1) {
      return 'Data akun tidak ditemukan!';
    }

    users[index]['name'] = normalizedName;

    await _saveUsers(users);

    return null;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('is_logged_in', false);
    await prefs.remove('current_email');
  }


static Future<bool> deleteAccount() async {
  final prefs = await SharedPreferences.getInstance();

  // Ambil email pengguna yang sedang login.
  final user = await getCurrentUser();

  if (user == null || user['email'] == null) {
    return false;
  }

  final email = user['email'].toString().trim().toLowerCase();

  // Hapus akun dari daftar pengguna.
  final savedUsers = prefs.getString('users');

  if (savedUsers != null) {
    try {
      final List<dynamic> users = jsonDecode(savedUsers);

      users.removeWhere((item) {
        if (item is! Map) return false;

        return item['email']
                ?.toString()
                .trim()
                .toLowerCase() ==
            email;
      });

      await prefs.setString('users', jsonEncode(users));
    } catch (e) {
      throw Exception('Gagal menghapus data akun.');
    }
  }

  // Hapus profil dan preferensi milik akun tersebut.
  await prefs.remove('bumble_profile_$email');
  await prefs.remove('bumble_preferences_$email');

  // Hapus status login.
  await prefs.setBool('is_logged_in', false);
  await prefs.remove('current_email');

  return true;
  }

}
