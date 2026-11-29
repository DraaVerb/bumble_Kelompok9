import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../login/login_screen.dart';
import '../settings/settings_screen.dart';

const Color bumbleYellow = Color(0xFFFFC629);
const Color bumbleBackground = Color(0xFFFFFDF7);
const Color bumbleDark = Color(0xFF252525);
const Color bumbleGrey = Color(0xFF858585);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final bioController = TextEditingController();
  final locationController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  Map<String, dynamic>? currentUser;

  bool isLoading = true;
  bool isSaving = false;

  String? profileImage;

  final List<String> allInterests = [
    'Music',
    'Travel',
    'Coffee',
    'Photography',
    'Movies',
    'Food',
    'Books',
    'Adventure',
    'Art',
    'Cooking',
    'Fitness',
    'Fashion',
    'Gaming',
    'Nature',
    'Sports',
  ];

  List<String> selectedInterests = [];

  String get storageKey {
    final email = currentUser?['email']?.toString() ?? 'default';
    return 'bumble_profile_$email';
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    bioController.dispose();
    locationController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final user = await AuthService.getCurrentUser();
      final prefs = await SharedPreferences.getInstance();

      final savedData = prefs.getString(
        'bumble_profile_${user?['email'] ?? 'default'}',
      );

      Map<String, dynamic> data = {};

      if (savedData != null) {
        data = Map<String, dynamic>.from(jsonDecode(savedData));
      }

      if (!mounted) return;

      setState(() {
        currentUser = user;

        nameController.text =
            data['name']?.toString() ?? user?['name']?.toString() ?? '';

        ageController.text = data['age']?.toString() ?? '';
        bioController.text = data['bio']?.toString() ?? '';
        locationController.text = data['location']?.toString() ?? '';

        selectedInterests = List<String>.from(data['interests'] ?? []);

        profileImage = data['image']?.toString();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Gagal memuat profil.');
    }
  }

  ImageProvider? get profileImageProvider {
    if (profileImage == null || profileImage!.isEmpty) {
      return null;
    }

    try {
      return MemoryImage(base64Decode(profileImage!));
    } catch (_) {
      return null;
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 800,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        profileImage = base64Encode(bytes);
      });
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal memilih foto. Silakan coba lagi.');
    }
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final name = nameController.text.trim();
    final age = int.tryParse(ageController.text.trim());

    if (name.isEmpty) {
      showMessage('Nama tidak boleh kosong.');
      return;
    }

    if (age == null || age < 18 || age > 100) {
      showMessage('Umur harus antara 18 sampai 100 tahun.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Pastikan pengguna sudah login
      if (currentUser == null) {
        showMessage('Data pengguna tidak ditemukan. Silakan login kembali.');
        return;
      }

      // Perbarui nama pada data akun
      final nameError = await AuthService.updateCurrentUserName(name);

      if (nameError != null) {
        showMessage(nameError);
        return;
      }

      // Siapkan data profil
      final profileData = {
        'name': name,
        'age': age,
        'bio': bioController.text.trim(),
        'location': locationController.text.trim(),
        'interests': selectedInterests,
        'image': profileImage,
      };

      // Simpan profil berdasarkan email pengguna
      final prefs = await SharedPreferences.getInstance();

      final saved = await prefs.setString(storageKey, jsonEncode(profileData));

      if (!saved) {
        showMessage('Gagal menyimpan data profil.');
        return;
      }

      if (!mounted) return;

      setState(() {
        currentUser = {...?currentUser, 'name': name};
      });

      showMessage('Profil berhasil disimpan!');
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal menyimpan profil.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: bumbleDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Logout'),
          content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal', style: TextStyle(color: bumbleGrey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: bumbleYellow,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: bumbleDark,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(fontSize: 13, color: bumbleGrey)),
      ],
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: bumbleDark,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textCapitalization: label == 'Full Name'
              ? TextCapitalization.words
              : TextCapitalization.sentences,
          style: const TextStyle(fontSize: 15, color: bumbleDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFAAA69F)),
            prefixIcon: icon == null
                ? null
                : Icon(icon, color: bumbleGrey, size: 21),
            filled: true,
            fillColor: const Color(0xFFFFFEFC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFEAE6DE)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFEAE6DE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: bumbleYellow, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildProfilePhoto() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 142,
                height: 142,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE7A3),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  backgroundColor: const Color(0xFFFFF1C9),
                  backgroundImage: profileImageProvider,
                  child: profileImageProvider == null
                      ? const Icon(
                          Icons.person_rounded,
                          size: 78,
                          color: bumbleYellow,
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 3,
                right: 3,
                child: Material(
                  color: bumbleYellow,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: pickImage,
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        color: bumbleDark,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Text(
            'Your Profile Photo',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: bumbleDark,
            ),
          ),
          const SizedBox(height: 5),
          TextButton.icon(
            onPressed: pickImage,
            icon: const Icon(Icons.add_a_photo_outlined, size: 17),
            label: const Text('Change Photo'),
            style: TextButton.styleFrom(foregroundColor: bumbleGrey),
          ),
        ],
      ),
    );
  }

  Widget buildInterests() {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: allInterests.map((interest) {
        final selected = selectedInterests.contains(interest);

        return FilterChip(
          label: Text(interest),
          selected: selected,
          showCheckmark: true,
          selectedColor: bumbleYellow,
          backgroundColor: Colors.white,
          checkmarkColor: bumbleDark,
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: bumbleDark,
          ),
          side: BorderSide(
            color: selected ? bumbleYellow : const Color(0xFFEAE6DE),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          onSelected: (value) {
            setState(() {
              if (value) {
                selectedInterests.add(interest);
              } else {
                selectedInterests.remove(interest);
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0EDE6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: bumbleBackground,
        body: Center(child: CircularProgressIndicator(color: bumbleYellow)),
      );
    }

    return Scaffold(
      backgroundColor: bumbleBackground,
      appBar: AppBar(
        backgroundColor: bumbleBackground,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 21,
            color: bumbleDark,
          ),
        ),
        actions: [
          // Tombol Settings
          IconButton(
            onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(),
              ),
            );
          },
          icon: const Icon(
            Icons.settings_rounded,
            color: Colors.black,
          ),
          tooltip: 'Settings',
        ),

        // Tombol Logout
        IconButton(
          onPressed: logout,
          icon: const Icon(
            Icons.logout_rounded,
            color: Colors.black,
          ),
          tooltip: 'Logout',
        ),
      ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildCard(
                        child: Column(
                          children: [
                            buildProfilePhoto(),
                            const SizedBox(height: 15),
                            Text(
                              nameController.text.isEmpty
                                  ? 'Complete your profile'
                                  : nameController.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: bumbleDark,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              currentUser?['email']?.toString() ?? '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: bumbleGrey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildSectionTitle(
                              'Basic Information',
                              'Tell others a little about yourself.',
                            ),
                            const SizedBox(height: 23),

                            buildTextField(
                              label: 'Full Name',
                              controller: nameController,
                              hint: 'Enter your full name',
                              icon: Icons.person_outline_rounded,
                            ),
                            const SizedBox(height: 19),

                            buildTextField(
                              label: 'Age',
                              controller: ageController,
                              hint: 'Enter your age',
                              icon: Icons.cake_outlined,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 19),

                            buildTextField(
                              label: 'Location',
                              controller: locationController,
                              hint: 'Example: Jakarta, Indonesia',
                              icon: Icons.location_on_outlined,
                            ),
                            const SizedBox(height: 19),

                            buildTextField(
                              label: 'About Me',
                              controller: bioController,
                              hint: 'Tell something about yourself...',
                              icon: Icons.edit_note_rounded,
                              maxLines: 4,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildSectionTitle(
                              'My Interests',
                              'Choose interests that describe you.',
                            ),
                            const SizedBox(height: 19),
                            buildInterests(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 57,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: bumbleYellow,
                            foregroundColor: bumbleDark,
                            disabledBackgroundColor: bumbleYellow.withValues(
                              alpha: 0.6,
                            ),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: isSaving
                              ? const SizedBox(
                                  width: 23,
                                  height: 23,
                                  child: CircularProgressIndicator(
                                    color: bumbleDark,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded),
                                    SizedBox(width: 9),
                                    Text(
                                      'Save Profile',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Center(
                        child: Text(
                          'Make your profile uniquely yours.',
                          style: TextStyle(fontSize: 12, color: bumbleGrey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
