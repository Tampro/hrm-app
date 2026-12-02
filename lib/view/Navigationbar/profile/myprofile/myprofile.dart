import 'package:attendance/view/Navigationbar/profile/myprofile/documents.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/personal.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/professional.dart';
import 'package:flutter/material.dart';

class myprofile extends StatelessWidget {
  const myprofile({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "My Profile",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            TabBar(
              padding: EdgeInsets.all(10),
              labelColor: Colors.black,
              tabs: [
                Tab(
                  text: "Personal",
                ),
                Tab(
                  text: "Professional",
                ),
                Tab(
                  text: "Documents",
                )
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  personal(),
                  professional(),
                  documents(),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
