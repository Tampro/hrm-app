import 'package:attendance/view/Navigationbar/profile/myprofile/documents.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/personal.dart';
import 'package:attendance/view/Navigationbar/profile/myprofile/professional.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

class myprofile extends StatelessWidget {
  const myprofile({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "My Profile",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            TabBar(
              padding: EdgeInsets.all(10),
              labelColor: Colors.black,
              tabs: [
                TestId(TestIds.myProfilePersonal, child: Tab(
                  text: AppLocalizations.of(context).personal,
                )),
                TestId(TestIds.myProfileProfessional, child: Tab(
                  text: AppLocalizations.of(context).professional,
                )),
                TestId(TestIds.myProfileDocuments, child: Tab(
                  text: AppLocalizations.of(context).documents,
                )),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  personal(),
                  professional(),
                  documents(),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
