import 'package:field_force/View/Screens/attandence_report.dart';
import 'package:field_force/View/Screens/travel_report.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
class Report extends StatelessWidget {
  const Report({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,

        automaticallyImplyLeading: false,
        title: Text('Reports',),
      ),
    backgroundColor: Colors.white,
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(children: [

          SizedBox(height: Get.height*0.05,),
          InkWell(
            onTap: (){
              Get.to(AttendanceReport());

            },
            child: Container(
              height: Get.height*0.1,
              child: Card(
                elevation:5.0,
                shape:RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),

                child: Center(
                  child: ListTile(
                    leading: Icon(Icons.check_box,color: Colors.blue.shade800,size: 35,),
                    title: Text('Attendance Report',style: GoogleFonts.inter(fontWeight: FontWeight.bold,fontSize: 15),),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: Get.height*0.01,),
          InkWell(
            onTap: (){
Get.to(TravelReport());
            },
            child: Container(
              height: Get.height*0.1,
              child: Card(
                elevation:5.0,
                shape:RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),

                child: Center(
                  child: ListTile(
                    leading: Icon(Icons.mode_of_travel_rounded,color: Colors.blue.shade800,size: 35,),
                    title: Text('Travel Report',style: GoogleFonts.inter(fontWeight: FontWeight.bold,fontSize: 15),),
                  ),
                ),
              ),
            ),
          ),
        ],),
      ),
    );
  }
}
