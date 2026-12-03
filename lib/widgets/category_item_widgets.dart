
import 'package:flutter/material.dart';
// Used in dashboard in education categpory section
class CategoryItem extends StatelessWidget {

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [

            CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFF0F0F7),
              child: Icon(
                icon,
                size: 18,
                color: Color(0xFF35419B),
              ),
            ),

            SizedBox(width: 12),

            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),

          ],
        ),
      ),
    );
  }
}
