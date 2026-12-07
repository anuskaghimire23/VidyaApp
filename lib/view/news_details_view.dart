
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/notice_model.dart';


class NewsDetailView extends StatelessWidget {
  final NewsModel item;

  NewsDetailView({
    super.key,
    required this.item,
  });

  final Color primaryColor = const Color(0xFF35449A);

  // Convert relative file path into an image URL
  String getImageUrl(String file) {
    if (file.startsWith('http')) {
      return file;
    }

    return 'https://stggems.vidyapp.com/$file';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
        ),
        title: const Text(
          'News & Notification',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Title
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 12),

            // Date
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.formattedDate,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Image
            if (item.file != null && item.file!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  getImageUrl(item.file!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),

            const SizedBox(height: 16),

            // Salutation
            if (item.salutation.isNotEmpty)
              Text(
                item.salutation,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),

            const SizedBox(height: 12),

            // Complete HTML Content
            Html(
              data: item.content,
              style: {
                "body": Style(
                  padding: HtmlPaddings.zero,
                  margin: Margins.zero,
                  fontSize: FontSize(13),
                  color: Colors.black87,
                ),
                "p": Style(
                  margin: Margins.only(bottom: 10),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
