import 'package:latlong2/latlong.dart';

class RouteResult {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final String startAddress;
  final String endAddress;

  RouteResult({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.startAddress,
    required this.endAddress,
  });
}

class HistoryItem {
  final String startAddress;
  final String endAddress;
  final String distance;
  final String duration;
  final String date;

  HistoryItem({
    required this.startAddress,
    required this.endAddress,
    required this.distance,
    required this.duration,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'startAddress': startAddress,
    'endAddress': endAddress,
    'distance': distance,
    'duration': duration,
    'date': date,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    startAddress: json['startAddress'],
    endAddress: json['endAddress'],
    distance: json['distance'],
    duration: json['duration'],
    date: json['date'],
  );
}