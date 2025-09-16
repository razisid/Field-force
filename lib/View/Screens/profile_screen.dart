import 'package:field_force/View/widgets/myTextFIeld.dart';
import 'package:field_force/controller/login_controller.dart';
import 'package:field_force/controller/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ProfileScreen extends StatefulWidget {


  const ProfileScreen({super.key});


  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController mailController = TextEditingController();
  TextEditingController designationController = TextEditingController();
  TextEditingController zoneController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  final box = GetStorage();
  final ProfileController profileController = Get.put(ProfileController());
  final LoginController loginController=Get.put(LoginController());

  @override
  void initState() {
    super.initState();
    nameController.text = box.read('name') ?? '';
    mailController.text = box.read('email') ?? '';
    designationController.text = box.read('designation') ?? '';

    phoneController.text = box.read('phone') ?? '';
    addressController.text = box.read('address') ?? '';
    cityController.text = box.read('zone') ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        // automaticallyImplyLeading: false,
        title: Text('Profile'),
      ),
      body: Obx(() {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 50,
                  backgroundImage: NetworkImage(box.read('avatar') ?? 'default_avatar_url'),
                ),
              ],
            ),
            SizedBox(height: Get.height * 0.02),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20),
              width: Get.width * 0.9,
              child: Column(
                children: [
                  MyTextField(controller: nameController, title: 'Name', prefix: Icons.person, isEdit: profileController.isEdit.value),
                  SizedBox(height: Get.height * 0.01),
                  MyTextField(controller: mailController, title: 'Email', prefix: Icons.email, isEdit: profileController.isEdit.value),
                  SizedBox(height: Get.height * 0.01),
                  MyTextField(controller: phoneController, title: 'Phone No', prefix: Icons.phone, isEdit: profileController.isEdit.value),
                  SizedBox(height: Get.height * 0.01),
                  MyTextField(controller: addressController, title: 'Address', prefix: Icons.location_history, isEdit: profileController.isEdit.value),
                  SizedBox(height: Get.height * 0.01),
                  MyTextField(controller: cityController, title: 'City', prefix: Icons.location_city, isEdit: profileController.isEdit.value),
                  SizedBox(height: Get.height * 0.01),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        width: Get.width * 0.35,
                        child: MaterialButton(
                          onPressed: () {

                            profileController.updateProfile(
                              nameController.text,
                              mailController.text,
                              phoneController.text,
                              addressController.text,
                              cityController.text,
                            );

                            profileController.isEdit.value = true;
                          },


                          color: Colors.blue.shade800,
                          child: Text('Save Changes', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      Container(
                        width: Get.width * 0.3,
                        child: MaterialButton(
                          onPressed: () {
                            profileController.isEdit.value = !profileController.isEdit.value;
                          },
                          color: Colors.blue.shade800,
                          child: Text(profileController.isEdit.value ? 'Edit field' : 'Cancel Edit', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: Get.height * 0.02),
            if (profileController.isLoading.value)
              CircularProgressIndicator(),
          ],
        );
      }),
    );
  }
}
