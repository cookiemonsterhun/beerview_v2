import 'package:beer_view/screens/landing_page.dart';
import 'package:beer_view/utils/scaler.dart';
import 'package:beer_view/utils/session_manager.dart';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> registerUser() async {
    final client = SupabaseService.client;

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    try {
      // 1️⃣ Insert user into your 'users' table
      final insertedUsers = await client.from('users').insert({
        'username': username,
        'password_hash': password, // Hash in production
      }).select();

      if (insertedUsers.isEmpty) {
        throw Exception("Failed to create user in users table");
      }

      final user = insertedUsers[0];

      // 2️⃣ Seed default beers for this user
      await client.rpc('seed_user_beers', params: {
        'p_user': user['id'], // FK matches inserted user
      });

      // 3️⃣ Save session locally
      await SessionManager.saveUser(
        userId: user['id'].toString(),
        username: user['username'],
      );

      // 4️⃣ Navigate to landing page
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingPage()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration Successful")),
      );
    } catch (e) {
      debugPrint("Registration error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Registration failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122A80),
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    "Register",
                    style: TextStyle(
                      fontFamily: "SpicySale",
                      fontSize: Scale.sp(200),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: Scale.h(60)),
                  _inputField("Username", usernameController),
                  SizedBox(height: Scale.h(80)),
                  _inputField("Password", passwordController, obscure: true),
                  SizedBox(height: Scale.h(100)),
                  _yellowButton(
                    text: "Register",
                    onTap: registerUser,
                  ),
                  SizedBox(height: Scale.h(100)),
                ],
              ),
            ),
          ),
          Positioned(
            top: Scale.h(200),
            left: Scale.w(60),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: Scale.sp(80),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String title, TextEditingController c, {bool obscure = false}) {
    return SizedBox(
      width: Scale.w(650),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: Scale.w(5), bottom: Scale.h(8)),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: "Dynapuff",
                color: const Color(0xFFF7E416),
                fontSize: Scale.sp(60),
              ),
            ),
          ),
          TextField(
            controller: c,
            obscureText: obscure,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Dynapuff",
              color: Colors.black,
              fontSize: Scale.sp(40),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFFF79A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Scale.w(50)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _yellowButton({required String text, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: Scale.w(350),
        padding: EdgeInsets.symmetric(vertical: Scale.h(15)),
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
