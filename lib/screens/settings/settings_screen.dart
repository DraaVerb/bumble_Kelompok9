
import 'package:flutter/material.dart';
import '../../services/preference_service.dart';
import 'package:bubmle_kel9/services/auth_service.dart';
import 'package:bubmle_kel9/screens/login/login_screen.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Color primaryColor = const Color(0xFFFFC629);

  String selectedGender = 'Semua';
  double minAge = 18;
  double maxAge = 30;
  String location = 'Semua lokasi';
  bool notificationsEnabled = true;

  bool isLoading = true;
  bool isSaving = false;

  final TextEditingController locationController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  Future<void> loadSettings() async {
    try {
      final preferences =
          await PreferenceService.getPreferences();

      if (!mounted) return;

      setState(() {
        selectedGender = preferences['gender'] ?? 'Semua';
        minAge = (preferences['minAge'] ?? 18).toDouble();
        maxAge = (preferences['maxAge'] ?? 30).toDouble();
        location = preferences['location'] ?? 'Semua lokasi';
        notificationsEnabled =
            preferences['notificationsEnabled'] ?? true;

        locationController.text =
            location == 'Semua lokasi' ? '' : location;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> saveSettings() async {
    setState(() => isSaving = true);

    try {
      final newLocation = locationController.text.trim();

      await PreferenceService.savePreferences({
        'gender': selectedGender,
        'minAge': minAge.round(),
        'maxAge': maxAge.round(),
        'location': newLocation.isEmpty
            ? 'Semua lokasi'
            : newLocation,
        'notificationsEnabled': notificationsEnabled,
      });

      if (!mounted) return;

      setState(() {
        location = newLocation.isEmpty
            ? 'Semua lokasi'
            : newLocation;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan berhasil disimpan!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pengaturan: $e'),
        ),
      );
    }
  }

  Future<void> resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Pengaturan?'),
        content: const Text(
          'Semua preferensi akan dikembalikan ke pengaturan awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await PreferenceService.resetPreferences();

    if (!mounted) return;

    setState(() {
      selectedGender = 'Semua';
      minAge = 18;
      maxAge = 30;
      location = 'Semua lokasi';
      locationController.clear();
      notificationsEnabled = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil direset.'),
      ),
    );
  }

  Future<void> deleteAccount() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete Account?'),
      content: const Text(
        'Apakah kamu yakin ingin menghapus akun secara permanen? '
        'Tindakan ini tidak dapat dibatalkan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text(
            'Hapus Akun',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    final success = await AuthService.deleteAccount();

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus akun.'),
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Terjadi kesalahan: $e'),
      ),
    );
  }
}

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF7),
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                sectionTitle('Discovery Preferences'),

                const Text(
                  'Who would you like to discover?',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  initialValue: selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Semua', 'Perempuan', 'Laki-laki']
                      .map(
                        (gender) => DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedGender = value);
                    }
                  },
                ),

                sectionTitle('Age Range'),

                Text(
                  '${minAge.round()} - ${maxAge.round()} tahun',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                RangeSlider(
                  values: RangeValues(minAge, maxAge),
                  min: 18,
                  max: 100,
                  divisions: 82,
                  activeColor: primaryColor,
                  labels: RangeLabels(
                    minAge.round().toString(),
                    maxAge.round().toString(),
                  ),
                  onChanged: (values) {
                    setState(() {
                      minAge = values.start;
                      maxAge = values.end;
                    });
                  },
                ),

                sectionTitle('Location'),

                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi pencarian',
                    hintText: 'Contoh: Jakarta',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),

                sectionTitle('Notifications'),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Enable Notifications',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Aktifkan atau nonaktifkan notifikasi aplikasi.',
                  ),
                  value: notificationsEnabled,
                  activeTrackColor: primaryColor,
                  onChanged: (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });
                  },
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: isSaving ? null : saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Save Settings',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: resetSettings,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Reset Settings'),
                ),

                const SizedBox(height: 30),
const Divider(),
const SizedBox(height: 12),

ListTile(
  contentPadding: EdgeInsets.zero,
  leading: const Icon(
    Icons.delete_forever,
    color: Colors.red,
  ),
  title: const Text(
    'Delete Account',
    style: TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
    ),
  ),
  subtitle: const Text(
    'Hapus akun dan data profil secara permanen.',
  ),
  onTap: deleteAccount,
),
              ],
            ),
    );
  }
}
