import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:field_force/View/Screens/homepage.dart';
import 'package:field_force/View/Screens/setting.dart';
import 'package:field_force/View/Screens/reports.dart';
import 'package:field_force/View/Screens/task.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class BottomBar extends StatefulWidget {



  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {

  static List Screens=[
   HomePage(),
    Remarks(),

    Report(),
   SettingScreen(),

  ];
  int _page = 0;
  GlobalKey<CurvedNavigationBarState> _bottomNavigationKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Confirm Exit'),
            content: Text('Do you really want to exit?'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Yes'),
              ),
            ],
          ),
        ) ?? false;
      },
      child: Scaffold(
        bottomNavigationBar: CurvedNavigationBar(
          backgroundColor: Colors.white,
          key: _bottomNavigationKey,
          items: [
            CurvedNavigationBarItem(
              child: Icon(Icons.home,color:Colors.blue.shade800,),
              label: 'Home',
            ),
            CurvedNavigationBarItem(
              child: Icon(Icons.task,color:Colors.blue.shade800,),
              label: 'Remarks',
            ),

            CurvedNavigationBarItem(
              child: Icon(Icons.receipt,color: Colors.blue.shade800,),
              label: 'Reports',
            ),

            CurvedNavigationBarItem(
              child: Icon(Icons.settings,color: Colors.blue.shade800,),
              label: 'Settings',
            ),

          ],
          onTap: (index) {
            setState(() {
              _page = index;
            });
          },
        ),
        body:Screens[_page],
      ),
    );
  }
}
