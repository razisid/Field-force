import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EditTaskScreen extends StatelessWidget {
  final Map<String, dynamic> task;

  const EditTaskScreen({required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        title: Text('Show Deatils'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTaskDetail(label: 'Shop Name', value: task['shopName']),
            _buildTaskDetail(label: 'Address', value: task['address']),
            _buildTaskDetail(label: 'Height', value: task['height'].toString()+' meter'),
            _buildTaskDetail(label: 'Width', value: task['width'].toString()+' meter'),
            _buildTaskDetail(label: 'Floor', value: task['floor']),
            SizedBox(height: 10.0),
            _buildTaskDetail(label: 'Distance', value: task['distance'].toStringAsFixed(2)+' KM'),
            SizedBox(height: 20.0),
            _buildPolylineScreenshotPreview(task['polylineScreenshot']),


          ],
        ),
      ),
    );
  }

  Widget _buildTaskDetail({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 10.0),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolylineScreenshotPreview(Uint8List? screenshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Polyline Screenshot:',
          style: TextStyle(fontSize: 16.0),
        ),
        SizedBox(height: 10.0),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
          ),
          child: screenshot != null
              ? Image.memory(screenshot)
              : Center(
            child: Text('No screenshot available'),
          ),
        ),
        SizedBox(height: Get.height*0.2,),
        // ClipRRect(
        //   borderRadius: BorderRadius.circular(10),
        //   child: Container(
        //       width: Get.width*0.9,
        //       height: Get.height*0.06,
        //       color: Colors.blue.shade800,
        //       child: MaterialButton(onPressed: (){
        //        Get.back();
        //       },child: Text('Back',style: GoogleFonts.lato(fontSize: 25,fontWeight: FontWeight.bold,fontStyle: FontStyle.italic,color: Colors.white) ,),)),
        // ),
      ],
    );
  }



}
