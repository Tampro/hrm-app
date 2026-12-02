import 'package:attendance/view/login&registration/login.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class passwordchanged extends StatelessWidget {
  const passwordchanged({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          //crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Image(
                image: AssetImage('assets/Group.png'),
                alignment: Alignment.center,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            ListTile(
              title: Text(
                "Password Changed",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                ),
              ),
              subtitle: Text(
                "Password changed succefully, you can login with your new password now,",
                textAlign: TextAlign.center,
                style: TextStyle(),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
                onPressed: () {
                  Get.offAll(login());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 217, 195, 220),
                  fixedSize: Size(Get.width, 60),
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  "Login",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ))
          ],
        ),
      ),
    );
  }
}
