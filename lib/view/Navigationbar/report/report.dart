import 'package:flutter/material.dart';
import 'package:get/get.dart';

class report extends StatelessWidget {
  const report({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Attendance Report",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
              child: Icon(
                Icons.search,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              mycard(name: 'Tarikul Abir'),
              mycard(name: 'Tarikul Abir'),
              mycard(name: 'Tarikul Abir'),
              mycard(name: 'Tarikul Abir'),
              mycard(name: 'Tarikul Abir'),
              mycard(name: 'Tarikul Abir'),
            ],
          ),
        ),
      ),
    );
  }

  Widget mycard({required String name}) {
    return SizedBox(
      width: Get.width,
      height: 90,
      child: Card(
        color: Color.fromARGB(255, 217, 195, 220),
        child: ListTile(
          leading: CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text(
            name,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Row(
            children: [
              Text(
                "Entry: 11.20",
                style: TextStyle(
                  color: Colors.deepPurple,
                ),
              ),
              Spacer(),
              Text(
                "Exit: 11.40",
                style: TextStyle(color: Colors.deepPurple),
              )
            ],
          ),
          trailing: Text(
            "2h30m",
            style: TextStyle(color: Colors.black),
          ),
        ),
      ),
    );
  }
}
