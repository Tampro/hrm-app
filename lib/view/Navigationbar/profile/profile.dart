import 'package:attendance/view/Navigationbar/profile/changepassword.dart';
import 'package:attendance/view/Navigationbar/profile/editprofile.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/myprofile.dart';
import 'package:attendance/view/login&registration/login.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';

class profile extends StatelessWidget {
  const profile({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 90,
            child: Container(
              color: const Color.fromARGB(255, 243, 240, 240),
              child: ListTile(
                leading: CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person, size: 30)),
                title: Text(
                  "Tarikul Abir",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text("Software Engineer"),
                trailing: Padding(
                  padding: const EdgeInsets.fromLTRB(75, 0, 0, 0),
                  child: TextButton(
                    autofocus: false,
                    style: ButtonStyle(),
                    onPressed: () {
                      Get.bottomSheet(
                        Material(
                          borderRadius: BorderRadius.circular(25),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              children: [
                                Container(
                                  margin: EdgeInsets.only(top: 5),
                                  height: 3,
                                  width: Get.width / 5,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                ),
                                ListTile(
                                  title: Text(
                                    "Logout",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(""),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                SizedBox(
                                  height: 50,
                                  width: Get.width,
                                  child: ElevatedButton(
                                    style: ButtonStyle(),
                                    onPressed: () {
                                      Get.offAll(login());
                                    },
                                    child: Text(
                                      "Logout",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                SizedBox(
                                  height: 50,
                                  width: Get.width,
                                  child: ElevatedButton(
                                    style: ButtonStyle(),
                                    onPressed: () {},
                                    child: Text(
                                      "Cancel",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      "Logout",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: const Color.fromARGB(255, 171, 6, 6),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          //
          SizedBox(
            height: 10,
          ),
          Container(
            child: profilebutton(
              name: "Edit Profile",
              symble: CupertinoIcons.person,
              myontap: () {
                //Get.toNamed(RoutesName.usersmyorder);
                Get.to(editprofile());
              },
            ),
          ),
          SizedBox(
            height: 10,
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            child: profilebutton(
              name: "My Profile",
              symble: CupertinoIcons.person,
              myontap: () {
                //Get.toNamed(RoutesName.usersmyorder);
                Get.to(myprofile());
              },
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            child: profilebutton(
              name: "Change Password",
              symble: CupertinoIcons.person,
              myontap: () {
                //Get.toNamed(RoutesName.usersmyorder);
                Get.to(changepassword());
              },
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            child: profilebutton(
              name: "My Profile",
              symble: CupertinoIcons.person,
              myontap: () {
                //Get.toNamed(RoutesName.usersmyorder);
                Get.to(myprofile());
              },
            ),
          ),
          SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }

  Widget profilebutton(
      {required String name,
      required IconData symble,
      required VoidCallback myontap}) {
    return InkWell(
      onTap: myontap,
      child: Container(
        decoration: const BoxDecoration(boxShadow: []),
        child: ListTile(
          title: Text(
            name.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          //subtitle: Text("data"),
          leading: Icon(
            symble,
            color: Colors.deepPurple,
          ),
          trailing: const FaIcon(
            FontAwesomeIcons.angleRight,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
