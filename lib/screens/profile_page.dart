import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../utils/session_manager.dart';
import '../screens/beer_wrapped_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String username = "";
  String favouriteBeer = "No data yet";
  List<Map<String, dynamic>> userBeers = [];
  String? userId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ✅ WRAPPED AVAILABILITY (TEST MODE = ALWAYS TRUE)
  bool _isWrappedAvailable() => true;

  // -----------------------------
  // LOAD PROFILE DATA
  // -----------------------------
  Future<void> _loadProfile() async {
    final session = await SessionManager.getUser();

    if (!mounted || session == null) return;

    userId = session['userId'] as String?;
    username = session['username'] ?? "";

    if (userId == null) return;

    await _loadFavouriteBeer(userId!);
    await _loadUserBeers(userId!);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  // -----------------------------
  // LOAD FAVOURITE BEER
  // -----------------------------
  Future<void> _loadFavouriteBeer(String uid) async {
    try {
      final logs = await SupabaseService.client
          .from('beer_logs')
          .select('beer_id')
          .eq('user_id', uid);

      if (logs.isEmpty) {
        favouriteBeer = "No drinks yet";
        return;
      }

      final Map<String, int> beerCount = {};

      for (final row in logs) {
        final String beerId = row['beer_id'];
        beerCount[beerId] = (beerCount[beerId] ?? 0) + 1;
      }

      final topBeerId = beerCount.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;

      final beer = await SupabaseService.client
          .from('beer_categories')
          .select('name')
          .eq('id', topBeerId)
          .single();

      favouriteBeer = beer['name'];
    } catch (e) {
      debugPrint("Favourite beer error: $e");
      favouriteBeer = "Error loading";
    }
  }

  // -----------------------------
  // LOAD USER BEERS
  // -----------------------------
  Future<void> _loadUserBeers(String uid) async {
    try {
      final data = await SupabaseService.client
          .from('beer_categories')
          .select()
          .eq('created_by', uid);

      userBeers = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("User beers error: $e");
    }
  }

  // -----------------------------
  // LOGOUT
  // -----------------------------
  Future<void> _logout() async {
    await SessionManager.clearUser();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/landing');
  }

  // -----------------------------
  // UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF122A80),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // -----------------------------
            // PROFILE HEADER
            // -----------------------------
            Row(
              children: [
                const SizedBox(width: 20),

                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE0E6F0),
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/images/default_pfp.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: "Lexend",
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Favourite this month: $favouriteBeer",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontFamily: "Lexend",
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 30),

            // -----------------------------
            // 🍺 BEER WRAPPED BUTTON
            // -----------------------------
            if (_isWrappedAvailable())
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BeerWrappedPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF7E416),
                    foregroundColor: const Color(0xFF122A80),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "🍺 View Beer Wrapped",
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: "Lexend",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 30),

            // -----------------------------
            // DISPLAY CASE TITLE
            // -----------------------------
            const Text(
              "Your Beer Display Case",
              style: TextStyle(
                color: Color(0xFFF7E416),
                fontSize: 22,
                fontFamily: "Lexend",
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // -----------------------------
            // DISPLAY CASE LIST
            // -----------------------------
            Expanded(
              child: userBeers.isEmpty
                  ? const Center(
                child: Text(
                  "No beers added yet.",
                  style: TextStyle(color: Colors.white),
                ),
              )
                  : ListView.builder(
                itemCount: userBeers.length,
                itemBuilder: (context, index) {
                  final beer = userBeers[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/beer_crate_2.png',
                          width: 55,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          beer['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Lexend',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // -----------------------------
            // LOGOUT BUTTON
            // -----------------------------
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 12),
                ),
                child: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
