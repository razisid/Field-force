import 'package:field_force/View/Screens/login.dart';
import 'package:field_force/View/Screens/profile_screen.dart';
import 'package:field_force/View/widgets/myTextFIeld.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final TextEditingController currentPassword = TextEditingController();
  final TextEditingController newPassword = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  final box=GetStorage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        automaticallyImplyLeading: false,
        title: Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => ProfileScreen()));
                    },
                    child: Card(
                      elevation: 5.0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(CupertinoIcons.profile_circled,
                            color: Colors.blue.shade800, size: 35),
                        title: Text('Profile',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _showChangePasswordDialog();
                    },
                    child: Card(
                      elevation: 5.0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(Icons.lock,
                            color: Colors.blue.shade800, size: 35),
                        title: Text('Change Password',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // Add your logic here
                    },
                    child: Card(
                      elevation: 5.0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(Icons.privacy_tip,
                            color: Colors.blue.shade800, size: 35),
                        title: Text('Privacy Policy',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ),
                  Card(
                    elevation: 5.0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(CupertinoIcons.question_circle_fill,
                          color: Colors.blue.shade800, size: 35),
                      title: Text('About us',
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // Add your logic here
                    },
                    child: Card(
                      elevation: 5.0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(Icons.info,
                            color: Colors.blue.shade800, size: 35),
                        title: Text('FAQ',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ),
                  Card(
                    elevation: 5.0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5)),
                    child: ListTile(
                      leading: Icon(Icons.highlight_remove,
                          color: Colors.blue.shade800, size: 35),
                      title: Text('Delete Account',
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (context) => Login()));
                    },
                    child: Card(
                      elevation: 5.0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      child: ListTile(
                        leading: Icon(Icons.logout_sharp,
                            color: Colors.blue.shade800, size: 35),
                        title: Text('Log out',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Center(
            child: Text('Change Password',
                style: TextStyle(
                    color: Colors.blue.shade800, fontWeight: FontWeight.bold)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyTextField(
                controller: currentPassword,
                title: 'Current Password',
                prefix: Icons.lock,
                isEdit: false,
                helper: 'Enter Current Password',
              ),
              MyTextField(
                controller: newPassword,
                title: 'New Password',
                prefix: Icons.lock,
                isEdit: false,
                helper: 'Enter new Password',
              ),
              MyTextField(
                controller: confirmPassword,
                title: 'Confirm Password',
                prefix: Icons.lock,
                isEdit: false,
                helper: 'Enter the Password again ',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Add your password change logic here
                _changePassword();
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _changePassword() async {
    if (newPassword.text != confirmPassword.text) {
      // Show an error message if the passwords don't match
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Passwords do not match'),
        ),
      );
      return;
    }

    // Assuming you have a way to get the agent ID and Bearer token, replace 'agn1089' and 'your_bearer_token' with the actual values
    String agentId = box.read('id');
    String bearerToken = box.read('api_token');
    String currentPasswordValue = currentPassword.text;
    String newPasswordValue = newPassword.text;

    var url = Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/password/change');
    var response = await http.patch(
      url,
      body: jsonEncode({
        "agent": agentId,
        "current_password": currentPasswordValue,
        "password": newPasswordValue,
        "password_confirmation": newPasswordValue,
      }),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
    );

    if (response.statusCode == 200) {
      // Password changed successfully
      var jsonResponse = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(jsonResponse['message']),
        ),
      );
    } else {
      // Show an error message if the password change fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to change password'),
        ),
      );
    }
  }
}