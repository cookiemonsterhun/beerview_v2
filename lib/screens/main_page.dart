import 'package:flutter/material.dart';
import '../services/beer_service.dart';
import '../utils/session_manager.dart';
import 'profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      BeerDashboard(key: UniqueKey()),
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122A80),
      body: _pages[_currentIndex],
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(50),
          topRight: Radius.circular(50),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: const Color(0xFF00173D),
          selectedItemColor: const Color(0xFFF7E416),
          unselectedItemColor: const Color(0xFFF7E416),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------
// BEER DASHBOARD
// ------------------------------
class BeerDashboard extends StatefulWidget {
  const BeerDashboard({super.key});

  @override
  State<BeerDashboard> createState() => _BeerDashboardState();
}

class _BeerDashboardState extends State<BeerDashboard> {
  final PageController _pageController = PageController();

  Map<String, int> userBeers = {};
  List<String> beerNames = [];
  String? userId;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final session = await SessionManager.getUser();
    if (!mounted) return;
    setState(() => userId = session?['userId']);

    if (userId != null) await _loadBeers();
  }

  Future<void> _loadBeers() async {
    if (userId == null) return;

    try {
      final beers = await BeerService.getUserBeers(userId!);
      if (!mounted) return;

      setState(() {
        userBeers = beers;
        beerNames = beers.keys.toList();
      });
    } catch (e) {
      debugPrint("ERROR LOADING BEERS: $e");
    }
  }

  Future<void> _addBeer(String beerName) async {
    if (userId == null) return;
    await BeerService.addBeer(userId!, beerName);
    await _loadBeers();
  }

  Future<void> _showAddBeerDialog() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF00173D),
          title: const Text(
            "Add Beer Type",
            style: TextStyle(
              color: Color(0xFFF7E416),
              fontFamily: 'Lexend',
            ),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "e.g. Mango IPA",
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                final name = controller.text.trim();

                if (name.isEmpty || userId == null) return;

                await BeerService.addBeerType(
                  userId!,
                  name,
                );

                await _loadBeers();

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }



  void _nextBeer() {
    if (_currentIndex < beerNames.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevBeer() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (userBeers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "No beers yet.\nTap 'add beer type' to begin.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Lexend',
                color: Colors.white,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _showAddBeerDialog,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFF7E416),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.black, size: 30),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "add beer type",
              style: TextStyle(
                fontFamily: 'Lexend',
                color: Color(0xFFF7E416),
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        // ------------------------
        // SLIDING BEER CARDS
        // ------------------------
        PageView.builder(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemCount: beerNames.length,
          itemBuilder: (context, index) {
            final beerName = beerNames[index];
            final count = userBeers[beerName]!;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ------------------------
                // TOP TEXT + ARROWS
                // ------------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _prevBeer,
                      icon: const Icon(Icons.arrow_left),
                      color: const Color(0xFFF7E416),
                      iconSize: 42,
                    ),
                    Column(
                      children: [
                        Text(
                          beerName,
                          style: const TextStyle(
                            fontFamily: 'Lexend',
                            color: Color(0xFFF7E416),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "$count x drank this month",
                          style: const TextStyle(
                            fontFamily: 'Lexend',
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: _nextBeer,
                      icon: const Icon(Icons.arrow_right),
                      color: const Color(0xFFF7E416),
                      iconSize: 42,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // ------------------------
                // BEER CRATE IMAGE
                // ------------------------
                Image.asset(
                  'assets/images/beer_crate.png',
                  width: 220,
                ),

                const SizedBox(height: 30),

                // ------------------------
                // PLUS BUTTON
                // ------------------------
                GestureDetector(
                  onTap: () => _addBeer(beerName),
                  child: Container(
                    width: 140,
                    height: 55,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF79916),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        // ------------------------
        // ADD BEER TYPE BUTTON
        // ------------------------
        Positioned(
          bottom: 100,
          right: 20,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showAddBeerDialog,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7E416),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.black, size: 30),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "add beer type",
                style: TextStyle(
                  fontFamily: 'Lexend',
                  color: Color(0xFFF7E416),
                  fontSize: 12,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
