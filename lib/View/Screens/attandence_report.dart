import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AttendanceReport extends StatefulWidget {
  const AttendanceReport({super.key});

  @override
  State<AttendanceReport> createState() => _AttendanceReportState();
}

class _AttendanceReportState extends State<AttendanceReport> {
  late Future<Map<String, dynamic>> attendanceData;
  final box = GetStorage();
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    attendanceData = fetchAttendanceData(selectedDate);
  }

  Future<Map<String, dynamic>> fetchAttendanceData(DateTime date) async {
    final String month = date.month.toString();
    final String year = date.year.toString();

    final response = await http.post(
      Uri.parse('http://alkhair.nashwagroup.com/api/v1/agent/attendance/monthly'),
      headers: {
        'Authorization': 'Bearer ${box.read('id')}',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'agn_code': box.read('id'),
        'month': int.parse(month),
        'year': int.parse(year),
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load attendance data');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        attendanceData = fetchAttendanceData(selectedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Report'),
        backgroundColor: Colors.blue.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
            tooltip: 'Select Date',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: attendanceData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final attendance = snapshot.data!['attendance'];
            final int daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
            final DateTime now = DateTime.now();

            return ListView.builder(
              itemCount: daysInMonth,
              itemBuilder: (context, index) {
                final day = index + 1;
                final DateTime date = DateTime(selectedDate.year, selectedDate.month, day);
                final String dayOfWeek = DateFormat('EEEE').format(date);

                // Skip Sundays and days beyond the current date
                if (dayOfWeek == 'Sunday' || (selectedDate.year == now.year && selectedDate.month == now.month && day > now.day)) {
                  return const SizedBox.shrink();
                }

                final status = attendance[day.toString()] ? 'Present' : 'Absent';
                return ListTile(
                  title: Text('Day $day ($dayOfWeek): $status'),
                  tileColor: status == 'Present' ? Colors.green.shade100 : Colors.red.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: status == 'Present' ? Colors.green : Colors.red,
                    child: Text(
                      day.toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  trailing: status == 'Present'
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.cancel, color: Colors.red),
                );
              },
            );
          }
        },
      ),
    );
  }
}