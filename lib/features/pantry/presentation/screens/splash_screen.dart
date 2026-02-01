// screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:cook_smart/features/pantry/presentation/screens/user_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    // Navigate after animation
    Future.delayed(const Duration(seconds: 3), () {
      _checkUserAndNavigate();
    });
  }

  Future<void> _checkUserAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final hasUser = prefs.getBool('hasUser') ?? false;
    final userId = prefs.getInt('userId');
    final username = prefs.getString('username');

    if (hasUser && userId != null && username != null) {
      // User exists, navigate to pantry
      // Note: You'll need to modify PantryScreen to accept these parameters
      Navigator.pushReplacementNamed(context, '/pantry', arguments: {
        'userId': userId,
        'username': username,
      });
    } else {
      // No user, go to form
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const UserFormScreen(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Food animation (you can use Lottie or Flare animation)
              Lottie.asset(
                'lib/assets/animations/Chef.json',
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.width * 0.8,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              const Text(
                'CookSmart',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color.fromRGBO(21, 16, 65, 1),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Smart Cooking Companion',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              // Loading indicator
              SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color.fromRGBO(21, 16, 65, 1).withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}