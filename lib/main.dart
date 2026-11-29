
import 'package:flutter/material.dart';

import 'constants/app_colors.dart';
import 'screens/login/login_screen.dart';

const Color bumbleYellow = Color(0xFFFFC629);
const Color bumbleBackground = Color(0xFFFFFDF7);
const Color bumbleDark = Color(0xFF252525);
const Color bumbleGrey = Color(0xFF858585);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BumbleApp());
}

class BumbleApp extends StatelessWidget {
  const BumbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bumblee',

      theme: ThemeData(
        useMaterial3: true,
<<<<<<< HEAD
        scaffoldBackgroundColor: bumbleBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bumbleYellow,
          primary: bumbleYellow,
          onPrimary: Colors.black,
          surface: bumbleBackground,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: bumbleBackground,
          foregroundColor: bumbleDark,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE8E5DE)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE8E5DE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: bumbleYellow,
=======
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.background,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.dark,
          elevation: 0,
          centerTitle: false,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.dark,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.lightGrey,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.lightGrey,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
              width: 2,
            ),
          ),
        ),
<<<<<<< HEAD
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bumbleYellow,
            foregroundColor: Colors.black,
            elevation: 0,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
=======
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
      ),

      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
<<<<<<< HEAD
            final isWide = constraints.maxWidth > 600;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 35,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 460 : 420,
=======
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
<<<<<<< HEAD
                      Container(
                        width: 116,
                        height: 116,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1C9),
                          borderRadius: BorderRadius.circular(36),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: bumbleYellow,
                          size: 76,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'bumble',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          color: bumbleDark,
                        ),
                      ),
                      const SizedBox(height: 10),
=======
                      const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.primary,
                        size: 90,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'bumble',
                        style: TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),

                      const SizedBox(height: 12),

>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
                      const Text(
                        'Make the first move.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
<<<<<<< HEAD
                          color: bumbleGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: double.infinity,
=======
                          color: AppColors.grey,
                        ),
                      ),

                      const SizedBox(height: 45),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
<<<<<<< HEAD
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Get Started'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Meet someone who makes you smile.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: bumbleGrey,
                          fontSize: 13,
                        ),
                      ),
=======
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
>>>>>>> 1d108133861fdd6c6752b038ef66f0b6176781e0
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
