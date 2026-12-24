import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/model/message_model.dart';
import 'package:vidya_app/view/chat_view.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class MessageView extends GetView<MessageController> {
  const MessageView({super.key});

  static const Color primaryColor = Color(0xFF35419B);
  static const Color backgroundColor = Color(0xFFF7F7FA);

  static const String imageBaseUrl =
      'https://stggems.vidyapp.com/storage/';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          toolbarHeight: 44,
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text(
            'Message',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          leading: IconButton(
            onPressed: () {
              Get.offAllNamed('/dashboard');
            },
            icon: const Icon(Icons.arrow_back_ios),
          ),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Chats'),
              Tab(text: 'Announcements'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Existing Chats UI remains unchanged.
            const ChatView(),

            // Announcements only.
            _buildAnnouncements(),
          ],
        ),
        bottomNavigationBar: BottomNavBar(currentIndex: 1),
      ),
    );
  }

  Widget _buildAnnouncements() {
    return Obx(() {
      if (controller.isAnnouncementsLoading.value ||
          controller.announcements.isEmpty) {
        return const SizedBox.expand();
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.announcements.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final announcement = controller.announcements[index];

          return _announcementCard(announcement);
        },
      );
    });
  }

  Widget _announcementCard(Datum announcement) {
    final creatorName = [
      announcement.creator?.firstName ?? '',
      announcement.creator?.lastName ?? '',
    ].where((name) => name.trim().isNotEmpty).join(' ');

    final detail = _removeHtmlTags(announcement.detail ?? '');

    final files = announcement.files is List
        ? announcement.files as List
        : [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Creator and date.
          Row(
            children: [
              const Icon(
                Icons.campaign_outlined,
                color: primaryColor,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  creatorName.isEmpty ? 'Announcement' : creatorName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
              if (announcement.createdAt != null)
                Text(
                  _formatDate(announcement.createdAt!),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Announcement title.
          Text(
            announcement.title ?? '',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),

          // Announcement description.
          if (detail.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              detail,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
          ],

          // Actual images from backend.
          if (files.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildAnnouncementImages(files),
          ],
        ],
      ),
    );
  }

  Widget _buildAnnouncementImages(List files) {
    final imagePaths = files
        .where((file) => file is String && file.trim().isNotEmpty)
        .map((file) => file.toString().trim())
        .toList();

    if (imagePaths.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: imagePaths.map((path) {
            final imageUrl = _getImageUrl(path);

            return GestureDetector(
              onTap: () {
                Get.to(
                  () => AnnouncementImageViewer(
                    imageUrls: imagePaths
                        .map((item) => _getImageUrl(item))
                        .toList(),
                    initialIndex: imagePaths.indexOf(path),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  // Web: use an HTML <img> if CORS blocks the normal fetch.
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  width: 145,
                  height: 120,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return Container(
                      width: 145,
                      height: 120,
                      color: Colors.grey.shade100,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('ANNOUNCEMENT IMAGE ERROR: $error');

                    return Container(
                      width: 145,
                      height: 120,
                      color: Colors.grey.shade100,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                        size: 32,
                      ),
                    );
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    return '$imageBaseUrl${path.replaceFirst(RegExp(r'^/+'), '')}';
  }

  String _removeHtmlTags(String value) {
    return value
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }
}

// Full-screen announcement image viewer.
class AnnouncementImageViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const AnnouncementImageViewer({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<AnnouncementImageViewer> createState() =>
      _AnnouncementImageViewerState();
}

class _AnnouncementImageViewerState
    extends State<AnnouncementImageViewer> {
  late PageController pageController;
  late int currentIndex;

  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;
    pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${currentIndex + 1}/${widget.imageUrls.length}',
          style: const TextStyle(fontSize: 16),
        ),
      ),
      body: PageView.builder(
        controller: pageController,
        itemCount: widget.imageUrls.length,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.8,
            maxScale: 4,
            child: Center(
              child: Image.network(
                widget.imageUrls[index],
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('VIEWER IMAGE ERROR: $error');

                  return const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                    size: 50,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}