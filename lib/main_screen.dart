import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'services.dart';
import 'models.dart';
import 'history_screen.dart';

class MainMapScreen extends StatefulWidget {
  @override
  _MainMapScreenState createState() => _MainMapScreenState();
}

class _MainMapScreenState extends State<MainMapScreen> {
  final MapController _mapController = MapController();
  LatLng? _pointA;
  LatLng? _pointB;
  List<LatLng> _routePoints = [];
  RouteResult? _lastResult;
  bool _isLoading = false;

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition();
    LatLng currentLatLng = LatLng(position.latitude, position.longitude);
    
    setState(() {
      _pointA = currentLatLng;
      _mapController.move(currentLatLng, 15);
    });
  }

  Future<void> _buildRoute() async {
    if (_pointA == null || _pointB == null) return;
    setState(() => _isLoading = true);

    try {
      final result = await MapService.getRoute(_pointA!, _pointB!);
      setState(() {
        _routePoints = result.points;
        _lastResult = result;
      });

      final bounds = LatLngBounds.fromPoints(_routePoints);
      _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: EdgeInsets.all(50)));

      await HistoryService.saveRoute(HistoryItem(
        startAddress: result.startAddress,
        endAddress: result.endAddress,
        distance: "${(result.distanceMeters / 1000).toStringAsFixed(2)} км",
        duration: "${(result.durationSeconds / 60).toStringAsFixed(0)} мин",
        date: DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now()),
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ошибка: Проверьте интернет")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _reset() {
    setState(() {
      _pointA = null;
      _pointB = null;
      _routePoints = [];
      _lastResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Навигатор"),
        actions: [
          IconButton(icon: Icon(Icons.history), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => HistoryScreen()))),
          IconButton(icon: Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(55.75, 37.61),
              initialZoom: 10,
              onTap: (tapPos, point) {
                setState(() {
                  if (_pointA == null) _pointA = point;
                  else if (_pointB == null) _pointB = point;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              PolylineLayer(polylines: [
                Polyline(points: _routePoints, strokeWidth: 5, color: Colors.blue),
              ]),
              MarkerLayer(markers: [
                if (_pointA != null) Marker(point: _pointA!, child: Icon(Icons.location_on, color: Colors.green, size: 40)),
                if (_pointB != null) Marker(point: _pointB!, child: Icon(Icons.location_on, color: Colors.red, size: 40)),
              ]),
            ],
          ),
          
    
          if (_lastResult != null) Positioned(
            bottom: 20, left: 20, right: 20,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Откуда: ${_lastResult!.startAddress}", maxLines: 1),
                    Text("Куда: ${_lastResult!.endAddress}", maxLines: 1),
                    Divider(),
                    Text("Расстояние: ${(_lastResult!.distanceMeters/1000).toStringAsFixed(2)} км | Время: ${(_lastResult!.durationSeconds/60).toStringAsFixed(0)} мин"),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(heroTag: "loc", child: Icon(Icons.my_location), onPressed: _getCurrentLocation),
          SizedBox(height: 10),
          FloatingActionButton(heroTag: "route", child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Icon(Icons.directions), onPressed: _buildRoute),
        ],
      ),
    );
  }
}