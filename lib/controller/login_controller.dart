import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var error = ''.obs;

  var data = {}.obs;

  Future<void> login(String email, String password) async {
    isLoading(true);
    error('');
    data({});

    final box = GetStorage();
    final response = await http.post(
      Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/login'),
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (!jsonResponse['error']) {

        box.write('avatar_base64', jsonResponse['data']['avatar_base64']);
        box.write('avatar', jsonResponse['data']['avatar']);
        box.write('id', jsonResponse['data']['id']);
        box.write('name', jsonResponse['data']['name']);
        box.write('email', jsonResponse['data']['email']);
        box.write('api_token', jsonResponse['data']['api_token']);
        box.write('hr_code', jsonResponse['data']['hr_code']);
        box.write('designation', jsonResponse['data']['designation']);
        box.write('zone', jsonResponse['data']['zone']);
        box.write('phone', jsonResponse['data']['contact_no']);
        box.write('address', jsonResponse['data']['address']);
        data(jsonResponse['data']);
      } else {
        error(jsonResponse['message']);
      }
    } else {
      error('Failed to login');
    }

    isLoading(false);
  }
}