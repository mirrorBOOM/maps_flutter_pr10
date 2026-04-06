import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class MapService {

  static Future<String> getAddressFromCoords(LatLng point) async {
  try {
    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${point.latitude}&lon=${point.longitude}&zoom=18&addressdetails=1');
    
    final response = await http.get(url, headers: {
      'User-Agent': 'my_flutter_maps_app' 
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final address = data['address'];
      
      String street = address['road'] ?? address['suburb'] ?? 'Неизвестная улица';
      String houseNumber = address['house_number'] ?? '';
      String city = address['city'] ?? address['town'] ?? address['village'] ?? '';

      return "$street $houseNumber, $city".trim();
    }
  } catch (e) {
    print("Ошибка геокодирования Nominatim: $e");
  }
  return "Адрес не найден";
}

  static Future<RouteResult> getRoute(LatLng start, LatLng end) async {
    final url = Uri.parse(
        "https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson");

    final response = await http.get(url);
    if (response.statusCode != 200) throw Exception("Ошибка загрузки маршрута");

    final data = jsonDecode(response.body);
    final route = data["routes"][0];
    final geometry = route["geometry"];
    final List coordinates = geometry["coordinates"];

    List<LatLng> points = coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();
    

    String startAddr = await getAddressFromCoords(start);
    String endAddr = await getAddressFromCoords(end);

    return RouteResult(
      points: points,
      distanceMeters: route["distance"].toDouble(),
      durationSeconds: route["duration"].toDouble(),
      startAddress: startAddr,
      endAddress: endAddr,
    );
  }
}

class HistoryService {
  static const String _key = 'route_history';

  static Future<void> saveRoute(HistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_key) ?? [];
    history.insert(0, jsonEncode(item.toJson())); 
    await prefs.setStringList(_key, history);
  }

  static Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_key) ?? [];
    return history.map((item) => HistoryItem.fromJson(jsonDecode(item))).toList();
  }
}