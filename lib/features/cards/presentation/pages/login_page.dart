import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/google_signin_button.dart';

class LoginPage extends StatelessWidget {
  final AuthService authService = AuthService();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E1E2C), Color(0xFF2D2D44)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.16),
              Text(
                "Bill Trackr",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              AnimatedTextKit(
                animatedTexts: [
                  TypewriterAnimatedText("Spending Edge",textStyle: TextStyle(color: Colors.white,decoration: TextDecoration.none,fontSize: 26),
                      speed: const Duration(milliseconds: 200)),
                  TypewriterAnimatedText("Card Controls",textStyle: TextStyle(color: Colors.white,decoration: TextDecoration.none,fontSize: 26),
                      speed: const Duration(milliseconds: 180)),
                  TypewriterAnimatedText("Credit Insight",textStyle: TextStyle(color: Colors.white,decoration: TextDecoration.none,fontSize: 26),
                      speed: const Duration(milliseconds: 180)),
                ],
                repeatForever: true,
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              Center(child: Image.asset('assets/images/transparentIcon.png', height: MediaQuery.of(context).size.height * 0.32)),
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              Center(child: GoogleSignUpButton(onPressed: () async {
                await authService.signInWithGoogle();
              })),
            ],
          ),
        ),
      ),
    );
  }
}
