import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mochioboy/src/ui/widgets/soft_card';
import '../state/dashboard_controller.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  GoogleMapController? _map;
  double _zoom = 15;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(dashboardControllerProvider);
    final ctrl = ref.read(dashboardControllerProvider.notifier);
    final s = data.state;

    final lat = s?.gps.lat ?? 0;
    final lng = s?.gps.lng ?? 0;
    final pos = LatLng(lat, lng);

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('mochi'),
        position: pos,
        infoWindow: const InfoWindow(title: 'MOCHI'),
      ),
    };

    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: pos, zoom: _zoom),
              markers: markers,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              onMapCreated: (c) => _map = c,
            ),
          ),

          Positioned(
            left: 18,
            right: 18,
            top: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Where’s Mochi?",
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('Tracking active',
                              style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(width: 8),
                          const Text('•', style: TextStyle(color: Colors.grey)),
                          const SizedBox(width: 8),
                          Text('Real-time',
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      )
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: IconButton(
                    onPressed: () async {
                      await ctrl.refresh();
                      _animateTo(pos);
                    },
                    icon: const Icon(Icons.refresh_rounded, color: Colors.blue),
                  ),
                )
              ],
            ),
          ),

          Positioned(
            right: 16,
            top: 140,
            child: Column(
              children: [
                _RoundBtn(icon: Icons.add, onTap: () => _setZoom(_zoom + 1, pos)),
                const SizedBox(height: 10),
                _RoundBtn(icon: Icons.remove, onTap: () => _setZoom(_zoom - 1, pos)),
                const SizedBox(height: 14),
                _RoundBtn(
                  icon: Icons.navigation_rounded,
                  color: Colors.blue,
                  iconColor: Colors.white,
                  onTap: () => _animateTo(pos),
                ),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 154,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.blue.withOpacity(0.15),
                  child: const Icon(Icons.smart_toy_outlined,
                      color: Colors.blue, size: 28),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: const Text(
                    'MOCHI',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 18,
            right: 18,
            bottom: 20,
            child: SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('COORDINATES',
                      style: TextStyle(
                        letterSpacing: 4,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 10),
                  Text(
                    '${lat.toStringAsFixed(4)}° N, ${lng.toStringAsFixed(4)}° E',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _animateTo(LatLng pos) async {
    await _map?.animateCamera(CameraUpdate.newLatLngZoom(pos, _zoom));
  }

  void _setZoom(double z, LatLng pos) {
    final nz = z.clamp(3, 20);
    setState(() => _zoom = z);

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      _animateTo(pos);
    });
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  const _RoundBtn({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.iconColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: iconColor),
        ),
      ),
    );
  }
}