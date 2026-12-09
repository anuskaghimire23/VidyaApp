
import 'package:get/get.dart';

import 'package:vidya_app/model/notice_model.dart';
import 'package:vidya_app/service/news_service.dart';

import 'package:vidya_app/view/news_details_view.dart';

class NewsController extends GetxController {

  var newsList = <NewsModel>[].obs;

  var selectedTab = 'All'.obs;

  var isLoading = false.obs;

  var loadingDetailId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    getAllNews();
  }

  // Handle both direct arrays and {data: []} responses
  List<dynamic> extractList(dynamic response) {
    if (response is List) {
      return response;
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    return [];
  }

  // Get News and Notice
 
Future<void> getAllNews() async {
  try {
    isLoading.value = true;

    List<NewsModel> allItems = [];

    // Fetch News
    final newsResponse = await NewsService.getNews();

    for (var item in newsResponse) {
      allItems.add(
        NewsModel.fromJson(item, type: 'News'),
      );
    }

    // Fetch Notice
    final noticeResponse = await NewsService.getNotice();

    for (var item in noticeResponse) {
      allItems.add(
        NewsModel.fromJson(item, type: 'Notice'),
      );
    }

    // Sort newest first
    allItems.sort((a, b) {
      return b.createdAt.compareTo(a.createdAt);
    });

    newsList.assignAll(allItems);

    // print('TOTAL NEWS AND NOTICE: ${newsList.length}');
    // print('NEWS IDs: ${newsList.map((e) => e.id).toList()}');

  } catch (e) {
    print('GET ALL NEWS ERROR: $e');

    Get.snackbar(
      'API Error',
      e.toString(),
      duration: const Duration(seconds: 5),
    );

  } finally {
    isLoading.value = false;
  }
}


  // Filter News and Notice
  List<NewsModel> get filteredList {

    if (selectedTab.value == 'All') {
      return newsList;
    }

    return newsList
        .where((item) => item.type == selectedTab.value)
        .toList();
  }

  // Change tab
  void changeTab(String tab) {
    selectedTab.value = tab;
  }

  // Open details
  Future<void> openDetails(NewsModel item) async {
    try {
      loadingDetailId.value = item.id;

      final response = await NewsService.getNewsById(item.id);

      Map<String, dynamic> json;

      if (response is List && response.isNotEmpty) {
        json = Map<String, dynamic>.from(response.first);
      } else if (response is Map && response['data'] is Map) {
        json = Map<String, dynamic>.from(response['data']);
      } else if (response is Map) {
        json = Map<String, dynamic>.from(response);
      } else {
        throw Exception('Invalid detail response');
      }

      NewsModel detail = NewsModel.fromJson(
        json,
        type: item.type,
      );

      Get.to(
        () => NewsDetailView(item: detail),
      );

    } catch (e) {
      Get.snackbar('Error', 'Unable to load details');
    } finally {
      loadingDetailId.value = 0;
    }
  }
}
