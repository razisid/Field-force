import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileController extends GetxController {
  var isLoading = false.obs;
  var isEdit = true.obs;
  final box = GetStorage();

  Future<void> updateProfile(String name, String email, String contactNo, String address, String city) async {
    isLoading(true);
    final url = 'https://alkhair.nashwagroup.com/api/v1/agent/agents/${box.read('id')}';
    final body = jsonEncode({
      "name": name,
      "email": email,
      "contact_no": contactNo,
      "address": address,
      "city": city
    });

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json',
          'Authorization': 'Bearer ${box.read('api_token')}',
          

        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] == false) {
          Get.snackbar('Success', data['message']);

        } else {
          Get.snackbar('Error', data['message']);

        }
      } else {
        Get.snackbar('Error', 'Failed to update profile');
        print(response.statusCode);
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred: $e');
    } finally {
      isLoading(false);
    }
  }
}
