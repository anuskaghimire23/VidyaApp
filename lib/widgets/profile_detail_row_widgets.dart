
import 'package:flutter/material.dart';

class ProfileDetailRow extends StatelessWidget {

  final String title;
  final String value;

  const ProfileDetailRow({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              color: Colors.black87,
            ),
          ),

        ],
      ),
    );
  }
}
