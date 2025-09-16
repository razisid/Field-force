import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:field_force/View/Screens/task_complete.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // For date formatting

class MapScreen extends StatefulWidget {
  final String name;

  const MapScreen({super.key, required this.name});

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Location _location;
  late bool _serviceEnabled;
  late PermissionStatus _permissionGranted;
  LocationData? _currentLocation;
  List<LatLng> _polylinePoints = [];
  double _lastLongitude = 0.0;
  double _lastLatitude = 0.0;
  double _totalDistance = 0.0;
  double _minDistanceThreshold = 0.001; // Increased threshold for walking
  double _dynamicDistanceThreshold = 0.001; // Increased initial dynamic threshold
  final double _stationaryThreshold = 0.0015; // Slightly higher threshold for stationary state
  int _stationaryCounter = 0; // Counter to track stationary state
  final int _stationaryLimit = 5; // Increased number of intervals to consider as stationary
  final GlobalKey _mapKey = GlobalKey();
  DateTime? _lastUpdateTime;
  final Duration _minTimeInterval = const Duration(seconds: 10); // 10 seconds interval
  List<LatLng> _locationHistory = [];
  bool _isTracking = true;
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    _location = Location();
    print(widget.name);
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _location.requestService();
      if (!_serviceEnabled) {
        return;
      }
    }

    _permissionGranted = await _location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await _location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    _currentLocation = await _location.getLocation();
    _lastLatitude = _currentLocation!.latitude!;
    _lastLongitude = _currentLocation!.longitude!;
    _polylinePoints.add(LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!));
    _lastUpdateTime = DateTime.now();

    _location.changeSettings(
      accuracy: LocationAccuracy.high,
      interval: 0, // 0 seconds interval to get updates as frequently as possible
      distanceFilter: 0, // 0 meters to get updates as frequently as possible
    );

    _location.onLocationChanged.listen((LocationData currentLocation) {
      if (_isTracking && mounted) {
        DateTime currentTime = DateTime.now();
        double distance = _calculateDistance(
          _lastLatitude,
          _lastLongitude,
          currentLocation.latitude!,
          currentLocation.longitude!,
        );

        if (_lastUpdateTime != null && currentTime.difference(_lastUpdateTime!) >= _minTimeInterval) {
          setState(() {
            _locationHistory.add(LatLng(currentLocation.latitude!, currentLocation.longitude!));
            if (_locationHistory.length > 7) {
              _locationHistory.removeAt(0);
            }

            _currentLocation = _applyMedianFilter();
            double filteredDistance = _calculateDistance(
              _lastLatitude,
              _lastLongitude,
              _currentLocation!.latitude!,
              _currentLocation!.longitude!,
            );

            print('Current Location: ${currentLocation.latitude}, ${currentLocation.longitude}');
            print('Filtered Distance: $filteredDistance');

            if (filteredDistance > _dynamicDistanceThreshold) {
              _polylinePoints.add(LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!));
              _totalDistance += filteredDistance;
              _lastLatitude = _currentLocation!.latitude!;
              _lastLongitude = _currentLocation!.longitude!;
              _lastUpdateTime = currentTime;
              _stationaryCounter = 0; // Reset stationary counter
              _dynamicDistanceThreshold = _minDistanceThreshold; // Reset to initial threshold
            } else {
              _stationaryCounter++;
              if (_stationaryCounter >= _stationaryLimit) {
                _dynamicDistanceThreshold = _stationaryThreshold; // Increase threshold
              }
            }
          });
        }
      }
    });
  }

  LocationData _applyMedianFilter() {
    List<double> latitudes = _locationHistory.map((point) => point.latitude).toList();
    List<double> longitudes = _locationHistory.map((point) => point.longitude).toList();

    latitudes.sort();
    longitudes.sort();

    double medianLatitude = latitudes[latitudes.length ~/ 2];
    double medianLongitude = longitudes[longitudes.length ~/ 2];

    return LocationData.fromMap({
      'latitude': medianLatitude,
      'longitude': medianLongitude,
      'accuracy': _currentLocation!.accuracy,
      'altitude': _currentLocation!.altitude,
      'speed': _currentLocation!.speed,
      'speed_accuracy': _currentLocation!.speedAccuracy,
      'heading': _currentLocation!.heading,
      'time': _currentLocation!.time,
    });
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  Future<void> _takeScreenshot() async {
    RenderRepaintBoundary boundary = _mapKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    ui.Image image = await boundary.toImage();
    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    Uint8List pngBytes = byteData!.buffer.asUint8List();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SingleChildScrollView(
            child: Column(
              children: [
                Image.memory(pngBytes),
                const SizedBox(height: 10),
                Text('Total Distance Travelled: ${_totalDistance.toStringAsFixed(2)} km'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Send'),
              onPressed: () async {
                Navigator.pop(context);
                bool success = await _sendDataToApi();
                if (success) {
                  _showSuccessDialog();
                } else {
                  _showFailureDialog();

                }
              },
            ),
            TextButton(
              child: const Text('Dismiss'),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _sendDataToApi() async {
    final uri = Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/checkout');

    final headers = {
      'Authorization': 'Bearer ${box.read('api_token')}',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      'agn_code': '${box.read('id')}',
      'trip_id': '${box.read('attendance_id')}',
      'distance': '$_totalDistance',
      'ended_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      '_method':'PATCH',
      'end_coordinates': _polylinePoints.map((point) => '${point.latitude},${point.longitude}').join(','),

    });

    try {
      final response = await http.post(uri, headers: headers, body: body);
      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.statusCode);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Success'),
          content: const Text('Data sent successfully!'),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  void _showFailureDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Failure'),
          content: const Text('Failed to send data. Please try again.'),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  void _finishTracking() async {
    setState(() {
      _isTracking = false;
    });
    await _takeScreenshot();
  }

  Future<bool> _onWillPop() async {
    return (await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Exit'),
        content: const Text('Please check out first before exiting.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _finishTracking();
              Navigator.of(context).pop(true);
            },
            child: const Text('Check Out'),
          ),
        ],
      ),
    )) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Map Live Tracking'),
          backgroundColor: Colors.blue.shade800,
        ),
        body: _currentLocation == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Expanded(
              child: RepaintBoundary(
                key: _mapKey,
                child: FlutterMap(
                  options: MapOptions(
                    center: LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!),
                    zoom: 15.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.app',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: _polylinePoints,
                          strokeWidth: 4.0,
                          color: Colors.blue,
                          strokeCap: StrokeCap.round,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _polylinePoints.first, // Start point
                          builder: (ctx) => Container(
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.green,
                              size: 40.0,
                            ),
                          ),
                        ),
                        Marker(
                          point: _polylinePoints.last, // End point
                          builder: (ctx) => Container(
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(
                    'Total Distance Travelled: ${_totalDistance.toStringAsFixed(2)} km',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.06,
                        width: MediaQuery.of(context).size.width * 0.8,
                        color: Colors.blue.shade800,
                        child: MaterialButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CompleteTask(
                                  taskName: 'Shop Details',
                                  latitude: _currentLocation!.latitude!,
                                  longitude: _currentLocation!.longitude!,
                                ),
                              ),
                            );
                          },
                          child: const Text('Add Shop', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.06,
                        width: MediaQuery.of(context).size.width * 0.8,
                        color: Colors.blue.shade800,
                        child: MaterialButton(
                          onPressed: _finishTracking,
                          child: const Text('Check Out', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}