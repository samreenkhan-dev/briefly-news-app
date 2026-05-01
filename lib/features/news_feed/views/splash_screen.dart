import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:iconsax/iconsax.dart';
import '../../../main_wrapper.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _blurAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _blurAnimation = Tween<double>(begin: 10.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
    _navigateToNext();
  }

  _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 4)); // Thoda extra time for animations
    final session = Supabase.instance.client.auth.currentSession;

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 1000),
          pageBuilder: (_, __, ___) => session != null ? const MainWrapper() : const LoginScreen(),
          transitionsBuilder: (_, anim, __, child) {
            return FadeTransition(opacity: anim, child: child);
          },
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
    const Color primaryColor = Color(0xFF1A237E);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Moving Background Elements
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    top: -50 * _controller.value,
                    left: -50 * _controller.value,
                    child: _buildBlurCircle(primaryColor.withOpacity(0.05), 250),
                  ),
                  Positioned(
                    bottom: -30 * _controller.value,
                    right: -30 * _controller.value,
                    child: _buildBlurCircle(primaryColor.withOpacity(0.08), 300),
                  ),
                ],
              );
            },
          ),

          // 2. Main Content with Elastic Scaling
          ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated News Icon
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      )
                    ],
                  ),
                  child: const Icon(
                    Iconsax.flash_15, // Faster, "Breaking" news feel
                    color: Colors.white,
                    size: 50,
                  ),
                ),

                const SizedBox(height: 40),

                // 3. Modern Letter-Spaced Typography
                const Text(
                  "BRIEFLY",
                  style: TextStyle(
                    color: Color(0xFF101828),
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 10,
                  ),
                ),

                const SizedBox(height: 10),

                // 4. Animated Tagline
                _buildTypewriterEffect("ELEVATING NEWS EXPERIENCE"),
              ],
            ),
          ),

          // 5. Progress Indicator at Bottom
          Positioned(
            bottom: 80,
            child: Column(
              children: [
                const SizedBox(
                  width: 150,
                  child: LinearProgressIndicator(
                    backgroundColor: Color(0xFFF2F4F7),
                    color: primaryColor,
                    minHeight: 2,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "INITIALIZING SYSTEM",
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildTypewriterEffect(String text) {
    return TweenAnimationBuilder(
      duration: const Duration(seconds: 2),
      tween: IntTween(begin: 0, end: text.length),
      builder: (context, int value, child) {
        return Text(
          text.substring(0, value),
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        );
      },
    );
  }
}