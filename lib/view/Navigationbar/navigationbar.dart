import 'package:attendance/view/Navigationbar/activity/activity.dart';
import 'package:attendance/view/Navigationbar/home/home.dart';
import 'package:attendance/view/Navigationbar/profile/profile.dart';
import 'package:attendance/view/Navigationbar/report/report.dart';
import 'package:flutter/material.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class navigationbar extends StatelessWidget {
  const navigationbar({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: TabBarView(
          children: [
            home(),
            report(),
            activity(),
            profile(),
          ],
        ),
        bottomNavigationBar: Container(
          height: 80,
          width: MediaQuery.of(context).size.width,
          child: TabBar(
            indicatorWeight: .1,
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            unselectedLabelStyle:
                TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            unselectedLabelColor: Colors.black,
            labelColor: Color.fromARGB(255, 217, 195, 220),
            tabs: [
              TestId(TestIds.navHome, child: Tab(text: "Home", icon: Icon(Icons.home))),
              TestId(TestIds.navReport, child: Tab(
                text: "Report",
                icon: Icon(Icons.padding_outlined),
              )),
              TestId(TestIds.navActivity, child: Tab(
                text: "Activity",
                icon: Icon(Icons.work),
              )),
              TestId(TestIds.navProfile, child: Tab(
                text: "Profile",
                icon: Icon(Icons.person),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
