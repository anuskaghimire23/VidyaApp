import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';

class ApplyLeaveView extends GetView<LeaveRequestController> {
  const ApplyLeaveView({super.key});

  @override
  Widget build(BuildContext context) {
    var key = GlobalKey<FormState>();

    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),

      appBar: AppBar(
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: Text("Apply Leave Request"),
        centerTitle: true,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(
              children: [
                Gap(20),

                // w1 Subject
                TextFormField(
                  controller: controller.subject,
                  decoration: InputDecoration(
                    hintText: "Subject",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Subject Required" : null,
                ),

                Gap(15),

                // w2 Reason
                TextFormField(
                  controller: controller.reason,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Reason....",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.all(20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Reason Required" : null,
                ),

                Gap(20),

                // w3 Dates
                Row(
                  children: [
                    Expanded(
                      child: Obx(() {
                        return InkWell(
                          onTap: () async {
                            DateTime? date = await showDatePicker(
                              context: context,
                              initialDate: controller.fromDate.value,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2030),
                            );

                            if (date != null) {
                              controller.updateFromDate(date);

                              if (controller.toDate.value.isBefore(date)) {
                                controller.updateToDate(
                                  date.add(Duration(days: 1)),
                                );
                              }
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Center(
                              child: Text(
                                controller.formatDate(
                                  controller.fromDate.value,
                                ),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

                    Gap(10),

                    Text("to"),

                    Gap(10),

                    Expanded(
                      child: Obx(() {
                        return InkWell(
                          onTap: () async {
                            DateTime? date = await showDatePicker(
                              context: context,
                              initialDate: controller.toDate.value,
                              firstDate: controller.fromDate.value,
                              lastDate: DateTime(2030),
                            );

                            if (date != null) {
                              controller.updateToDate(date);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Center(
                              child: Text(
                                controller.formatDate(controller.toDate.value),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),

                Gap(35),

                // w4 Submit
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: Obx(
                    () => FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF35419B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () {
                              if (key.currentState!.validate()) {
                                controller.addRequest();
                              }
                            },
                      child: controller.isSubmitting.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Submit",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
