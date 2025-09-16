import 'package:field_force/View/Screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeController extends GetxController {
  var isLoading = false.obs;
  var attendanceId = 0.obs;
  var errorMessage = ''.obs;

  Future<void> checkIn(String agnCode, String startCoordinates, String date, String startedAt) async {
    isLoading(true);
    errorMessage('');
    final box = GetStorage();

    final url = Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/checkin');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': '${box.read('api_token')}', // Replace with your actual bearer token
    };
    final body = jsonEncode({
      "agn_code": agnCode,
      "start_coordinates": startCoordinates,
      "date": date,
      "started_at": startedAt,
    });

    // Show circular progress dialog
    Get.dialog(
      Center(
        child: CircularProgressIndicator(),
      ),
      barrierDismissible: false, // Prevent closing the dialog while checking in
    );

    try {
      final response = await http.post(url, headers: headers, body: body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] == false) {
          // Save attendance_id
          attendanceId(data['data']['attendance_id']);
          box.write('attendance_id', data['data']['attendance_id']);
          print(data['data']['attendance_id']);

          // Close the circular progress dialog
          Get.back();

          // Show success dialog with icon
          Get.dialog(
            AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 24),
                  SizedBox(width: 8),
                  Text('Success'),
                ],
              ),
              content: Text('Checked in added successfully!'),
              actions: [
                TextButton(
                  onPressed: () {
                    Get.back(); // Close the dialog
                    Get.to(MapScreen(name: 'tracking')); // Navigate to MapScreen
                  },
                  child: Text('OK'),
                ),
              ],
            ),
          );
        } else {
          // Close the circular progress dialog
          Get.back();

          // Show failure dialog with icon
          Get.dialog(
            AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.error, color: Colors.red, size: 24),
                  SizedBox(width: 8),
                  Text('Error'),
                ],
              ),
              content: Text(data['message']),
              actions: [
                TextButton(
                  onPressed: () {
                    Get.back(); // Close the dialog
                  },
                  child: Text('OK'),
                ),
              ],
            ),
          );
          errorMessage(data['message']);
        }
      } else {
        // Close the circular progress dialog
        Get.back();

        // Show failure dialog with icon
        Get.dialog(
          AlertDialog(
            title: Row(
              children: [
                Icon(Icons.error, color: Colors.red, size: 24),
                SizedBox(width: 8),
                Text('Error'),
              ],
            ),
            content: Text('Failed to check in. Please try again.'),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back(); // Close the dialog
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
        errorMessage('Failed to check in. Please try again.');
      }
    } catch (e) {
      // Close the circular progress dialog
      Get.back();

      // Show failure dialog with icon
      Get.dialog(
        AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Error'),
            ],
          ),
          content: Text('An error occurred. Please try again.'),
          actions: [
            TextButton(
              onPressed: () {
                Get.back(); // Close the dialog
              },
              child: Text('OK'),
            ),
          ],
        ),
      );
      errorMessage('An error occurred. Please try again.');
    } finally {
      isLoading(false);
    }
  }
}
