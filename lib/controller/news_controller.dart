
import 'package:get/get.dart';

class NewsController extends GetxController {

  // Selected category
  RxString selectedCategory = 'All'.obs;

  // Dummy news data
  List<Map<String, dynamic>> newsList = [

    {
      'title': 'Thunderbolts Cup 2026 - Swimming Championship.',
      'date': 'June 21, 2026',
      'description': 'Get Ready for the thunderbolts cup 2026!',
      'type': 'News',
      'image': '',
      'details':
          'Dear Parents/Guardians,\n\n'
          'Get ready for the Thunderbolts Cup 2026 Swimming Championship!\n\n'
          'Join us on 22-23 August 2026 and watch the exciting swimming action live on the GEMS Thunderbolts YouTube channel!',
      'link': 'Join Live',
    },

    {
      'title': 'Online Class on Sunday, Bharda 8th 2083',
      'date': 'June 21, 2026',
      'description': 'Please be informed that the classes will be...',
      'type': 'Notice',
      'image': '',
      'details':
          'Dear Parents and Students,\n\n'
          'Please be informed that the classes will be conducted online on Sunday.',
      'link': '',
    },

  ];

  // Filter news according to selected category
  List<Map<String, dynamic>> get filteredNews {

    if (selectedCategory.value == 'All') {
      return newsList;
    }

    return newsList
        .where((news) =>
            news['type'] == selectedCategory.value)
        .toList();
  }

  // Change category
  void changeCategory(String category) {
    selectedCategory.value = category;
  }
}
