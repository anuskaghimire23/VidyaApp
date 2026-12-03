import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/widgets/profile_detail_card_widgets.dart';
import 'package:vidya_app/widgets/profile_detail_row_widgets.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // w1 Profile Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Color(0xFF35419B),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    children: [
                      // Back Button
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              Get.back();
                            },
                            child: Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),

                      Gap(10),

                      // Profile Image
                      CircleAvatar(
                        radius: 31,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: Color(0xFFE8E8E8),
                          child: Icon(
                            Icons.person,
                            size: 35,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      Gap(10),

                      // Student Name
                      Text(
                        "ANUSKA GHIMIRE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Gap(5),

                      // Registration Number
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Registration No: 12710",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Gap(5),
                          Icon(Icons.copy, color: Colors.white, size: 12),
                        ],
                      ),

                      Gap(5),

                      // Email
                      Text(
                        "anuskaghimire@example.com",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),

                      Gap(15),
                    ],
                  ),
                ),

                Gap(12),

                // w2 General Details
                ProfileDetailCard(
                  title: "General",
                  details: [
                    ProfileDetailRow(
                      title: "Date of Birth",
                      value: "2015-05-15",
                    ),
                    ProfileDetailRow(title: "Class", value: "VI"),
                    ProfileDetailRow(title: "Section", value: "D"),
                    ProfileDetailRow(title: "Roll No", value: "13"),
                    ProfileDetailRow(
                      title: "Phone Number",
                      value: "9851276405",
                    ),
                    ProfileDetailRow(title: "Transportation", value: "Bus"),
                    ProfileDetailRow(title: "Bus No", value: "13"),
                  ],
                ),

                Gap(10),

                // w3 Parent Details
                ProfileDetailCard(
                  title: "Parent Details",
                  details: [
                    ProfileDetailRow(title: "Name", value: "Mrs. XXXX XXXX"),
                    ProfileDetailRow(
                      title: "Phone Number",
                      value: "9851276405",
                    ),
                  ],
                ),

                Gap(25),

                // w5 Emergency Number
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(25),
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.notifications_active_outlined,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),

                      Gap(12),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Emergency Number",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Gap(3),

                          Text(
                            "98XXXXXXXX",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Gap(30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
