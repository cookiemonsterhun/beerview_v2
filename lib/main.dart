import 'package:beer_view/screens/main_page.dart';
import 'package:beer_view/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/landing_page.dart';
import 'utils/scaler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jrzidfmnspoqttpqbjtb.supabase.co',   // ✅ YOUR REAL URL
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpyemlkZm1uc3BvcXR0cHFianRiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4NjQwMDEsImV4cCI6MjA3ODQ0MDAwMX0.w1TolF7b2Me7pxoRhug8j_CdigwffJnnpyLKOTLRzRo',              // ✅ YOUR REAL KEY
  );

  runApp(const BeerViewApp());
}

class BeerViewApp extends StatelessWidget {
  const BeerViewApp({super.key});

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder ensures we are inside the widget tree and MediaQuery exists
    return LayoutBuilder(
      builder: (context, constraints) {
        return Builder(
          builder: (context) {
            // initialize the scaler once here, using your base design resolution:
            Scale.init(context, 1080, 2400);
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              initialRoute: '/',
              routes: {
                '/': (context) => const MainPage(),
                '/landing': (context) => const LandingPage(),
              },
            );
          },
        );
      },
    );
  }
}