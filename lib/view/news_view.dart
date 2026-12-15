
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/news_controller.dart';
import 'package:vidya_app/model/notice_model.dart';


class NewsView extends StatelessWidget {
  NewsView({super.key});

  final NewsController controller = Get.put(NewsController());

  final Color primaryColor = const Color(0xFF35449A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        toolbarHeight: 100,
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
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [

          // Tabs
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(
              () => Row(
                children: [
                  tabButton('All'),
                  const SizedBox(width: 8),
                  tabButton('Notice'),
                  const SizedBox(width: 8),
                  tabButton('News'),
                ],
              ),
            ),
          ),

          // News List
          Expanded(
            child: Obx(() {

              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final items = controller.filteredList;

              if (items.isEmpty) {
                return const Center(
                  child: Text('No news or notices available'),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.getAllNews,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {

                    final item = items[index];

                    return newsCard(item);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // Tab Button
  Widget tabButton(String title) {
    bool selected = controller.selectedTab.value == title;

    return GestureDetector(
      onTap: () {
        controller.changeTab(title);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected
                ? primaryColor
                : Colors.grey.shade200,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // News Card
  Widget newsCard(NewsModel item) {

    bool isNews = item.type == 'News';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Date and Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.formattedDate,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isNews
                      ? Colors.pink
                      : Colors.teal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.type,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Title
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF202536),
            ),
          ),

          const SizedBox(height: 5),

          // Content
          Text(
            item.content.replaceAll(
              RegExp(r'<[^>]*>'),
              '',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 10),

          // Read More
          Obx(
            () => GestureDetector(
              onTap: () {
                controller.openDetails(item);
              },
              child: Text(
                controller.loadingDetailId.value == item.id
                    ? 'LOADING...'
                    : 'READ MORE...',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
