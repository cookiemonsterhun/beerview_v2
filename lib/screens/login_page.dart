import 'package:beer_view/screens/main_page.dart';
import 'package:beer_view/utils/scaler.dart';
import 'package:beer_view/utils/session_manager.dart';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> loginUser() async {
    final client = SupabaseService.client;

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    final result = await client
        .from('users')
        .select()
        .eq('username', username)
        .eq('password_hash', password)
        .maybeSingle();

    if (result != null) {
  await SessionManager.saveUser(
    userId: result['id'].toString(),
    username: result['username'],
  );

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const MainPage()),
  );

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Login Successful")),
  );
}

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122A80),

      // ⭐ STACK FOR BACK BUTTON + CONTENT
      body: Stack(
        children: [
          // MAIN PAGE CONTENT
          Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    "Login",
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
                    text: "Login",
                    onTap: loginUser,
                  ),

                  SizedBox(height: Scale.h(100)),
                ],
              ),
            ),
          ),

          // 🔙 BACK BUTTON (TOP LEFT)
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
                Navigator.pop(context); // go back to landing page
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------
  // INPUT FIELD WITH TITLE ABOVE
  // ------------------------------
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
              textAlign: TextAlign.right,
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
