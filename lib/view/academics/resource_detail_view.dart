import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/assignment_resource_controller.dart';

class ResourceDetailView extends StatefulWidget {
  const ResourceDetailView({super.key});

  @override
  State<ResourceDetailView> createState() => _ResourceDetailViewState();
}

class _ResourceDetailViewState extends State<ResourceDetailView> {
  final controller = Get.find<AssignmentResourceController>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final int id = Get.arguments as int;
      controller.fetchResourceById(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7f7),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: Obx(
          () => Text(
            controller.selectedResource.value?.subjectName ??
                'Resource Details',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),

      body: Obx(() {
        if (controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final resource = controller.selectedResource.value;

        if (resource == null) {
          return const Center(child: Text('Resource not found'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File preview placeholder
              Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.insert_drive_file_outlined,
                  size: 90,
                  color: Color(0xff303f91),
                ),
              ),

              const SizedBox(height: 18),

              // Resource information
              _section(
                title: 'Resource Information',
                child: Column(
                  children: [
                    _infoRow('Subject', resource.subjectName ?? '-'),

                    _infoRow(
                      'File Type',
                      resource.files.isNotEmpty
                          ? resource.files.first.split('.').last.toUpperCase()
                          : '-',
                    ),

                    _infoRow(
                      'Upload Date',
                      resource.createdAt?.toString().split(' ').first ?? '-',
                    ),

                    _infoRow(
                      'Due Date',
                      resource.duedate?.toString().split(' ').first ?? '-',
                    ),

                    _infoRow(
                      'Teacher',
                      '${resource.creator?.firstName ?? ''} '
                          '${resource.creator?.lastName ?? ''}',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _section(
                title: 'Description',
                child: Html(
                  data: resource.instruction ?? 'No description available',
                  style: {
                    "body": Style(
                      color: Colors.grey.shade700,
                      fontSize: FontSize(14),
                      lineHeight: const LineHeight(1.6),
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                    "p": Style(margin: Margins.zero),
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Files
              _section(
                title: 'Attached Files',
                child: resource.files.isEmpty
                    ? const Text('No files attached')
                    : Column(
                        children: resource.files.map((file) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.insert_drive_file,
                              color: Color(0xff303f91),
                            ),
                            title: Text(
                              file.split('/').last,
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const Divider(height: 22),

          child,
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
