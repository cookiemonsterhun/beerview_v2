import 'dart:math';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class BeerWrappedPage extends StatefulWidget {
  const BeerWrappedPage({super.key});

  @override
  State<BeerWrappedPage> createState() => _BeerWrappedPageState();
}

class _BeerWrappedPageState extends State<BeerWrappedPage> {
  final PageController _controller = PageController();
  int _index = 0;

  // ✅ LIVE DATA
  List<Map<String, dynamic>> top5 = [];
  String bestDay = '';
  int bestDayAmount = 0;
  String favBeer = '';
  int favCount = 0;
  List<String> newBeers = [];
  double totalLiters = 0.0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // ✅ LOAD WRAPPED STATS (NO ml COLUMN USED)
  // --------------------------------------------------
  Future<void> _loadStats() async {
    final client = SupabaseService.client;

    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      // ----------------------------
      // 1️⃣ Top 5 Beers
      // ----------------------------
      final top5Res = await client
          .from('beer_logs')
          .select('beer_id, beer_categories(name)')
          .gte('drink_date', startOfMonth.toIso8601String());

      Map<String, int> beerCounts = {};
      for (final row in top5Res) {
        final name = row['beer_categories']?['name'];
        if (name != null) {
          beerCounts[name] = (beerCounts[name] ?? 0) + 1;
        }
      }

      final sorted = beerCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      top5 = sorted
          .take(5)
          .map((e) => {'name': e.key, 'count': e.value})
          .toList();

      // ----------------------------
      // 2️⃣ Best Drinking Day
      // ----------------------------
      final bestDayRes = await client
          .from('beer_logs')
          .select('drink_date')
          .gte('drink_date', startOfMonth.toIso8601String());

      Map<String, int> dayCounts = {};
      for (final row in bestDayRes) {
        final String date = row['drink_date'].toString();
        dayCounts[date] = (dayCounts[date] ?? 0) + 1;
      }

      if (dayCounts.isNotEmpty) {
        final bestEntry =
        dayCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
        bestDay = bestEntry.key;
        bestDayAmount = bestEntry.value;
      }

      // ----------------------------
      // 3️⃣ Favourite Beer
      // ----------------------------
      if (beerCounts.isNotEmpty) {
        final favEntry = beerCounts.entries
            .reduce((a, b) => a.value > b.value ? a : b);
        favBeer = favEntry.key;
        favCount = favEntry.value;
      }

      // ----------------------------
      // 4️⃣ New Beers This Month
      // ----------------------------
      final newBeersRes = await client
          .from('beer_categories')
          .select('name')
          .gte('created_at', startOfMonth.toIso8601String());

      newBeers = (newBeersRes as List)
          .map((e) => e['name'] as String)
          .toList();

      // ----------------------------
      // 5️⃣ Total Liters (COUNT × 0.5L)
      // ----------------------------
      final totalRes = await client
          .from('beer_logs')
          .select('id')
          .gte('drink_date', startOfMonth.toIso8601String());

      final int totalBeers = (totalRes as List).length;
      totalLiters = totalBeers * 0.5;

      setState(() => loading = false);
    } catch (e) {
      debugPrint('❌ ERROR LOADING BEER STATS: $e');
    }
  }

  // --------------------------------------------------
  // NAVIGATION
  // --------------------------------------------------
  void _next() {
    if (_index < 4) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutExpo,
      );
    }
  }

  void _prev() {
    if (_index > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutExpo,
      );
    }
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF122A80), Color(0xFF00173D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _pageTop5(),
                  _pageBestDay(),
                  _pageFavourite(),
                  _pageNewBeers(),
                  _pageTotal(),
                ],
              ),

              Positioned(
                bottom: 30,
                left: 20,
                child: IconButton(
                  onPressed: _prev,
                  icon: const Icon(Icons.arrow_back_ios),
                  color: Colors.white,
                ),
              ),

              Positioned(
                bottom: 30,
                right: 20,
                child: IconButton(
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward_ios),
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PAGES
  // --------------------------------------------------
  Widget _pageTop5() => _animatedPage(
    title: "Your Top 5 Beers 🍺",
    child: Column(
      children: top5
          .map(
            (b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: _countUpText(
            "${b['name']} — ${b['count']}x",
            b['count'],
            22,
          ),
        ),
      )
          .toList(),
    ),
  );

  Widget _pageBestDay() => _animatedPage(
    title: "Your Wildest Day 📅",
    child: Column(
      children: [
        _glowText(bestDay, 36),
        const SizedBox(height: 12),
        _countUpText(
          "You drank $bestDayAmount beers 🍻",
          bestDayAmount,
          18,
        ),
      ],
    ),
  );

  Widget _pageFavourite() => _animatedPage(
    title: "Your Favourite Beer ❤️",
    child: Column(
      children: [
        _glowText(favBeer, 40),
        const SizedBox(height: 12),
        _countUpText(
          "$favCount times this month",
          favCount,
          18,
        ),
      ],
    ),
  );

  Widget _pageNewBeers() => _animatedPage(
    title: "New Beers Discovered 🆕",
    child: Column(
      children: newBeers
          .map(
            (b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _slideFadeText("• $b"),
        ),
      )
          .toList(),
    ),
  );

  Widget _pageTotal() => Stack(
    children: [
      _animatedPage(
        title: "Total Beer Power 🍺",
        child: Column(
          children: [
            _countUpText(
              "${totalLiters.toStringAsFixed(1)} Liters",
              totalLiters.round(),
              44,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF7E416),
                foregroundColor: const Color(0xFF122A80),
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 14),
              ),
              child: const Text("Close"),
            ),
          ],
        ),
      ),

      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            painter: _ConfettiPainter(),
          ),
        ),
      ),
    ],
  );

  // --------------------------------------------------
  // ANIMATIONS
  // --------------------------------------------------
  Widget _animatedPage({
    required String title,
    required Widget child,
  }) =>
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.elasticOut,
        builder: (context, value, _) => Transform.translate(
          offset: Offset(0, 80 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.scale(
                      scale: value,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFF7E416),
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _countUpText(String label, int target, double size) =>
      TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: target),
        duration: const Duration(milliseconds: 1400),
        builder: (context, value, _) => Text(
          label.replaceAll(target.toString(), value.toString()),
          style: TextStyle(color: Colors.white, fontSize: size),
        ),
      );

  Widget _slideFadeText(String text) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 800),
    builder: (context, v, _) => Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 30 * (1 - v)),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 22),
        ),
      ),
    ),
  );

  Widget _glowText(String text, double size) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      shadows: const [
        Shadow(color: Colors.yellow, blurRadius: 20),
      ],
    ),
  );
}

// --------------------------------------------------
// CONFETTI
// --------------------------------------------------
class _ConfettiPainter extends CustomPainter {
  final Random _rnd = Random();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (int i = 0; i < 120; i++) {
      paint.color =
      Colors.primaries[_rnd.nextInt(Colors.primaries.length)];
      final x = _rnd.nextDouble() * size.width;
      final y = _rnd.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
