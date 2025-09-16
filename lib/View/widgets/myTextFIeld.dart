import 'package:flutter/material.dart';

class MyTextField extends StatefulWidget {
  final String title;
  final TextEditingController controller;
  final IconData prefix;
  final bool isEdit;
  final String? helper;

   MyTextField({super.key, required this.controller, required this.title, required this.prefix, required this.isEdit, this.helper});

  @override
  _MyTextFieldState createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
        ),
        SizedBox(height: 8),
        TextField(
          readOnly: widget.isEdit,
          controller: widget.controller,
          decoration: InputDecoration(
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue.shade800),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue.shade800),
            ),
            hintText: widget.helper,
            prefixIcon: Icon(widget.prefix, color: Colors.blue.shade800),
          ),
        ),
      ],
    );
  }
}
