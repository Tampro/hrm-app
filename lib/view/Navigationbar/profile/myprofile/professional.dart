import 'package:flutter/material.dart';

class professional extends StatelessWidget {
  const professional({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            ListTile(
              title: Text(
                "Employee ID",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "234512",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Designation",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "Software Engineer",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Company Email Address",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "abcde@gmail.com",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Employee Type",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "Permanent",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Office Time",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "9:00 am to 8.00 pm",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
          ],
        ),
      ),
    );
  }
}
