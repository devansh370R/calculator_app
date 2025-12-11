import 'dart:async';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // We need a TickerProvider for animations

  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animation Controller (e.g., for a smooth fade-in)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // Animation duration
    );

    // 2. Create an Opacity Animation
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // Start the fade-in animation
    _controller.forward();

    // 3. Navigation Timer (after 3 seconds)
    // Note: The timer runs concurrently with the animation
    Timer(const Duration(seconds: 3), () {
      // It's good practice to check if the widget is still mounted before navigating
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a Container with a BoxDecoration for a beautiful gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            // Use colors that match your app's theme
            colors: [
              Color(0xFF434343), // Darker shade at the top
              Color(0xFF000000), // Black at the bottom
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          // Use FadeTransition to apply the smooth opacity animation
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // 1. App Icon/Image
                Image.asset(
                  'assets/images/calculator_icon.png',
                  height: 150, // Set a specific size
                ),
                const SizedBox(height: 20),
                // 2. App Name/Title
                const Text(
                  'My Calculator',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 100),
                // 3. Optional: Circular Progress Indicator (for a modern loading feel)
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
