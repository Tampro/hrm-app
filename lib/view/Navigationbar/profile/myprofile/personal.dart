import 'package:flutter/material.dart';

class personal extends StatelessWidget {
  const personal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            ListTile(
              title: Text(
                "Full Name",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "Tarikul Abir",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Email Address",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "abcd@gmail.com",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Phone number",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "(+88)01234568",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            Divider(),
            ListTile(
              title: Text(
                "Address",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              subtitle: Text(
                "Dhaka Bangladesh",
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
