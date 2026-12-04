
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/news_controller.dart';
import 'package:vidya_app/view/news_details_view.dart';



class NewsView extends StatelessWidget {
  const NewsView({super.key});

  @override
  Widget build(BuildContext context) {

    final controller = Get.put(NewsController());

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

      body: Column(
        children: [

          // Category Tabs
          Padding(
            padding: const EdgeInsets.all(16),

            child: Obx(() => Row(
              children: [

                _categoryButton(controller, 'All'),

                const SizedBox(width: 8),

                _categoryButton(controller, 'Notice'),

                const SizedBox(width: 8),

                _categoryButton(controller, 'News'),

              ],
            )),
          ),

          // News List
          Expanded(
            child: Obx(() {

              final news = controller.filteredNews;

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                itemCount: news.length,

                itemBuilder: (context, index) {

                  final item = news[index];

                  return _newsCard(item);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  // Category Button
  Widget _categoryButton(
    NewsController controller,
    String category,
  ) {

    bool isSelected =
        controller.selectedCategory.value == category;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          controller.changeCategory(category);
        },

        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),

          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF35419B)
                : Colors.white,

            borderRadius: BorderRadius.circular(25),
          ),

          child: Text(
            category,
            textAlign: TextAlign.center,

            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Colors.grey,

              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // News Card
  Widget _newsCard(Map<String, dynamic> item) {

    bool isNews = item['type'] == 'News';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // Date and Category
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: const Color(0xFFF0F0F3),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  item['date'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: isNews
                      ? Colors.pink
                      : Colors.green,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  item['type'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Title
          Text(
            item['title'],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 6),

          // Description
          Text(
            item['description'],
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 10),

          // Read More
          GestureDetector(
            onTap: () {
              Get.to(
                () => NewsDetailView(news: item),
              );
            },

            child: const Text(
              'READ MORE...',
              style: TextStyle(
                color: Color(0xFF35419B),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
