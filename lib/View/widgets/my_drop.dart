import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyDropdown extends StatefulWidget {
  final String title;
  final IconData prefix;
  final List<String> items;
  final ValueChanged<String> onChanged;
  final String selectedValue;

  const MyDropdown({
    super.key,
    required this.title,
    required this.prefix,
    required this.items,
    required this.onChanged,
    required this.selectedValue,
  });

  @override
  _MyDropdownState createState() => _MyDropdownState();
}

class _MyDropdownState extends State<MyDropdown> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width*0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
          ),
          SizedBox(height: 8),
          Container(
            height: Get.height*0.07,
            child: InputDecorator(
              decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue.shade800),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue.shade800),
                ),
                prefixIcon: Icon(widget.prefix, color: Colors.blue.shade800),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: widget.selectedValue,
                  isExpanded: true,
                  onChanged: (value) {
                    widget.onChanged(value!);
                  },
                  items: widget.items.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String get capitalizeFirst => this[0].toUpperCase() + substring(1);
}
