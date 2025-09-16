import 'dart:convert';
import 'package:field_force/View/Screens/update_distributor.dart';
import 'package:field_force/controller/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final box = GetStorage();
  final HomeController controller = Get.put(HomeController());
  Location location = Location();
  LatLng? _currentLocation;
  List<Map<String, dynamic>> distributorList = [];
  final String bearerToken = 'YOUR_BEARER_TOKEN'; // Replace with your actual token
  bool isProfile = true; // Define the isProfile variable

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _fetchDistributors();
  }

  Future<void> _getCurrentLocation() async {
    bool _serviceEnabled;
    PermissionStatus _permissionGranted;
    LocationData _locationData;

    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        return;
      }
    }

    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    _locationData = await location.getLocation();
    setState(() {
      _currentLocation = LatLng(_locationData.latitude!, _locationData.longitude!);
    });
  }

  Future<void> _fetchDistributors() async {
    final response = await http.get(
      Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/getdistributors/${box.read('id')}'),
      headers: {
        'Authorization': 'Bearer $bearerToken',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['error'] == false) {
        setState(() {
          distributorList = List<Map<String, dynamic>>.from(data['data']);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String formattedDate = DateFormat('yMMMMd').format(now);
    final String formattedDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Profile section
              isProfile
                  ? InkWell(
                onTap: () {
                  setState(() {
                    isProfile = !isProfile;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  height: Get.height * 0.3,
                  width: Get.width,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade800,
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 50,
                              backgroundImage: NetworkImage(box.read('avatar'))
                          ),
                          SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                box.read('name'),
                                style: GoogleFonts.lato(
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 25,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Agent code:${box.read('id')}',
                                style: GoogleFonts.lato(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                formattedDate,
                                style: GoogleFonts.lato(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                              SizedBox(height: 20),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: Get.height * 0.05,
                                  width: Get.width * 0.4,
                                  color: Colors.white,
                                  child: MaterialButton(
                                    onPressed: () async {
                                      await _getCurrentLocation();
                                      if (_currentLocation != null) {
                                        String coordinates = '${_currentLocation!.latitude},${_currentLocation!.longitude}';
                                        controller.checkIn(
                                          box.read('id'), // Replace with dynamic value if needed
                                          coordinates,
                                          now.toIso8601String().split('T')[0],
                                          formattedDateTime,
                                        );
                                      }
                                    },
                                    child: Text(
                                      'Check in',
                                      style: GoogleFonts.lato(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.blue.shade800,
                                      ),
                                    )
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
                  : InkWell(
                onTap: () {
                  setState(() {
                    isProfile = !isProfile;
                  });
                },
                child: Container(
                  color: Colors.blue.shade800,
                  child: Column(
                    children: [
                      SizedBox(height: Get.height * 0.05),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 20,
                          backgroundImage: AssetImage('assets/user.jpg'),
                        ),
                        title: Text(
                          'Username',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        trailing: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: Get.height * 0.03,
                            width: Get.width * 0.2,
                            color: Colors.white,
                            child: MaterialButton(
                              onPressed: () async {
                                await _getCurrentLocation();
                                if (_currentLocation != null) {
                                  String coordinates = '${_currentLocation!.latitude},${_currentLocation!.longitude}';
                                  controller.checkIn(
                                    box.read('id'), // Replace with dynamic value if needed
                                    coordinates,
                                    now.toIso8601String().split('T')[0],
                                    formattedDateTime,
                                  );
                                }
                              },
                              child: Text(
                                'Check in',
                                style: GoogleFonts.lato(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.blue.shade800,
                                ),
                              )
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: Get.height * 0.02),
              Padding(
                padding: const EdgeInsets.only(top: 15.0, left: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Distributor List',
                      style: GoogleFonts.lato(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        color: Colors.blue.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: distributorList.length,
                itemBuilder: (context, index) {
                  final distributor = distributorList[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade800,
                        child: Text(
                          distributor['name'][0].toUpperCase(),
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        distributor['name'],
                        style: GoogleFonts.lato(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        '${distributor['address']}, ${distributor['contact_no_1']}',
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.blue.shade800,
                      ),
                      onTap: () {
                        Get.to(() => UpdateDistributorScreen(distributor: distributor))!.then((value) => _fetchDistributors());
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
