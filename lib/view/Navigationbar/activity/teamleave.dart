import 'package:flutter/material.dart';
import 'package:get/get.dart';

class teamleave extends StatelessWidget {
  const teamleave({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              mycard(),
              mycard(),
              mycard(),
              mycard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget mycard() {
    return SizedBox(
      width: Get.width,
      height: 90,
      child: Container(
        child: Card(
          color: Color.fromARGB(255, 217, 195, 220),
          child: Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 30),
                ),
                title: Text("Tarikul Abir"),
                subtitle: Text("Apr 15,2024 - Apr 15, 2024"),
                trailing: Container(
                  color: const Color.fromARGB(255, 105, 165, 107),
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Approved",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
