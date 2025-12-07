import 'package:beer_view/utils/scaler.dart';
import 'package:flutter/material.dart';

import 'login_page.dart';
import 'register_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122A80),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Text(
              "Beerview",
              style: TextStyle(
                fontFamily: "SpicySale",
                fontSize: Scale.sp(120),
                color: Colors.white,
              ),
            ),

            SizedBox(height: Scale.h(80)),

            _yellowButton(
              text: "Login",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const LoginPage()),
                );
              },
            ),

            SizedBox(height: Scale.h(50)),

            _yellowButton(
              text: "Register",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const RegisterPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _yellowButton({required String text, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: Scale.w(600),
        padding: EdgeInsets.symmetric(vertical: Scale.h(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFF7E416),
          borderRadius: BorderRadius.circular(Scale.w(50)),
          boxShadow: [
            BoxShadow(
              color: Colors.black,
              spreadRadius: Scale.w(4),
              blurRadius: Scale.w(8),
              offset: Offset(0, Scale.h(4)),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: "Dynapuff",
              fontSize: Scale.sp(65),
              color: const Color(0xFF122A80),
            ),
          ),
        ),
      ),
    );
  }
}
