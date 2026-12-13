import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const KarachiHelpFinderScreen(),
    );
  }
}

// Model Class for Places
class Place {
  final String name;
  final String category;
  final LatLng location;

  Place({required this.name, required this.category, required this.location});
}

class KarachiHelpFinderScreen extends StatefulWidget {
  const KarachiHelpFinderScreen({super.key});

  @override
  State<KarachiHelpFinderScreen> createState() => _KarachiHelpFinderScreenState();
}

class _KarachiHelpFinderScreenState extends State<KarachiHelpFinderScreen> {
  String _selectedCategory = 'All';

  // Fixed Sample Coordinates in Karachi
  final List<Place> allPlaces = [
    // Hospitals
    Place(name: 'Aga Khan Hospital', category: 'Hospitals', location: const LatLng(24.8935, 67.0750)),
    Place(name: 'Jinnah Hospital', category: 'Hospitals', location: const LatLng(24.8551, 67.0443)),
    // Libraries
    Place(name: 'Liaquat National Library', category: 'Libraries', location: const LatLng(24.8838, 67.0650)),
    Place(name: 'KU Central Library', category: 'Libraries', location: const LatLng(24.9420, 67.1215)),
    // Public Services
    Place(name: 'Empress Market (Public)', category: 'Public Services', location: const LatLng(24.8627, 67.0298)),
    Place(name: 'Frere Hall', category: 'Public Services', location: const LatLng(24.8449, 67.0331)),
  ];

  // Get filtered places based on category
  List<Place> get _filteredPlaces {
    if (_selectedCategory == 'All') return allPlaces;
    return allPlaces.where((place) => place.category == _selectedCategory).toList();
  }

  // Get Map Markers based on filtered places
  Set<Marker> get _markers {
    return _filteredPlaces.map((place) {
      // Different colors for different categories
      double hue = BitmapDescriptor.hueRed; // Default (Hospitals)
      if (place.category == 'Libraries') hue = BitmapDescriptor.hueBlue;
      if (place.category == 'Public Services') hue = BitmapDescriptor.hueGreen;

      return Marker(
        markerId: MarkerId(place.name),
        position: place.location,
        infoWindow: InfoWindow(title: place.name, snippet: place.category),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karachi Help Finder', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // 1. MAP
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(24.8607, 67.0011), // Center of Karachi
              zoom: 11.5,
            ),
            markers: _markers,
            zoomControlsEnabled: true,
          ),

          // 2. CATEGORY FILTER CHIPS (Top Overlay)
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  _buildCategoryChip('All'),
                  _buildCategoryChip('Hospitals'),
                  _buildCategoryChip('Libraries'),
                  _buildCategoryChip('Public Services'),
                ],
              ),
            ),
          ),

          // 3. INFO CARD (Bottom Overlay)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _selectedCategory == 'Hospitals' ? Icons.local_hospital :
                          _selectedCategory == 'Libraries' ? Icons.menu_book :
                          _selectedCategory == 'Public Services' ? Icons.location_city : Icons.map,
                          color: Colors.teal,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _selectedCategory == 'All' ? 'Showing All Places' : 'Showing $_selectedCategory',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      'Total Locations Found: ${_filteredPlaces.length}',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Tap on the map markers to see the name.',
                      style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget for Filter Chips
  Widget _buildCategoryChip(String category) {
    bool isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(category),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedCategory = category;
            });
          }
        },
        selectedColor: Colors.teal,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}