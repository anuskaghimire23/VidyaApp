
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vidya_app/widgets/profile_detail_row_widgets.dart';

class ProfileDetailCard extends StatelessWidget {

  final String title;
  final List<ProfileDetailRow> details;

  const ProfileDetailCard({
    super.key,
    required this.title,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),

          Gap(8),

          ...details,

        ],
      ),
    );
  }
}
