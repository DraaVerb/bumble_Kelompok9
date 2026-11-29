
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../widgets/custom_bottom_navbar.dart';

import 'home_screen.dart';
import '../discovery/discovery_screen.dart';
import '../likes/likes_screen.dart';
import '../chat/chat_screen.dart';
import '../profile/profile_screen.dart';

const Color bumbleYellow = Color(0xFFFFC629);
const Color bumbleBackground = Color(0xFFFFFDF7);
const Color bumbleDark = Color(0xFF252525);

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  late final List<Widget> pages = [
    const HomeScreen(),
    const DiscoveryScreen(),
    const LikesScreen(),
    const ChatScreen(),
    const ProfileScreen(),
  ];

  void changePage(int index) {
    if (index < 0 || index >= pages.length) return;

    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
<<<<<<< HEAD
      backgroundColor: bumbleBackground,

      // Konten halaman
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      // Navigasi selalu berada di bawah
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: bumbleDark,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
        ),
        elevation: 12,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Likes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
=======
      backgroundColor: AppColors.background,

      // Menampilkan halaman sesuai menu yang dipilih.
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),

      // Navigasi utama lima menu.
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: selectedIndex,
        onTap: changePage,
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
      ),
    );
  }
}
