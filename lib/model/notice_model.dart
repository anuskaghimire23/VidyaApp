
class NewsModel {
  final int id;
  final String title;
  final String salutation;
  final String content;
  final String? file;
  final String createdAt;
  final String type;

  NewsModel({
    required this.id,
    required this.title,
    required this.salutation,
    required this.content,
    this.file,
    required this.createdAt,
    required this.type,
  });

  factory NewsModel.fromJson(
    Map<String, dynamic> json, {
    required String type,
  }) {
    return NewsModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      salutation: json['salutation'] ?? '',
      content: json['content'] ?? '',
      file: json['file']?.toString(),
      createdAt: json['created_at'] ?? '',
      type: type,
    );
  }

  String get formattedDate {
    try {
      DateTime date = DateTime.parse(createdAt);
      return '${date.day} ${_month(date.month)}, ${date.year}';
    } catch (e) {
      return '';
    }
  }

  String _month(int month) {
    List<String> months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return months[month - 1];
  }
}
