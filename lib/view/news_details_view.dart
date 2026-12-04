
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewsDetailView extends StatelessWidget {

  final Map<String, dynamic> news;

  const NewsDetailView({
    super.key,
    required this.news,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: const Text('News & Notification'),
        centerTitle: true,
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // News Title
            Text(
              news['title'],
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Date
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),

              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F3),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                news['date'],
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // News Image
            if (news['image'] != null &&
                news['image'].toString().isNotEmpty)

              ClipRRect(
                borderRadius: BorderRadius.circular(20),

                child: Image.network(
                  news['image'],
                  width: double.infinity,
                  height: 330,
                  fit: BoxFit.cover,
                ),
              )

            else

              Container(
                width: double.infinity,
                height: 250,

                decoration: BoxDecoration(
                  color: const Color(0xFFE5EAF5),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: const Icon(
                  Icons.image,
                  size: 60,
                  color: Color(0xFF35419B),
                ),
              ),

            const SizedBox(height: 20),

            // Description
            Text(
              news['details'],
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 20),

            // Join Live Link
            if (news['link'] != null &&
                news['link'].toString().isNotEmpty)

              GestureDetector(
                onTap: () {
                  Get.snackbar(
                    'Join Live',
                    'Actual YouTube link will be added later.',
                  );
                },

                child: Text(
                  news['link'],
                  style: const TextStyle(
                    color: Color(0xFF35419B),
                    fontSize: 13,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
