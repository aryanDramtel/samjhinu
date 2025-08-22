import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Samjhinu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MapHomePage(title: 'Samjhinu — Map Picker'),
    );
  }
}

class MapHomePage extends StatefulWidget {
  const MapHomePage({super.key, required this.title});
  final String title;

  @override
  State<MapHomePage> createState() => _MapHomePageState();
}

class _MapHomePageState extends State<MapHomePage> {
  // Default view: somewhere safe & wide (near equator/prime meridian)
  static const LatLng _defaultCenter = LatLng(0, 0);
  static const double _defaultZoom = 2.5;

  final MapController _mapController = MapController();

  LatLng? _selectedPoint;
  List<Marker> _markers = const [];

  void _handleMapTap(TapPosition tapPosition, LatLng latLng) {
    setState(() {
      _selectedPoint = latLng;
      _markers = [
        Marker(
          point: latLng,
          width: 48,
          height: 48,
          child: const Icon(
            Icons.location_on,
            size: 48,
          ),
        ),
      ];
    });

    // Quick feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pinned: ${latLng.latitude.toStringAsFixed(6)}, '
          '${latLng.longitude.toStringAsFixed(6)}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearPin() {
    setState(() {
      _selectedPoint = null;
      _markers = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          if (_selectedPoint != null)
            IconButton(
              tooltip: 'Clear pin',
              onPressed: _clearPin,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
      body: Column(
        children: [
          // Map
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _defaultCenter,
                initialZoom: _defaultZoom,
                onTap: _handleMapTap, // <— tap to drop a marker
              ),
              children: [
                // OpenStreetMap tiles (free)
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      'com.samjhinu.app', // identify your app to OSM
                ),

                // Dropped pin(s)
                MarkerLayer(markers: _markers),

                // Simple OSM attribution (optional but nice)
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      '© OpenStreetMap contributors',
                      onTap: () => _showAttributionDialog(context),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom info panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Picked location',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_selectedPoint == null)
                  Text(
                    'Tap anywhere on the map to drop a pin.',
                    style: theme.textTheme.bodyMedium!
                        .copyWith(color: theme.hintColor),
                  )
                else
                  Row(
                    children: [
                      const Icon(Icons.place),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_selectedPoint!.latitude.toStringAsFixed(6)}, '
                          '${_selectedPoint!.longitude.toStringAsFixed(6)}',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () {
                          // Hook this up to your "Create Reminder" flow later.
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Coming soon'),
                              content: const Text(
                                  'We\'ll attach a reminder to this location next.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_alert),
                        label: const Text('Use this pin'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectedPoint == null ? null : _clearPin,
        icon: const Icon(Icons.layers_clear),
        label: const Text('Clear pin'),
      ),
    );
  }

  void _showAttributionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text('Map data & tiles'),
        content: Text('Map tiles © OpenStreetMap contributors.'),
      ),
    );
  }
}
