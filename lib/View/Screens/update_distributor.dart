import 'dart:convert';
import 'dart:typed_data';

import 'package:field_force/View/widgets/myTextFIeld.dart';
import 'package:field_force/View/widgets/my_drop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class UpdateDistributorScreen extends StatefulWidget {
  final Map<String, dynamic> distributor;

  UpdateDistributorScreen({required this.distributor});

  @override
  State<UpdateDistributorScreen> createState() => _UpdateDistributorScreenState();
}

class _UpdateDistributorScreenState extends State<UpdateDistributorScreen> {
  String? selectedType;
  int? disType;
  final box = GetStorage();
  String? selectedPosession;
  int? pos;
  int? member;
  String? selectedCustomer;

  String sizeText = '';
  TextEditingController nameController = TextEditingController();
  final TextEditingController shopNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController cnicController = TextEditingController();
  final TextEditingController coordinateController = TextEditingController();
  final TextEditingController agentController = TextEditingController();
  final TextEditingController sizeController = TextEditingController();
  final TextEditingController coveredSaleController = TextEditingController();
  final TextEditingController uncoveredSaleController = TextEditingController();
  final TextEditingController totalSaleController = TextEditingController();
  final TextEditingController creditLimitSaleController = TextEditingController();
  final TextEditingController ourBrandsController = TextEditingController();
  final TextEditingController contact1Controller = TextEditingController();
  final TextEditingController contact2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController companiesController = TextEditingController();
  List<Uint8List> images = [];
  List<String> imageExtensions = [];

  @override
  void initState() {
    super.initState();
    selectedType = widget.distributor['distributor_type']?.toString() ?? '';
    nameController.text = widget.distributor['name']?.toString() ?? '';
    if (widget.distributor['distributor_type'] == 'Distributor') {
      disType = 0;
    } else if (widget.distributor['distributor_type'] == 'Dealer') {
      disType = 1;
    } else if (widget.distributor['distributor_type'] == 'Retailer') {
      disType = 2;
    }
    shopNameController.text = widget.distributor['shop_name']?.toString() ?? '';
    emailController.text = widget.distributor['email']?.toString() ?? '';
    cnicController.text = widget.distributor['cnic']?.toString() ?? '';
    addressController.text = widget.distributor['address']?.toString() ?? '';
    cityController.text = widget.distributor['city']?.toString() ?? '';
    coordinateController.text = widget.distributor['coordinates']?.toString() ?? '';
    agentController.text = box.read('id')?.toString() ?? '';

    if (widget.distributor['depth'] == null || widget.distributor['width'] == null) {
      sizeText = '0';
    } else {
      sizeText = '${widget.distributor['depth']},${widget.distributor['width']}';
    }
    sizeController.text = sizeText;

    pos = widget.distributor['owned'] is int ? widget.distributor['owned'] : null;

    if (pos == 1) {
      selectedPosession = "Owned";
    } else if (pos == 0) {
      selectedPosession = "Rented";
    } else {
      selectedPosession = "unknown";
    }
    coveredSaleController.text = widget.distributor['covered_sale']?.toString() ?? '';
    uncoveredSaleController.text = widget.distributor['uncovered_sale']?.toString() ?? '';
    totalSaleController.text = widget.distributor['total_sale']?.toString() ?? '';
    creditLimitSaleController.text = widget.distributor['credit_limit']?.toString() ?? '';
    companiesController.text = widget.distributor['companies_working_with']?.toString() ?? '';
    member = widget.distributor['working_with_us'] is int ? widget.distributor['working_with_us'] : null;

    if (member == 0) {
      selectedCustomer = 'No';
    } else if (member == 1) {
      selectedCustomer = 'Yes';
    }
    ourBrandsController.text = widget.distributor['our_brands']?.toString() ?? '';
    contact1Controller.text = widget.distributor['contact_no_1']?.toString() ?? '';
    contact2Controller.text = widget.distributor['contact_no_2']?.toString() ?? '';
  }

