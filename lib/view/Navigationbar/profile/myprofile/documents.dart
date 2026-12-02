import 'package:flutter/material.dart';

class documents extends StatelessWidget {
  const documents({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.file_copy_rounded),
              title: Text(
                "Offer Letter",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(Icons.download),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.file_copy_rounded),
              title: Text(
                "Appointment Letter",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(Icons.download),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.file_copy_rounded),
              title: Text(
                "Bond Agreement",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(Icons.download),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.file_copy_rounded),
              title: Text(
                "Salary Slip",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Icon(Icons.download),
            ),
            Divider(),
          ],
        ),
      ),
    );
  }
}
