import 'dart:math';

import 'package:action_slider/action_slider.dart';
import 'package:attendance/view/Navigationbar/leaveapplication/leaveapplication.dart';
import 'package:attendance/view/notification/notifications.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class home extends StatelessWidget {
  const home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: ListTile(
          leading: CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: TestId(TestIds.homeUserName,
              child: Obx(() => Text(Get.find<SessionController>().displayName))),
          subtitle: TestId(TestIds.homeUserSubtitle, child: Obx(() {
            final session = Get.find<SessionController>();
            final e = session.employee.value;
            return Text(e?.designation?.name ??
                e?.email ??
                session.user.value?.username ??
                '');
          })),
          trailing: InkWell(
            onTap: () {
              Get.to(notifications());
            },
            child: Icon(Icons.notifications),
          ),
        ),
      ),
      body: Container(
        padding: EdgeInsets.all(18),
        child: GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          children: [
            //Check in
            Container(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_circle_up_outlined,
                        ),
                        Text(
                          "Check In",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      "12.20 am",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    //Slide Button
                    ActionSlider.standard(
                      height: 40,
                      width: Get.width,
                      child: Text("Check In"),
                      action: (controller) async {},
                    )
                  ],
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Color.fromARGB(255, 217, 195, 220),
              ),
            ),
            //Check Out
            Container(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_circle_up_outlined,
                        ),
                        Text(
                          "Check Out",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      "12.20 am",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    //Slide Button
                    ActionSlider.standard(
                      height: 40,
                      width: Get.width,
                      child: Text("Check Out"),
                      action: (controller) async {},
                    )
                  ],
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Color.fromARGB(255, 217, 195, 220),
              ),
            ),
            //Break Time
            Container(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.coffee,
                        ),
                        Text(
                          "Break Time",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      "Total: 32 min",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    //Slide Button
                    ActionSlider.dual(
                      backgroundBorderRadius: BorderRadius.circular(20.0),
                      foregroundBorderRadius: BorderRadius.circular(20.0),
                      width: Get.width,
                      height: 40,
                      startChild: Text("Start"),
                      endChild: Text("End"),
                      icon: Padding(
                        padding: const EdgeInsets.only(right: 2.0),
                        child: Transform.rotate(
                          angle: 0.5 * pi,
                          child:
                              const Icon(Icons.unfold_more_rounded, size: 28.0),
                        ),
                      ),
                      startAction: (controller) async {
                        controller.loading(); //starts loading animation
                        await Future.delayed(const Duration(seconds: 3));
                        controller.success(); //starts success animation
                        await Future.delayed(const Duration(seconds: 1));
                        controller.reset(); //resets the slider
                      },
                      endAction: (controller) async {
                        controller.loading(); //starts loading animation
                        await Future.delayed(const Duration(seconds: 3));
                        controller.success(); //starts success animation
                        await Future.delayed(const Duration(seconds: 1));
                        controller.reset(); //resets the slider
                      },
                    )
                  ],
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Color.fromARGB(255, 217, 195, 220),
              ),
            ),
            //Total Attendance
            card(
              title: "Total Days",
              icon: Icons.calendar_month,
              time: "28 Working Days",
            ),
            //Total number of leave
            card(
              title: "Total Leave",
              icon: Icons.time_to_leave,
              time: "10 Days",
            ),
            //Remain Leave
            card(
              title: "Leave Balance",
              icon: Icons.balance,
              time: "6 Days",
            ),
            card(
              title: "Leave Balance",
              icon: Icons.balance,
              time: "6 Days",
            ),
            card(
              title: "Leave Balance",
              icon: Icons.balance,
              time: "6 Days",
            ),
            SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(leaveapplication());
        },
        backgroundColor: Color.fromARGB(255, 146, 122, 149),
        label: Text(
          "Apply Leave",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget card({
    required String title,
    required dynamic icon,
    required dynamic time,
  }) {
    return Container(
      width: Get.width,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
            Text(
              "$time",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Color.fromARGB(255, 217, 195, 220),
      ),
    );
  }
}
