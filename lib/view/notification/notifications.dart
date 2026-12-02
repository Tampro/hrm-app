import 'package:flutter/material.dart';
import 'package:get/get.dart';

class notifications extends StatelessWidget {
  const notifications({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Notification",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              mycard(
                title: "Check In",
                subtitle: "Checked in on time",
                time: "2min",
              ),
              mycard(
                title: "Password Changed",
                subtitle: "Password changed successful",
                time: "2min",
              ),
              mycard(
                title: "Break",
                subtitle: "Break Start",
                time: "2min",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget mycard(
      {required String title, required String subtitle, required String time}) {
    return SizedBox(
      width: Get.width,
      height: 90,
      child: Card(
        color: Color.fromARGB(255, 217, 195, 220),
        child: ListTile(
          leading: Icon(Icons.notifications),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Text(time),
        ),
      ),
    );
  }
}
