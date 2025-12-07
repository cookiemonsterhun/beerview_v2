import 'package:shared_preferences/shared_preferences.dart';
import '../services/supabase_service.dart';

class SessionManager {
  // ------------------------------
  // Save user session
  // ------------------------------
  static Future<void> saveUser({
    required String userId,
    required String username,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', userId);
    await prefs.setString('username', username);
  }

  // ------------------------------
  // Get current user session
  // ------------------------------
  static Future<Map<String, String>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    final username = prefs.getString('username');
    if (userId != null && username != null) {
      return {'userId': userId, 'username': username};
    }
    return null;
  }

  // ------------------------------
  // Clear user session (logout)
  // ------------------------------
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('username');
  }

  // ------------------------------
  // Get user beers (wraps Supabase)
  // ------------------------------
  static Future<Map<String, int>> getUserBeers({required String userId}) async {
    final client = SupabaseService.client;

    final data = await client
        .from('user_beers')
        .select()
        .eq('user_id', userId);

    // Convert list of rows into a Map<String, int>
    final List<dynamic> rows = data as List<dynamic>? ?? [];
    final Map<String, int> beers = {};
    for (var row in rows) {
      final name = row['beer_name'] as String;
      final count = row['count'] as int;
      beers[name] = count;
    }

    return beers;
  }
}
