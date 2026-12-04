import 'package:flutter/material.dart';

import '../models/place.dart';
import '../services/place_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const double _headerHeight = 124;
  static const double _searchOverlap = 26;

  final PlaceService _service = PlaceService();
  late Future<List<Place>> _futurePlaces;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _futurePlaces = _service.getAllPlace();
  }

  void _reload() {
    setState(() {
      _futurePlaces = _service.getAllPlace();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildCategories(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'Popular Destinations',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          // Only the Popular Destinations area scrolls,
          // the header and categories stay fixed.
          Expanded(
            child: FutureBuilder<List<Place>>(
              future: _futurePlaces,
              builder: (context, snapshot) => _buildPlaces(snapshot),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ---------- Header ----------
  Widget _buildHeader() {
    final double topPadding = MediaQuery.of(context).padding.top;

    // The search box overlaps the bottom of the purple header, but stays
    // inside this SizedBox so the whole box can be tapped.
    return SizedBox(
      height: topPadding + _headerHeight + _searchOverlap,
      child: Stack(
        children: [
          Container(
            height: topPadding + _headerHeight,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topPadding + 16, 16, 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7C5CE0), Color(0xFF9B7BF0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi Guy!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Where are you going next?',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(10),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Search your destination',
                  hintStyle: TextStyle(fontSize: 12),
                  prefixIcon: Icon(Icons.search, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Categories ----------
  Widget _buildCategories() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Row(
        children: [
          _CategoryItem(
            label: 'Hotels',
            icon: Icons.apartment,
            bg: Color(0xFFFDE5D8),
            fg: Color(0xFFF08A5D),
          ),
          SizedBox(width: 12),
          _CategoryItem(
            label: 'Flights',
            icon: Icons.flight,
            bg: Color(0xFFFBDADA),
            fg: Color(0xFFE76F6F),
          ),
          SizedBox(width: 12),
          _CategoryItem(
            label: 'All',
            icon: Icons.near_me,
            bg: Color(0xFFD5F0EC),
            fg: Color(0xFF3DB9A5),
          ),
        ],
      ),
    );
  }

  // ---------- Places (data from API getAllPlace) ----------
  Widget _buildPlaces(AsyncSnapshot<List<Place>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
            const SizedBox(height: 8),
            const Text('Could not load destinations'),
            TextButton(onPressed: _reload, child: const Text('Retry')),
          ],
        ),
      );
    }

    final places = snapshot.data ?? [];
    if (places.isEmpty) {
      return const Center(child: Text('No destinations found'));
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: places.length,
      itemBuilder: (context, index) => _PlaceCard(place: places[index]),
    );
  }

  // ---------- Bottom navigation ----------
  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _navIndex,
      onDestinationSelected: (i) => setState(() => _navIndex = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'HOME'),
        NavigationDestination(icon: Icon(Icons.search), label: 'SEARCH'),
        NavigationDestination(icon: Icon(Icons.luggage), label: 'TRIPS'),
        NavigationDestination(icon: Icon(Icons.person), label: 'PROFILE'),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  const _CategoryItem({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Icon(icon, color: fg, size: 22)),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final Place place;

  const _PlaceCard({required this.place});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            place.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: Colors.grey.shade300,
              child: const Icon(Icons.image_not_supported),
            ),
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : Container(color: Colors.grey.shade200),
          ),
          // Dark fade at the bottom so the white text is readable.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
                stops: [0.5, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Icon(
              Icons.favorite,
              color: place.favorite ? Colors.red : Colors.white70,
              size: 22,
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        place.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
