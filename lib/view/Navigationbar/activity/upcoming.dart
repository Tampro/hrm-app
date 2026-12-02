import 'package:flutter/material.dart';
import 'package:get/get.dart';

class upcoming extends StatelessWidget {
  const upcoming({super.key});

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
      height: 170,
      child: Container(
        child: Card(
          color: Color.fromARGB(255, 217, 195, 220),
          child: Column(
            children: [
              ListTile(
                title: Text("Date"),
                subtitle: Text("Apr 15,2024 - Apr 15, 2024"),
                trailing: Text(
                  "Approved",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                child: Divider(
                  color: Colors.grey,
                ),
              ),
              ListTile(
                title: Text("Apply Days"),
                subtitle: Text("3 Days"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
