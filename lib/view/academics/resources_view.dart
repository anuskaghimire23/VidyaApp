
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/assignment_resource_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class ResourceView extends StatefulWidget {
  const ResourceView({super.key});

  @override
  State<ResourceView> createState() => _ResourceViewState();
}

class _ResourceViewState extends State<ResourceView> {

  final controller = Get.find<AssignmentResourceController>();

  @override
  void initState() {
    super.initState();

    // Get the subject ID passed through navigation
   WidgetsBinding.instance.addPostFrameCallback((_) {
  final subjectId = Get.arguments;

  if (subjectId == null || subjectId is! int) {
    print('Subject ID is missing');
    return;
  }

  controller.fetchResources(
    subjectId: subjectId,
    type: 'Assignment',
  );
});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7f7),

      appBar: AppBar(
        backgroundColor: const Color(0xff303f91),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Resources',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Obx(() {

        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Text(controller.errorMessage.value),
          );
        }

        if (controller.resources.isEmpty) {
          return const Center(
            child: Text(
              'No resources available',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.resources.length,

          itemBuilder: (context, index) {

            final resource = controller.resources[index];

            final fileName = resource.files.isNotEmpty
                ? resource.files.first.split('/').last
                : '';

            final extension = fileName.contains('.')
                ? fileName.split('.').last.toUpperCase()
                : 'FILE';

            return GestureDetector(
              onTap: () {
                Get.toNamed(
                  AppRoutes.resourceDetails,
                  arguments: resource.id,
                );
              },

              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),

                child: Row(
                  children: [

                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xfff0f1f8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_outlined,
                        color: Color(0xff303f91),
                        size: 27,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            resource.title ?? 'Untitled Resource',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${resource.subjectName ?? 'Subject'}  •  $extension',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),

                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 15,
                      color: Colors.grey,
                    ),

                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