  Future<void> _pickImage(ImageSource source) async {
    if (images.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can only capture 3 images.')),
      );
      return;
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      final imageBytes = await pickedFile.readAsBytes();
      final extension = pickedFile.path.split('.').last; // Get file extension
      setState(() {
        images.add(Uint8List.fromList(imageBytes));
        imageExtensions.add(extension); // Store the extension
      });
    }
  }

  void _handleDropdownChange(String value) {
    setState(() {
      selectedType = value;
      switch (value) {
        case 'Distributor':
          disType = 0;
          break;
        case 'Dealer':
          disType = 1;
          break;
        case 'Retailer':
          disType = 2;
          break;
      }
    });
  }

  void _handlePosession(String value) {
    setState(() {
      selectedPosession = value;
      switch (value) {
        case 'Rented':
          pos = 0;
          break;
        case 'Owned':
          pos = 1;
          break;
      }
    });
  }

  void _handleCustomer(String value) {
    setState(() {
      selectedCustomer = value;
      switch (value) {
        case 'No':
          member = 0;
          break;
        case 'Yes':
          member = 1;
          break;
      }
    });
  }

  void _deleteImage(int index) {
    setState(() {
      images.removeAt(index);
      imageExtensions.removeAt(index); // Remove the corresponding extension
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        title: Text('Update Distributor Details'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              MyDropdown(
                title: 'Select Type',
                prefix: Icons.category,
                items: ['Distributor', 'Dealer', 'Retailer'],
                onChanged: _handleDropdownChange,
                selectedValue: selectedType!,
              ),
              const SizedBox(height: 10),
              MyTextField(
                helper: 'Write the name of distributor',
                controller: nameController,
                title: 'Name',
                prefix: Icons.person,
                isEdit: false,
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: shopNameController,
                title: 'Shop Name',
                prefix: Icons.business,
                isEdit: false,
                helper: 'Write the Shop name',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: emailController,
                title: 'Email',
                prefix: Icons.email,
                isEdit: false,
                helper: 'Write the Email',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: cnicController,
                title: 'CNIC',
                prefix: Icons.badge,
                isEdit: false,
                helper: 'Write the CNIC',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: addressController,
                title: 'Address',
                prefix: Icons.location_on,
                isEdit: false,
                helper: 'Write the Address',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: cityController,
                title: 'City',
                prefix: Icons.location_city,
                isEdit: false,
                helper: 'Write the City Name',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: coordinateController,
                title: 'Coordinates',
                prefix: Icons.map,
                isEdit: true,
                helper: '',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: agentController,
                title: 'Added by',
                prefix: Icons.support_agent,
                isEdit: true,
                helper: '',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: sizeController,
                title: 'Shop Size',
                prefix: Icons.straighten,
                isEdit: false,
                helper: 'Write the length and width',
              ),
              const SizedBox(height: 10),
              MyDropdown(
                title: 'Possession',
                prefix: Icons.local_police,
                items: ['Owned', 'Rented'],
                onChanged: _handlePosession,
                selectedValue: selectedPosession!,
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: coveredSaleController,
                title: 'Covered Sale',
                prefix: Icons.money,
                isEdit: false,
                helper: 'Write the Covered Sale',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: uncoveredSaleController,
                title: 'Un-Covered Sale',
                prefix: Icons.money,
                isEdit: false,
                helper: 'Write the Uncovered Sale',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: totalSaleController,
                title: 'Total Sale',
                prefix: Icons.money,
                isEdit: false,
                helper: 'Write the Total Sale',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: creditLimitSaleController,
                title: 'Credit Limit',
                prefix: Icons.credit_card,
                isEdit: false,
                helper: 'Write the Credit Limit',
              ),
              const SizedBox(height: 10),
              MyTextField(
                controller: companiesController,
                title: 'Companies working with us',
                prefix: Icons.branding_watermark_rounded,
                isEdit: false,
                helper: 'Write the companies working with us',
              ),
              const SizedBox(height: 10),
              MyDropdown(
                title: 'Working with us',
                prefix: CupertinoIcons.question_circle_fill,
                items: ['Yes', 'No'],
                onChanged: _handleCustomer,
                selectedValue: selectedCustomer!,
              ),
              const SizedBox(height: 10),
              MyTextField(
                helper: 'Write the name of Brands',
                controller: ourBrandsController,
                title: 'Our Brands',
                prefix: Icons.branding_watermark_sharp,
                isEdit: false,
              ),
              const SizedBox(height: 10),
              MyTextField(
                helper: '0300123456',
                controller: contact1Controller,
                title: 'Contact No 1',
                prefix: Icons.phone,
                isEdit: false,
              ),
              const SizedBox(height: 10),
              MyTextField(
                helper: '0300123456',
                controller: contact2Controller,
                title: 'Contact No 2',
                prefix: Icons.phone,
                isEdit: false,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      minimumSize: Size(Get.width * 0.8, Get.height * 0.05),
                    ),
                    onPressed: () => _pickImage(ImageSource.camera),
                    label: const Text(
                      'Capture image',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    icon: const Icon(
                      Icons.camera,
                      color: Colors.white,
                      size: 35,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (images.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Image.memory(
                          images[index],
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: 0,
                          right: 20,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white,
                            child: Center(
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                  size: 15,
                                ),
                                onPressed: () => _deleteImage(index),
                              ),
                            ),
                          ),
                        )
                      ],
                    );
                  },
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  minimumSize: Size(Get.width * 0.8, Get.height * 0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: () {
                _submitForm();
                },
                child: const Text(
                  'Submit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  // bool _areFieldsEmpty() {
  //   return shopNameController.text.isEmpty ||
  //       addressController.text.isEmpty ||
  //       emailController.text.isEmpty ||
  //       cnicController.text.isEmpty ||
  //       sizeController.text.isEmpty ||
  //       coveredSaleController.text.isEmpty ||
  //       uncoveredSaleController.text.isEmpty ||
  //       totalSaleController.text.isEmpty ||
  //       creditLimitSaleController.text.isEmpty ||
  //       ourBrandsController.text.isEmpty ||
  //       contact1Controller.text.isEmpty ||
  //       contact2Controller.text.isEmpty;
  // }
  Future<void> _submitForm() async {
    // if (_areFieldsEmpty()) {
    //   _showErrorDialog('Please fill all the fields.');
    //   return;
    // }

    final url = Uri.parse('https://alkhair.nashwagroup.com/api/v1/agent/UpdateDistributor');
    final request = http.MultipartRequest('POST', url);

    // Add headers
    request.headers['Authorization'] = 'Bearer YOUR_BEARER_TOKEN';

    // Add form fields
    request.fields['distributor_type'] = disType.toString();
    request.fields['name'] = nameController.text;
    request.fields['shop_name'] = shopNameController.text;
    request.fields['email'] = emailController.text;
    request.fields['cnic'] = cnicController.text;
    request.fields['address'] = addressController.text;
    request.fields['city'] = cityController.text; // Assuming city is the same as address
    request.fields['coordinates'] = coordinateController.text;
    request.fields['added_by'] = agentController.text;
    request.fields['shop_size'] = sizeController.text;
    request.fields['owned'] = pos.toString();
    request.fields['covered_sale'] = coveredSaleController.text;
    request.fields['uncovered_sale'] = uncoveredSaleController.text;
    request.fields['total_sale'] = totalSaleController.text;
    request.fields['credit_limit'] = creditLimitSaleController.text;
    request.fields['companies_working_with'] = companiesController.text;
    request.fields['working_with_us'] = member.toString();
    request.fields['our_brands'] = ourBrandsController.text;
    request.fields['contact_no_1'] = contact1Controller.text;
    request.fields['contact_no_2'] = contact2Controller.text;
    request.fields['password'] = '000000';
    request.fields['password_confirmation'] = '000000';
    request.fields['agent'] = box.read('id');
    request.fields['dist_code'] = widget.distributor['dst_code'];


    // Add images with dynamic content type
    for (int i = 0; i < images.length; i++) {
      final extension = imageExtensions[i];
      final contentType = lookupMimeType('file.$extension') ?? 'application/octet-stream';
      final multipartFile = http.MultipartFile.fromBytes(
        'images',
        images[i],
        filename: 'image$i.$extension',
        contentType: MediaType.parse(contentType),
      );
      request.files.add(multipartFile);
    }

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final data = jsonDecode(responseBody);
        if (data['error'] == false) {
          _showSuccessDialog('Distributor Added Successfully');
        } else {
          print(response.statusCode);
          _showErrorDialog('Error: Something went wrong please try again');
        }
      } else {
        _showErrorDialog('Failed to add distributor');
      }
    } catch (e) {
      _showErrorDialog('An error occurred');
    }

  }
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 24),
              SizedBox(width: 8),
              Text('Success'),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Error'),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
}