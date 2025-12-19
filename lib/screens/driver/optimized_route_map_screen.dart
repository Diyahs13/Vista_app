import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/request_model.dart';
import '../../utils/colors.dart';

class OptimizedRouteMapScreen extends StatelessWidget {
  final List<RequestModel> optimizedRequests;

  const OptimizedRouteMapScreen({super.key, required this.optimizedRequests});

  @override
  Widget build(BuildContext context) {
    LatLng initialCenter = const LatLng(34.0522, -118.2437);
    if (optimizedRequests.isNotEmpty) {
      initialCenter = LatLng(optimizedRequests.first.latitude, optimizedRequests.first.longitude);
    }

    final routePoints = optimizedRequests.map((req) => LatLng(req.latitude, req.longitude)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Optimized Route'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: FlutterMap(
        options: MapOptions(initialCenter: initialCenter, initialZoom: 12.0),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.vista_app',
          ),
          if (routePoints.length > 1)
            PolylineLayer(
              polylines: [Polyline(points: routePoints, strokeWidth: 5.0, color: AppColors.primary)],
            ),
          MarkerLayer(
            markers: optimizedRequests.asMap().entries.map((entry) {
              int index = entry.key;
              RequestModel request = entry.value;
              return Marker(
                width: 120.0, height: 70.0,
                point: LatLng(request.latitude, request.longitude),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                      child: Text((index + 1).toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const Icon(Icons.location_pin, color: AppColors.primary, size: 35),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
