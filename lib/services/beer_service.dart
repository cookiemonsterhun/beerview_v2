import '../services/supabase_service.dart';

class BeerService {
  static final _client = SupabaseService.client;

  // ✅ MAIN SOURCE OF TRUTH:
  // beer_categories (id, name)
  // beer_logs (id, user_id, beer_id, drink_date)

  // ✅ LOAD ALL BEERS + THIS MONTH COUNTS
  static Future<Map<String, int>> getUserBeers(String userId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      // 1️⃣ LOAD ALL AVAILABLE BEERS
      final beerRes = await _client
          .from('beer_categories')
          .select('id, name');

      final Map<String, int> beerCounts = {
        for (final row in beerRes) row['name']: 0,
      };

      // 2️⃣ LOAD THIS MONTH'S DRINK LOGS
      final logRes = await _client
          .from('beer_logs')
          .select('beer_id, beer_categories(name)')
          .eq('user_id', userId)
          .gte('drink_date', startOfMonth.toIso8601String());

      // 3️⃣ COUNT THEM
      for (final row in logRes) {
        final name = row['beer_categories']?['name'];
        if (name != null) {
          beerCounts[name] = (beerCounts[name] ?? 0) + 1;
        }
      }

      return beerCounts;
    } catch (e) {
      print("❌ FAILED TO LOAD USER BEERS: $e");
      return {};
    }
  }

  // ✅ LOAD DEFAULT BEERS
  static Future<List<String>> getDefaultBeers() async {
    final data = await _client
        .from('default_beers')
        .select('name');

    return (data as List)
        .map((e) => e['name'] as String)
        .toList();
  }

  // ✅ CREATE NEW BEER TYPE (GLOBAL)
  static Future<void> addBeerType(String userId, String beerName) async {
    await _client.from('beer_categories').insert({
      'name': beerName,
      'created_by': userId,
    });
  }


  static Future<void> addBeer(String userId, String beerName) async {
    // 1️⃣ FIND BEER ID
    final beerRes = await _client
        .from('beer_categories')
        .select('id')
        .eq('name', beerName)
        .single();

    final String beerId = beerRes['id'];

    // INSERT INTO beer_logs
    await _client.from('beer_logs').insert({
      'user_id': userId,
      'beer_id': beerId,
      'drink_date': DateTime.now().toIso8601String(),
    });
  }

  // ✅ DELETE LAST DRINK (OPTIONAL FUTURE FEATURE)
  static Future<void> removeBeer(String userId, String beerName) async {
    final beerRes = await _client
        .from('beer_categories')
        .select('id')
        .eq('name', beerName)
        .single();

    final String beerId = beerRes['id'];

    await _client
        .from('beer_logs')
        .delete()
        .eq('user_id', userId)
        .eq('beer_id', beerId)
        .order('drink_date', ascending: false)
        .limit(1);
  }
}
