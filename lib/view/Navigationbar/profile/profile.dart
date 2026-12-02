import 'package:attendance/view/Navigationbar/profile/changepassword.dart';
import 'package:attendance/view/Navigationbar/profile/editprofile.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/myprofile.dart';
import 'package:attendance/features/auth/presentation/login_page.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/features/payroll/presentation/payslip_pages.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';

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
                title: TestId(TestIds.profileName, child: Obx(() => Text(
                  Get.find<SessionController>().displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ))),
                subtitle: TestId(TestIds.profileDesignation, child: Obx(() => Text(Get.find<SessionController>()
                        .employee
                        .value
                        ?.designation
                        ?.name ??
                    ''))),
                trailing: Padding(
                  padding: const EdgeInsets.fromLTRB(75, 0, 0, 0),
                  child: TestId(TestIds.profileLogout, child: TextButton(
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
                                    AppLocalizations.of(context).logoutConfirm,
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                SizedBox(
                                  height: 50,
                                  width: Get.width,
                                  child: TestId(TestIds.logoutConfirm, child: ElevatedButton(
                                    style: ButtonStyle(),
                                    onPressed: () async {
                                      await Get.find<SessionController>()
                                          .logout();
                                      Get.offAll(() => const LoginPage());
                                    },
                                    child: Text(
                                      "Logout",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.black,
                                      ),
                                    ),
                                  )),
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                SizedBox(
                                  height: 50,
                                  width: Get.width,
                                  child: TestId(TestIds.logoutCancel, child: ElevatedButton(
                                    style: ButtonStyle(),
                                    onPressed: () => Get.back(),
                                    child: Text(
                                      AppLocalizations.of(context).cancel,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  )),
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
                  )),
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
          TestId(TestIds.profileMyProfile,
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
          TestId(
            TestIds.profilePayslips,
            child: profilebutton(
              name: AppLocalizations.of(context).payslips,
              symble: Icons.receipt_long,
              myontap: () => Get.to(() => const PayslipListPage()),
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
