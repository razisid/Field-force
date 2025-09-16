import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Remarks extends StatefulWidget {
  const Remarks({super.key});

  @override
  State<Remarks> createState() => _RemarksState();
}

class _RemarksState extends State<Remarks> {
  DateTime selectedDate = DateTime.now();
  List remarksData = [];
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    fetchRemarks();
  }

  Future<void> fetchRemarks() async {
    String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    final response = await http.post(
      Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/daily-remarks-index'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${box.read('api_token')}',
      },
      body: jsonEncode({
        "date": formattedDate,
        "agn_code": "${box.read('id')}",
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        remarksData = data["activties"];
      });
    } else {
      print("Failed to fetch data");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      fetchRemarks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        title: Text(
          'Remarks',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                MaterialButton(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  onPressed: (){},color: Colors.blue.shade800,child: Container(width: Get.width*0.3,height: Get.height*0.05,child: Center(child: Text('Sync Data',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 16),)),),),
                MaterialButton(
                  onPressed: () => _selectDate(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  color: Colors.blue.shade800,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today, color: Colors.white, size: 18),
                      SizedBox(width: 10),
                      Text(
                        DateFormat('dd-MM-yyyy').format(selectedDate),
                        style: GoogleFonts.lato(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Remarks List
            Expanded(
              child: remarksData.isEmpty
                  ? Center(
                child: Text(
                  "No remarks available",
                  style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade600),
                ),
              )
                  : ListView.builder(
                itemCount: remarksData.length,
                itemBuilder: (context, index) {
                  var remark = remarksData[index];
                  return Card(
                    elevation: 4,
                    margin: EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            remark['shop_name'] ?? 'Unknown Shop',
                            style: GoogleFonts.lato(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Remarks: ${remark['remarks'] ?? 'No remarks'}",
                            style: GoogleFonts.lato(fontSize: 14, color: Colors.black87),
                          ),
                          SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "City: ${remark['distributor_city'] ?? 'Unknown'}",
                                style: GoogleFonts.lato(fontSize: 14, color: Colors.grey.shade700),
                              ),
                              Icon(Icons.location_on, color: Colors.red.shade600, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
