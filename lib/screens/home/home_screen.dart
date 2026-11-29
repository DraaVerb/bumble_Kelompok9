
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../login/login_screen.dart';
import '../discovery/discovery_screen.dart';

const Color bumbleYellow = Color(0xFFFFC629);
const Color bumbleBackground = Color(0xFFFFFDF7);
const Color bumbleDark = Color(0xFF252525);
const Color bumbleGrey = Color(0xFF858585);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? currentUser;
  bool isLoading = true;
  String? profileImage;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    try {
      final user = await AuthService.getCurrentUser();
      final prefs = await SharedPreferences.getInstance();

      final email = user?['email'] ?? 'default';
      final savedData = prefs.getString('bumble_profile_$email');

      Map<String, dynamic> profileData = {};

      if (savedData != null) {
        profileData = Map<String, dynamic>.from(
          jsonDecode(savedData),
        );
      }

      if (!mounted) return;

      setState(() {
        currentUser = {
          ...?user,
          ...profileData,
        };

        profileImage = profileData['image']?.toString();
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  ImageProvider? get imageProvider {
    if (profileImage == null || profileImage!.isEmpty) return null;

    try {
      return MemoryImage(base64Decode(profileImage!));
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Future<void> openDiscovery() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DiscoveryScreen(),
      ),
    );

    await loadUser();
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: bumbleDark,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: bumbleGrey,
          ),
        ),
      ],
    );
  }

  Widget buildGreeting() {
    final name = currentUser?['name']?.toString() ?? 'User';

    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: Color(0xFFFFE7A3),
            shape: BoxShape.circle,
          ),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFFFF1C9),
            backgroundImage: imageProvider,
            child: imageProvider == null
                ? const Icon(
                    Icons.person_rounded,
                    color: bumbleYellow,
                    size: 32,
                  )
                : null,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $name 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: bumbleDark,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Ready to make a new connection?',
                style: TextStyle(
                  fontSize: 12,
                  color: bumbleGrey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFD65A),
            Color(0xFFFFC629),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -12,
            bottom: -25,
            child: Icon(
              Icons.favorite_rounded,
              size: 125,
              color: Color(0x30FFFFFF),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 27,
                  color: bumbleDark,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Make the first move.',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: bumbleDark,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Meet new people and create meaningful connections.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF51421D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDiscoveryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFF0EDE6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1C9),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.people_alt_rounded,
              size: 65,
              color: bumbleYellow,
            ),
          ),
          const SizedBox(height: 19),
          const Text(
            'Find your connection',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: bumbleDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover new people and see where a connection takes you.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: bumbleGrey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton(
              onPressed: openDiscovery,
              style: ElevatedButton.styleFrom(
                backgroundColor: bumbleYellow,
                foregroundColor: bumbleDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.explore_rounded),
                  SizedBox(width: 9),
                  Text(
                    'Explore Now',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(width: 7),
                  Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: bumbleBackground,
        body: Center(
          child: CircularProgressIndicator(
            color: bumbleYellow,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bumbleBackground,
      appBar: AppBar(
        backgroundColor: bumbleBackground,
        elevation: 0,
        title: const Text(
          'bumble',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            color: bumbleDark,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadUser,
            tooltip: 'Refresh Profile',
            icon: const Icon(
              Icons.refresh_rounded,
              color: bumbleDark,
            ),
          ),
          IconButton(
            onPressed: logout,
            tooltip: 'Logout',
            icon: const Icon(
              Icons.logout_rounded,
              color: bumbleDark,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 35),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildGreeting(),

                      const SizedBox(height: 28),

                      buildBanner(),

                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: buildSectionTitle(
                              'Discover People',
                              'Your next connection starts here.',
                            ),
                          ),
                          TextButton(
                            onPressed: openDiscovery,
                            style: TextButton.styleFrom(
                              foregroundColor: bumbleDark,
                            ),
                            child: const Text(
                              'See all',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      buildDiscoveryCard(),

                      const SizedBox(height: 20),

                      const Center(
                        child: Text(
                          'Good connections start with a hello.',
                          style: TextStyle(
                            color: bumbleGrey,
                            fontSize: 12,
                          ),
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
