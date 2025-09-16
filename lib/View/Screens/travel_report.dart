import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

class TravelReport extends StatefulWidget {
  const TravelReport({super.key});

  @override
  State<TravelReport> createState() => _TravelReportState();
}

class _TravelReportState extends State<TravelReport> {
  List<Map<String, dynamic>> trips = [];
  bool isLoading = true;
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    fetchTrips();
  }

  Future<void> fetchTrips() async {
    final response = await http.get(
      Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/trips?agn_code=${box.read('id')}'),
      headers: {
        'Authorization': 'Bearer ${box.read('api_token')}',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        trips = List<Map<String, dynamic>>.from(data['data']);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      throw Exception('Failed to load trips');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Report'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : trips.isEmpty
          ? const Center(
        child: Text(
          "No Trips Available",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      )
          : Column(
        children: [
          // List of Trip Details
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Trip ID
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade800,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "Trip ID: ${trip['trip_id']}",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Distance
                        Row(
                          children: [
                            Icon(Icons.route, color: Colors.blue.shade800, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              'Distance: ${trip['distance']} km',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Started & Ended Time
                        Row(
                          children: [
                            const Icon(Icons.play_circle_fill, color: Colors.green),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Started: ${trip['started_at']}',
                                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.stop_circle, color: Colors.red),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Ended: ${trip['ended_at']}',
                                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Graph Heading
          if (trips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Trip Distance Overview",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
                ),
              ),
            ),
          const SizedBox(height: 10),

          // Minimal Bar Graph Below the Tiles
          if (trips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    barGroups: trips.asMap().entries.map((entry) {
                      int index = entry.key;
                      var trip = entry.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: double.parse(trip['distance'].toString()), // Distance as Y value
                            color: Colors.blue.shade800,
                            width: 16,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      );
                    }).toList(),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            return Text(
                              '${value.toInt()} km',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            return Text(
                              trips[value.toInt()]['trip_id'].toString(),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            );
                          },
                        ),
                      ),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
